import 'package:flutter/material.dart';

import '../models/wisata.dart';
import '../widgets/wisata_image.dart';
import 'detail_wisata_page.dart';

class BerandaPage extends StatefulWidget {
  final List<Wisata> semuaWisata;
  final VoidCallback bukaDaftar;
  final VoidCallback bukaFavorit;
  final VoidCallback? bukaProfil;
  final VoidCallback? bukaDikunjungi;
  final ValueChanged<String> pilihKategori;
  final List<Wisata> daftarFavorit;
  final ValueChanged<Wisata> ubahFavorit;
  final List<Wisata> daftarRencana;
  final ValueChanged<Wisata> ubahRencana;
  final Set<int> daftarDikunjungi;
  final ValueChanged<Wisata> ubahDikunjungi;
  final Future<void> Function()? onRefresh;

  const BerandaPage({
    super.key,
    required this.semuaWisata,
    required this.bukaDaftar,
    required this.bukaFavorit,
    this.bukaProfil,
    this.bukaDikunjungi,
    required this.pilihKategori,
    required this.daftarFavorit,
    required this.ubahFavorit,
    required this.daftarRencana,
    required this.ubahRencana,
    required this.daftarDikunjungi,
    required this.ubahDikunjungi,
    this.onRefresh,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  static const Color hijau = Color(0xFF176B52);
  static const Color krem = Color(0xFFF7F5EF);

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

  List<Wisata> get destinasiDikunjungi {
    return widget.semuaWisata.where((item) {
      return widget.daftarDikunjungi.contains(item.id);
    }).toList();
  }

  void bukaDetail(Wisata wisata) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailWisataPage(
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
    final List<Wisata> rekomendasi = widget.semuaWisata.take(6).toList();
    final List<Wisata> listDikunjungi = destinasiDikunjungi;

    Widget bodyContent = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: hijau,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.travel_explore,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'JelajahNusantara',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: hijau,
                      ),
                    ),
                    const Text(
                      'Temukan keindahan Indonesia (Multi-API)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.bukaProfil != null) ...[
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: widget.bukaProfil,
                    borderRadius: BorderRadius.circular(14),
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(
                        Icons.person_outline,
                        color: hijau,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              // AKSES FAVORIT DI BAGIAN ATAS
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: widget.bukaFavorit,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.favorite,
                          color: Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${widget.daftarFavorit.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // BANNER UTAMA
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: hijau,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jelajahi Indonesia!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Data wisata dinamis terintegrasi OpenTripMap, '
                  'OpenStreetMap, Wikimedia, dan Wikipedia.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: widget.bukaDaftar,
                  icon: const Icon(Icons.explore),
                  label: const Text('Jelajahi Wisata'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: hijau,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          // KATEGORI WISATA
          const Text(
            'Kategori Wisata',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _kategoriChip('Gunung', Icons.landscape),
              _kategoriChip('Pantai', Icons.beach_access),
              _kategoriChip('Sejarah', Icons.account_balance),
              _kategoriChip('Danau', Icons.water),
              _kategoriChip('Alam', Icons.park),
              _kategoriChip('Rekreasi', Icons.attractions),
            ],
          ),

          const SizedBox(height: 28),

          // REKOMENDASI WISATA
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Rekomendasi Wisata',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.bukaDaftar,
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    color: hijau,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (rekomendasi.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Memuat data wisata dari API...'),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rekomendasi.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, index) {
                final wisata = rekomendasi[index];
                final favorit = isFavorit(wisata);

                return InkWell(
                  onTap: () => bukaDetail(wisata),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              WisataImage(
                                imageUrl: wisata.imageUrl,
                                fallbackAsset: wisata.gambar,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Material(
                                  color: Colors.white,
                                  shape: const CircleBorder(),
                                  child: IconButton(
                                    visualDensity:
                                        VisualDensity.compact,
                                    tooltip: favorit
                                        ? 'Hapus dari favorit'
                                        : 'Tambah ke favorit',
                                    onPressed: () {
                                      widget.ubahFavorit(wisata);
                                    },
                                    icon: Icon(
                                      favorit
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: favorit
                                          ? Colors.red
                                          : hijau,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                              if (widget.daftarDikunjungi
                                  .contains(wisata.id))
                                Positioned(
                                  bottom: 8,
                                  left: 8,
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: hijau,
                                      borderRadius:
                                          BorderRadius.circular(8),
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
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(11),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                wisata.nama,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 14,
                                    color: hijau,
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      wisata.lokasi,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0EADF),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      wisata.kategori,
                                      style: const TextStyle(
                                        color: hijau,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (wisata.rating != null) ...[
                                    Icon(
                                      Icons.star,
                                      color: Colors.orange.shade700,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${wisata.rating}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward,
                                    size: 16,
                                    color: hijau,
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

          const SizedBox(height: 28),

          // BAGIAN PERNAH DIKUNJUNGI
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'Pernah Dikunjungi',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (listDikunjungi.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: hijau,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${listDikunjungi.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (widget.bukaDikunjungi != null && listDikunjungi.isNotEmpty)
                TextButton(
                  onPressed: widget.bukaDikunjungi,
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(
                      color: hijau,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          if (listDikunjungi.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 26,
                horizontal: 20,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.black.withAlpha(20),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5EE),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.place_outlined,
                      size: 36,
                      color: hijau,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Belum Ada Destinasi Dikunjungi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tandai tempat wisata yang sudah pernah Anda kunjungi di halaman detail untuk mencatat riwayat perjalanan Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hijau,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onPressed: widget.bukaDaftar,
                    icon: const Icon(Icons.explore_outlined, size: 18),
                    label: const Text('Mulai Jelajahi Wisata'),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 240,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: listDikunjungi.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final wisata = listDikunjungi[index];
                  final favorit = isFavorit(wisata);

                  return InkWell(
                    onTap: () => bukaDetail(wisata),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 190,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(15),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WisataImage(
                                  imageUrl: wisata.imageUrl,
                                  fallbackAsset: wisata.gambar,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Material(
                                    color: Colors.white,
                                    shape: const CircleBorder(),
                                    child: IconButton(
                                      visualDensity:
                                          VisualDensity.compact,
                                      tooltip: favorit
                                          ? 'Hapus dari favorit'
                                          : 'Tambah ke favorit',
                                      onPressed: () {
                                        widget.ubahFavorit(wisata);
                                      },
                                      icon: Icon(
                                        favorit
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: favorit
                                            ? Colors.red
                                            : hijau,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: hijau,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Dikunjungi',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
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
                          Padding(
                            padding: const EdgeInsets.all(11),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  wisata.nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 13,
                                      color: hijau,
                                    ),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(
                                        wisata.lokasi,
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0EADF),
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        wisata.kategori,
                                        style: const TextStyle(
                                          color: hijau,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (wisata.rating != null) ...[
                                      Icon(
                                        Icons.star,
                                        color: Colors.orange.shade700,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${wisata.rating}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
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

          const SizedBox(height: 24),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: krem,
      body: SafeArea(
        child: widget.onRefresh != null
            ? RefreshIndicator(
                color: hijau,
                onRefresh: widget.onRefresh!,
                child: bodyContent,
              )
            : bodyContent,
      ),
    );
  }

  Widget _kategoriChip(String kategori, IconData ikon) {
    return ActionChip(
      avatar: Icon(
        ikon,
        size: 18,
        color: hijau,
      ),
      label: Text(kategori),
      backgroundColor: Colors.white,
      side: const BorderSide(
        color: Color(0x32176B52),
      ),
      onPressed: () => widget.pilihKategori(kategori),
    );
  }
}
