import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

class KunjunganService {
  static String get _keyKunjungan =>
      'daftar_wisata_dikunjungi_${AuthService.currentUid ?? 'guest'}';

  /// Mengambil daftar ID wisata yang sudah dikunjungi milik akun yang sedang login.
  static Future<Set<int>> ambilKunjungan() async {
    final prefs = await SharedPreferences.getInstance();
    final daftarId = prefs.getStringList(_keyKunjungan) ?? [];

    return daftarId.map((id) => int.tryParse(id)).whereType<int>().toSet();
  }

  /// Menyimpan seluruh daftar ID kunjungan untuk akun yang sedang login.
  static Future<void> simpanSemuaKunjungan(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _keyKunjungan,
      ids.map((id) => id.toString()).toList(),
    );
  }

  /// Menambah atau menghapus status kunjungan untuk akun yang sedang login.
  static Future<void> ubahKunjungan(
    int idWisata,
    bool sudahDikunjungi,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final daftarId = prefs.getStringList(_keyKunjungan) ?? [];

    if (sudahDikunjungi) {
      if (!daftarId.contains(idWisata.toString())) {
        daftarId.add(idWisata.toString());
      }
    } else {
      daftarId.remove(idWisata.toString());
    }

    await prefs.setStringList(_keyKunjungan, daftarId);
  }
}
