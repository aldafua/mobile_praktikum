import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/rencana_wisata.dart';
import 'auth_service.dart';

class RencanaService {
  static String get _keyRencanaV2 =>
      'daftar_rencana_wisata_v2_${AuthService.currentUid ?? 'guest'}';

  static Future<List<RencanaWisata>> ambilRencana() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyRencanaV2);
    if (raw == null || raw.isEmpty) return [];

    try {
      final List<dynamic> decoded = jsonDecode(raw);
      return decoded
          .map((e) => RencanaWisata.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> simpanRencana(List<RencanaWisata> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(daftar.map((e) => e.toJson()).toList());
    await prefs.setString(_keyRencanaV2, encoded);
  }
}
