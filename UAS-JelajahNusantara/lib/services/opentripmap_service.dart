
import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenTripMapService {
  static const String _baseUrl =
      'https://api.opentripmap.com/0.1/en/places';

  // Gunakan API Key pengganti milikmu.
  // Jangan membagikan API Key kepada orang lain.
  static const String _apiKey = '5ae2e3f221c38a28845f05b68c58e011773f761187e31e7d7c0f56fe';

  /// Mengambil daftar tempat wisata berdasarkan koordinat.
  Future<List<Map<String, dynamic>>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    int radius = 5000,
    int limit = 20,
  }) async {
    final uri = Uri.parse('$_baseUrl/radius').replace(
      queryParameters: {
        'radius': radius.toString(),
        'lon': longitude.toString(),
        'lat': latitude.toString(),
        'kinds':
            'natural,cultural,historic,architecture,museums,amusement_parks,zoos,aquariums,view_points',
        'format': 'json',
        'limit': limit.toString(),
        'apikey': _apiKey,
      },
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      // Kategori yang termasuk destinasi wisata murni.
      const allowedKinds = {
        'natural',
        'beaches',
        'waterfalls',
        'caves',
        'national_parks',
        'gardens_and_parks',
        'museums',
        'cultural',
        'historic',
        'architecture',
        'monuments',
        'monuments_and_memorials',
        'view_points',
        'amusement_parks',
        'water_parks',
        'theme_parks',
        'zoos',
        'aquariums',
      };

      // Kategori tempat non-wisata yang harus dikecualikan (bioskop, mall, belanja, fasilitas umum).
      const excludedKinds = {
        'religion',
        'mosques',
        'churches',
        'synagogues',
        'other_temples',
        'monasteries',
        'cemeteries',
        'burial_places',
        'cinemas',
        'movie_theatres',
        'theatres_and_entertainments',
        'malls',
        'supermarkets',
        'shops',
        'shopping',
        'marketplaces',
        'banks',
        'atm',
        'foods',
        'restaurants',
        'cafes',
        'fast_food',
        'food_shops',
        'pubs',
        'bars',
        'clubs',
        'nightclubs',
        'casinos',
        'accommodations',
        'hotels',
        'motels',
        'hostels',
        'guest_houses',
        'apartments',
        'transport',
        'fuel',
        'car_rental',
        'parking',
        'toilets',
        'post_offices',
        'police',
        'hospitals',
        'pharmacies',
        'dentists',
        'doctors',
        'schools',
        'kindergartens',
        'colleges',
        'universities',
        'offices',
        'industrial_facilities',
        'commercial',
        'other',
        'unclassified_objects',
      };

      // Kata kunci nama yang bukan destinasi wisata
      const excludedKeywords = [
        'massage',
        'pijat',
        'reflexology',
        'refleksi',
        'spa',
        'salon',
        'barber',
        'cinema',
        'bioskop',
        'movimax',
        'xxi',
        'cgv',
        'cinepolis',
        'mall',
        'plaza',
        'hotel',
        'homestay',
        'residence',
        'apartment',
        'apartemen',
        'karaoke',
        'billiard',
        'warnet',
        'laundry',
        'bengkel',
        'klinik',
        'clinic',
        'apotek',
        'pharmacy',
        'hospital',
        'rumah sakit',
        'spbu',
        'indomaret',
        'alfamart',
        'toko',
      ];

      // Memeriksa nama dan kategori setiap tempat.
      return data
          .where((place) {
            final name = place['name']?.toString().trim() ?? '';
            final nameLower = name.toLowerCase();

            if (name.isEmpty) return false;

            // Saring nama yang mengandung kata kunci non-wisata
            final isExcludedByName = excludedKeywords
                .any((keyword) => nameLower.contains(keyword));
            if (isExcludedByName) return false;

            final kinds = (place['kinds']?.toString() ?? '')
                .split(',')
                .map((kind) => kind.trim().toLowerCase())
                .toSet();

            final isTourism =
                kinds.intersection(allowedKinds).isNotEmpty;

            final isExcluded =
                kinds.intersection(excludedKinds).isNotEmpty;

            return isTourism && !isExcluded;
          })
          .map((place) => Map<String, dynamic>.from(place))
          .toList();
    }

    throw Exception(
      'Gagal mengambil data wisata: ${response.statusCode}',
    );
  }
    /// Mengambil informasi detail tempat wisata berdasarkan XID.
  Future<Map<String, dynamic>> getPlaceDetails(String xid) async {
    final uri = Uri.parse('$_baseUrl/xid/$xid').replace(
      queryParameters: {
        'apikey': _apiKey,
      },
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    }

    throw Exception(
      'Gagal mengambil detail wisata: ${response.statusCode}',
    );
  }
}
