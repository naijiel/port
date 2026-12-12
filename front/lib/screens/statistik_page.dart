import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/stok_service.dart';
import 'daftar_bahan_page.dart';
import 'riwayat_page.dart';

/// Menampilkan halaman statistik dan grafik efisiensi pengelolaan bahan makanan.
class StatistikPage extends StatefulWidget {
  final User user;

  /// Membuat halaman [StatistikPage] untuk menampilkan ringkasan statistik milik [user].
  const StatistikPage({super.key, required this.user});

  @override
  State<StatistikPage> createState() => _StatistikPageState();
}

class _StatistikPageState extends State<StatistikPage> {
  final StokService _stokService = StokService();

  bool _isLoading = true;
  bool _isSidebarOpen = false;

  int _totalTerinput = 0;
  int _totalSelesai = 0;
  int _totalTerabaikan = 0;
  double _rataRataDurasi = 0.0;

  Map<String, List<dynamic>> _grafikKategori = {
    'Sayuran': [],
    'Daging': [],
    'Buah': [],
    'Bumbu': [],
  };

  static const Map<String, Color> _kategoriColors = {
    'Sayuran': Color(0xFF4CAF50),
    'Daging': Color(0xFFE57373),
    'Buah': Color(0xFFFFB74D),
    'Bumbu': Color(0xFF64B5F6),
  };

  @override
  void initState() {
    super.initState();
    _loadStatistik();
  }

  Future<void> _loadStatistik() async {
    setState(() => _isLoading = true);
    final data = await _stokService.getStatistikByUser(widget.user.idUser ?? 0);

    if (mounted) {
      setState(() {
        if (data != null) {
          _totalTerinput = (data['total_terinput'] ?? 0) as int;
          _totalSelesai = (data['total_selesai'] ?? 0) as int;
          _totalTerabaikan = (data['total_terabaikan'] ?? 0) as int;
          _rataRataDurasi = ((data['rata_rata_durasi'] ?? 0) as num).toDouble();

          final rawGrafik =
              (data['grafik_kategori'] as Map<String, dynamic>?) ?? {};
          _grafikKategori = {
            'Sayuran': List<dynamic>.from(rawGrafik['Sayuran'] ?? []),
            'Daging': List<dynamic>.from(rawGrafik['Daging'] ?? []),
            'Buah': List<dynamic>.from(rawGrafik['Buah'] ?? []),
            'Bumbu': List<dynamic>.from(rawGrafik['Bumbu'] ?? []),
          };
        }
        _isLoading = false;
      });
    }
  }

  String _formatPersen(int bagian, int total) {
    if (total <= 0) return '0%';
    final persen = (bagian / total) * 100;
    return '${persen.toStringAsFixed(1)}%';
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
                      isActive: false,
                      activeAccentColor: const Color(0xFFF66478),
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
                      isActive: true,
                      activeAccentColor: const Color(0xFFBA68C8),
                      onTap: () => setState(() => _isSidebarOpen = false),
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
                  color: const Color(0xFFF8F8F8),
                  child: Scaffold(
                    backgroundColor: const Color(0xFFF8F8F8),
                    body: Stack(
                      children: [
                        Container(
                          height: 180,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFFBA68C8).withOpacity(0.35),
                                const Color(0xFFF8F8F8),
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
                                    const Expanded(
                                      child: Text(
                                        'Statistik Pengelolaan',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 48),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: _isLoading
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : RefreshIndicator(
                                        onRefresh: _loadStatistik,
                                        child: SingleChildScrollView(
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 24.0,
                                            vertical: 8.0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              _buildGrafikCard(),
                                              const SizedBox(height: 16),
                                              _buildRingkasanCard(
                                                title: 'Bahan Selesai',
                                                subtitle: 'Berhasil dikelola sebelum rusak',
                                                jumlah: _totalSelesai,
                                                persentase: _formatPersen(
                                                  _totalSelesai,
                                                  _totalTerinput,
                                                ),
                                                accentColor: const Color(
                                                  0xFF4CAF50,
                                                ),
                                                icon:
                                                    Icons.check_circle_outline,
                                              ),
                                              const SizedBox(height: 12),
                                              _buildRingkasanCard(
                                                title: 'Bahan Terabaikan',
                                                subtitle: 'Melewati batas H+1 hari rusak',
                                                jumlah: _totalTerabaikan,
                                                persentase: _formatPersen(
                                                  _totalTerabaikan,
                                                  _totalTerinput,
                                                ),
                                                accentColor: const Color(
                                                  0xFFE57373,
                                                ),
                                                icon:
                                                    Icons.warning_amber_rounded,
                                              ),
                                              const SizedBox(height: 12),
                                              _buildRingkasanCard(
                                                title: 'Total Data Terinput',
                                                subtitle: 'Rasio bahan yang sudah diproses',
                                                jumlah: _totalTerinput,
                                                persentase: _formatPersen(
                                                  _totalSelesai +
                                                      _totalTerabaikan,
                                                  _totalTerinput,
                                                ),
                                                accentColor: const Color(
                                                  0xFFBA68C8,
                                                ),
                                                icon:
                                                    Icons.inventory_2_outlined,
                                              ),
                                              const SizedBox(height: 24),
                                            ],
                                          ),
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

  Widget _buildGrafikCard() {
    final bool adaDataGrafik = _grafikKategori.values.any(
      (list) => list.isNotEmpty,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Margin Kesegaran Bulanan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Sumbu Y: Sisa Hari Aman • Sumbu X: Urutan Selesai',
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFBA68C8).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      '${_rataRataDurasi.toStringAsFixed(1)} hr',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF7B1FA2),
                      ),
                    ),
                    const Text(
                      'Rata-rata Sisa',
                      style: TextStyle(fontSize: 9, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 190,
            width: double.infinity,
            child: adaDataGrafik
                ? CustomPaint(
                    painter: _KategoriLineChartPainter(
                      data: _grafikKategori,
                      colors: _kategoriColors,
                    ),
                  )
                : Center(
                    child: Text(
                      'Belum ada bahan selesai di bulan ini\nuntuk ditampilkan di grafik',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: _kategoriColors.entries.map((entry) {
              final count = _grafikKategori[entry.key]?.length ?? 0;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: entry.value,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${entry.key} ($count)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRingkasanCard({
    required String title,
    required String subtitle,
    required int jumlah,
    required String persentase,
    required Color accentColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accentColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$jumlah',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  persentase,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KategoriLineChartPainter extends CustomPainter {
  final Map<String, List<dynamic>> data;
  final Map<String, Color> colors;

  _KategoriLineChartPainter({required this.data, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    const double leftPad = 32;
    const double bottomPad = 22;
    const double topPad = 10;
    const double rightPad = 12;

    final double chartWidth = size.width - leftPad - rightPad;
    final double chartHeight = size.height - topPad - bottomPad;

    int maxX = 1;
    double rawMaxY = 4.0;

    data.forEach((_, list) {
      if (list.length > maxX) maxX = list.length;
      for (final point in list) {
        final sisaHari = ((point['durasi'] ?? 0) as num).toDouble();
        if (sisaHari > rawMaxY) rawMaxY = sisaHari;
      }
    });

    final double maxY = math.max(4.0, (rawMaxY / 4).ceil() * 4.0);

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1.2;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    const int ySteps = 4;
    for (int i = 0; i <= ySteps; i++) {
      final double yVal = (maxY / ySteps) * i;
      final double yPos = topPad + chartHeight - (i / ySteps) * chartHeight;

      canvas.drawLine(
        Offset(leftPad, yPos),
        Offset(leftPad + chartWidth, yPos),
        gridPaint,
      );

      textPainter.text = TextSpan(
        text: '${yVal.round()}h',
        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(leftPad - textPainter.width - 6, yPos - textPainter.height / 2),
      );
    }

    canvas.drawLine(
      Offset(leftPad, topPad),
      Offset(leftPad, topPad + chartHeight),
      axisPaint,
    );
    canvas.drawLine(
      Offset(leftPad, topPad + chartHeight),
      Offset(leftPad + chartWidth, topPad + chartHeight),
      axisPaint,
    );

    for (int x = 1; x <= maxX; x++) {
      final double xPos = maxX == 1
          ? leftPad + chartWidth / 2
          : leftPad + ((x - 1) / (maxX - 1)) * chartWidth;

      textPainter.text = TextSpan(
        text: '$x',
        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(xPos - textPainter.width / 2, topPad + chartHeight + 6),
      );
    }

    data.forEach((kategori, list) {
      if (list.isEmpty) return;
      final color = colors[kategori] ?? Colors.blue;

      final linePaint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final path = Path();
      final List<Offset> offsets = [];

      for (int i = 0; i < list.length; i++) {
        final double sisaHari = ((list[i]['durasi'] ?? 0) as num).toDouble();
        final double xPos = maxX == 1
            ? leftPad + chartWidth / 2
            : leftPad + (i / math.max(1, maxX - 1)) * chartWidth;
        final double yPos =
            topPad + chartHeight - (sisaHari / maxY) * chartHeight;

        offsets.add(Offset(xPos, yPos));
        if (i == 0) {
          path.moveTo(xPos, yPos);
        } else {
          path.lineTo(xPos, yPos);
        }
      }

      if (offsets.length > 1) {
        canvas.drawPath(path, linePaint);
      }

      for (final pt in offsets) {
        canvas.drawCircle(pt, 4.0, dotPaint);
        canvas.drawCircle(pt, 2.0, Paint()..color = Colors.white);
      }
    });
  }

  @override
  bool shouldRepaint(covariant _KategoriLineChartPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}
