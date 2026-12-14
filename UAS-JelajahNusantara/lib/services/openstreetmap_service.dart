import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenStreetMapService {
  static const String _userAgent = 'JelajahNusantara/1.0 (Android Mobile App; contact@jelajahnusantara.id)';

  /// Mengambil informasi alamat dan lokasi geografis menggunakan OpenStreetMap Nominatim Reverse Geocoding.
  Future<String?> getFormattedAddress({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=$latitude&lon=$longitude&format=json&addressdetails=1',
      );

      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final address = data['address'] as Map<String, dynamic>?;

        if (address != null) {
          final parts = <String>[];

          final city = address['city'] ??
              address['town'] ??
              address['regency'] ??
              address['county'] ??
              address['municipality'];

          final state = address['state'] ?? address['province'];

          if (city != null && city.toString().trim().isNotEmpty) {
            parts.add(city.toString().trim());
          }
          if (state != null && state.toString().trim().isNotEmpty) {
            parts.add(state.toString().trim());
          }

          if (parts.isNotEmpty) {
            return parts.join(', ');
          }

          final displayName = data['display_name']?.toString();
          if (displayName != null && displayName.isNotEmpty) {
            return displayName;
          }
        }
      }
    } catch (_) {}

    return null;
  }

  /// Mencari koordinat latitude dan longitude dari nama kota/kabupaten di Indonesia.
  Future<Map<String, double>?> geocodeCity(
    String cityName, {
    String? provinceName,
  }) async {
    try {
      final cleanedCity = cityName
          .replaceAll(RegExp(r'^(KABUPATEN|KOTA)\s+', caseSensitive: false), '')
          .trim();
      final query = provinceName != null && provinceName.trim().isNotEmpty
          ? '$cleanedCity, $provinceName, Indonesia'
          : '$cleanedCity, Indonesia';

      final uri = Uri.parse('https://nominatim.openstreetmap.org/search')
          .replace(
        queryParameters: {
          'q': query,
          'countrycodes': 'id',
          'format': 'json',
          'limit': '1',
        },
      );

      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final first = data.first as Map<String, dynamic>;
          final lat = double.tryParse(first['lat']?.toString() ?? '');
          final lon = double.tryParse(first['lon']?.toString() ?? '');
          if (lat != null && lon != null) {
            return {'lat': lat, 'lon': lon};
          }
        }
      }
    } catch (_) {}

    return null;
  }

  /// Mencari objek wisata di sekitar koordinat GPS menggunakan Overpass API.
  Future<List<Map<String, dynamic>>> fetchNearbyTourismOverpass({
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) async {
    final query = '''
[out:json][timeout:15];
(
  node["tourism"~"attraction|museum|viewpoint|theme_park|zoo|aquarium"](around:$radiusMeters,$latitude,$longitude);
  way["tourism"~"attraction|museum|viewpoint|theme_park|zoo|aquarium"](around:$radiusMeters,$latitude,$longitude);
  node["natural"~"peak|volcano|beach|water|waterfall|spring"](around:$radiusMeters,$latitude,$longitude);
  node["historic"~"monument|memorial|archaeological_site|castle|ruins"](around:$radiusMeters,$latitude,$longitude);
  way["leisure"~"park|water_park|nature_reserve"](around:$radiusMeters,$latitude,$longitude);
);
out center 60;
''';

    final endpoints = [
      'https://overpass-api.de/api/interpreter',
      'https://overpass.kumi.systems/api/interpreter',
      'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
    ];

    http.Response? response;
    for (final endpoint in endpoints) {
      try {
        final res = await http
            .post(
              Uri.parse(endpoint),
              headers: {
                'User-Agent': _userAgent,
                'Content-Type': 'application/x-www-form-urlencoded',
              },
              body: {'data': query},
            )
            .timeout(const Duration(seconds: 12));
        if (res.statusCode == 200 && res.body.trimLeft().startsWith('{')) {
          response = res;
          break;
        }
      } catch (_) {}
    }

    if (response == null) {
      throw Exception('Server Overpass sedang sibuk. Silakan coba lagi.');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final elements = decoded['elements'] as List<dynamic>? ?? [];
    final Set<String> seenOsmIds = {};
    final List<Map<String, dynamic>> results = [];

    for (final el in elements) {
      final item = el as Map<String, dynamic>;
      final tags = item['tags'] as Map<String, dynamic>? ?? {};
      final name = tags['name']?.toString().trim() ?? '';
      if (name.isEmpty) continue;

      final osmKey = '${item['type']}_${item['id']}';
      if (seenOsmIds.contains(osmKey)) continue;
      seenOsmIds.add(osmKey);

      final center = item['center'] as Map<String, dynamic>?;
      final lat = (item['lat'] as num?)?.toDouble() ??
          (center?['lat'] as num?)?.toDouble();
      final lon = (item['lon'] as num?)?.toDouble() ??
          (center?['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) continue;

      final kategori = _mapOsmKategori(name, tags);
      if (kategori == null) continue;

      results.add({
        'osmId': osmKey,
        'nama': name,
        'kategori': kategori,
        'lat': lat,
        'lon': lon,
        'alamat': tags['addr:city']?.toString() ??
            tags['addr:street']?.toString() ??
            'Sekitar lokasi Anda',
      });
    }

    return results;
  }

  String? _mapOsmKategori(String name, Map<String, dynamic> tags) {
    final lowerName = name.toLowerCase();
    const blockedKeywords = [
      'massage',
      'pijat',
      'reflexology',
      'refleksi',
      'spa',
      'salon',
      'barber',
      'klinik',
      'clinic',
      'apotek',
      'pharmacy',
      'rumah sakit',
      'hospital',
      'laundry',
      'bengkel',
      'toko',
      'minimarket',
      'supermarket',
      'indomaret',
      'alfamart',
      'hotel',
      'homestay',
      'guest house',
      'kost',
      'kos ',
      'bank',
      'atm',
      'spbu',
      'karaoke',
      'bioskop',
      'cinema',
      'mall',
      'plaza',
    ];
    if (blockedKeywords.any((k) => lowerName.contains(k))) {
      return null;
    }

    // Tolak objek yang memiliki tag komersial/kesehatan/jasa
    if (tags.containsKey('shop') ||
        tags.containsKey('healthcare') ||
        tags.containsKey('office') ||
        tags.containsKey('craft') ||
        tags.containsKey('beauty') ||
        tags.containsKey('massage')) {
      return null;
    }

    final tourism = tags['tourism']?.toString().toLowerCase() ?? '';
    final natural = tags['natural']?.toString().toLowerCase() ?? '';
    final historic = tags['historic']?.toString().toLowerCase() ?? '';
    final leisure = tags['leisure']?.toString().toLowerCase() ?? '';
    final amenity = tags['amenity']?.toString().toLowerCase() ?? '';

    const blockedAmenities = {
      'hotel',
      'restaurant',
      'cafe',
      'fast_food',
      'atm',
      'bank',
      'fuel',
      'place_of_worship',
      'clinic',
      'hospital',
      'pharmacy',
      'doctors',
      'dentist',
      'school',
      'university',
      'college',
      'marketplace',
    };
    if (amenity.isNotEmpty && blockedAmenities.contains(amenity)) {
      return null;
    }

    if (natural == 'peak' || natural == 'volcano') return 'Gunung';
    if (natural == 'beach') return 'Pantai';
    if (historic.isNotEmpty || tourism == 'museum') return 'Sejarah';
    if (natural == 'water' || natural == 'spring') return 'Danau';
    if (natural == 'waterfall' ||
        leisure == 'nature_reserve' ||
        tourism == 'viewpoint') {
      return 'Alam';
    }
    if (tourism == 'theme_park' ||
        tourism == 'zoo' ||
        tourism == 'aquarium' ||
        tourism == 'attraction' ||
        leisure == 'park' ||
        leisure == 'water_park') {
      return 'Rekreasi';
    }
    return null;
  }
}

