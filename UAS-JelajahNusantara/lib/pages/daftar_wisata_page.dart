import 'package:flutter/material.dart';

import '../models/wisata.dart';
import '../widgets/wisata_image.dart';
import 'detail_wisata_page.dart';

const List<String> daftarKategori = [
  'Semua',
  'Gunung',
  'Pantai',
  'Sejarah',
  'Danau',
  'Alam',
  'Rekreasi',
];

class DaftarWisataPage extends StatefulWidget {
  final List<Wisata> semuaWisata;
  final String kategori;
  final ValueChanged<String> onKategoriChanged;
  final List<Wisata> daftarFavorit;
  final ValueChanged<Wisata> ubahFavorit;
  final List<Wisata> daftarRencana;
  final ValueChanged<Wisata> ubahRencana;
  final Set<int> daftarDikunjungi;
  final ValueChanged<Wisata>? ubahDikunjungi;
  final Future<void> Function()? onRefresh;

  const DaftarWisataPage({
    super.key,
    required this.semuaWisata,
    required this.kategori,
    required this.onKategoriChanged,
    required this.daftarFavorit,
    required this.ubahFavorit,
    required this.daftarRencana,
    required this.ubahRencana,
    this.daftarDikunjungi = const {},
    this.ubahDikunjungi,
    this.onRefresh,
  });

  @override
  State<DaftarWisataPage> createState() => _DaftarWisataPageState();
}

class _DaftarWisataPageState extends State<DaftarWisataPage> {
  final TextEditingController pencarianController =
      TextEditingController();

  String kataKunci = '';

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  List<Wisata> get wisataTersaring {
    return widget.semuaWisata.where((wisata) {
      final cocokKategori = widget.kategori == 'Semua' ||
          wisata.kategori == widget.kategori;

      final cocokPencarian =
          wisata.nama.toLowerCase().contains(kataKunci.toLowerCase()) ||
          wisata.lokasi.toLowerCase().contains(kataKunci.toLowerCase()) ||
          wisata.kategori.toLowerCase().contains(kataKunci.toLowerCase());

      return cocokKategori && cocokPencarian;
    }).toList();
  }

  bool isFavorit(Wisata wisata) {
    return widget.daftarFavorit.any(
      (item) => item.id == wisata.id,
    );
  }

  bool isDirencanakan(Wisata wisata) {
    return widget.daftarRencana.any(
      (item) => item.id == wisata.id,
    );
  }

  void bukaDetail(Wisata wisata) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailWisataPage(
          wisata: wisata,
          isFavorit: isFavorit(wisata),
          ubahFavorit: widget.ubahFavorit,
          isDirencanakan: isDirencanakan(wisata),
          ubahRencana: widget.ubahRencana,
          isDikunjungi: widget.daftarDikunjungi.contains(wisata.id),
          ubahDikunjungi: widget.ubahDikunjungi,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = wisataTersaring;

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(
            'Jelajahi Wisata',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Temukan destinasi menarik di Indonesia via API.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: pencarianController,
            onChanged: (value) {
              setState(() => kataKunci = value);
            },
            decoration: InputDecoration(
              hintText: 'Cari nama, lokasi, atau kategori...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: kataKunci.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        pencarianController.clear();
                        setState(() => kataKunci = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: daftarKategori.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = daftarKategori[index];
              final aktif = item == widget.kategori;

              return ChoiceChip(
                label: Text(item),
                selected: aktif,
                onSelected: (_) => widget.onKategoriChanged(item),
                selectedColor: const Color(0xFF176B52),
                labelStyle: TextStyle(
                  color: aktif ? Colors.white : Colors.black87,
                  fontWeight:
                      aktif ? FontWeight.bold : FontWeight.normal,
                ),
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: aktif
                      ? const Color(0xFF176B52)
                      : Colors.grey.shade300,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: daftar.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.travel_explore,
                        size: 70,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Destinasi tidak ditemukan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Coba kata kunci atau kategori yang lain.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftar.length,
                  itemBuilder: (context, index) {
                    final wisata = daftar[index];
                    final favorit = isFavorit(wisata);
                    final direncanakan = isDirencanakan(wisata);
                    final dikunjungi =
                        widget.daftarDikunjungi.contains(wisata.id);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      color: Colors.white,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => bukaDetail(wisata),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                WisataImage(
                                  imageUrl: wisata.imageUrl,
                                  fallbackAsset: wisata.gambar,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  right: 12,
                                  top: 12,
                                  child: Material(
                                    color: Colors.white,
                                    shape: const CircleBorder(),
                                    child: IconButton(
                                      tooltip: favorit
                                          ? 'Hapus dari favorit'
                                          : 'Tambah ke favorit',
                                      icon: Icon(
                                        favorit
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: favorit
                                            ? Colors.red
                                            : Colors.black87,
                                      ),
                                      onPressed: () {
                                        widget.ubahFavorit(wisata);
                                      },
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 12,
                                  top: 12,
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      wisata.kategori,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                if (direncanakan)
                                  Positioned(
                                    left: 12,
                                    bottom: 12,
                                    child: Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            const Color(0xFF176B52),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: const Row(
                                        mainAxisSize:
                                            MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.event_available,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Rencana',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (dikunjungi)
                                  Positioned(
                                    right: 12,
                                    bottom: 12,
                                    child: Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            const Color(0xFF176B52),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: const Row(
                                        mainAxisSize:
                                            MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'Dikunjungi',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    wisata.nama,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: Color(0xFF176B52),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          wisata.lokasi,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceBetween,
                                    children: [
                                      if (wisata.rating != null)
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.star,
                                              size: 18,
                                              color: Colors
                                                  .orange.shade700,
                                            ),
                                            const SizedBox(
                                                width: 4),
                                            Text(
                                              '${wisata.rating}',
                                              style: const TextStyle(
                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        )
                                      else
                                        const SizedBox.shrink(),
                                      const Text(
                                        'Lihat Detail >',
                                        style: TextStyle(
                                          color: Color(0xFF176B52),
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
    );

    return SafeArea(
      child: widget.onRefresh != null
          ? RefreshIndicator(
              color: const Color(0xFF176B52),
              onRefresh: widget.onRefresh!,
              child: content,
            )
          : content,
    );
  }
}
