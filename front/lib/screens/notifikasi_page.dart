import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// import '../models/stok.dart';
import '../models/user.dart';
import '../services/notification_service.dart';
import '../services/stok_service.dart';
import 'detail_bahan_page.dart';

/// Menampilkan daftar notifikasi pengingat masa simpan bahan makanan milik pengguna.
class NotifikasiPage extends StatefulWidget {
  final User user;
  final String? filterTipe;
  final String? filterTanggal;

  /// Membuat halaman [NotifikasiPage] untuk [user] dengan opsional [filterTipe] dan [filterTanggal].
  const NotifikasiPage({
    super.key,
    required this.user,
    this.filterTipe,
    this.filterTanggal,
  });

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  final StokService _stokService = StokService();

  static const Color primaryBlueAccent = Color(0xFF83AEF0);
  static const Color warningAmber = Color(0xFFFFB74D);
  static const Color urgentRed = Color(0xFFF66478);

  bool _isLoading = true;
  List<NotifikasiItem> _items = [];
  Set<String> _openedNotifKeys = {};

  String get _openedNotifPrefKey =>
      'opened_notif_cards_${widget.user.idUser ?? 0}';

  String _getNotifKey(NotifikasiItem item) {
    final tgl =
        '${item.jadwalMuncul.year}-${item.jadwalMuncul.month.toString().padLeft(2, '0')}-${item.jadwalMuncul.day.toString().padLeft(2, '0')}';
    return '${item.stok.idStok ?? 0}_${item.tipe}_$tgl';
  }

  @override
  void initState() {
    super.initState();
    _loadNotifikasi();
  }

  Future<void> _loadNotifikasi() async {
    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final openedKeys =
        prefs.getStringList(_openedNotifPrefKey)?.toSet() ?? <String>{};

    final listStok = await _stokService.getStokByUser(widget.user.idUser ?? 0);

    await NotificationService.instance.syncNotifications(listStok);

    List<NotifikasiItem> allFeed = NotificationService.instance
        .buildNotificationFeed(listStok);

    if (widget.filterTipe != null && widget.filterTanggal != null) {
      final filtered = allFeed.where((item) {
        final itemDate =
            '${item.jadwalMuncul.year}-${item.jadwalMuncul.month.toString().padLeft(2, '0')}-${item.jadwalMuncul.day.toString().padLeft(2, '0')}';
        return item.tipe == widget.filterTipe &&
            itemDate == widget.filterTanggal;
      }).toList();

      if (filtered.isNotEmpty) {
        allFeed = filtered;
      }
    }

    if (mounted) {
      setState(() {
        _openedNotifKeys = openedKeys;
        _items = allFeed;
        _isLoading = false;
      });
    }
  }

  Future<void> _markItemAsOpened(NotifikasiItem item) async {
    final key = _getNotifKey(item);
    if (_openedNotifKeys.contains(key)) return;

    final updatedSet = {..._openedNotifKeys, key};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_openedNotifPrefKey, updatedSet.toList());

    if (mounted) {
      setState(() {
        _openedNotifKeys = updatedSet;
      });
    }
  }

  Future<void> _bukaDetailBahan(NotifikasiItem item) async {
    await _markItemAsOpened(item);
    if (!mounted) return;

    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailBahanPage(stok: item.stok)),
    );

    if (updated == true && mounted) {
      _loadNotifikasi();
    }
  }

  Color _badgeColor(String tipe) {
    switch (tipe) {
      case 'H0':
        return urgentRed;
      case 'H1':
        return warningAmber;
      default:
        return primaryBlueAccent;
    }
  }

  IconData _badgeIcon(String tipe) {
    switch (tipe) {
      case 'H0':
        return Icons.error_outline_rounded;
      case 'H1':
        return Icons.warning_amber_rounded;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  String _formatDurasi(DateTime jadwal) {
    final now = DateTime.now();
    final diff = now.difference(jadwal);

    if (diff.isNegative) {
      return 'Hari ini';
    }
    if (diff.inMinutes < 1) {
      return 'Baru saja';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} jam lalu';
    }
    if (diff.inDays == 1) {
      return 'Kemarin';
    }
    return '${diff.inDays} hari lalu';
  }

  String _formatTanggal(String rawDate) {
    if (rawDate.isEmpty) return '-';
    try {
      final dateOnly = rawDate.split('T').first.split(' ').first;
      final parts = dateOnly.split('-');
      if (parts.length == 3) {
        return '${parts[2]}/${parts[1]}/${parts[0]}';
      }
      return rawDate;
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F7F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off_outlined,
                          size: 56,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Belum ada notifikasi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1E1E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pengingat stok bahan akan muncul di sini',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final color = _badgeColor(item.tipe);
                      final isUnread = !_openedNotifKeys.contains(
                        _getNotifKey(item),
                      );

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: color.withOpacity(0.35),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: InkWell(
                              onTap: () => _bukaDetailBahan(item),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: color.withOpacity(0.16),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _badgeIcon(item.tipe),
                                        color: Color.lerp(
                                          color,
                                          Colors.black,
                                          0.25,
                                        ),
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.judul,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF1E1E1E),
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: primaryBlueAccent
                                                      .withOpacity(0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  item.stok.namaBahan,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            item.pesan,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: Colors.grey.shade700,
                                              height: 1.35,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${_formatDurasi(item.jadwalMuncul)} • Rusak: ${_formatTanggal(item.stok.tanggalPembusukan)}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey.shade500,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const Text(
                                                'Lihat bahan →',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF4A7FD1),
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
                            ),
                          ),
                          if (isUnread)
                            Positioned(
                              top: -3,
                              right: -3,
                              child: Container(
                                width: 11,
                                height: 11,
                                decoration: BoxDecoration(
                                  color: urgentRed,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFF6F7F9),
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              child: Text(
                'Notifikasi akan terhapus dalam 14 hari',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
