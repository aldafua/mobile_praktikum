import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/rencana_wisata.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> simpanProfil({
    required String uid,
    required String nama,
    required String email,
    String? photoPath,
  }) async {
    await _db.collection('users').doc(uid).set(
      {
        'uid': uid,
        'nama': nama,
        'email': email,
        if (photoPath != null) 'photoPath': photoPath,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  static Future<Map<String, dynamic>?> ambilProfil(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  static Future<void> simpanRencana(String uid, RencanaWisata rencana) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('rencana')
        .doc(rencana.id)
        .set(rencana.toJson());
  }

  static Future<void> hapusRencana(String uid, String rencanaId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('rencana')
        .doc(rencanaId)
        .delete();
  }

  static Future<List<RencanaWisata>> ambilSemuaRencana(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('rencana')
        .get();

    return snapshot.docs
        .map((doc) => RencanaWisata.fromJson(doc.data()))
        .toList();
  }

  static Future<void> simpanFavoritIds(String uid, Set<int> ids) async {
    await _db.collection('users').doc(uid).set(
      {'favoritIds': ids.toList()},
      SetOptions(merge: true),
    );
  }

  static Future<Set<int>?> ambilFavoritIds(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final raw = doc.data()?['favoritIds'] as List<dynamic>?;
    if (raw == null) return null;
    return raw.map((e) => (e as num).toInt()).toSet();
  }

  static Future<void> simpanKunjunganIds(String uid, Set<int> ids) async {
    await _db.collection('users').doc(uid).set(
      {'kunjunganIds': ids.toList()},
      SetOptions(merge: true),
    );
  }

  static Future<Set<int>?> ambilKunjunganIds(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final raw = doc.data()?['kunjunganIds'] as List<dynamic>?;
    if (raw == null) return null;
    return raw.map((e) => (e as num).toInt()).toSet();
  }
}
