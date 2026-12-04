import 'dart:io';

import 'package:flutter/material.dart';

import '../models/stok.dart';
import '../models/user.dart';
import '../services/stok_image_service.dart';
import '../services/stok_service.dart';
import 'daftar_bahan_page.dart';
import 'statistik_page.dart';

class RiwayatPage extends StatefulWidget {
  final User user;

  const RiwayatPage({super.key, required this.user});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final StokService _stokService = StokService();
  final TextEditingController _searchController = TextEditingController();

  List<Stok> listRiwayat = [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _isSidebarOpen = false;

  // State Filter
  String _selectedStatus = 'Semua'; // 'Semua', 'Selesai', 'Terabaikan'
  String _selectedKategori =
      'Semua'; // 'Semua', 'Sayuran', 'Daging', 'Buah', 'Bumbu'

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
    return (color: const Color(0xFF83AEF0), icon: Icons.kitchen_rounded);
  }

  List<Stok> get _filteredRiwayat {
    return listRiwayat.where((item) {
      bool matchSearch = true;
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        final nama = item.namaBahan.toLowerCase();
        final kategori = (item.namaKategori ?? '').toLowerCase();
        final deskripsi = item.deskripsi.toLowerCase();
        matchSearch =
            nama.contains(q) || kategori.contains(q) || deskripsi.contains(q);
      }

      bool matchStatus = true;
      if (_selectedStatus == 'Selesai') {
        matchStatus = item.statusStok.toUpperCase() == 'SELESAI';
      } else if (_selectedStatus == 'Terabaikan') {
        matchStatus = item.statusStok.toUpperCase() == 'TERABAIKAN';
      }

      bool matchKategori = true;
      if (_selectedKategori != 'Semua') {
        final kategoriItem = (item.namaKategori ?? '').toLowerCase();
        matchKategori = kategoriItem == _selectedKategori.toLowerCase();
      }

      return matchSearch && matchStatus && matchKategori;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRiwayat() async {
    setState(() => _isLoading = true);
    await StokImageService.instance.initCache();
    final data = await _stokService.getRiwayatByUser(widget.user.idUser ?? 0);

    if (mounted) {
      setState(() {
        listRiwayat = data;
        _isLoading = false;
      });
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

  void _bukaModalFilter() {
    String tempStatus = _selectedStatus;
    String tempKategori = _selectedKategori;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Riwayat',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            tempStatus = 'Semua';
                            tempKategori = 'Semua';
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Status Pengelolaan',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Semua', 'Selesai', 'Terabaikan'].map((status) {
                      final selected = tempStatus == status;
                      return ChoiceChip(
                        label: Text(status),
                        selected: selected,
                        selectedColor: const Color(0xFFF66478)
                            .withOpacity(0.30),
                        onSelected: (_) {
                          setModalState(() => tempStatus = status);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Kategori Bahan',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Semua', 'Sayuran', 'Daging', 'Buah', 'Bumbu']
                        .map((kat) {
                          final selected = tempKategori == kat;
                          return ChoiceChip(
                            label: Text(kat),
                            selected: selected,
                            selectedColor: const Color(0xFFF66478)
                                .withOpacity(0.30),
                            onSelected: (_) {
                              setModalState(() => tempKategori = kat);
                            },
                          );
                        })
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _selectedStatus = tempStatus;
                          _selectedKategori = tempKategori;
                        });
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E1E1E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Terapkan Filter',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double sidebarWidth = screenWidth * 0.65;
    final displayedRiwayat = _filteredRiwayat;
    final bool isFilterActive =
        _selectedStatus != 'Semua' || _selectedKategori != 'Semua';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Sidebar Menu Interaktif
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
                      isActive: false,
                      activeAccentColor: const Color(0xFF83AEF0),
                      onTap: () {
                        setState(() => _isSidebarOpen = false);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DaftarBahanPage(user: widget.user),
                          ),
                        );
                      },
                    ),
                    _buildSidebarItem(
                      icon: Icons.history,
                      title: 'Riwayat',
                      isActive: true,
                      activeAccentColor: const Color(0xFFF66478),
                      onTap: () => setState(() => _isSidebarOpen = false),
                    ),
                    _buildSidebarItem(
                      icon: Icons.bar_chart,
                      title: 'Statistik pengelolaan',
                      isActive: false,
                      activeAccentColor: const Color(0xFFBA68C8),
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

          // Main Content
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
                                const Color(0xFFF66478).withOpacity(0.35),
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
                                            color: const Color(0xFFF66478),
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
                                                      hintText:
                                                          'Cari riwayat...',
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

                              if (!_isLoading && listRiwayat.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0,
                                    vertical: 8.0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (isFilterActive)
                                        Expanded(
                                          child: Text(
                                            'Filter: $_selectedStatus • $_selectedKategori',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        )
                                      else
                                        const SizedBox.shrink(),
                                      GestureDetector(
                                        onTap: _bukaModalFilter,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isFilterActive
                                                ? const Color(0xFFF66478)
                                                : Colors.black,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.tune,
                                                color: Colors.white,
                                                size: 16,
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'Filter',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 13,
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
                                    : listRiwayat.isEmpty
                                    ? _buildTampilanKosong()
                                    : displayedRiwayat.isEmpty
                                    ? _buildFilterTidakDitemukan()
                                    : _buildDaftarRiwayat(displayedRiwayat),
                              ),

                              if (!_isLoading && listRiwayat.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24.0,
                                    8.0,
                                    24.0,
                                    16.0,
                                  ),
                                  child: Text(
                                    'Daftar riwayat akan terhapus dalam 30 hari',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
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
            'Riwayat masih kosong',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Bahan yang selesai atau terabaikan akan muncul di sini',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTidakDitemukan() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.filter_list_off, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          const Text(
            'Tidak ada riwayat yang cocok',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () {
              setState(() {
                _searchController.clear();
                _searchQuery = '';
                _selectedStatus = 'Semua';
                _selectedKategori = 'Semua';
              });
            },
            child: const Text('Reset Pencarian & Filter'),
          ),
        ],
      ),
    );
  }

  Widget _buildDaftarRiwayat(List<Stok> items) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final bool isSelesai = item.statusStok.toUpperCase() == 'SELESAI';
        final visual = _getKategoriVisual(item);
        final imagePath = StokImageService.instance.getImagePathSync(
          item.idStok,
        );
        final Color statusBorderColor = isSelesai
            ? const Color(0xFF66BB6A)
            : const Color(0xFFF66478);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: statusBorderColor.withOpacity(0.35),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tampilkan foto jika ada, atau ikon kategori berwarna pastel jika tidak ada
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
                        child: Image.file(File(imagePath), fit: BoxFit.cover),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            color: isSelesai
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isSelesai ? 'Selesai' : 'Terabaikan',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: isSelesai
                                  ? Colors.green.shade900
                                  : Colors.red.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: visual.color.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.namaKategori ?? 'Kategori #${item.idKategori}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Color.lerp(visual.color, Colors.black, 0.35),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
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
                        Text(
                          'Masuk: ${_formatTanggal(item.tanggalMasuk)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '•',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
                        Text(
                          'Rusak: ${_formatTanggal(item.tanggalPembusukan)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
