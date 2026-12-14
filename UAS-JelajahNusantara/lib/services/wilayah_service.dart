import 'dart:convert';
import 'package:http/http.dart' as http;

class WilayahItem {
  final String id;
  final String name;

  const WilayahItem({
    required this.id,
    required this.name,
  });

  factory WilayahItem.fromJson(Map<String, dynamic> json) {
    return WilayahItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class WilayahService {
  static const String wilayahBaseUrl =
      'https://emsifa.github.io/api-wilayah-indonesia/api';

  List<WilayahItem>? _cachedProvinsi;
  final Map<String, List<WilayahItem>> _cachedKabupaten = {};

  /// Mengambil daftar seluruh provinsi di Indonesia.
  Future<List<WilayahItem>> getProvinsi() async {
    if (_cachedProvinsi != null) {
      return _cachedProvinsi!;
    }

    try {
      final uri = Uri.parse('$wilayahBaseUrl/provinces.json');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _cachedProvinsi = data
            .map((e) => WilayahItem.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        return _cachedProvinsi!;
      }
    } catch (_) {}

    return [];
  }

  /// Mengambil daftar kabupaten/kota berdasarkan ID provinsi.
  Future<List<WilayahItem>> getKabupatenKota(String provinsiId) async {
    if (_cachedKabupaten.containsKey(provinsiId)) {
      return _cachedKabupaten[provinsiId]!;
    }

    try {
      final uri = Uri.parse('$wilayahBaseUrl/regencies/$provinsiId.json');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final list = data
            .map((e) => WilayahItem.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        _cachedKabupaten[provinsiId] = list;
        return list;
      }
    } catch (_) {}

    return [];
  }
}
