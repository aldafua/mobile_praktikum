import 'dart:convert';
import 'package:http/http.dart' as http;

class WikipediaService {
  static const String _userAgent =
      'JelajahNusantara/1.0 (Android Mobile App; contact@jelajahnusantara.id)';

  /// Memeriksa apakah judul hasil pencarian benar-benar relevan dengan tempat yang dicari.
  bool _isTitleMatch(String query, String resultTitle) {
    final q = query.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();
    final t =
        resultTitle.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();

    if (t.isEmpty || q.isEmpty) return false;

    // 1. Cocok persis atau salah satu terkandung langsung
    if (t == q || t.contains(q) || q.contains(t)) return true;

    // 2. Periksa kecocokan kata kunci utama (abaikan kata sambung)
    const stopWords = {
      'dan',
      'di',
      'ke',
      'dari',
      'yang',
      'untuk',
      'pada',
      'the',
      'of',
      'in',
      'and'
    };
    final qWords = q
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2 && !stopWords.contains(w))
        .toSet();
    final tWords = t
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2 && !stopWords.contains(w))
        .toSet();

    if (qWords.isEmpty || tWords.isEmpty) return false;

    final intersection = qWords.intersection(tWords);
    // Minimal separuh kata kunci harus ada di judul artikel
    return intersection.length >= (qWords.length / 2).ceil();
  }

  /// Mengambil ringkasan deskripsi destinasi dari Wikipedia Bahasa Indonesia.
  Future<Map<String, dynamic>?> getSummary(String query) async {
    final cleanQuery = query
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^\w\d_]'), '');

    if (cleanQuery.isEmpty) return null;

    try {
      final summaryUri = Uri.parse(
        'https://id.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(cleanQuery)}',
      );

      final response = await http.get(
        summaryUri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final title = data['title']?.toString() ?? '';
        final extract = data['extract']?.toString();

        // Validasi kecocokan judul
        if (extract != null &&
            extract.trim().isNotEmpty &&
            _isTitleMatch(query, title)) {
          final thumbnailMap = data['thumbnail'] as Map<String, dynamic>?;
          final contentUrls = data['content_urls'] as Map<String, dynamic>?;
          final desktop = contentUrls?['desktop'] as Map<String, dynamic>?;

          return {
            'title': title,
            'extract': extract.trim(),
            'thumbnail': thumbnailMap?['source']?.toString(),
            'pageUrl': desktop?['page']?.toString() ??
                'https://id.wikipedia.org/wiki/${Uri.encodeComponent(cleanQuery)}',
          };
        }
      }

      // Jika pencarian langsung tidak cocok, gunakan MediaWiki search API dengan verifikasi ketat
      return await _searchWikipedia(query);
    } catch (_) {
      return null;
    }
  }

  /// Pencarian alternatif jika judul halaman tidak langsung cocok.
  Future<Map<String, dynamic>?> _searchWikipedia(String keyword) async {
    try {
      final searchUri = Uri.parse(
        'https://id.wikipedia.org/w/api.php?action=query&list=search&srsearch=${Uri.encodeComponent(keyword)}&format=json&utf8=1&srlimit=3',
      );

      final response = await http.get(
        searchUri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final query = data['query'] as Map<String, dynamic>?;
        final search = query?['search'] as List<dynamic>?;

        if (search != null && search.isNotEmpty) {
          for (final result in search) {
            final resMap = result as Map<String, dynamic>;
            final matchedTitle = resMap['title']?.toString() ?? '';

            // TOLAK jika judul artikel tidak relevan dengan query (mencegah salah tempat)
            if (!_isTitleMatch(keyword, matchedTitle)) {
              continue;
            }

            final summaryUri = Uri.parse(
              'https://id.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(matchedTitle)}',
            );

            final subResp = await http.get(
              summaryUri,
              headers: {'User-Agent': _userAgent},
            ).timeout(const Duration(seconds: 8));

            if (subResp.statusCode == 200) {
              final subData = jsonDecode(subResp.body) as Map<String, dynamic>;
              final extract = subData['extract']?.toString();

              if (extract != null && extract.trim().isNotEmpty) {
                final thumbnailMap =
                    subData['thumbnail'] as Map<String, dynamic>?;
                final contentUrls =
                    subData['content_urls'] as Map<String, dynamic>?;
                final desktop = contentUrls?['desktop'] as Map<String, dynamic>?;

                return {
                  'title': subData['title']?.toString() ?? matchedTitle,
                  'extract': extract.trim(),
                  'thumbnail': thumbnailMap?['source']?.toString(),
                  'pageUrl': desktop?['page']?.toString() ??
                      'https://id.wikipedia.org/wiki/${Uri.encodeComponent(matchedTitle)}',
                };
              }
            }
          }
        }
      }
    } catch (_) {}

    return null;
  }
}
