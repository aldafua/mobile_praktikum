import 'package:flutter/material.dart';

import '../models/wisata.dart';
import '../widgets/wisata_image.dart';
import 'detail_wisata_page.dart';

class FavoritPage extends StatefulWidget {
  final List<Wisata> daftarFavorit;
  final ValueChanged<Wisata> ubahFavorit;
  final List<Wisata> daftarRencana;
  final ValueChanged<Wisata> ubahRencana;
  final Set<int> daftarDikunjungi;
  final ValueChanged<Wisata>? ubahDikunjungi;

  const FavoritPage({
    super.key,
    required this.daftarFavorit,
    required this.ubahFavorit,
    required this.daftarRencana,
    required this.ubahRencana,
    this.daftarDikunjungi = const {},
    this.ubahDikunjungi,
  });

  @override
  State<FavoritPage> createState() => _FavoritPageState();
}

class _FavoritPageState extends State<FavoritPage> {
  static const hijau = Color(0xFF176B52);
  static const krem = Color(0xFFF7F5EF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: krem,
      appBar: AppBar(
        backgroundColor: krem,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Wisata Favorit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.daftarFavorit.length} destinasi tersimpan',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: widget.daftarFavorit.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_border,
                              size: 72,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Belum Ada Wisata Favorit',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tambahkan wisata melalui ikon hati.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: widget.daftarFavorit.length,
                        itemBuilder: (context, index) {
                          final wisata = widget.daftarFavorit[index];
                          final direncanakan = widget.daftarRencana.any(
                            (item) => item.id == wisata.id,
                          );
                          final dikunjungi =
                              widget.daftarDikunjungi.contains(wisata.id);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 14),
                            color: Colors.white,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailWisataPage(
                                      wisata: wisata,
                                      isFavorit: true,
                                      ubahFavorit: widget.ubahFavorit,
                                      isDirencanakan: direncanakan,
                                      ubahRencana: widget.ubahRencana,
                                      isDikunjungi: dikunjungi,
                                      ubahDikunjungi: widget.ubahDikunjungi,
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 120,
                                    height: 125,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        WisataImage(
                                          imageUrl: wisata.imageUrl,
                                          fallbackAsset: wisata.gambar,
                                          fit: BoxFit.cover,
                                        ),
                                        if (dikunjungi)
                                          Positioned(
                                            bottom: 6,
                                            left: 6,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 3,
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
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            wisata.nama,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            wisata.lokasi,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.black54,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            wisata.kategori,
                                            style: const TextStyle(
                                              color: hijau,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (direncanakan)
                                            const Padding(
                                              padding:
                                                  EdgeInsets.only(top: 5),
                                              child: Text(
                                                'Sudah masuk rencana',
                                                style: TextStyle(
                                                  color: hijau,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus dari favorit',
                                    onPressed: () {
                                      setState(() {
                                        widget.ubahFavorit(wisata);
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.favorite,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
