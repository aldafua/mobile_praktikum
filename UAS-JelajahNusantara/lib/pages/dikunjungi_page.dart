import 'package:flutter/material.dart';

import '../models/wisata.dart';
import '../widgets/wisata_image.dart';
import 'detail_wisata_page.dart';

class DikunjungiPage extends StatelessWidget {
  final List<Wisata> semuaWisata;
  final Set<int> daftarDikunjungi;
  final ValueChanged<Wisata> ubahDikunjungi;
  final List<Wisata> daftarFavorit;
  final ValueChanged<Wisata> ubahFavorit;
  final List<Wisata> daftarRencana;
  final ValueChanged<Wisata> ubahRencana;
  final VoidCallback? bukaDaftar;

  const DikunjungiPage({
    super.key,
    required this.semuaWisata,
    required this.daftarDikunjungi,
    required this.ubahDikunjungi,
    required this.daftarFavorit,
    required this.ubahFavorit,
    required this.daftarRencana,
    required this.ubahRencana,
    this.bukaDaftar,
  });

  List<Wisata> get listDikunjungi {
    return semuaWisata.where((w) => daftarDikunjungi.contains(w.id)).toList();
  }

  bool isFavorit(Wisata wisata) {
    return daftarFavorit.any((item) => item.id == wisata.id);
  }

  bool isDirencanakan(Wisata wisata) {
    return daftarRencana.any((item) => item.id == wisata.id);
  }

  @override
  Widget build(BuildContext context) {
    const hijau = Color(0xFF176B52);
    final data = listDikunjungi;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pernah Dikunjungi',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${data.length} destinasi telah Anda kunjungi',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: data.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 72,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Belum Ada Destinasi Dikunjungi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tandai tempat wisata yang sudah pernah Anda kunjungi di halaman detail.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                          if (bukaDaftar != null) ...[
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hijau,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: bukaDaftar,
                              icon: const Icon(Icons.explore_outlined),
                              label: const Text('Mulai Jelajahi'),
                            ),
                          ],
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final wisata = data[index];
                        final favorit = isFavorit(wisata);
                        final direncanakan = isDirencanakan(wisata);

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
                                    isFavorit: favorit,
                                    ubahFavorit: ubahFavorit,
                                    isDirencanakan: direncanakan,
                                    ubahRencana: ubahRencana,
                                    isDikunjungi: true,
                                    ubahDikunjungi: ubahDikunjungi,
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
                                      Positioned(
                                        bottom: 6,
                                        left: 6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: hijau,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.check,
                                                  size: 11,
                                                  color: Colors.white),
                                              SizedBox(width: 3),
                                              Text(
                                                'Dikunjungi',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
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
                                        Row(
                                          children: [
                                            Text(
                                              wisata.kategori,
                                              style: const TextStyle(
                                                color: hijau,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (wisata.rating != null) ...[
                                              const SizedBox(width: 8),
                                              Icon(
                                                Icons.star,
                                                size: 14,
                                                color: Colors.orange.shade700,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${wisata.rating}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Batalkan status dikunjungi',
                                  onPressed: () => ubahDikunjungi(wisata),
                                  icon: const Icon(
                                    Icons.check_circle,
                                    color: hijau,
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
    );
  }
}
