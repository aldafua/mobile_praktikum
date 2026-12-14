import 'package:firebase_auth/firebase_auth.dart';

import 'firestore_service.dart';

class UserAccount {
  final String uid;
  final String nama;
  final String email;
  final String? photoPath;

  const UserAccount({
    required this.uid,
    required this.nama,
    required this.email,
    this.photoPath,
  });

  UserAccount copyWith({
    String? uid,
    String? nama,
    String? email,
    String? photoPath,
  }) {
    return UserAccount(
      uid: uid ?? this.uid,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}

/// Service autentikasi menggunakan Firebase Authentication dan Cloud Firestore.
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get currentUid => _auth.currentUser?.uid;

  static Future<String?> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          )
          .timeout(const Duration(seconds: 20));

      final user = credential.user;
      if (user != null) {
        // Update displayName & simpan profil Firestore dengan timeout agar tidak hang
        // jika Firestore lambat atau belum aktif, tanpa membatalkan akun yang sudah dibuat.
        try {
          await user
              .updateDisplayName(nama.trim())
              .timeout(const Duration(seconds: 5));
        } catch (_) {}

        try {
          await FirestoreService.simpanProfil(
            uid: user.uid,
            nama: nama.trim(),
            email: email.trim().toLowerCase(),
          ).timeout(const Duration(seconds: 6));
        } catch (_) {}
      }

      try {
        await _auth.signOut().timeout(const Duration(seconds: 5));
      } catch (_) {}

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Email sudah terdaftar. Silakan login atau gunakan email lain.';
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'weak-password':
          return 'Password terlalu lemah (minimal 6 karakter).';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
        default:
          return e.message ?? 'Registrasi gagal. Silakan coba lagi.';
      }
    } catch (_) {
      return 'Koneksi timeout atau terjadi kesalahan. Silakan coba lagi.';
    }
  }

  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau password salah.';
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
        default:
          return e.message ?? 'Login gagal. Silakan coba lagi.';
      }
    } catch (_) {
      return 'Terjadi kesalahan saat login.';
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }

  static Future<UserAccount?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final data = await FirestoreService.ambilProfil(user.uid);
      return UserAccount(
        uid: user.uid,
        nama: data?['nama']?.toString() ??
            user.displayName ??
            'Pengguna Jelajah Nusantara',
        email: data?['email']?.toString() ?? user.email ?? '',
        photoPath: data?['photoPath']?.toString(),
      );
    } catch (_) {
      return UserAccount(
        uid: user.uid,
        nama: user.displayName ?? 'Pengguna Jelajah Nusantara',
        email: user.email ?? '',
      );
    }
  }

  static Future<UserAccount?> updateProfile({
    required String nama,
    String? photoPath,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    await user.updateDisplayName(nama.trim());
    await FirestoreService.simpanProfil(
      uid: user.uid,
      nama: nama.trim(),
      email: user.email ?? '',
      photoPath: photoPath,
    );

    return getCurrentUser();
  }
}
