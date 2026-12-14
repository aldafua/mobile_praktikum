
class Wisata {
  final int id;
  final String nama;
  final String lokasi;
  final String kategori;
  final String deskripsi;
  final String hargaTiket;
  final String gambar;
  final double? rating;

  // Field data dari API
  final String? xid;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final String? imageAttribution;
  final String? imageLicense;
  final String? wikipediaUrl;

  // Penanda apakah data berasal dari API dinamis
  final bool isDynamic;

  const Wisata({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.kategori,
    required this.deskripsi,
    required this.hargaTiket,
    required this.gambar,
    this.rating,
    this.xid,
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.imageAttribution,
    this.imageLicense,
    this.wikipediaUrl,
    this.isDynamic = false,
  });

  Wisata copyWith({
    int? id,
    String? nama,
    String? lokasi,
    String? kategori,
    String? deskripsi,
    String? hargaTiket,
    String? gambar,
    double? rating,
    String? xid,
    double? latitude,
    double? longitude,
    String? imageUrl,
    String? imageAttribution,
    String? imageLicense,
    String? wikipediaUrl,
    bool? isDynamic,
  }) {
    return Wisata(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      lokasi: lokasi ?? this.lokasi,
      kategori: kategori ?? this.kategori,
      deskripsi: deskripsi ?? this.deskripsi,
      hargaTiket: hargaTiket ?? this.hargaTiket,
      gambar: gambar ?? this.gambar,
      rating: rating ?? this.rating,
      xid: xid ?? this.xid,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imageUrl: imageUrl ?? this.imageUrl,
      imageAttribution: imageAttribution ?? this.imageAttribution,
      imageLicense: imageLicense ?? this.imageLicense,
      wikipediaUrl: wikipediaUrl ?? this.wikipediaUrl,
      isDynamic: isDynamic ?? this.isDynamic,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'lokasi': lokasi,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'hargaTiket': hargaTiket,
      'gambar': gambar,
      'rating': rating,
      'xid': xid,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrl': imageUrl,
      'imageAttribution': imageAttribution,
      'imageLicense': imageLicense,
      'wikipediaUrl': wikipediaUrl,
      'isDynamic': isDynamic,
    };
  }

  factory Wisata.fromJson(Map<String, dynamic> json) {
    return Wisata(
      id: json['id'] as int? ?? (json['xid']?.toString().hashCode.abs() ?? 0),
      nama: json['nama'] as String? ?? 'Nama Tidak Diketahui',
      lokasi: json['lokasi'] as String? ?? 'Lokasi Belum Tersedia',
      kategori: json['kategori'] as String? ?? 'Alam',
      deskripsi: json['deskripsi'] as String? ?? 'Deskripsi belum tersedia.',
      hargaTiket: json['hargaTiket'] as String? ?? 'Informasi tiket belum tersedia',
      gambar: json['gambar'] as String? ?? 'assets/images/bromo.jpg',
      rating: (json['rating'] as num?)?.toDouble(),
      xid: json['xid']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      imageUrl: json['imageUrl']?.toString(),
      imageAttribution: json['imageAttribution']?.toString(),
      imageLicense: json['imageLicense']?.toString(),
      wikipediaUrl: json['wikipediaUrl']?.toString(),
      isDynamic: json['isDynamic'] as bool? ?? false,
    );
  }
}

/// Data inisial cadangan yang aman saat perangkat offline atau sebelum sinkronisasi API pertama kali selesai.
/// Semua destinasi dipilih dari tempat populer yang memiliki artikel Wikipedia dan foto Wikimedia Commons.
const List<Wisata> daftarWisata = [
  // ── JAWA TIMUR ──────────────────────────────────────────
  Wisata(
    id: 1,
    nama: 'Gunung Bromo',
    lokasi: 'Probolinggo, Jawa Timur',
    kategori: 'Gunung',
    deskripsi:
        'Gunung berapi aktif di Jawa Timur yang terkenal dengan kaldera Tengger, lautan pasir, dan panorama matahari terbit spektakuler.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/bromo.jpg',
    xid: 'N59073041',
    latitude: -7.942494,
    longitude: 112.953012,
  ),
  Wisata(
    id: 2,
    nama: 'Kawah Ijen',
    lokasi: 'Banyuwangi, Jawa Timur',
    kategori: 'Gunung',
    deskripsi:
        'Kawah vulkanik yang terkenal dengan fenomena api biru (blue fire) langka dan danau kawah asam berwarna toska.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/ijen.jpg',
    xid: 'N1772635920',
    latitude: -8.0583,
    longitude: 114.2422,
  ),
  Wisata(
    id: 11,
    nama: 'Taman Nasional Baluran',
    lokasi: 'Situbondo, Jawa Timur',
    kategori: 'Alam',
    deskripsi:
        'Kawasan konservasi alam yang dijuluki "Afrika van Java" karena sabana luas, satwa liar seperti banteng, merak, dan rusa, serta padang rumput yang eksotis.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/Taman_Nasional_Baluran.jpg',
    latitude: -7.8603,
    longitude: 114.3663,
  ),
  Wisata(
    id: 12,
    nama: 'Pantai Banyuwangi',
    lokasi: 'Banyuwangi, Jawa Timur',
    kategori: 'Pantai',
    deskripsi:
        'Kabupaten Banyuwangi memiliki deretan pantai indah seperti Pantai Pulau Merah dan Pantai Plengkung (G-Land) yang terkenal di kalangan peselancar dunia.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/Pantai_Banyuwangi.jpeg',
    longitude: 114.3691,
  ),
  // ── JAWA TENGAH & YOGYAKARTA ────────────────────────────
  Wisata(
    id: 3,
    nama: 'Candi Borobudur',
    lokasi: 'Magelang, Jawa Tengah',
    kategori: 'Sejarah',
    deskripsi:
        'Candi Buddha terbesar di dunia yang dibangun pada abad ke-8 dan ke-9 Masehi oleh Dinasti Syailendra, terdaftar sebagai Situs Warisan Dunia UNESCO.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/borobudur.jpg',
    xid: 'W88237584',
    latitude: -7.6079,
    longitude: 110.2038,
  ),
  Wisata(
    id: 4,
    nama: 'Candi Prambanan',
    lokasi: 'Sleman, DI Yogyakarta',
    kategori: 'Sejarah',
    deskripsi:
        'Kompleks candi Hindu terbesar di Indonesia yang dipersembahkan untuk Trimurti, terkenal dengan relief kisah Ramayana.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/prambanan.jpg',
    xid: 'W40656094',
    latitude: -7.7520,
    longitude: 110.4915,
  ),
  Wisata(
    id: 13,
    nama: 'Keraton Yogyakarta',
    lokasi: 'Kota Yogyakarta, DI Yogyakarta',
    kategori: 'Sejarah',
    deskripsi:
        'Istana resmi Kesultanan Ngayogyakarta Hadiningrat yang dibangun pada 1755 M, menjadi pusat budaya, seni, dan filosofi Jawa yang masih aktif hingga kini.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/Keraton_Yogyakarta.jpeg',
    latitude: -7.8054,
    longitude: 110.3641,
  ),
  Wisata(
    id: 14,
    nama: 'Gunung Merapi',
    lokasi: 'Sleman, DI Yogyakarta',
    kategori: 'Gunung',
    deskripsi:
        'Gunung berapi paling aktif di Indonesia dan dunia, dengan kawasan wisata Kaliadem, museum vulkanologi, dan jeep lava tour menelusuri sisa letusan 2010.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/gunung_merapi.png',
    latitude: -7.5407,
    longitude: 110.4457,
  ),
  Wisata(
    id: 15,
    nama: 'Pantai Parangtritis',
    lokasi: 'Bantul, DI Yogyakarta',
    kategori: 'Pantai',
    deskripsi:
        'Pantai legendaris di selatan Yogyakarta yang terkenal dengan ombak besar, gumuk pasir (barchan dunes) unik, dan nilai mistis dalam kepercayaan masyarakat Jawa.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/pantai_parangtritis.jpg',
    latitude: -8.0255,
    longitude: 110.3321,
  ),
  // ── BALI ────────────────────────────────────────────────
  Wisata(
    id: 9,
    nama: 'Pura Tanah Lot',
    lokasi: 'Tabanan, Bali',
    kategori: 'Sejarah',
    deskripsi:
        'Pura laut ikonik di atas bongkahan batu karang besar di lepas pantai barat Bali, terkenal dengan pemandangan siluet matahari terbenam.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/pura_tanah_lot.jpg',
    latitude: -8.6212,
    longitude: 115.0868,
  ),
  Wisata(
    id: 16,
    nama: 'Ubud',
    lokasi: 'Gianyar, Bali',
    kategori: 'Sejarah',
    deskripsi:
        'Pusat seni, budaya, dan spiritualitas Bali yang terkenal dengan sawah terasering Tegalalang, pasar tradisional, galeri seni, dan pertunjukan tari Kecak.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/ubud.jpeg',
    latitude: -8.5069,
    longitude: 115.2625,
  ),
  Wisata(
    id: 17,
    nama: 'Pantai Kuta',
    lokasi: 'Badung, Bali',
    kategori: 'Pantai',
    deskripsi:
        'Pantai paling terkenal di Bali dengan pasir putih lembut, ombak cocok untuk berselancar, dan pemandangan matahari terbenam yang memukau sepanjang tahun.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/pantai_kuta.jpg',
    latitude: -8.7215,
    longitude: 115.1683,
  ),
  Wisata(
    id: 18,
    nama: 'Nusa Penida',
    lokasi: 'Klungkung, Bali',
    kategori: 'Pantai',
    deskripsi:
        'Pulau yang terkenal dengan tebing dramatis Kelingking Beach, Diamond Beach, dan Angel\'s Billabong yang menjadi destinasi foto alam paling viral di Bali.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/nusa_penida.jpg',
    latitude: -8.7278,
    longitude: 115.5444,
  ),
  // ── SUMATERA ────────────────────────────────────────────
  Wisata(
    id: 5,
    nama: 'Danau Toba',
    lokasi: 'Sumatera Utara',
    kategori: 'Danau',
    deskripsi:
        'Danau vulkanik terbesar di dunia hasil letusan supervolcano puluhan ribu tahun lalu, dengan Pulau Samosir di tengahnya.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/toba.jpg',
    xid: 'R7174620',
    latitude: 2.6845,
    longitude: 98.8756,
  ),
  Wisata(
    id: 19,
    nama: 'Istana Maimun',
    lokasi: 'Medan, Sumatera Utara',
    kategori: 'Sejarah',
    deskripsi:
        'Istana peninggalan Kesultanan Deli yang dibangun pada 1888 M dengan arsitektur Melayu, Spanyol, India, dan Eropa yang berpadu indah di kota Medan.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/istana_maimun.jpeg',
    latitude: 3.5750,
    longitude: 98.6799,
  ),
  Wisata(
    id: 20,
    nama: 'Taman Nasional Gunung Leuser',
    lokasi: 'Aceh Tenggara, Aceh',
    kategori: 'Alam',
    deskripsi:
        'Kawasan warisan dunia UNESCO yang menjadi salah satu ekosistem hutan hujan tropis terkaya di Asia, rumah bagi orang utan Sumatera, harimau, dan gajah.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/taman_nasional_gunung_lueser.jpeg',
    latitude: 3.7500,
    longitude: 97.5000,
  ),
  Wisata(
    id: 21,
    nama: 'Jam Gadang',
    lokasi: 'Bukittinggi, Sumatera Barat',
    kategori: 'Sejarah',
    deskripsi:
        'Menara jam ikonik berarsitektur Minangkabau yang dibangun pada 1926 M, menjadi ikon dan pusat kota Bukittinggi yang dikelilingi panorama alam Ngarai Sianok.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/jam_gadang.jpeg',
    latitude: -0.3049,
    longitude: 100.3691,
  ),
  // ── KALIMANTAN ──────────────────────────────────────────
  Wisata(
    id: 22,
    nama: 'Taman Nasional Tanjung Puting',
    lokasi: 'Kotawaringin Barat, Kalimantan Tengah',
    kategori: 'Alam',
    deskripsi:
        'Kawasan rehabilitasi dan konservasi orang utan terbesar di dunia, dengan pengalaman susur sungai Sekonyer menggunakan kapal klotok di tengah hutan gambut.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/taman_nasional_tanjung_puting.jpeg',
    latitude: -2.7222,
    longitude: 111.9444,
  ),
  Wisata(
    id: 23,
    nama: 'Kepulauan Derawan',
    lokasi: 'Berau, Kalimantan Timur',
    kategori: 'Pantai',
    deskripsi:
        'Gugusan pulau berpasir putih di Laut Sulawesi yang terkenal dengan penyu hijau, ubur-ubur tidak menyengat di Danau Kakaban, dan terumbu karang yang kaya.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kepulauan_derawan.jpeg',
    latitude: 2.2833,
    longitude: 118.2500,
  ),
  // ── SULAWESI ────────────────────────────────────────────
  Wisata(
    id: 24,
    nama: 'Tana Toraja',
    lokasi: 'Tana Toraja, Sulawesi Selatan',
    kategori: 'Sejarah',
    deskripsi:
        'Kawasan budaya dengan tradisi pemakaman Rambu Solo yang unik, rumah adat tongkonan beratap perahu, dan ukiran kayu yang menjadi daya tarik antropologis dunia.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/tana_toraja.jpeg',
    latitude: -3.0470,
    longitude: 119.8244,
  ),
  Wisata(
    id: 25,
    nama: 'Taman Nasional Wakatobi',
    lokasi: 'Wakatobi, Sulawesi Tenggara',
    kategori: 'Pantai',
    deskripsi:
        'Kawasan taman laut nasional dengan keanekaragaman hayati bawah laut tertinggi kedua di dunia, mencakup 750 spesies terumbu karang dari 850 total jenis di dunia.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/taman_nasional_wakatobi.jpeg',
    latitude: -5.4833,
    longitude: 123.9000,
  ),
  // ── NUSA TENGGARA ───────────────────────────────────────
  Wisata(
    id: 6,
    nama: 'Taman Nasional Komodo',
    lokasi: 'Manggarai Barat, Nusa Tenggara Timur',
    kategori: 'Alam',
    deskripsi:
        'Habitat asli kadal purba terbesar di dunia yaitu Komodo (Varanus komodoensis), dengan keindahan pantai merah muda dan pemandangan pulau savana.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/taman_nasional_komodo.jpg',
    latitude: -8.5434,
    longitude: 119.4894,
  ),
  Wisata(
    id: 8,
    nama: 'Danau Kelimutu',
    lokasi: 'Ende, Nusa Tenggara Timur',
    kategori: 'Danau',
    deskripsi:
        'Danau kawah tiga warna di puncak Gunung Kelimutu yang memiliki air yang dapat berubah warna secara alami akibat aktivitas mineral vulkanik.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kelimutu.jpg',
    xid: 'N2487401569',
    latitude: -8.7667,
    longitude: 121.8167,
  ),
  Wisata(
    id: 26,
    nama: 'Pantai Pink Lombok',
    lokasi: 'Lombok Timur, Nusa Tenggara Barat',
    kategori: 'Pantai',
    deskripsi:
        'Pantai dengan pasir berwarna merah muda alami akibat percampuran pasir putih dan pecahan terumbu karang merah, terletak di kawasan Taman Nasional Gunung Rinjani.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/pantai_pink_lombok.jpg',
    longitude: 116.5075,
  ),
  Wisata(
    id: 27,
    nama: 'Gunung Rinjani',
    lokasi: 'Lombok Utara, Nusa Tenggara Barat',
    kategori: 'Gunung',
    deskripsi:
        'Gunung berapi tertinggi kedua di Indonesia dengan ketinggian 3.726 mdpl, menawarkan pendakian epik menuju Danau Segara Anak di kaldera raksasanya.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/gunung_rinjani.jpeg',
    latitude: -8.4119,
    longitude: 116.4653,
  ),
  // ── PAPUA ───────────────────────────────────────────────
  Wisata(
    id: 7,
    nama: 'Kepulauan Raja Ampat',
    lokasi: 'Papua Barat Daya',
    kategori: 'Pantai',
    deskripsi:
        'Gugusan kepulauan karang di ujung timur Indonesia dengan keanekaragaman hayati bawah laut tertinggi di dunia dan gugusan pulau karang eksotis.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kepulauan_raja_ampat.jpg',
    latitude: -0.2333,
    longitude: 130.5167,
  ),
  Wisata(
    id: 28,
    nama: 'Lembah Baliem',
    lokasi: 'Jayawijaya, Papua Pegunungan',
    kategori: 'Alam',
    deskripsi:
        'Lembah subur di pegunungan tengah Papua yang dihuni suku Dani, dengan Festival Budaya Lembah Baliem sebagai atraksi perang-perangan tradisional yang terkenal dunia.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/lembah_baliem.jpeg',
    latitude: -3.9833,
    longitude: 138.9500,
  ),
  // ── JAKARTA & JAWA BARAT ────────────────────────────────
  Wisata(
    id: 10,
    nama: 'Taman Mini Indonesia Indah',
    lokasi: 'Jakarta Timur, DKI Jakarta',
    kategori: 'Rekreasi',
    deskripsi:
        'Kawasan taman wisata rekreasi budaya yang merangkum anjungan rumah adat, museum, dan kekayaan budaya dari seluruh provinsi di Indonesia.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/taman_mini_indonesia_indah.jpg',
    latitude: -6.3024,
    longitude: 106.8952,
  ),
  Wisata(
    id: 29,
    nama: 'Kawah Putih',
    lokasi: 'Bandung Selatan, Jawa Barat',
    kategori: 'Alam',
    deskripsi:
        'Danau kawah vulkanik berwarna hijau toska keputihan di lereng Gunung Patuha, dikelilingi pemandangan hutan pinus dan kabut dramatis yang ikonik.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kawah_putih.jpeg',
    latitude: -7.1662,
    longitude: 107.4019,
  ),
  Wisata(
    id: 30,
    nama: 'Pantai Pangandaran',
    lokasi: 'Pangandaran, Jawa Barat',
    kategori: 'Pantai',
    deskripsi:
        'Pantai terpopuler di Jawa Barat dengan pasir hitam dan putih di dua sisi semenanjung, cagar alam hutan lindung, serta Green Canyon yang memukau.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/pantai_pangandaran.jpeg',
    latitude: -7.6966,
    longitude: 108.6500,
  ),
  Wisata(
    id: 31,
    nama: 'Kebun Raya Bogor',
    lokasi: 'Kota Bogor, Jawa Barat',
    kategori: 'Rekreasi',
    deskripsi:
        'Kebun botani tertua dan terbesar di Asia Tenggara yang didirikan pada 1817 M, menyimpan koleksi lebih dari 15.000 spesies tumbuhan dari seluruh dunia.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/kebun_raya_bogor.jpeg',
    latitude: -6.6007,
    longitude: 106.7982,
  ),
  Wisata(
    id: 32,
    nama: 'Monumen Nasional',
    lokasi: 'Jakarta Pusat, DKI Jakarta',
    kategori: 'Sejarah',
    deskripsi:
        'Monumen setinggi 132 meter sebagai lambang kemerdekaan dan perjuangan bangsa Indonesia, dilengkapi museum sejarah perjuangan di dalam bangunan bawah tanahnya.',
    hargaTiket: 'Informasi tiket belum tersedia dari sumber resmi',
    gambar: 'assets/images/borobudur.jpg',
    xid: 'N304102000',
    latitude: -6.1754,
    longitude: 106.8272,
  ),
];
