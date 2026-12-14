import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'models/rencana_wisata.dart';
import 'models/wisata.dart';
import 'pages/beranda_page.dart';
import 'pages/daftar_wisata_page.dart';
import 'pages/dikunjungi_page.dart';
import 'pages/favorit_page.dart';
import 'pages/login_page.dart';
import 'pages/profil_page.dart';
import 'pages/rencana_page.dart';
import 'pages/wisata_terdekat_page.dart';
import 'services/auth_service.dart';
import 'services/favorit_service.dart';
import 'services/firestore_service.dart';
import 'services/kunjungan_service.dart';
import 'services/notifikasi_service.dart';
import 'services/rencana_service.dart';
import 'services/wisata_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  await NotifikasiService().init();
  runApp(const JelajahNusantaraApp());
}

class JelajahNusantaraApp extends StatefulWidget {
  const JelajahNusantaraApp({super.key});

  @override
  State<JelajahNusantaraApp> createState() => _JelajahNusantaraAppState();
}

class _JelajahNusantaraAppState extends State<JelajahNusantaraApp> {
  bool _checkingAuth = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _isLoggedIn = user != null;
      _checkingAuth = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JelajahNusantara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B52),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F5EF),
        fontFamily: 'Roboto',
      ),
      home: _checkingAuth
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF176B52)),
              ),
            )
          : _isLoggedIn
              ? HalamanUtama(
                  key: ValueKey(AuthService.currentUid ?? 'user'),
                  onLogout: () => setState(() => _isLoggedIn = false),
                )
              : LoginPage(
                  onLoginSuccess: () => setState(() => _isLoggedIn = true),
                ),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  final VoidCallback onLogout;

  const HalamanUtama({
    super.key,
    required this.onLogout,
  });

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int halamanAktif = 0;
  String kategoriAktif = 'Semua';

  List<Wisata> daftarSemuaWisata = List<Wisata>.from(daftarWisata);
  final List<Wisata> daftarFavorit = [];
  final List<RencanaWisata> daftarRencana = [];
  final Set<int> daftarDikunjungi = {};

  final WisataService _wisataService = WisataService();

  @override
  void initState() {
    super.initState();
    _muatSeluruhData();
  }

  Future<void> _muatSeluruhData() async {
    // 1. Muat data wisata terintegrasi API
    try {
      final listApi = await _wisataService.getDaftarWisata();
      if (mounted) {
        setState(() {
          daftarSemuaWisata = listApi;
        });
      }
    } catch (_) {}

    final uid = AuthService.currentUid;

    // 2. Muat status kunjungan per akun (Firestore + SharedPreferences per UID)
    try {
      Set<int>? visitedIds;
      if (uid != null) {
        try {
          visitedIds = await FirestoreService.ambilKunjunganIds(uid);
          if (visitedIds != null) {
            await KunjunganService.simpanSemuaKunjungan(visitedIds);
          }
        } catch (_) {}
      }
      visitedIds ??= await KunjunganService.ambilKunjungan();
      if (mounted) {
        setState(() {
          daftarDikunjungi.clear();
          daftarDikunjungi.addAll(visitedIds!);
        });
      }
    } catch (_) {}

    // 3. Muat status favorit per akun (Firestore + SharedPreferences per UID)
    try {
      Set<int>? favIds;
      if (uid != null) {
        try {
          favIds = await FirestoreService.ambilFavoritIds(uid);
          if (favIds != null) {
            await FavoritService.simpanSemuaFavorit(favIds);
          }
        } catch (_) {}
      }
      favIds ??= await FavoritService.ambilFavorit();
      if (mounted) {
        setState(() {
          daftarFavorit.clear();
          for (final w in daftarSemuaWisata) {
            if (favIds!.contains(w.id)) {
              daftarFavorit.add(w);
            }
          }
        });
      }
    } catch (_) {}

    // 4. Muat rencana perjalanan dari Cloud Firestore (jika online) & SharedPreferences per UID
    try {
      List<RencanaWisata> plans = [];
      if (uid != null) {
        try {
          plans = await FirestoreService.ambilSemuaRencana(uid);
          await RencanaService.simpanRencana(plans);
        } catch (_) {}
      }
      if (plans.isEmpty && uid == null) {
        plans = await RencanaService.ambilRencana();
      }
      if (mounted) {
        setState(() {
          daftarRencana.clear();
          daftarRencana.addAll(plans);
        });
      }
      for (final p in plans) {
        await NotifikasiService().jadwalkanPengingat(p);
      }
    } catch (_) {}
  }

  Future<void> ubahDikunjungi(Wisata wisata) async {
    final sudahDikunjungi = daftarDikunjungi.contains(wisata.id);

    setState(() {
      if (sudahDikunjungi) {
        daftarDikunjungi.remove(wisata.id);
      } else {
        daftarDikunjungi.add(wisata.id);
      }
    });

    await KunjunganService.ubahKunjungan(
      wisata.id,
      !sudahDikunjungi,
    );
    final uid = AuthService.currentUid;
    if (uid != null) {
      try {
        await FirestoreService.simpanKunjunganIds(uid, daftarDikunjungi);
      } catch (_) {}
    }
  }

  Future<void> ubahFavorit(Wisata wisata) async {
    final isFav = daftarFavorit.any((item) => item.id == wisata.id);

    setState(() {
      if (isFav) {
        daftarFavorit.removeWhere((item) => item.id == wisata.id);
      } else {
        daftarFavorit.add(wisata);
      }
    });

    await FavoritService.ubahFavorit(wisata.id, !isFav);
    final uid = AuthService.currentUid;
    if (uid != null) {
      try {
        await FirestoreService.simpanFavoritIds(
          uid,
          daftarFavorit.map((w) => w.id).toSet(),
        );
      } catch (_) {}
    }
  }

  Future<void> tambahRencanaDenganTanggal(
    Wisata wisata,
    DateTime tanggal,
  ) async {
    final rencana = RencanaWisata(
      id: '${wisata.id}_${DateTime.now().millisecondsSinceEpoch}',
      wisata: wisata,
      tanggalKunjungan: tanggal,
    );

    setState(() {
      daftarRencana.add(rencana);
    });

    await RencanaService.simpanRencana(daftarRencana);
    final uid = AuthService.currentUid;
    if (uid != null) {
      try {
        await FirestoreService.simpanRencana(uid, rencana);
      } catch (_) {}
    }
    await NotifikasiService().jadwalkanPengingat(rencana);
  }

  Future<void> ubahTanggalRencana(
    RencanaWisata rencana,
    DateTime tanggalBaru,
  ) async {
    final updated = rencana.copyWith(tanggalKunjungan: tanggalBaru);
    setState(() {
      final idx = daftarRencana.indexWhere((r) => r.id == rencana.id);
      if (idx != -1) {
        daftarRencana[idx] = updated;
      }
    });

    await RencanaService.simpanRencana(daftarRencana);
    final uid = AuthService.currentUid;
    if (uid != null) {
      try {
        await FirestoreService.simpanRencana(uid, updated);
      } catch (_) {}
    }
    await NotifikasiService().jadwalkanPengingat(updated);
  }

  Future<void> hapusRencana(RencanaWisata rencana) async {
    setState(() {
      daftarRencana.removeWhere((r) => r.id == rencana.id);
    });

    await RencanaService.simpanRencana(daftarRencana);
    final uid = AuthService.currentUid;
    if (uid != null) {
      try {
        await FirestoreService.hapusRencana(uid, rencana.id);
      } catch (_) {}
    }
    await NotifikasiService().batalkanPengingat(rencana);
  }

  Future<void> ubahRencana(Wisata wisata) async {
    final existingIdx =
        daftarRencana.indexWhere((item) => item.wisata.id == wisata.id);

    if (existingIdx != -1) {
      await hapusRencana(daftarRencana[existingIdx]);
      return;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: today.add(const Duration(days: 1)),
      firstDate: today,
      lastDate: DateTime(2030, 12, 31),
      helpText: 'Pilih Tanggal Kunjungan',
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Pilih Jam Notifikasi',
    );

    if (pickedTime != null) {
      await tambahRencanaDenganTanggal(
        wisata,
        DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        ),
      );
    }
  }

  void bukaKategori(String kategori) {
    setState(() {
      kategoriAktif = kategori;
      halamanAktif = 1;
    });
  }

  void bukaDikunjungi() {
    setState(() {
      halamanAktif = 2;
    });
  }

  void bukaFavorit() {
    final listWisataRencana = daftarRencana.map((r) => r.wisata).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FavoritPage(
          daftarFavorit: daftarFavorit,
          ubahFavorit: ubahFavorit,
          daftarRencana: listWisataRencana,
          ubahRencana: ubahRencana,
          daftarDikunjungi: daftarDikunjungi,
          ubahDikunjungi: ubahDikunjungi,
        ),
      ),
    );
  }

  void bukaProfil() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilPage(onLogout: widget.onLogout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listWisataRencana = daftarRencana.map((r) => r.wisata).toList();

    final List<Widget> halaman = [
      BerandaPage(
        semuaWisata: daftarSemuaWisata,
        bukaDaftar: () => bukaKategori('Semua'),
        bukaFavorit: bukaFavorit,
        bukaProfil: bukaProfil,
        bukaDikunjungi: bukaDikunjungi,
        pilihKategori: bukaKategori,
        daftarFavorit: daftarFavorit,
        ubahFavorit: ubahFavorit,
        daftarRencana: listWisataRencana,
        ubahRencana: ubahRencana,
        daftarDikunjungi: daftarDikunjungi,
        ubahDikunjungi: ubahDikunjungi,
        onRefresh: () async {
          final refreshed =
              await _wisataService.getDaftarWisata(forceRefresh: true);
          setState(() {
            daftarSemuaWisata = refreshed;
          });
        },
      ),
      DaftarWisataPage(
        semuaWisata: daftarSemuaWisata,
        kategori: kategoriAktif,
        onKategoriChanged: (kategori) {
          setState(() {
            kategoriAktif = kategori;
          });
        },
        daftarFavorit: daftarFavorit,
        ubahFavorit: ubahFavorit,
        daftarRencana: listWisataRencana,
        ubahRencana: ubahRencana,
        daftarDikunjungi: daftarDikunjungi,
        ubahDikunjungi: ubahDikunjungi,
        onRefresh: () async {
          final refreshed =
              await _wisataService.getDaftarWisata(forceRefresh: true);
          setState(() {
            daftarSemuaWisata = refreshed;
          });
        },
      ),
      DikunjungiPage(
        semuaWisata: daftarSemuaWisata,
        daftarDikunjungi: daftarDikunjungi,
        ubahDikunjungi: ubahDikunjungi,
        daftarFavorit: daftarFavorit,
        ubahFavorit: ubahFavorit,
        daftarRencana: listWisataRencana,
        ubahRencana: ubahRencana,
        bukaDaftar: () => bukaKategori('Semua'),
      ),
      RencanaPage(
        semuaWisata: daftarSemuaWisata,
        daftarRencana: daftarRencana,
        onTambahRencana: tambahRencanaDenganTanggal,
        onUbahTanggal: ubahTanggalRencana,
        onHapusRencana: hapusRencana,
        ubahFavorit: ubahFavorit,
        daftarFavorit: daftarFavorit,
        ubahRencana: ubahRencana,
        daftarDikunjungi: daftarDikunjungi,
        ubahDikunjungi: ubahDikunjungi,
      ),
      WisataTerdekatPage(
        daftarFavorit: daftarFavorit,
        ubahFavorit: ubahFavorit,
        daftarRencana: listWisataRencana,
        ubahRencana: ubahRencana,
        daftarDikunjungi: daftarDikunjungi,
        ubahDikunjungi: ubahDikunjungi,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: halamanAktif,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: halamanAktif,
        onDestinationSelected: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Wisata',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_outlined),
            selectedIcon: Icon(Icons.verified),
            label: 'Dikunjungi',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Rencana',
          ),
          NavigationDestination(
            icon: Icon(Icons.near_me_outlined),
            selectedIcon: Icon(Icons.near_me),
            label: 'Terdekat',
          ),
        ],
      ),
    );
  }
}
