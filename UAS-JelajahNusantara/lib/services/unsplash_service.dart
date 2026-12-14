import 'dart:convert';
import 'package:http/http.dart' as http;

class UnsplashService {
  static const String unsplashBaseUrl = 'https://api.unsplash.com';
  static const String unsplashAccessKey =
      'WxkHlebiNFAvxJVhUjbjloCcd2jmlqLyFKeHDGoVBV0';

  final Map<String, Map<String, String>?> _cache = {};

  /// Mencari foto cadangan dari Unsplash API berdasarkan nama tempat atau kategori.
  Future<Map<String, String>?> searchPhoto(
    String query, {
    String? fallbackQuery,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    final result = await _fetchSinglePhoto(trimmed, isIllustration: false);
    if (result != null) return result;

    if (fallbackQuery != null && fallbackQuery.trim().isNotEmpty) {
      return _fetchSinglePhoto(
        fallbackQuery.trim(),
        isIllustration: true,
      );
    }

    return null;
  }

  Future<Map<String, String>?> _fetchSinglePhoto(
    String query, {
    required bool isIllustration,
  }) async {
    final cacheKey = '${query.toLowerCase()}|$isIllustration';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    try {
      final uri = Uri.parse('$unsplashBaseUrl/search/photos').replace(
        queryParameters: {
          'query': query,
          'per_page': '1',
          'orientation': 'landscape',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Client-ID $unsplashAccessKey',
          'Accept-Version': 'v1',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>?;

        if (results != null && results.isNotEmpty) {
          final first = results.first as Map<String, dynamic>;
          final urls = first['urls'] as Map<String, dynamic>?;
          final user = first['user'] as Map<String, dynamic>?;

          final imageUrl =
              urls?['regular']?.toString() ?? urls?['small']?.toString();
          final photographer = user?['name']?.toString() ?? 'Kontributor Unsplash';

          if (imageUrl != null && imageUrl.isNotEmpty) {
            final photoData = <String, String>{
              'imageUrl': imageUrl,
              'attribution': isIllustration
                  ? 'Foto ilustrasi oleh $photographer di Unsplash'
                  : 'Foto oleh $photographer di Unsplash',
              'license': 'Unsplash License',
            };
            _cache[cacheKey] = photoData;
            return photoData;
          }
        }
      }
    } catch (_) {}

    _cache[cacheKey] = null;
    return null;
  }
}
