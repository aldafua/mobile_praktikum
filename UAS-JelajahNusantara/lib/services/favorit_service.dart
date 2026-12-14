import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

class FavoritService {
  static String get _keyFavorit =>
      'daftar_wisata_favorit_${AuthService.currentUid ?? 'guest'}';

  /// Mengambil daftar ID wisata yang difavoritkan milik akun yang sedang login.
  static Future<Set<int>> ambilFavorit() async {
    final prefs = await SharedPreferences.getInstance();
    final daftarId = prefs.getStringList(_keyFavorit) ?? [];

    return daftarId.map((id) => int.tryParse(id)).whereType<int>().toSet();
  }

  /// Menyimpan seluruh daftar ID favorit untuk akun yang sedang login.
  static Future<void> simpanSemuaFavorit(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _keyFavorit,
      ids.map((id) => id.toString()).toList(),
    );
  }

  /// Menambah atau menghapus status favorit wisata untuk akun yang sedang login.
  static Future<void> ubahFavorit(int idWisata, bool isFavorit) async {
    final prefs = await SharedPreferences.getInstance();
    final daftarId = prefs.getStringList(_keyFavorit) ?? [];

    if (isFavorit) {
      if (!daftarId.contains(idWisata.toString())) {
        daftarId.add(idWisata.toString());
      }
    } else {
      daftarId.remove(idWisata.toString());
    }

    await prefs.setStringList(_keyFavorit, daftarId);
  }
}
