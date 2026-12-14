import 'package:flutter/material.dart';

import '../models/wisata.dart';
import '../services/wisata_service.dart';
import '../widgets/wisata_image.dart';

class DetailWisataPage extends StatefulWidget {
  final Wisata wisata;
  final bool isFavorit;
  final ValueChanged<Wisata>? ubahFavorit;
  final bool isDirencanakan;
  final ValueChanged<Wisata>? ubahRencana;
  final bool isDikunjungi;
  final ValueChanged<Wisata>? ubahDikunjungi;

  const DetailWisataPage({
    super.key,
    required this.wisata,
    this.isFavorit = false,
    this.ubahFavorit,
    this.isDirencanakan = false,
    this.ubahRencana,
    this.isDikunjungi = false,
    this.ubahDikunjungi,
  });

  @override
  State<DetailWisataPage> createState() => _DetailWisataPageState();
}

class _DetailWisataPageState extends State<DetailWisataPage> {
  static const hijau = Color(0xFF176B52);
  static const hijauMuda = Color(0xFFE8F5EE);
  static const latar = Color(0xFFF7F9F7);
  static const teksSekunder = Color(0xFF6B7280);

  late Wisata _wisata;
  late bool _isFavorit;
  late bool _isDirencanakan;
  late bool _isDikunjungi;
  bool _memuatDetail = false;

  @override
  void initState() {
    super.initState();
    _wisata = widget.wisata;
    _isFavorit = widget.isFavorit;
    _isDirencanakan = widget.isDirencanakan;
    _isDikunjungi = widget.isDikunjungi;
    _muatDetailDinamis();
  }

  Future<void> _muatDetailDinamis() async {
    setState(() => _memuatDetail = true);
    try {
      final enriched = await WisataService().getDetailWisata(_wisata);
      if (mounted) {
        setState(() {
          _wisata = enriched;
          _memuatDetail = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _memuatDetail = false);
      }
    }
  }

  @override
  void didUpdateWidget(covariant DetailWisataPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorit != widget.isFavorit) {
      _isFavorit = widget.isFavorit;
    }
    if (oldWidget.isDirencanakan != widget.isDirencanakan) {
      _isDirencanakan = widget.isDirencanakan;
    }
    if (oldWidget.isDikunjungi != widget.isDikunjungi) {
      _isDikunjungi = widget.isDikunjungi;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: latar,
      appBar: AppBar(
        backgroundColor: latar,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Detail Wisata',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          if (_memuatDetail)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: hijau,
                  ),
                ),
              ),
            ),
          if (widget.ubahFavorit != null)
            IconButton(
              tooltip: _isFavorit
                  ? 'Hapus dari favorit'
                  : 'Tambah ke favorit',
              onPressed: () {
                setState(() {
                  _isFavorit = !_isFavorit;
                });
                widget.ubahFavorit!(_wisata);
              },
              icon: Icon(
                _isFavorit ? Icons.favorite : Icons.favorite_border,
                color: _isFavorit ? Colors.red : hijau,
                size: 27,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto utama destinasi (Wikimedia Commons / API / Asset)
            WisataImage(
              imageUrl: _wisata.imageUrl,
              fallbackAsset: _wisata.gambar,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            ),

            // Keterangan atribusi foto dari Wikimedia Commons jika tersedia
            if (_wisata.imageAttribution != null &&
                _wisata.imageAttribution!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                color: Colors.black.withAlpha(20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      size: 14,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _wisata.imageAttribution!,
                        style: const TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kategori & Indikator Dikunjungi
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0EADF),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          _wisata.kategori,
                          style: const TextStyle(
                            color: hijau,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (_isDikunjungi)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: hijau,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: Colors.white,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Pernah Dikunjungi',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (_wisata.isDynamic)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.blue.shade200,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cloud_done_outlined,
                                size: 14,
                                color: Colors.blue,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Data API',
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Nama destinasi
                  Text(
                    _wisata.nama,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2933),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Lokasi / Alamat dari OpenStreetMap
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: hijau,
                        size: 23,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _wisata.lokasi,
                          style: const TextStyle(
                            fontSize: 15,
                            color: teksSekunder,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Rating (Hanya tampil jika ada dari sumber resmi/tepercaya)
                  if (_wisata.rating != null) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFF4B942),
                          size: 27,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_wisata.rating} / 5.0',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Rating resmi',
                          style: TextStyle(
                            fontSize: 12,
                            color: teksSekunder,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ] else
                    const SizedBox(height: 16),

                  // Deskripsi Destinasi (dari Wikipedia API)
                  const Text(
                    'Tentang Destinasi',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _wisata.deskripsi,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.7,
                      color: Color(0xFF374151),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Koordinat Lokasi dari OpenStreetMap / OpenTripMap
                  if (_wisata.latitude != null && _wisata.longitude != null)
                    _kartuInformasi(
                      ikon: Icons.map_outlined,
                      judul: 'Koordinat Lokasi',
                      isi:
                          '${_wisata.latitude!.toStringAsFixed(6)}, ${_wisata.longitude!.toStringAsFixed(6)}',
                      keterangan:
                          'Data koordinat geografis resmi dari OpenStreetMap & OpenTripMap.',
                    ),

                  // Referensi Wikipedia
                  if (_wisata.wikipediaUrl != null &&
                      _wisata.wikipediaUrl!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _kartuInformasi(
                      ikon: Icons.menu_book_outlined,
                      judul: 'Referensi Informasi',
                      isi: 'Ensiklopedia Wikipedia',
                      keterangan:
                          'Deskripsi destinasi disusun berdasarkan rujukan artikel Wikipedia Bahasa Indonesia.',
                    ),
                  ],

                  const SizedBox(height: 14),

                  // Sumber Data Terintegrasi
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.travel_explore,
                              color: hijau,
                              size: 22,
                            ),
                            SizedBox(width: 9),
                            Text(
                              'Sumber Data Resmi & Terbuka',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Aplikasi ini memadukan data dari OpenTripMap (POI wisata), OpenStreetMap (geografis & alamat), Wikipedia (sejarah & deskripsi), serta Wikimedia Commons (foto & lisensi).',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: teksSekunder,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Tombol rencana perjalanan
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: hijau,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: widget.ubahRencana == null
                          ? null
                          : () {
                              setState(() {
                                _isDirencanakan = !_isDirencanakan;
                              });
                              widget.ubahRencana!(_wisata);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _isDirencanakan
                                        ? '${_wisata.nama} ditambahkan ke rencana.'
                                        : '${_wisata.nama} dihapus dari rencana.',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                      icon: Icon(
                        _isDirencanakan
                            ? Icons.check_circle_outline
                            : Icons.luggage_outlined,
                      ),
                      label: Text(
                        _isDirencanakan
                            ? 'Sudah Masuk Rencana'
                            : 'Tambah ke Rencana',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Tombol tandai sudah dikunjungi
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: hijau,
                          width: _isDikunjungi ? 1.5 : 1.2,
                        ),
                        backgroundColor:
                            _isDikunjungi ? hijauMuda : Colors.transparent,
                        foregroundColor: hijau,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: widget.ubahDikunjungi == null
                          ? null
                          : () {
                              setState(() {
                                _isDikunjungi = !_isDikunjungi;
                              });
                              widget.ubahDikunjungi!(_wisata);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _isDikunjungi
                                        ? '${_wisata.nama} ditandai sudah dikunjungi.'
                                        : 'Status kunjungan ${_wisata.nama} dibatalkan.',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                      icon: Icon(
                        _isDikunjungi
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                        color: hijau,
                      ),
                      label: Text(
                        _isDikunjungi
                            ? 'Sudah Pernah Dikunjungi (Batalkan)'
                            : 'Tandai Pernah Dikunjungi',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuInformasi({
    required IconData ikon,
    required String judul,
    required String isi,
    required String keterangan,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: hijauMuda,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, color: hijau, size: 22),
              const SizedBox(width: 9),
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isi,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: hijau,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            keterangan,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: teksSekunder,
            ),
          ),
        ],
      ),
    );
  }
}
