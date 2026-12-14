import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/wisata.dart';
import '../services/openstreetmap_service.dart';
import '../services/opentripmap_service.dart';
import '../services/unsplash_service.dart';
import '../services/wikimedia_service.dart';
import '../widgets/wisata_image.dart';
import 'detail_wisata_page.dart';

class WisataTerdekatPage extends StatefulWidget {
  final List<Wisata> daftarFavorit;
  final ValueChanged<Wisata>? ubahFavorit;
  final List<Wisata> daftarRencana;
  final ValueChanged<Wisata>? ubahRencana;
  final Set<int> daftarDikunjungi;
  final ValueChanged<Wisata>? ubahDikunjungi;

  const WisataTerdekatPage({
    super.key,
    this.daftarFavorit = const [],
    this.ubahFavorit,
    this.daftarRencana = const [],
    this.ubahRencana,
    this.daftarDikunjungi = const {},
    this.ubahDikunjungi,
  });

  @override
  State<WisataTerdekatPage> createState() => _WisataTerdekatPageState();
}

class _WisataTerdekatPageState extends State<WisataTerdekatPage> {
  final OpenStreetMapService _osmService = OpenStreetMapService();
  final OpenTripMapService _otmService = OpenTripMapService();
  final WikimediaService _wikimediaService = WikimediaService();
  final UnsplashService _unsplashService = UnsplashService();

  static const int _radiusMeters = 5000;
  static const int _maxWisata = 20;

  Position? _position;
  List<Wisata> _wisataTerdekat = [];
  int _activeRadiusKm = 5;
  bool _isLoading = true;
  String? _errorMessage;

  static const Color hijau = Color(0xFF176B52);
  static const Color krem = Color(0xFFF7F5EF);

  @override
  void initState() {
    super.initState();
    _loadNearbyPlaces();
  }

  Future<void> _loadNearbyPlaces() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Aktifkan GPS pada perangkat terlebih dahulu.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak. Izinkan akses lokasi untuk mencari wisata terdekat.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. Aktifkan melalui pengaturan aplikasi.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Radius pencarian 5 km (tanpa memperluas puluhan km), maksimal 20 wisata.
      List<Map<String, dynamic>> rawPlaces = [];
      const int usedRadius = _radiusMeters;

      try {
        rawPlaces = await _osmService.fetchNearbyTourismOverpass(
          latitude: pos.latitude,
          longitude: pos.longitude,
          radiusMeters: usedRadius,
        );
      } catch (_) {
        rawPlaces = [];
      }

      if (rawPlaces.isEmpty) {
        final otmPlaces = await _otmService.getNearbyPlaces(
          latitude: pos.latitude,
          longitude: pos.longitude,
          radius: usedRadius,
          limit: 40,
        );
        final Set<String> seenNames = {};
        for (final p in otmPlaces) {
          final nama = p['name']?.toString().trim() ?? '';
          final point = p['point'] as Map<String, dynamic>?;
          final lat = (point?['lat'] as num?)?.toDouble();
          final lon = (point?['lon'] as num?)?.toDouble();
          if (nama.isEmpty || lat == null || lon == null) continue;
          if (!seenNames.add(nama.toLowerCase())) continue;

          final kinds = (p['kinds']?.toString() ?? '').toLowerCase();
          String kategori = 'Alam';
          if (kinds.contains('historic') ||
              kinds.contains('monuments') ||
              kinds.contains('museum') ||
              kinds.contains('architecture')) {
            kategori = 'Sejarah';
          } else if (kinds.contains('beach')) {
            kategori = 'Pantai';
          } else if (kinds.contains('mountain') || kinds.contains('volcano')) {
            kategori = 'Gunung';
          } else if (kinds.contains('water') || kinds.contains('lake')) {
            kategori = 'Danau';
          } else if (kinds.contains('amusement') ||
              kinds.contains('park') ||
              kinds.contains('zoo')) {
            kategori = 'Rekreasi';
          }

          rawPlaces.add({
            'osmId': p['xid']?.toString() ?? nama,
            'xid': p['xid']?.toString(),
            'nama': nama,
            'kategori': kategori,
            'lat': lat,
            'lon': lon,
            'alamat': 'Sekitar lokasi Anda',
          });
        }
      }

      final List<_WisataDenganJarak> listDenganJarak = [];
      final Set<String> uniqueNames = {};
      for (final item in rawPlaces) {
        final lat = item['lat'] as double;
        final lon = item['lon'] as double;
        final jarakMeter = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          lat,
          lon,
        );

        if (jarakMeter > usedRadius) continue;

        final osmId = item['osmId'].toString();
        final nama = item['nama'].toString();
        if (!uniqueNames.add(nama.toLowerCase())) continue;

        final kategori = item['kategori'].toString();
        final alamat = item['alamat'].toString();

        final wisata = Wisata(
          id: osmId.hashCode.abs(),
          nama: nama,
          lokasi: alamat,
          kategori: kategori,
          deskripsi:
              '$nama merupakan destinasi wisata kategori $kategori yang terdeteksi di sekitar lokasi Anda ($alamat) pada koordinat ${lat.toStringAsFixed(4)}, ${lon.toStringAsFixed(4)}.',
          hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
          gambar: _fallbackAssetFor(nama, kategori),
          xid: item['xid']?.toString(),
          latitude: lat,
          longitude: lon,
          isDynamic: true,
        );

        listDenganJarak.add(_WisataDenganJarak(wisata: wisata, jarakMeter: jarakMeter));
      }

      listDenganJarak.sort((a, b) => a.jarakMeter.compareTo(b.jarakMeter));

      // Ambil maksimal 20, lalu hapus Monumen UM, Pentagonal, dan Wihuy tanpa menambah list baru
      const excludedNames = [
        'monumen um',
        'museum um',
        'pentagonal',
        'wihuy',
      ];
      final topList = listDenganJarak
          .take(_maxWisata)
          .map((e) => e.wisata)
          .where((w) {
            final lower = w.nama.toLowerCase();
            return !excludedNames.any((ex) => lower.contains(ex));
          })
          .toList();

      if (!mounted) return;
      setState(() {
        _position = pos;
        _activeRadiusKm = usedRadius ~/ 1000;
        _wisataTerdekat = topList;
        _isLoading = false;
      });

      // Perkaya foto secara asinkron: Wikimedia -> Assets khusus (jika ada) / Unsplash -> Fallback kategori
      _enrichPhotosAsync(topList);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  double? _hitungJarakMeter(Wisata wisata) {
    if (_position == null ||
        wisata.latitude == null ||
        wisata.longitude == null) {
      return null;
    }
    return Geolocator.distanceBetween(
      _position!.latitude,
      _position!.longitude,
      wisata.latitude!,
      wisata.longitude!,
    );
  }

  Future<void> _enrichPhotosAsync(List<Wisata> initialList) async {
    final List<Wisata> updatedList = List<Wisata>.from(initialList);

    for (int i = 0; i < updatedList.length; i++) {
      if (!mounted) return;
      final item = updatedList[i];
      String? photoUrl;
      String? attribution;
      String? license;

      // Prioritas 1: Wikimedia Commons
      try {
        final wikiMedia =
            await _wikimediaService.getImageWithAttribution(item.nama);
        if (wikiMedia != null && wikiMedia['imageUrl'] != null) {
          photoUrl = wikiMedia['imageUrl'];
          attribution = wikiMedia['attribution'];
          license = wikiMedia['license'];
        }
      } catch (_) {}

      // Prioritas 2: Jika tidak ada foto khusus di assets, coba Unsplash
      final hasExactLocalAsset = _findExactLocalAsset(item.nama) != null;
      if (photoUrl == null && !hasExactLocalAsset) {
        try {
          final unsplash =
              await _unsplashService.searchPhoto('${item.nama} Indonesia');
          if (unsplash != null && unsplash['imageUrl'] != null) {
            photoUrl = unsplash['imageUrl'];
            attribution = unsplash['attribution'];
            license = unsplash['license'];
          }
        } catch (_) {}
      }

      // Prioritas 3: Assets lokal tetap menjadi fallback otomatis di WisataImage (item.gambar)
      if (photoUrl != null && mounted) {
        updatedList[i] = item.copyWith(
          imageUrl: photoUrl,
          imageAttribution: attribution,
          imageLicense: license,
        );
        setState(() {
          _wisataTerdekat = List<Wisata>.from(updatedList);
        });
      }
    }
  }

  String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String? _findExactLocalAsset(String nama) {
    final norm = _normalize(nama);

    const Map<String, String> exactAssets = {
      'alun alun bundar': 'assets/images/alun_alun_bundar_malang.jpeg',
      'alun alun tugu': 'assets/images/alun_alun_bundar_malang.jpeg',
      'alun alun merdeka': 'assets/images/alun_alun_merdeka.jpeg',
      'flower market': 'assets/images/flower_market.jpeg',
      'pasar bunga': 'assets/images/flower_market.jpeg',
      'hutan kota malabar': 'assets/images/hutan kota malabar.jpeg',
      'kampung tridi': 'assets/images/kampung tridi.jpeg',
      'kampung 3d': 'assets/images/kampung tridi.jpeg',
      'kampung biru arema': 'assets/images/kampung_biru_arema.jpeg',
      'kutobedah': 'assets/images/kutobedah.jpeg',
      'lapangan rampal': 'assets/images/lapangan rampal.jpeg',
      'malang stoomtram maatschappij':
          'assets/images/malang_stoomtram_maatschappij.jpg',
      'monumen bunga mawar': 'assets/images/monumen bunga mawar.jpeg',
      'monumen panglima besar sudirman':
          'assets/images/monumen panglima besar sudirman.jpeg',
      'panglima besar sudirman':
          'assets/images/monumen panglima besar sudirman.jpeg',
      'monumen juang': 'assets/images/monumen_juang.jpeg',
      'museum musik indonesia': 'assets/images/museum musik indonesia.jpeg',
      'museum zoologi': 'assets/images/museum zoologi frater vianney.jpeg',
      'frater vianney': 'assets/images/museum zoologi frater vianney.jpeg',
      'museum brawijaya': 'assets/images/museum_brawijaya.jpeg',
      'museum inggil': 'assets/images/museum_inggil.jpeg',
      'pasar burung malang': 'assets/images/pasar_burung_malang.jpeg',
      'patung tank tentara': 'assets/images/patung_tank_tentara.jpeg',
      'taman slamet': 'assets/images/taman slamet.jpeg',
      'taman trunojoyo': 'assets/images/taman_trunojoyo.jpeg',
      'tarekot': 'assets/images/tarekot_malang_city_park.jpeg',
      'taman rekreasi kota': 'assets/images/tarekot_malang_city_park.jpeg',
      'titik nol kota malang': 'assets/images/titik_nol_kota_malang.jpeg',
      'afstandpaal': 'assets/images/titik_nol_kota_malang.jpeg',
      'viewpoint for colorful 3d village':
          'assets/images/viewpoint for colorful 3d village.jpeg',
      'colorful 3d village':
          'assets/images/viewpoint for colorful 3d village.jpeg',
      'white village': 'assets/images/white_village.jpeg',
      'candi badut': 'assets/images/candi_badut.jpeg',
      'candi singosari': 'assets/images/candi_singosari.jpeg',
      'jatim park': 'assets/images/jatim_park_2.jpg',
      'batu night spectacular':
          'assets/images/Batu_Night_Spectacular_(BNS).jpg',
      'gunung panderman': 'assets/images/gunung_panderman.jpeg',
      'sumber maron': 'assets/images/sumber_maron.jpeg',
    };

    for (final entry in exactAssets.entries) {
      if (norm.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  String _fallbackAssetFor(String nama, String kategori) {
    final exact = _findExactLocalAsset(nama);
    if (exact != null) return exact;

    switch (kategori) {
      case 'Gunung':
        return 'assets/images/bromo.jpg';
      case 'Pantai':
        return 'assets/images/pantai_kuta.jpg';
      case 'Sejarah':
        return 'assets/images/borobudur.jpg';
      case 'Danau':
        return 'assets/images/toba.jpg';
      case 'Alam':
        return 'assets/images/Taman_Nasional_Baluran.jpg';
      case 'Rekreasi':
      default:
        return 'assets/images/jatim_park_2.jpg';
    }
  }

  String _formatJarak(double meter) {
    if (meter >= 1000) {
      return '${(meter / 1000).toStringAsFixed(1)} km';
    }
    return '${meter.toStringAsFixed(0)} m';
  }

  void _openDetail(Wisata wisata) {
    final isFav = widget.daftarFavorit.any((item) => item.id == wisata.id);
    final isPlan = widget.daftarRencana.any((item) => item.id == wisata.id);
    final isVis = widget.daftarDikunjungi.contains(wisata.id);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailWisataPage(
          wisata: wisata,
          isFavorit: isFav,
          ubahFavorit: widget.ubahFavorit,
          isDirencanakan: isPlan,
          ubahRencana: widget.ubahRencana,
          isDikunjungi: isVis,
          ubahDikunjungi: widget.ubahDikunjungi,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: krem,
      appBar: AppBar(
        title: const Text(
          'Wisata Terdekat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: krem,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadNearbyPlaces,
            icon: const Icon(Icons.my_location),
            tooltip: 'Perbarui lokasi',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: hijau),
                  SizedBox(height: 14),
                  Text('Mencari wisata di sekitar koordinat GPS Anda...'),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_off_outlined,
                          size: 60,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: hijau,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _loadNearbyPlaces,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    if (_position != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        color: const Color(0xFFE8F5EE),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, size: 16, color: hijau),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'GPS: ${_position!.latitude.toStringAsFixed(4)}, ${_position!.longitude.toStringAsFixed(4)} • Radius $_activeRadiusKm km (${_wisataTerdekat.length} wisata)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: hijau,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: _wisataTerdekat.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.explore_off_outlined,
                                      size: 60,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Belum ada destinasi wisata yang ditemukan dalam radius $_activeRadiusKm km.',
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: hijau,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: _loadNearbyPlaces,
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Muat Ulang'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                              itemCount: _wisataTerdekat.length,
                              itemBuilder: (context, index) {
                                final wisata = _wisataTerdekat[index];
                                final jarak = _hitungJarakMeter(wisata);
                                final isVisited =
                                    widget.daftarDikunjungi.contains(wisata.id);

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  color: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    onTap: () => _openDetail(wisata),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: WisataImage(
                                        imageUrl: wisata.imageUrl,
                                        fallbackAsset: wisata.gambar,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    title: Text(
                                      wisata.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          wisata.lokasi,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE8F5EE),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                wisata.kategori,
                                                style: const TextStyle(
                                                  color: hijau,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            if (jarak != null) ...[
                                              const SizedBox(width: 8),
                                              Text(
                                                _formatJarak(jarak),
                                                style: const TextStyle(
                                                  color: hijau,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                            if (isVisited) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: hijau,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'Dikunjungi',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 14,
                                      color: hijau,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class _WisataDenganJarak {
  final Wisata wisata;
  final double jarakMeter;

  const _WisataDenganJarak({
    required this.wisata,
    required this.jarakMeter,
  });
}
