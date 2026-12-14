import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/wisata.dart';
import 'openstreetmap_service.dart';
import 'opentripmap_service.dart';
import 'unsplash_service.dart';
import 'wikimedia_service.dart';
import 'wikipedia_service.dart';

class WisataService {
  static final WisataService _instance = WisataService._internal();
  factory WisataService() => _instance;
  WisataService._internal();

  final OpenTripMapService _openTripMap = OpenTripMapService();
  final WikipediaService _wikipedia = WikipediaService();
  final WikimediaService _wikimedia = WikimediaService();
  final OpenStreetMapService _openStreetMap = OpenStreetMapService();
  final UnsplashService _unsplash = UnsplashService();

  static const String _keyCacheWisata = 'cached_daftar_wisata_api_v2';

  List<Wisata>? _cachedList;

  /// Mengambil daftar destinasi utama yang terintegrasi dengan API.
  Future<List<Wisata>> getDaftarWisata({bool forceRefresh = false}) async {
    if (_cachedList != null && !forceRefresh) {
      return _cachedList!;
    }

    final prefs = await SharedPreferences.getInstance();
    final cachedJson = prefs.getString(_keyCacheWisata);

    if (cachedJson != null && !forceRefresh) {
      try {
        final List<dynamic> decoded = jsonDecode(cachedJson);
        _cachedList = decoded
            .map((item) => Wisata.fromJson(item as Map<String, dynamic>))
            .toList();
        return _cachedList!;
      } catch (_) {}
    }

    List<Wisata> currentList = List<Wisata>.from(daftarWisata);
    _cachedList = currentList;

    _sinkronkanDataApi(currentList);

    return currentList;
  }

  /// Sinkronisasi data API di latar belakang dan simpan ke SharedPreferences
  Future<void> _sinkronkanDataApi(List<Wisata> baseList) async {
    try {
      final List<Wisata> updatedList = [];

      for (final wisata in baseList) {
        Wisata updated = wisata;

        // Ambil deskripsi dan thumbnail dari Wikipedia (dengan validasi kecocokan ketat)
        final wikiData = await _wikipedia.getSummary(wisata.nama);
        if (wikiData != null) {
          updated = updated.copyWith(
            deskripsi: wikiData['extract']?.toString() ?? updated.deskripsi,
            wikipediaUrl: wikiData['pageUrl']?.toString(),
            imageUrl: updated.imageUrl ?? wikiData['thumbnail']?.toString(),
          );
        }

        // Ambil foto dan atribusi dari Wikimedia Commons jika relevan
        if (updated.imageAttribution == null) {
          final mediaData =
              await _wikimedia.getImageWithAttribution(wisata.nama);
          if (mediaData != null) {
            updated = updated.copyWith(
              imageUrl: mediaData['imageUrl']?.toString() ?? updated.imageUrl,
              imageAttribution: mediaData['attribution']?.toString(),
              imageLicense: mediaData['license']?.toString(),
            );
          }
        }

        // Jika Wikimedia/Wikipedia belum ada foto, coba Unsplash dengan nama spesifik
        if (updated.imageUrl == null) {
          final unsplashData =
              await _unsplash.searchPhoto('${wisata.nama} Indonesia');
          if (unsplashData != null) {
            updated = updated.copyWith(
              imageUrl: unsplashData['imageUrl'],
              imageAttribution: unsplashData['attribution'],
              imageLicense: unsplashData['license'],
            );
          }
        }

        // Ambil alamat akurat dari OpenStreetMap
        if (updated.latitude != null && updated.longitude != null) {
          final address = await _openStreetMap.getFormattedAddress(
            latitude: updated.latitude!,
            longitude: updated.longitude!,
          );
          if (address != null && address.isNotEmpty) {
            updated = updated.copyWith(lokasi: address);
          }
        }

        updatedList.add(updated.copyWith(isDynamic: true));
      }

      _cachedList = updatedList;

      // Simpan ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final jsonList = updatedList.map((w) => w.toJson()).toList();
      await prefs.setString(_keyCacheWisata, jsonEncode(jsonList));
    } catch (_) {}
  }

  /// Mengambil detail destinasi yang diperkaya dengan OpenTripMap, Wikipedia, Wikimedia, dan OpenStreetMap.
  Future<Wisata> getDetailWisata(Wisata wisata) async {
    Wisata updated = wisata;

    try {
      // 1. Ambil detail OpenTripMap jika memiliki XID
      if (wisata.xid != null && wisata.xid!.isNotEmpty) {
        try {
          final otmDetail = await _openTripMap.getPlaceDetails(wisata.xid!);
          final point = otmDetail['point'] as Map<String, dynamic>?;
          final otmExtracts =
              otmDetail['wikipedia_extracts'] as Map<String, dynamic>?;
          final otmText = otmExtracts?['text']?.toString();
          final otmPreview = otmDetail['preview'] as Map<String, dynamic>?;
          final otmImg = otmPreview?['source']?.toString();
          final otmImageFile = otmDetail['image']?.toString();

          updated = updated.copyWith(
            latitude: (point?['lat'] as num?)?.toDouble() ?? updated.latitude,
            longitude: (point?['lon'] as num?)?.toDouble() ?? updated.longitude,
            deskripsi: (otmText != null && otmText.isNotEmpty)
                ? otmText
                : updated.deskripsi,
            imageUrl: otmImg ?? updated.imageUrl,
          );

          // Jika ada referensi file Wikimedia di OpenTripMap, ambil lisensi resminya
          if (otmImageFile != null && otmImageFile.contains('File:')) {
            final fileName = otmImageFile.substring(otmImageFile.indexOf('File:'));
            final mediaExact =
                await _wikimedia.getExactFileWithAttribution(fileName);
            if (mediaExact != null) {
              updated = updated.copyWith(
                imageUrl: mediaExact['imageUrl']?.toString() ?? updated.imageUrl,
                imageAttribution: mediaExact['attribution']?.toString(),
                imageLicense: mediaExact['license']?.toString(),
              );
            }
          }
        } catch (_) {}
      }

      // 2. Ambil deskripsi resmi Bahasa Indonesia dari Wikipedia (hanya jika judul benar-benar cocok)
      final wiki = await _wikipedia.getSummary(wisata.nama);
      if (wiki != null) {
        updated = updated.copyWith(
          deskripsi: wiki['extract']?.toString() ?? updated.deskripsi,
          wikipediaUrl: wiki['pageUrl']?.toString() ?? updated.wikipediaUrl,
          imageUrl: updated.imageUrl ?? wiki['thumbnail']?.toString(),
        );
      }

      // 3. Ambil foto resmi dan informasi lisensi atribusi dari Wikimedia Commons jika belum ada
      if (updated.imageUrl == null) {
        final media = await _wikimedia.getImageWithAttribution(wisata.nama);
        if (media != null) {
          updated = updated.copyWith(
            imageUrl: media['imageUrl']?.toString(),
            imageAttribution: media['attribution']?.toString(),
            imageLicense: media['license']?.toString(),
          );
        }
      }

      // 4. Jika Wikimedia belum tersedia, coba Unsplash dengan nama destinasi spesifik
      if (updated.imageUrl == null) {
        final unsplashPhoto =
            await _unsplash.searchPhoto('${wisata.nama} Indonesia');
        if (unsplashPhoto != null) {
          updated = updated.copyWith(
            imageUrl: unsplashPhoto['imageUrl'],
            imageAttribution: unsplashPhoto['attribution'],
            imageLicense: unsplashPhoto['license'],
          );
        }
      }

      // 4. Ambil alamat geografis akurat dari OpenStreetMap
      if (updated.latitude != null && updated.longitude != null) {
        final osmAddress = await _openStreetMap.getFormattedAddress(
          latitude: updated.latitude!,
          longitude: updated.longitude!,
        );
        if (osmAddress != null && osmAddress.isNotEmpty) {
          updated = updated.copyWith(lokasi: osmAddress);
        }
      }

      // 5. Susun deskripsi faktual jika artikel Wikipedia/OpenTripMap belum tersedia
      if (_needsFactualDescription(updated.deskripsi)) {
        updated = updated.copyWith(
          deskripsi: _buildFactualDescription(updated),
        );
      }
    } catch (_) {}

    return updated;
  }

  bool _needsFactualDescription(String deskripsi) {
    final trimmed = deskripsi.trim();
    return trimmed.isEmpty ||
        trimmed.startsWith('Destinasi wisata yang terdeteksi di sekitar lokasi Anda') ||
        trimmed == 'Deskripsi belum tersedia.';
  }

  String _buildFactualDescription(Wisata wisata) {
    final buffer = StringBuffer(
      '${wisata.nama} merupakan destinasi wisata kategori ${wisata.kategori} yang berlokasi di ${wisata.lokasi}.',
    );
    if (wisata.latitude != null && wisata.longitude != null) {
      buffer.write(
        ' Titik lokasi berada pada koordinat ${wisata.latitude!.toStringAsFixed(4)}, ${wisata.longitude!.toStringAsFixed(4)}.',
      );
    }
    return buffer.toString();
  }

  /// Mengambil daftar destinasi wisata berdasarkan kota/kabupaten dari API Wilayah Indonesia.
  /// Hanya mengembalikan destinasi yang berhasil mendapatkan foto agar tampilan tetap rapi.
  Future<List<Wisata>> getWisataByWilayah({
    required String kotaName,
    String? provinsiName,
  }) async {
    final coords = await _openStreetMap.geocodeCity(
      kotaName,
      provinceName: provinsiName,
    );
    if (coords == null) {
      return [];
    }

    final rawPlaces = await _openTripMap.getNearbyPlaces(
      latitude: coords['lat']!,
      longitude: coords['lon']!,
      radius: 35000,
      limit: 25,
    );

    final formattedCity = kotaName
        .replaceAll(RegExp(r'^(KABUPATEN|KOTA)\s+', caseSensitive: false), '')
        .trim();

    final List<Wisata> kandidat = [];
    for (final place in rawPlaces.take(25)) {
      final name = place['name']?.toString().trim() ?? '';
      if (name.isEmpty) continue;

      final xid = place['xid']?.toString() ?? '';
      final point = place['point'] as Map<String, dynamic>?;
      final lat = (point?['lat'] as num?)?.toDouble();
      final lon = (point?['lon'] as num?)?.toDouble();
      final kinds = (place['kinds']?.toString() ?? '').toLowerCase();

      kandidat.add(
        Wisata(
          id: xid.isNotEmpty ? xid.hashCode.abs() : name.hashCode.abs(),
          nama: name,
          lokasi: provinsiName != null
              ? '$formattedCity, $provinsiName'
              : formattedCity,
          kategori: _mapKategori(kinds),
          deskripsi: '',
          hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
          gambar: '',
          xid: xid,
          latitude: lat,
          longitude: lon,
          isDynamic: true,
        ),
      );
    }

    return _filterWithVerifiedPhotos(kandidat, maxResults: 12);
  }

  /// Memperkaya kandidat secara bertahap (batch 5) dan hanya mengembalikan
  /// destinasi yang memiliki foto resmi dari Wikipedia, Wikimedia, atau OpenTripMap (Opsi A).
  Future<List<Wisata>> _filterWithVerifiedPhotos(
    List<Wisata> kandidat, {
    int maxResults = 15,
  }) async {
    final List<Wisata> verified = [];
    const int batchSize = 5;

    for (var i = 0; i < kandidat.length; i += batchSize) {
      if (verified.length >= maxResults) break;

      final batch = kandidat.skip(i).take(batchSize).toList();
      final enrichedBatch = await Future.wait(batch.map(_enrichCandidate));

      for (final item in enrichedBatch) {
        if (item.imageUrl != null && item.imageUrl!.isNotEmpty) {
          verified.add(item);
          if (verified.length >= maxResults) break;
        }
      }
    }

    return verified;
  }

  Future<Wisata> _enrichCandidate(Wisata wisata) async {
    Wisata updated = wisata;

    try {
      // Gunakan HANYA detail resmi OpenTripMap berdasarkan XID agar foto & info
      // 100% sesuai koordinat lokasi (tidak pernah tertukar tempat bernama mirip di Sulawesi/kota lain).
      if (wisata.xid != null && wisata.xid!.isNotEmpty) {
        final otmDetail = await _openTripMap.getPlaceDetails(wisata.xid!);
        final otmPreview = otmDetail['preview'] as Map<String, dynamic>?;
        final otmImg = otmPreview?['source']?.toString();
        final otmExtracts =
            otmDetail['wikipedia_extracts'] as Map<String, dynamic>?;
        final otmText = otmExtracts?['text']?.toString();

        updated = updated.copyWith(
          imageUrl: otmImg,
          deskripsi: (otmText != null && otmText.isNotEmpty)
              ? otmText
              : updated.deskripsi,
        );
      }
    } catch (_) {}

    if (_needsFactualDescription(updated.deskripsi)) {
      updated = updated.copyWith(
        deskripsi: _buildFactualDescription(updated),
      );
    }

    return updated;
  }

  String _mapKategori(String kinds) {
    if (kinds.contains('historic') ||
        kinds.contains('monuments') ||
        kinds.contains('architecture')) {
      return 'Sejarah';
    } else if (kinds.contains('beach') || kinds.contains('beaches')) {
      return 'Pantai';
    } else if (kinds.contains('mountain') || kinds.contains('volcano')) {
      return 'Gunung';
    } else if (kinds.contains('water') || kinds.contains('lake')) {
      return 'Danau';
    } else if (kinds.contains('amusements') || kinds.contains('parks')) {
      return 'Rekreasi';
    }
    return 'Alam';
  }

  /// Mengonversi hasil OpenTripMap terdekat menjadi daftar model Wisata
  /// dan hanya menampilkan destinasi yang memiliki foto resmi (Opsi A).
  Future<List<Wisata>> getWisataTerdekat({
    required double latitude,
    required double longitude,
    int radius = 50000,
    int limit = 150,
  }) async {
    final rawPlaces = await _openTripMap.getNearbyPlaces(
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      limit: limit,
    );

    final List<Wisata> kandidat = [];
    final Set<String> seenNames = {};

    for (final place in rawPlaces) {
      final name = place['name']?.toString().trim() ?? '';
      if (name.isEmpty) continue;

      final normalizedName = name.toLowerCase();
      if (seenNames.contains(normalizedName)) continue;
      seenNames.add(normalizedName);

      final xid = place['xid']?.toString() ?? '';
      final point = place['point'] as Map<String, dynamic>?;
      final lat = (point?['lat'] as num?)?.toDouble();
      final lon = (point?['lon'] as num?)?.toDouble();
      final distMeters = (place['dist'] as num?)?.toDouble();
      final kinds = (place['kinds']?.toString() ?? '').toLowerCase();

      final jarakTeks = distMeters == null
          ? 'Sekitar lokasi Anda'
          : distMeters >= 1000
              ? 'Sekitar ${(distMeters / 1000).toStringAsFixed(1)} km dari lokasi Anda'
              : 'Sekitar ${distMeters.toStringAsFixed(0)} m dari lokasi Anda';

      final int generatedId =
          xid.isNotEmpty ? xid.hashCode.abs() : name.hashCode.abs();

      kandidat.add(
        Wisata(
          id: generatedId,
          nama: name,
          lokasi: jarakTeks,
          kategori: _mapKategori(kinds),
          deskripsi: '',
          hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
          gambar: '',
          xid: xid,
          latitude: lat,
          longitude: lon,
          isDynamic: true,
        ),
      );

      if (kandidat.length >= 60) break;
    }

    return _filterWithVerifiedPhotos(kandidat, maxResults: 20);
  }
}
