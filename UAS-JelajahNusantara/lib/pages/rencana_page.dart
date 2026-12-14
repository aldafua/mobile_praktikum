import 'package:flutter/material.dart';

import '../models/rencana_wisata.dart';
import '../models/wisata.dart';
import '../services/notifikasi_service.dart';
import '../widgets/wisata_image.dart';
import 'detail_wisata_page.dart';

class RencanaPage extends StatelessWidget {
  final List<Wisata> semuaWisata;
  final List<RencanaWisata> daftarRencana;
  final void Function(Wisata wisata, DateTime tanggal) onTambahRencana;
  final void Function(RencanaWisata rencana, DateTime tanggalBaru)
      onUbahTanggal;
  final ValueChanged<RencanaWisata> onHapusRencana;
  final List<Wisata> daftarFavorit;
  final ValueChanged<Wisata> ubahFavorit;
  final ValueChanged<Wisata> ubahRencana;
  final Set<int> daftarDikunjungi;
  final ValueChanged<Wisata>? ubahDikunjungi;

  const RencanaPage({
    super.key,
    required this.semuaWisata,
    required this.daftarRencana,
    required this.onTambahRencana,
    required this.onUbahTanggal,
    required this.onHapusRencana,
    required this.daftarFavorit,
    required this.ubahFavorit,
    required this.ubahRencana,
    this.daftarDikunjungi = const {},
    this.ubahDikunjungi,
  });

  static const Color hijau = Color(0xFF176B52);

  Future<void> _tampilkanFormTambah(BuildContext context) async {
    if (semuaWisata.isEmpty) return;

    Wisata wisataDipilih = semuaWisata.first;
    DateTime? tanggalDipilih;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Rencana Wisata'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<Wisata>(
                      initialValue: wisataDipilih,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Destinasi Wisata',
                        border: OutlineInputBorder(),
                      ),
                      items: semuaWisata
                          .map(
                            (w) => DropdownMenuItem(
                              value: w,
                              child: Text(
                                w.nama,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => wisataDipilih = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, color: hijau),
                      label: Text(
                        tanggalDipilih == null
                            ? 'Pilih Tanggal & Jam Notifikasi (Wajib)'
                            : '${RencanaWisata.formatTanggal(tanggalDipilih!)} • ${tanggalDipilih!.hour.toString().padLeft(2, '0')}:${tanggalDipilih!.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          color: tanggalDipilih == null
                              ? Colors.red.shade700
                              : hijau,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () async {
                        final now = DateTime.now();
                        final today = DateTime(now.year, now.month, now.day);
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: tanggalDipilih ?? today,
                          firstDate: today,
                          lastDate: DateTime(2030, 12, 31),
                        );
                        if (pickedDate == null || !context.mounted) return;
                        final pickedTime = await showTimePicker(
                          context: context,
                          initialTime: tanggalDipilih != null
                              ? TimeOfDay.fromDateTime(tanggalDipilih!)
                              : const TimeOfDay(hour: 9, minute: 0),
                        );
                        if (pickedTime == null) return;
                        setDialogState(() {
                          tanggalDipilih = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hijau,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: tanggalDipilih == null
                      ? null
                      : () {
                          onTambahRencana(wisataDipilih, tanggalDipilih!);
                          Navigator.pop(dialogContext);
                        },
                  child: const Text('Simpan Rencana'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _ubahTanggal(
    BuildContext context,
    RencanaWisata rencana,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = rencana.tanggalKunjungan.isBefore(today)
        ? today
        : rencana.tanggalKunjungan;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(2030, 12, 31),
    );
    if (pickedDate == null || !context.mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(rencana.tanggalKunjungan),
    );
    if (pickedTime != null) {
      onUbahTanggal(
        rencana,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5EF),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        onPressed: () => _tampilkanFormTambah(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Rencana'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 16, 4),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Rencana Perjalanan',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Uji Notifikasi (1 Menit)',
                  onPressed: () async {
                    await NotifikasiService().jadwalkanNotifikasiUjiCoba();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Notifikasi uji coba dijadwalkan 1 menit dari sekarang.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.notifications_active_outlined,
                    color: hijau,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '${daftarRencana.length} rencana terjadwal (pengingat H-7 & H-1)',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: daftarRencana.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_note_outlined,
                            size: 72,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum ada rencana perjalanan',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Tekan tombol "Tambah Rencana" untuk memilih wisata dan tanggal kunjungan.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: daftarRencana.length,
                    itemBuilder: (context, index) {
                      final rencana = daftarRencana[index];
                      final wisata = rencana.wisata;
                      final isFav = daftarFavorit.any((f) => f.id == wisata.id);
                      final isVis = daftarDikunjungi.contains(wisata.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailWisataPage(
                                  wisata: wisata,
                                  isFavorit: isFav,
                                  ubahFavorit: ubahFavorit,
                                  isDirencanakan: true,
                                  ubahRencana: ubahRencana,
                                  isDikunjungi: isVis,
                                  ubahDikunjungi: ubahDikunjungi,
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: WisataImage(
                                        imageUrl: wisata.imageUrl,
                                        fallbackAsset: wisata.gambar,
                                        width: 72,
                                        height: 72,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            wisata.nama,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            wisata.lokasi,
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.calendar_month,
                                                size: 14,
                                                color: hijau,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  '${RencanaWisata.formatTanggal(rencana.tanggalKunjungan)} • ${rencana.tanggalKunjungan.hour.toString().padLeft(2, '0')}:${rencana.tanggalKunjungan.minute.toString().padLeft(2, '0')}',
                                                  style: const TextStyle(
                                                    color: hijau,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () =>
                                          _ubahTanggal(context, rencana),
                                      icon: const Icon(Icons.edit_calendar,
                                          size: 16),
                                      label: const Text('Ubah Tanggal'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: hijau,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton.icon(
                                      onPressed: () => onHapusRencana(rencana),
                                      icon: const Icon(Icons.delete_outline,
                                          size: 16),
                                      label: const Text('Hapus'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
