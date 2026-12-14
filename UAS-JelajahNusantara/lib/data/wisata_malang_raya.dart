import '../models/wisata.dart';

/// Enam kategori wajib yang ditampilkan sekaligus pada halaman Wisata Terdekat.
const List<String> kategoriMalangRaya = [
  'Gunung',
  'Pantai',
  'Sejarah',
  'Danau',
  'Alam',
  'Rekreasi',
];

/// Data wisata terverifikasi khusus wilayah Malang Raya
/// (Kota Malang, Kabupaten Malang, Kota Batu).
const List<Wisata> daftarWisataMalangRaya = [
  // ── 1. GUNUNG ───────────────────────────────────────────
  Wisata(
    id: 101,
    nama: 'Gunung Panderman',
    lokasi: 'Kota Batu, Malang Raya',
    kategori: 'Gunung',
    deskripsi:
        'Gunung di Kota Batu dengan ketinggian sekitar 2.045 mdpl yang populer untuk pendakian ringan serta panorama Kota Batu dari puncaknya.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/gunung_panderman.jpeg',
    longitude: 112.4958,
  ),
  Wisata(
    id: 102,
    nama: 'Gunung Bromo (Akses Tumpang Malang)',
    lokasi: 'Poncokusumo, Kabupaten Malang',
    kategori: 'Gunung',
    deskripsi:
        'Akses wisata menuju kawasan Taman Nasional Bromo Tengger Semeru melalui jalur Tumpang dan Gubugklakah di Kabupaten Malang.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/bromo.jpg',
    xid: 'N59073041',
    latitude: -7.9425,
    longitude: 112.9530,
  ),
  Wisata(
    id: 103,
    nama: 'Gunung Banyak',
    lokasi: 'Songgokerto, Kota Batu',
    kategori: 'Gunung',
    deskripsi:
        'Kawasan perbukitan di Kota Batu yang terkenal dengan wisata paralayang serta pemandangan lanskap pegunungan dan kota dari ketinggian.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/batur.jpg',
    latitude: -7.8558,
    longitude: 112.4919,
  ),

  // ── 2. PANTAI ───────────────────────────────────────────
  Wisata(
    id: 201,
    nama: 'Pantai Balekambang',
    lokasi: 'Bantur, Kabupaten Malang',
    kategori: 'Pantai',
    deskripsi:
        'Pantai ikonik di pesisir selatan Kabupaten Malang dengan jembatan menuju Pulau Ismoyo dan Pura Luhur Amertha Jati.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kuta.jpg',
    latitude: -8.4036,
    longitude: 112.5392,
  ),
  Wisata(
    id: 202,
    nama: 'Pantai Tiga Warna',
    lokasi: 'Sumbermanjing Wetan, Kabupaten Malang',
    kategori: 'Pantai',
    deskripsi:
        'Pantai konservasi di kawasan Clungup Mangrove Conservation yang terkenal dengan gradasi air laut tiga warna dan terumbu karang.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/pantai_pink.jpg',
    latitude: -8.4397,
    longitude: 112.6783,
  ),
  Wisata(
    id: 203,
    nama: 'Pantai Ngliyep',
    lokasi: 'Donomulyo, Kabupaten Malang',
    kategori: 'Pantai',
    deskripsi:
        'Pantai berpasir putih dengan tebing karang dan hutan lindung di pesisir selatan Kabupaten Malang.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/parangtritis.jpg',
    latitude: -8.3842,
    longitude: 112.4236,
  ),
  Wisata(
    id: 204,
    nama: 'Pantai Goa Cina',
    lokasi: 'Sumbermanjing Wetan, Kabupaten Malang',
    kategori: 'Pantai',
    deskripsi:
        'Pantai di selatan Kabupaten Malang dengan gugusan pulau karang di tengah laut dan ombak khas Samudra Hindia.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/nusa_penida.jpg',
    latitude: -8.4472,
    longitude: 112.6553,
  ),

  // ── 3. SEJARAH ──────────────────────────────────────────
  Wisata(
    id: 301,
    nama: 'Candi Singosari',
    lokasi: 'Singosari, Kabupaten Malang',
    kategori: 'Sejarah',
    deskripsi:
        'Candi peninggalan Kerajaan Singhasari dari abad ke-13 Masehi yang menjadi penghormatan bagi Raja Kertanegara.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/candi_singosari.jpeg',
    longitude: 112.6639,
  ),
  Wisata(
    id: 302,
    nama: 'Museum Brawijaya',
    lokasi: 'Klojen, Kota Malang',
    kategori: 'Sejarah',
    deskripsi:
        'Museum sejarah perjuangan TNI Kodam V/Brawijaya di Kota Malang yang menyimpan koleksi kendaraan tempur, senjata, dan Gerbong Maut.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/museum_brawijaya.jpeg',
    longitude: 112.6214,
  ),
  Wisata(
    id: 303,
    nama: 'Candi Badut',
    lokasi: 'Sukun, Kota Malang',
    kategori: 'Sejarah',
    deskripsi:
        'Candi tertua di Jawa Timur yang berasal dari masa Kerajaan Kanjuruhan sekitar abad ke-8 Masehi.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/candi_badut.jpeg',
    longitude: 112.5986,
  ),

  // ── 4. DANAU ────────────────────────────────────────────
  Wisata(
    id: 401,
    nama: 'Ranu Pani',
    lokasi: 'Poncokusumo / Perbatasan Malang–Lumajang',
    kategori: 'Danau',
    deskripsi:
        'Danau vulkanik di lereng Gunung Semeru yang menjadi gerbang pendakian serta destinasi wisata alam tenang di dataran tinggi.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/toba.jpg',
    latitude: -8.0158,
    longitude: 112.9481,
  ),
  Wisata(
    id: 402,
    nama: 'Waduk Selorejo',
    lokasi: 'Ngantang, Kabupaten Malang',
    kategori: 'Danau',
    deskripsi:
        'Waduk buatan di Kecamatan Ngantang yang dikelilingi perbukitan hijau dengan fasilitas perahu wisata dan taman tepi air.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kelimutu.jpg',
    latitude: -7.8711,
    longitude: 112.3578,
  ),
  Wisata(
    id: 403,
    nama: 'Sumber Maron',
    lokasi: 'Pagelaran, Kabupaten Malang',
    kategori: 'Danau',
    deskripsi:
        'Kawasan mata air jernih dan danau alami di Kabupaten Malang yang populer untuk river tubing serta wisata air keluarga.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/sumber_maron.jpeg',
    longitude: 112.5894,
  ),

  // ── 5. ALAM ─────────────────────────────────────────────
  Wisata(
    id: 501,
    nama: 'Coban Rondo',
    lokasi: 'Pujon, Kabupaten Malang',
    kategori: 'Alam',
    deskripsi:
        'Air terjun setinggi sekitar 84 meter di kawasan Pujon dengan hutan pinus sejuk, taman labirin, dan area berkemah.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/baluran.jpg',
    latitude: -7.8847,
    longitude: 112.4772,
  ),
  Wisata(
    id: 502,
    nama: 'Coban Talun',
    lokasi: 'Bumiaji, Kota Batu',
    kategori: 'Alam',
    deskripsi:
        'Air terjun alami di Kota Batu yang dikelilingi hutan pinus, kebun bunga, dan penginapan tematik di alam terbuka.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kawah_putih.jpg',
    latitude: -7.8058,
    longitude: 112.5175,
  ),
  Wisata(
    id: 503,
    nama: 'Taman Langit Gunung Banyak',
    lokasi: 'Songgokerto, Kota Batu',
    kategori: 'Alam',
    deskripsi:
        'Destinasi wisata alam di ketinggian Kota Batu dengan spot foto artistik menghadap hamparan lembah dan pegunungan.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/komodo.jpg',
    latitude: -7.8542,
    longitude: 112.4903,
  ),

  // ── 6. REKREASI ─────────────────────────────────────────
  Wisata(
    id: 601,
    nama: 'Jatim Park 2',
    lokasi: 'Oro-Oro Ombo, Kota Batu',
    kategori: 'Rekreasi',
    deskripsi:
        'Taman rekreasi edukasi modern di Kota Batu yang terdiri dari Batu Secret Zoo dan Museum Satwa.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/jatim_park_2.jpg',
    latitude: -7.8886,
    longitude: 112.5297,
  ),
  Wisata(
    id: 602,
    nama: 'Batu Night Spectacular (BNS)',
    lokasi: 'Oro-Oro Ombo, Kota Batu',
    kategori: 'Rekreasi',
    deskripsi:
        'Taman rekreasi malam hari di Kota Batu dengan taman lampion, wahana permainan, dan pertunjukan cahaya.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/Batu_Night_Spectacular_(BNS).jpg',
    longitude: 112.5347,
  ),
  Wisata(
    id: 603,
    nama: 'Taman Rekreasi Selecta',
    lokasi: 'Bumiaji, Kota Batu',
    kategori: 'Rekreasi',
    deskripsi:
        'Taman rekreasi bersejarah sejak masa kolonial di Kota Batu yang terkenal dengan taman bunga warna-warni dan udara sejuk.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/jatim_park_2.jpg',
    latitude: -7.8178,
    longitude: 112.5253,
  ),
];
