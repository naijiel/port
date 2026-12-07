import 'dart:io';

import 'package:flutter/material.dart';

import '../models/stok.dart';
import '../models/user.dart';
import '../services/notification_service.dart';
import '../services/stok_image_service.dart';
import '../services/stok_service.dart';
import 'detail_bahan_page.dart';
import 'riwayat_page.dart';
import 'statistik_page.dart';
import 'tambah_bahan_modal.dart';

class DaftarBahanPage extends StatefulWidget {
  final User user;
  final Stok? initialStok;

  const DaftarBahanPage({super.key, required this.user, this.initialStok});

  @override
  State<DaftarBahanPage> createState() => _DaftarBahanPageState();
}

class _DaftarBahanPageState extends State<DaftarBahanPage> {
  final StokService _stokService = StokService();
  final TextEditingController _searchController = TextEditingController();

  static const Color primaryBlueAccent = Color(0xFF83AEF0);
  static const Color primaryRedAccent = Color(0xFFF66478);
  static const Color primaryPurpleAccent = Color(0xFFBA68C8);

  List<Stok> listStok = [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _isSidebarOpen = false;
  bool _hasOpenedInitialStok = false;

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

  // Menentukan warna & ikon vektor berdasarkan kategori bahan
  ({Color color, IconData icon}) _getKategoriVisual(Stok item) {
    final kat = (item.namaKategori ?? '').toLowerCase();
    if (kat.contains('sayur')) {
      return (color: const Color(0xFF66BB6A), icon: Icons.eco_rounded);
    } else if (kat.contains('buah')) {
      return (color: const Color(0xFFFF8A65), icon: Icons.spa_rounded);
    } else if (kat.contains('daging') ||
        kat.contains('ikan') ||
        kat.contains('lauk')) {
      return (color: const Color(0xFFF66478), icon: Icons.set_meal_rounded);
    } else if (kat.contains('bumbu') || kat.contains('rempah')) {
      return (
        color: const Color(0xFFFFB74D),
        icon: Icons.local_florist_rounded,
      );
    }
    return (color: primaryBlueAccent, icon: Icons.kitchen_rounded);
  }

  // Mengecek apakah bahan sudah masuk masa kritis (H-1 atau Hari-H)
  bool _isKritis(String rawDate) {
    if (rawDate.isEmpty) return false;
    try {
      final clean = rawDate.split('T').first.split(' ').first;
      final parts = clean.split('-');
      if (parts.length == 3) {
        final tglBusuk = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        return tglBusuk.difference(today).inDays <= 1;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // Getter untuk menyaring listStok secara real-time berdasarkan kata kunci
  List<Stok> get _filteredStok {
    if (_searchQuery.trim().isEmpty) return listStok;
    final query = _searchQuery.toLowerCase().trim();

    return listStok.where((item) {
      final nama = item.namaBahan.toLowerCase();
      final kategori = (item.namaKategori ?? '').toLowerCase();
      final deskripsi = item.deskripsi.toLowerCase();

      return nama.contains(query) ||
          kategori.contains(query) ||
          deskripsi.contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadStok();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStok() async {
    setState(() => _isLoading = true);

    await StokImageService.instance.initCache();
    final data = await _stokService.getStokByUser(widget.user.idUser ?? 0);
    await NotificationService.instance.syncNotifications(data);

    if (mounted) {
      setState(() {
        listStok = data;
        _isLoading = false;
      });

      // Jika masuk dari notifikasi tunggal, buka DetailBahanPage via await Navigator.push
      // agar sinyal hasil edit (updated == true) langsung memicu reload daftar ini
      if (!_hasOpenedInitialStok && widget.initialStok != null) {
        _hasOpenedInitialStok = true;
        final target = data.cast<Stok?>().firstWhere(
          (s) => s?.idStok == widget.initialStok!.idStok,
          orElse: () => widget.initialStok,
        );

        if (target != null) {
          final updated = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailBahanPage(stok: target),
            ),
          );

          if (updated == true && mounted) {
            _loadStok();
          }
        }
      }
    }
  }

  Future<void> _simpanStok(Stok stok, File? imageFile) async {
    final newId = await _stokService.createStok(stok);

    if (!mounted) return;

    if (newId != null) {
      if (imageFile != null && newId > 0) {
        await StokImageService.instance.saveImageForStok(newId, imageFile);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok berhasil disimpan ke database!')),
      );
      _loadStok();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan stok ke server')),
      );
    }
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String title,
    required bool isActive,
    required Color activeAccentColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: Material(
        color: isActive
            ? activeAccentColor.withOpacity(0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          hoverColor: Colors.black.withOpacity(0.05),
          splashColor: activeAccentColor.withOpacity(0.20),
          highlightColor: activeAccentColor.withOpacity(0.10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: isActive
                  ? Border.all(
                      color: activeAccentColor.withOpacity(0.55),
                      width: 1.2,
                    )
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isActive ? Colors.black : Colors.grey.shade600,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive ? Colors.black : Colors.grey.shade700,
                    ),
                  ),
                ),
                if (isActive)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: activeAccentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double sidebarWidth = screenWidth * 0.65;
    final displayedStok = _filteredStok;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            left: _isSidebarOpen ? 0 : -sidebarWidth,
            width: sidebarWidth,
            top: 0,
            bottom: 0,
            child: Container(
              color: Colors.white,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: GestureDetector(
                        onTap: () =>
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst),
                        child: const Text(
                          'SisaIn',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSidebarItem(
                      icon: Icons.format_list_bulleted,
                      title: 'Daftar bahan',
                      isActive: true,
                      activeAccentColor: primaryBlueAccent,
                      onTap: () => setState(() => _isSidebarOpen = false),
                    ),
                    _buildSidebarItem(
                      icon: Icons.history,
                      title: 'Riwayat',
                      isActive: false,
                      activeAccentColor: primaryRedAccent,
                      onTap: () {
                        setState(() => _isSidebarOpen = false);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RiwayatPage(user: widget.user),
                          ),
                        );
                      },
                    ),
                    _buildSidebarItem(
                      icon: Icons.bar_chart,
                      title: 'Statistik pengelolaan',
                      isActive: false,
                      activeAccentColor: primaryPurpleAccent,
                      onTap: () {
                        setState(() => _isSidebarOpen = false);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                StatistikPage(user: widget.user),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            left: _isSidebarOpen ? sidebarWidth : 0,
            right: _isSidebarOpen ? -sidebarWidth : 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: _isSidebarOpen
                  ? () => setState(() => _isSidebarOpen = false)
                  : null,
              child: AbsorbPointer(
                absorbing: _isSidebarOpen,
                child: Material(
                  elevation: _isSidebarOpen ? 8 : 0,
                  color: const Color(0xFFF6F7F9),
                  child: Scaffold(
                    backgroundColor: const Color(0xFFF6F7F9),
                    body: Stack(
                      children: [
                        Container(
                          height: 180,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                primaryBlueAccent.withOpacity(0.35),
                                const Color(0xFFF6F7F9),
                              ],
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                  vertical: 12.0,
                                ),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.menu,
                                        size: 28,
                                        color: Colors.black,
                                      ),
                                      onPressed: () {
                                        setState(
                                          () =>
                                              _isSidebarOpen = !_isSidebarOpen,
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Container(
                                        height: 44,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.95),
                                          borderRadius: BorderRadius.circular(
                                            24,
                                          ),
                                          border: Border.all(
                                            color: primaryBlueAccent,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.search,
                                              color: Colors.black87,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: TextField(
                                                controller: _searchController,
                                                onChanged: (value) {
                                                  setState(() {
                                                    _searchQuery = value;
                                                  });
                                                },
                                                decoration:
                                                    const InputDecoration(
                                                      hintText: 'Cari...',
                                                      hintStyle: TextStyle(
                                                        color: Colors.black38,
                                                      ),
                                                      border: InputBorder.none,
                                                      isDense: true,
                                                      contentPadding:
                                                          EdgeInsets.zero,
                                                    ),
                                              ),
                                            ),
                                            if (_searchQuery.isNotEmpty)
                                              GestureDetector(
                                                onTap: () {
                                                  _searchController.clear();
                                                  setState(
                                                    () => _searchQuery = '',
                                                  );
                                                },
                                                child: const Icon(
                                                  Icons.close,
                                                  size: 18,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: _isLoading
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : listStok.isEmpty
                                    ? _buildTampilanKosong()
                                    : displayedStok.isEmpty
                                    ? _buildPencarianTidakDitemukan()
                                    : _buildTampilanDaftarAda(displayedStok),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    floatingActionButton: FloatingActionButton.extended(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TambahBahanPage(
                              idUser: widget.user.idUser ?? 0,
                            ),
                          ),
                        );

                        if (result is Map<String, dynamic> &&
                            result['stok'] is Stok) {
                          await _simpanStok(
                            result['stok'] as Stok,
                            result['imageFile'] as File?,
                          );
                        }
                      },
                      backgroundColor: const Color(0xFF6B9CE4),
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(
                        'Tambah Daftar',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTampilanKosong() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Daftar kosong',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Buat untuk menampilkan daftar',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildPencarianTidakDitemukan() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          const Text(
            'Bahan tidak ditemukan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba kata kunci nama, kategori, atau deskripsi lain',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildTampilanDaftarAda(List<Stok> items) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 88),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final visual = _getKategoriVisual(item);
        final kritis = _isKritis(item.tanggalPembusukan);
        final imagePath = StokImageService.instance.getImagePathSync(
          item.idStok,
        );

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: visual.color.withOpacity(0.32),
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
            onTap: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailBahanPage(stok: item),
                ),
              );

              if (updated == true) {
                _loadStok();
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: visual.color.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(
                              File(imagePath),
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(
                            visual.icon,
                            color: Color.lerp(visual.color, Colors.black, 0.25),
                            size: 24,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.namaBahan,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Color(0xFF1E1E1E),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: visual.color.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.namaKategori ??
                                    'Kategori #${item.idKategori}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color.lerp(
                                    visual.color,
                                    Colors.black,
                                    0.35,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.deskripsi.isNotEmpty
                              ? item.deskripsi
                              : 'Tidak ada deskripsi',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade700,
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Masuk: ${_formatTanggal(item.tanggalMasuk)}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.grey.shade500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                '•',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                'Rusak: ${_formatTanggal(item.tanggalPembusukan)}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: kritis
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                  color: kritis
                                      ? primaryRedAccent
                                      : Colors.grey.shade600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    color: Colors.white,
                    surfaceTintColor: Colors.white,
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_vert,
                      color: Colors.grey.shade500,
                      size: 20,
                    ),
                    onSelected: (value) async {
                      if (value == 'hapus') {
                        final konfirmasi = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Hapus Bahan?'),
                            content: Text(
                              'Tandai "${item.namaBahan}" sudah dikelola dan pindahkan ke riwayat?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text(
                                  'Hapus',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (konfirmasi == true && item.idStok != null) {
                          final sukses = await _stokService.hapusStok(
                            item.idStok!,
                          );
                          if (sukses && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Bahan berhasil dipindahkan ke riwayat',
                                ),
                              ),
                            );
                            _loadStok();
                          }
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'hapus',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text('Hapus', style: TextStyle(color: Colors.red)),
                          ],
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
    );
  }
}
