import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/stok.dart';
import '../models/user.dart';
import '../screens/daftar_bahan_page.dart';
import '../screens/notifikasi_page.dart';
import 'session_service.dart';
import 'stok_service.dart';

/// Merepresentasikan satu item pengingat masa simpan bahan makanan.
class NotifikasiItem {
  final String id;

  /// Kategori pengingat (`H3`, `H1`, atau `H0`).
  final String tipe;
  final String judul;
  final String pesan;
  final DateTime jadwalMuncul;
  final Stok stok;

  /// Membuat instance [NotifikasiItem] dengan detail jadwal dan data [stok] terkait.
  NotifikasiItem({
    required this.id,
    required this.tipe,
    required this.judul,
    required this.pesan,
    required this.jadwalMuncul,
    required this.stok,
  });
}

/// Mengelola penjadwalan, sinkronisasi, dan navigasi notifikasi lokal stok bahan.
class NotificationService {
  NotificationService._();

  /// Instance singleton dari [NotificationService].
  static final NotificationService instance = NotificationService._();

  /// Kunci navigator global untuk melakukan perpindahan halaman saat notifikasi ditekan.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  String? _pendingLaunchPayload;

  static const int _notifHour = 22;
  static const int _notifMinute = 21;

  /// Menginisialisasi zona waktu, pengaturan plugin notifikasi lokal, serta izin perangkat.
  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {}

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          handleNotificationTap(response.payload!);
        }
      },
    );

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true &&
        launchDetails?.notificationResponse?.payload != null) {
      _pendingLaunchPayload = launchDetails!.notificationResponse!.payload;
    }

    _isInitialized = true;
  }

  /// Memproses payload notifikasi yang tertunda apabila aplikasi dibuka dari notifikasi.
  Future<void> processPendingLaunchPayload() async {
    if (_pendingLaunchPayload != null) {
      final payload = _pendingLaunchPayload!;
      _pendingLaunchPayload = null;
      await handleNotificationTap(payload);
    }
  }

  /// Menyinkronkan ulang seluruh jadwal notifikasi berdasarkan daftar [listStok] aktif.
  Future<void> syncNotifications(List<Stok> listStok) async {
    await init();
    await _plugin.cancelAll();

    final now = DateTime.now();
    final Map<String, List<NotifikasiItem>> groupedEvents = {};

    for (final stok in listStok) {
      if (stok.idStok == null) continue;
      if (stok.statusStok.toLowerCase() != 'aktif' &&
          stok.statusStok.isNotEmpty) {
        continue;
      }

      final tglBusuk = _parseDateOnly(stok.tanggalPembusukan);
      if (tglBusuk == null) continue;

      if (stok.notifikasi3HariSebelum) {
        final jadwalH3 = DateTime(
          tglBusuk.year,
          tglBusuk.month,
          tglBusuk.day - 3,
          _notifHour,
          _notifMinute,
        );
        if (jadwalH3.isAfter(now)) {
          final key = 'H3_${_dateKey(jadwalH3)}';
          groupedEvents
              .putIfAbsent(key, () => [])
              .add(
                NotifikasiItem(
                  id: 'H3_${stok.idStok}',
                  tipe: 'H3',
                  judul: 'Pengingat 3 hari',
                  pesan: 'stok bahan anda akan rusak dalam 3 hari, kelola stok bahan anda segera!',
                  jadwalMuncul: jadwalH3,
                  stok: stok,
                ),
              );
        }
      }

      if (stok.notifikasi1HariSebelum) {
        final jadwalH1 = DateTime(
          tglBusuk.year,
          tglBusuk.month,
          tglBusuk.day - 1,
          _notifHour,
          _notifMinute,
        );
        if (jadwalH1.isAfter(now)) {
          final key = 'H1_${_dateKey(jadwalH1)}';
          groupedEvents
              .putIfAbsent(key, () => [])
              .add(
                NotifikasiItem(
                  id: 'H1_${stok.idStok}',
                  tipe: 'H1',
                  judul: '1 hari tersisa!',
                  pesan: 'pastikan anda mengelola stok anda sekarang!',
                  jadwalMuncul: jadwalH1,
                  stok: stok,
                ),
              );
        }
      }

      if (stok.notifikasiHariPembusukan) {
        final jadwalH0 = DateTime(
          tglBusuk.year,
          tglBusuk.month,
          tglBusuk.day,
          _notifHour,
          _notifMinute,
        );
        if (jadwalH0.isAfter(now)) {
          final key = 'H0_${_dateKey(jadwalH0)}';
          groupedEvents
              .putIfAbsent(key, () => [])
              .add(
                NotifikasiItem(
                  id: 'H0_${stok.idStok}',
                  tipe: 'H0',
                  judul: 'sudah jatuh tempo!',
                  pesan: 'kelola sekarang atau dialihkan nanti',
                  jadwalMuncul: jadwalH0,
                  stok: stok,
                ),
              );
        }
      }
    }

    int notifIdCounter = 1000;
    for (final entry in groupedEvents.entries) {
      final items = entry.value;
      if (items.isEmpty) continue;

      final first = items.first;
      final bool isGrouped = items.length > 1;

      final String title = isGrouped
          ? '(${items.length}) ${first.judul}'
          : first.judul;
      final String body = first.pesan;

      final String payload = jsonEncode({
        'mode': isGrouped ? 'group' : 'single',
        'id_stok': first.stok.idStok,
        'tipe': first.tipe,
        'tanggal': _dateKey(first.jadwalMuncul),
      });

      final scheduledTZ = tz.TZDateTime.from(first.jadwalMuncul, tz.local);

      const androidDetails = AndroidNotificationDetails(
        'sisain_expiry_channel',
        'Pengingat Stok Bahan',
        channelDescription: 'Notifikasi pengingat masa simpan bahan makanan',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );

      await _plugin.zonedSchedule(
        notifIdCounter++,
        title,
        body,
        scheduledTZ,
        const NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    }
  }

  /// Menghasilkan daftar item notifikasi aktif maksimal 14 hari terakhir untuk [NotifikasiPage].
  List<NotifikasiItem> buildNotificationFeed(List<Stok> listStok) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final List<NotifikasiItem> feed = [];

    for (final stok in listStok) {
      if (stok.idStok == null) continue;
      if (stok.statusStok.toLowerCase() != 'aktif' &&
          stok.statusStok.isNotEmpty) {
        continue;
      }

      final tglBusuk = _parseDateOnly(stok.tanggalPembusukan);
      if (tglBusuk == null) continue;

      final diffDays = tglBusuk.difference(today).inDays;
      NotifikasiItem? candidate;

      if (stok.notifikasiHariPembusukan && diffDays <= 0) {
        candidate = NotifikasiItem(
          id: 'H0_${stok.idStok}',
          tipe: 'H0',
          judul: 'sudah jatuh tempo!',
          pesan: 'kelola sekarang atau dialihkan nanti',
          jadwalMuncul: DateTime(
            tglBusuk.year,
            tglBusuk.month,
            tglBusuk.day,
            _notifHour,
            _notifMinute,
          ),
          stok: stok,
        );
      } else if (stok.notifikasi1HariSebelum &&
          diffDays <= 1 &&
          diffDays >= 0) {
        final d = tglBusuk.subtract(const Duration(days: 1));
        candidate = NotifikasiItem(
          id: 'H1_${stok.idStok}',
          tipe: 'H1',
          judul: '1 hari tersisa!',
          pesan: 'pastikan anda mengelola stok anda sekarang!',
          jadwalMuncul: DateTime(
            d.year,
            d.month,
            d.day,
            _notifHour,
            _notifMinute,
          ),
          stok: stok,
        );
      } else if (stok.notifikasi3HariSebelum && diffDays <= 3 && diffDays > 1) {
        final d = tglBusuk.subtract(const Duration(days: 3));
        candidate = NotifikasiItem(
          id: 'H3_${stok.idStok}',
          tipe: 'H3',
          judul: 'Pengingat 3 hari',
          pesan: 'stok bahan anda akan rusak dalam 3 hari, kelola stok bahan anda segera!',
          jadwalMuncul: DateTime(
            d.year,
            d.month,
            d.day,
            _notifHour,
            _notifMinute,
          ),
          stok: stok,
        );
      }

      if (candidate != null) {
        final ageDays = now.difference(candidate.jadwalMuncul).inDays;
        if (ageDays <= 14) {
          feed.add(candidate);
        }
      }
    }

    feed.sort((a, b) => b.jadwalMuncul.compareTo(a.jadwalMuncul));
    return feed;
  }

  /// Menangani navigasi layar saat pengguna menekan notifikasi menggunakan [rawPayload].
  Future<void> handleNotificationTap(String rawPayload) async {
    final User? user = await SessionService.getUser();
    if (user == null || user.idUser == null) return;

    final nav = navigatorKey.currentState;
    if (nav == null) return;

    Map<String, dynamic> data;
    try {
      data = jsonDecode(rawPayload) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final mode = data['mode'] as String?;
    final listStok = await StokService().getStokByUser(user.idUser!);

    if (mode == 'single') {
      final int? targetId = data['id_stok'] as int?;
      final stokTarget = listStok.cast<Stok?>().firstWhere(
        (s) => s?.idStok == targetId,
        orElse: () => null,
      );

      nav.push(
        MaterialPageRoute(
          builder: (_) => DaftarBahanPage(user: user, initialStok: stokTarget),
        ),
      );
    } else if (mode == 'group') {
      final String? filterTipe = data['tipe'] as String?;
      final String? filterTanggal = data['tanggal'] as String?;

      nav.push(
        MaterialPageRoute(
          builder: (_) => NotifikasiPage(
            user: user,
            filterTipe: filterTipe,
            filterTanggal: filterTanggal,
          ),
        ),
      );
    }
  }

  DateTime? _parseDateOnly(String raw) {
    if (raw.isEmpty) return null;
    try {
      final clean = raw.split('T').first.split(' ').first;
      final parts = clean.split('-');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
      }
      final parsed = DateTime.parse(raw);
      return DateTime(parsed.year, parsed.month, parsed.day);
    } catch (_) {
      return null;
    }
  }

  String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
