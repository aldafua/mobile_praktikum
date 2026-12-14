import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/rencana_wisata.dart';

class NotifikasiService {
  static final NotifikasiService _instance = NotifikasiService._internal();
  factory NotifikasiService() => _instance;
  NotifikasiService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();

    const channel = AndroidNotificationChannel(
      'rencana_wisata_channel',
      'Pengingat Rencana Wisata',
      description:
          'Notifikasi pengingat H-7 dan H-1 sebelum tanggal kunjungan wisata.',
      importance: Importance.high,
    );
    await androidImpl?.createNotificationChannel(channel);

    _initialized = true;
  }

  /// Menjadwalkan pengingat 7 hari dan 1 hari sebelum tanggal kunjungan (pukul 09.00 WIB).
  Future<void> jadwalkanPengingat(RencanaWisata rencana) async {
    await init();
    await batalkanPengingat(rencana);

    final now = tz.TZDateTime.now(tz.local);
    final tgl = rencana.tanggalKunjungan;

    // Jadwal pengingat: H-7, H-3, H-1 (pada jam pilihan), dan Hari H (pukul 06.00 WIB)
    final waktuKunjungan = tz.TZDateTime(
      tz.local,
      tgl.year,
      tgl.month,
      tgl.day,
      tgl.hour,
      tgl.minute,
    );

    final hMin7 = waktuKunjungan.subtract(const Duration(days: 7));
    final hMin3 = waktuKunjungan.subtract(const Duration(days: 3));
    final hMin1 = waktuKunjungan.subtract(const Duration(days: 1));
    final hariH = tz.TZDateTime(
      tz.local,
      tgl.year,
      tgl.month,
      tgl.day,
      6,
      0,
    );

    const androidDetails = AndroidNotificationDetails(
      'rencana_wisata_channel',
      'Pengingat Rencana Wisata',
      channelDescription:
          'Notifikasi pengingat H-7, H-3, H-1, dan Hari H sebelum kunjungan wisata.',
      importance: Importance.high,
      priority: Priority.high,
    );
    const notifDetails = NotificationDetails(android: androidDetails);

    final isHMin7SameMinuteOrNow = hMin7.year == now.year &&
        hMin7.month == now.month &&
        hMin7.day == now.day &&
        !hMin7.isAfter(now) &&
        now.difference(hMin7).inMinutes <= 2;

    if (isHMin7SameMinuteOrNow) {
      // Pengguna menyetel H-7 tepat pada jam sekarang: tampilkan segera (3 detik)
      Future.delayed(const Duration(seconds: 3), () async {
        await _plugin.show(
          rencana.notifId7Hari,
          'Pengingat Wisata (7 Hari Lagi)',
          'Pengingat Wisata! Kamu akan mengunjungi ${rencana.wisata.nama} dalam 7 hari lagi. Persiapkan perjalananmu!',
          notifDetails,
        );
      });
    } else if (hMin7.isAfter(now)) {
      await _scheduleSafe(
        id: rencana.notifId7Hari,
        title: 'Pengingat Wisata (7 Hari Lagi)',
        body:
            'Pengingat Wisata! Kamu akan mengunjungi ${rencana.wisata.nama} dalam 7 hari lagi. Persiapkan perjalananmu!',
        scheduledDate: hMin7,
        notifDetails: notifDetails,
      );
    }

    if (hMin3.isAfter(now)) {
      await _scheduleSafe(
        id: rencana.notifId3Hari,
        title: 'Pengingat Wisata (3 Hari Lagi)',
        body:
            '3 hari lagi menuju perjalanan ke ${rencana.wisata.nama}! Pastikan perlengkapanmu siap.',
        scheduledDate: hMin3,
        notifDetails: notifDetails,
      );
    }

    if (hMin1.isAfter(now)) {
      await _scheduleSafe(
        id: rencana.notifId1Hari,
        title: 'Besok Berwisata!',
        body:
            'Besok waktunya berwisata ke ${rencana.wisata.nama}! Jangan lupa persiapkan perjalananmu.',
        scheduledDate: hMin1,
        notifDetails: notifDetails,
      );
    }

    if (hariH.isAfter(now)) {
      await _scheduleSafe(
        id: rencana.notifIdHariH,
        title: 'Hari Ini Waktunya Berwisata!',
        body:
            'Hari ini jadwal kunjunganmu ke ${rencana.wisata.nama}. Selamat menikmati perjalanan!',
        scheduledDate: hariH,
        notifDetails: notifDetails,
      );
    }
  }

  /// Membatalkan seluruh notifikasi terkait rencana tertentu.
  Future<void> batalkanPengingat(RencanaWisata rencana) async {
    await init();
    await _plugin.cancel(rencana.notifId7Hari);
    await _plugin.cancel(rencana.notifId3Hari);
    await _plugin.cancel(rencana.notifId1Hari);
    await _plugin.cancel(rencana.notifIdHariH);
  }

  /// Mode pengujian UAS: menjadwalkan notifikasi 10 detik dari sekarang
  /// agar langsung terlihat di emulator tanpa tertunda Doze mode Android.
  Future<void> jadwalkanNotifikasiUjiCoba() async {
    await init();
    const int testNotifId = 999999;
    await _plugin.cancel(testNotifId);

    const androidDetails = AndroidNotificationDetails(
      'rencana_wisata_channel',
      'Pengingat Rencana Wisata',
      channelDescription:
          'Notifikasi pengingat H-7 dan H-1 sebelum tanggal kunjungan wisata.',
      importance: Importance.high,
      priority: Priority.high,
    );
    const notifDetails = NotificationDetails(android: androidDetails);

    // Jadwalkan via zonedSchedule (1 menit) + fallback timer 10 detik agar pasti muncul di emulator
    final jadwal = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 1));
    await _scheduleSafe(
      id: testNotifId,
      title: 'Pengingat Perjalanan.',
      body:
          'Persiapkan perjalananmu! Destinasi wisata yang sudah kamu rencanakan akan segera tiba.',
      scheduledDate: jadwal,
      notifDetails: notifDetails,
    );

    Future.delayed(const Duration(seconds: 10), () async {
      await _plugin.show(
        testNotifId,
        'Pengingat Perjalanan.',
        'Persiapkan perjalananmu! Destinasi wisata yang sudah kamu rencanakan akan segera tiba.',
        notifDetails,
      );
    });
  }

  Future<void> _scheduleSafe({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notifDetails,
  }) async {
    // Jika jadwal <= 10 menit dari sekarang, tambahkan timer in-process agar pasti muncul tepat detik di emulator
    final diff = scheduledDate.difference(tz.TZDateTime.now(tz.local));
    if (!diff.isNegative && diff.inMinutes <= 10) {
      Future.delayed(diff, () async {
        await _plugin.show(id, title, body, notifDetails);
      });
    }

    // Prioritaskan alarmClock agar kebal Doze mode dan muncul tepat di menit jadwal WIB
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notifDetails,
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return;
    } catch (_) {}

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notifDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // Fallback jika perangkat membatasi exact alarm
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notifDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}
