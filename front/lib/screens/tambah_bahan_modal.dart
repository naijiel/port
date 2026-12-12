import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/stok.dart';

/// Menampilkan halaman formulir untuk menambahkan stok bahan makanan baru.
class TambahBahanPage extends StatefulWidget {
  final int idUser;

  /// Membuat halaman [TambahBahanPage] untuk menambahkan bahan milik [idUser].
  const TambahBahanPage({super.key, required this.idUser});

  @override
  State<TambahBahanPage> createState() => _TambahBahanPageState();
}

class _TambahBahanPageState extends State<TambahBahanPage> {
  final _namaController = TextEditingController();
  final _tglMasukController = TextEditingController();
  final _tglRusakController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;

  int _selectedKategoriId = 1;
  final _kategoriOptions = [
    {'id': 1, 'nama': 'Sayuran'},
    {'id': 2, 'nama': 'Daging'},
    {'id': 3, 'nama': 'Buah'},
    {'id': 4, 'nama': 'Bumbu'},
  ];

  bool _notifHariPembusukan = true;
  bool _notif1HariSebelum = true;
  bool _notif3HariSebelum = true;
  String? _errorMessage;

  static const Color _borderDefault = Color(0xFFD0D5DD);
  static const Color _primaryBlue = Color(0xFF83AEF0);
  static const Color _buttonBlue = Color(0xFF6B9CE4);

  InputDecoration _buildInputDecoration({
    String? hintText,
    Widget? suffixIcon,
  }) {
    final borderSide = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _borderDefault, width: 1.2),
    );

    final focusedBorderSide = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _primaryBlue, width: 1.8),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: borderSide,
      enabledBorder: borderSide,
      focusedBorder: focusedBorderSide,
    );
  }

  Future<void> _pilihSumberGambar() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Foto Bahan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _primaryBlue.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.photo_library_outlined,
                      color: Color(0xFF4A7FD1),
                    ),
                  ),
                  title: const Text(
                    'Pilih dari Galeri',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Mendukung JPG, PNG, WEBP, HEIC, dll.',
                    style: TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _ambilGambar(ImageSource.gallery);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _primaryBlue.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      color: Color(0xFF4A7FD1),
                    ),
                  ),
                  title: const Text(
                    'Ambil Foto dengan Kamera',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Foto langsung bahan makananmu',
                    style: TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _ambilGambar(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _ambilGambar(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        requestFullMetadata: false,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal memuat file gambar. Pastikan file berupa gambar yang valid.';
        });
      }
    }
  }

  Future<void> _pilihTanggal(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {
        controller.text = formatted;
      });
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _tglMasukController.dispose();
    _tglRusakController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Widget _buildImageUploadBox() {
    return GestureDetector(
      onTap: _pilihSumberGambar,
      child: CustomPaint(
        painter: _DashedRRectPainter(
          color: _primaryBlue,
          strokeWidth: 1.6,
          radius: 16,
          dashWidth: 6,
          dashSpace: 4,
        ),
        child: Container(
          height: _selectedImage != null ? 160 : 120,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: _selectedImage != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_selectedImage!, fit: BoxFit.cover),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Row(
                          children: [
                            _buildImageActionChip(
                              icon: Icons.edit_outlined,
                              label: 'Ganti',
                              onTap: _pilihSumberGambar,
                            ),
                            const SizedBox(width: 6),
                            _buildImageActionChip(
                              icon: Icons.close,
                              label: 'Hapus',
                              onTap: () {
                                setState(() => _selectedImage = null);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 36,
                      color: Color(0xFF5D93E8),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Unggah Foto Bahan (Opsional)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4A7FD1),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ketuk untuk memilih gambar dari perangkat',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildImageActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.65),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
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
          'Tambah Daftar',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImageUploadBox(),
              const SizedBox(height: 18),
              const Text(
                'Nama Bahan',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _namaController,
                decoration: _buildInputDecoration(
                  hintText: 'Contoh: Filet Paha 1kg',
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Kategori',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _selectedKategoriId,
                dropdownColor: Colors.white,
                decoration: _buildInputDecoration(),
                items: _kategoriOptions.map((kat) {
                  return DropdownMenuItem<int>(
                    value: kat['id'] as int,
                    child: Text(kat['nama'] as String),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedKategoriId = val);
                  }
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal Masuk',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E1E1E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tglMasukController,
                          readOnly: true,
                          onTap: () => _pilihTanggal(_tglMasukController),
                          decoration: _buildInputDecoration(
                            hintText: 'YYYY-MM-DD',
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: Color(0xFF5D93E8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal Rusak',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E1E1E),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tglRusakController,
                          readOnly: true,
                          onTap: () => _pilihTanggal(_tglRusakController),
                          decoration: _buildInputDecoration(
                            hintText: 'YYYY-MM-DD',
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: Color(0xFF5D93E8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Deskripsi',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E1E1E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _deskripsiController,
                maxLines: 3,
                maxLength: 200,
                decoration: _buildInputDecoration(
                  hintText: 'Deskripsikan bahanmu...',
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _borderDefault.withOpacity(0.8)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Notifikasi hari pembusukan',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF344054),
                          ),
                        ),
                        Switch(
                          value: _notifHariPembusukan,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _primaryBlue,
                          inactiveThumbColor: Colors.grey.shade400,
                          inactiveTrackColor: Colors.grey.shade200,
                          onChanged: (val) =>
                              setState(() => _notifHariPembusukan = val),
                        ),
                      ],
                    ),
                    Divider(height: 1, color: Colors.grey.shade200),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ingatkan 1 hari sebelumnya',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF344054),
                          ),
                        ),
                        Switch(
                          value: _notif1HariSebelum,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _primaryBlue,
                          inactiveThumbColor: Colors.grey.shade400,
                          inactiveTrackColor: Colors.grey.shade200,
                          onChanged: (val) =>
                              setState(() => _notif1HariSebelum = val),
                        ),
                      ],
                    ),
                    Divider(height: 1, color: Colors.grey.shade200),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ingatkan 3 hari sebelumnya',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF344054),
                          ),
                        ),
                        Switch(
                          value: _notif3HariSebelum,
                          activeThumbColor: Colors.white,
                          activeTrackColor: _primaryBlue,
                          inactiveThumbColor: Colors.grey.shade400,
                          inactiveTrackColor: Colors.grey.shade200,
                          onChanged: (val) =>
                              setState(() => _notif3HariSebelum = val),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red.shade700,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: Colors.red.shade800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final nama = _namaController.text.trim();
                    final tglMasuk = _tglMasukController.text;
                    final tglRusak = _tglRusakController.text;

                    if (nama.isEmpty || tglMasuk.isEmpty || tglRusak.isEmpty) {
                      setState(() {
                        _errorMessage = 'Nama bahan, tanggal masuk, dan tanggal rusak wajib diisi!';
                      });
                      return;
                    }

                    if (nama.length < 3 || RegExp(r'^[0-9]+$').hasMatch(nama)) {
                      setState(() {
                        _errorMessage = 'Nama bahan minimal 3 karakter dan tidak boleh hanya angka!';
                      });
                      return;
                    }

                    final dateMasuk = DateTime.parse(tglMasuk);
                    final dateRusak = DateTime.parse(tglRusak);
                    if (dateRusak.isBefore(dateMasuk)) {
                      setState(() {
                        _errorMessage = 'Tanggal rusak tidak boleh lebih awal dari tanggal masuk!';
                      });
                      return;
                    }

                    setState(() => _errorMessage = null);

                    final stokBaru = Stok(
                      idUser: widget.idUser,
                      idKategori: _selectedKategoriId,
                      namaBahan: nama,
                      tanggalMasuk: tglMasuk,
                      tanggalPembusukan: tglRusak,
                      deskripsi: _deskripsiController.text.trim(),
                      notifikasi3HariSebelum: _notif3HariSebelum,
                      notifikasi1HariSebelum: _notif1HariSebelum,
                      notifikasiHariPembusukan: _notifHariPembusukan,
                      statusStok: 'AKTIF',
                    );

                    Navigator.pop(context, {
                      'stok': stokBaru,
                      'imageFile': _selectedImage,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _buttonBlue,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashWidth;
  final double dashSpace;

  _DashedRRectPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.radius = 16,
    this.dashWidth = 6,
    this.dashSpace = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final dashedPath = Path();

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double nextDistance = distance + dashWidth;
        dashedPath.addPath(
          metric.extractPath(distance, nextDistance.clamp(0.0, metric.length)),
          Offset.zero,
        );
        distance = nextDistance + dashSpace;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashSpace != dashSpace;
  }
}
