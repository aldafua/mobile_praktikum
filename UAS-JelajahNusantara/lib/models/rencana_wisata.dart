import 'wisata.dart';

class RencanaWisata {
  final String id;
  final Wisata wisata;
  final DateTime tanggalKunjungan;

  const RencanaWisata({
    required this.id,
    required this.wisata,
    required this.tanggalKunjungan,
  });

  int get _baseNotifId => (id.hashCode.abs() % 50000000) * 4;
  int get notifId7Hari => _baseNotifId;
  int get notifId3Hari => _baseNotifId + 1;
  int get notifId1Hari => _baseNotifId + 2;
  int get notifIdHariH => _baseNotifId + 3;

  RencanaWisata copyWith({
    String? id,
    Wisata? wisata,
    DateTime? tanggalKunjungan,
  }) {
    return RencanaWisata(
      id: id ?? this.id,
      wisata: wisata ?? this.wisata,
      tanggalKunjungan: tanggalKunjungan ?? this.tanggalKunjungan,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wisata': wisata.toJson(),
      'tanggalKunjungan': tanggalKunjungan.toIso8601String(),
    };
  }

  factory RencanaWisata.fromJson(Map<String, dynamic> json) {
    return RencanaWisata(
      id: json['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      wisata: Wisata.fromJson(json['wisata'] as Map<String, dynamic>),
      tanggalKunjungan: DateTime.tryParse(
            json['tanggalKunjungan']?.toString() ?? '',
          ) ??
          DateTime.now().add(const Duration(days: 1)),
    );
  }

  /// Format tanggal Indonesia yang mudah dibaca, misalnya: Senin, 20 Desember 2026.
  static String formatTanggal(DateTime date) {
    const namaHari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const namaBulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final hari = namaHari[date.weekday - 1];
    final bulan = namaBulan[date.month - 1];
    return '$hari, ${date.day} $bulan ${date.year}';
  }
}
