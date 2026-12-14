import 'dart:convert';
import 'package:http/http.dart' as http;

class WikimediaService {
  static const String _userAgent =
      'JelajahNusantara/1.0 (Android Mobile App; contact@jelajahnusantara.id)';

  /// Mengambil informasi atribusi dan lisensi untuk file Wikimedia Commons spesifik.
  Future<Map<String, dynamic>?> getExactFileWithAttribution(
      String fullFileName) async {
    try {
      final fileName = fullFileName.startsWith('File:')
          ? fullFileName
          : 'File:$fullFileName';

      final uri = Uri.parse(
        'https://commons.wikimedia.org/w/api.php?action=query&prop=imageinfo&iiprop=url|extmetadata&titles=${Uri.encodeComponent(fileName)}&format=json',
      );

      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final queryResult = data['query'] as Map<String, dynamic>?;
        final pages = queryResult?['pages'] as Map<String, dynamic>?;

        if (pages != null && pages.isNotEmpty) {
          final firstPage = pages.values.first as Map<String, dynamic>;
          final imageInfoList = firstPage['imageinfo'] as List<dynamic>?;

          if (imageInfoList != null && imageInfoList.isNotEmpty) {
            final imageInfo = imageInfoList.first as Map<String, dynamic>;
            final url = imageInfo['url']?.toString();
            final extMetadata =
                imageInfo['extmetadata'] as Map<String, dynamic>?;

            final artistRaw = extMetadata?['Artist']?['value']?.toString();
            final license =
                extMetadata?['LicenseShortName']?['value']?.toString() ??
                    extMetadata?['UsageTerms']?['value']?.toString();
            final licenseUrl = extMetadata?['LicenseUrl']?['value']?.toString();

            final cleanArtist =
                artistRaw?.replaceAll(RegExp(r'<[^>]*>'), '').trim();

            if (url != null && url.isNotEmpty) {
              return {
                'imageUrl': url,
                'artist': cleanArtist,
                'license': license,
                'licenseUrl': licenseUrl,
                'attribution': cleanArtist != null && license != null
                    ? 'Foto oleh $cleanArtist ($license via Wikimedia Commons)'
                    : 'Sumber: Wikimedia Commons',
              };
            }
          }
        }
      }
    } catch (_) {}

    return null;
  }

  /// Mengambil foto resmi dan informasi lisensi/atribusi dari Wikimedia Commons dengan verifikasi ketat.
  Future<Map<String, dynamic>?> getImageWithAttribution(String query) async {
    try {
      final searchUri = Uri.parse(
        'https://commons.wikimedia.org/w/api.php?action=query&prop=imageinfo&iiprop=url|extmetadata&generator=search&gsrsearch=${Uri.encodeComponent(query)}&gsrlimit=3&format=json',
      );

      final response = await http.get(
        searchUri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final queryResult = data['query'] as Map<String, dynamic>?;
        final pages = queryResult?['pages'] as Map<String, dynamic>?;

        if (pages != null && pages.isNotEmpty) {
          final queryKeywords = query
              .toLowerCase()
              .split(RegExp(r'\s+'))
              .where((w) => w.length > 2)
              .toSet();

          for (final page in pages.values) {
            final pageMap = page as Map<String, dynamic>;
            final title = pageMap['title']?.toString().toLowerCase() ?? '';

            // Validasi: Pastikan nama file di Wikimedia Commons mengandung setidaknya satu kata kunci destinasi
            final titleWords = title
                .replaceAll('file:', '')
                .split(RegExp(r'[^\w\d]+'))
                .where((w) => w.length > 2)
                .toSet();

            if (queryKeywords.intersection(titleWords).isEmpty) {
              // Abaikan gambar jika nama filenya sama sekali tidak berkaitan dengan query
              continue;
            }

            final imageInfoList = pageMap['imageinfo'] as List<dynamic>?;

            if (imageInfoList != null && imageInfoList.isNotEmpty) {
              final imageInfo = imageInfoList.first as Map<String, dynamic>;
              final url = imageInfo['url']?.toString();
              final extMetadata =
                  imageInfo['extmetadata'] as Map<String, dynamic>?;

              final artistRaw = extMetadata?['Artist']?['value']?.toString();
              final license =
                  extMetadata?['LicenseShortName']?['value']?.toString() ??
                      extMetadata?['UsageTerms']?['value']?.toString();
              final licenseUrl =
                  extMetadata?['LicenseUrl']?['value']?.toString();

              final cleanArtist =
                  artistRaw?.replaceAll(RegExp(r'<[^>]*>'), '').trim();

              if (url != null && url.isNotEmpty) {
                return {
                  'imageUrl': url,
                  'artist': cleanArtist,
                  'license': license,
                  'licenseUrl': licenseUrl,
                  'attribution': cleanArtist != null && license != null
                      ? 'Foto oleh $cleanArtist ($license via Wikimedia Commons)'
                      : 'Sumber: Wikimedia Commons',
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
