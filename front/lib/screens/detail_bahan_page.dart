import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/stok.dart';
import '../services/stok_image_service.dart';
import '../services/stok_service.dart';

/// Menampilkan halaman detail dan formulir pengubahan informasi stok bahan makanan.
class DetailBahanPage extends StatefulWidget {
  final Stok stok;

  /// Membuat halaman [DetailBahanPage] untuk menampilkan dan mengedit data [stok].
  const DetailBahanPage({super.key, required this.stok});

  @override
  State<DetailBahanPage> createState() => _DetailBahanPageState();
}

class _DetailBahanPageState extends State<DetailBahanPage> {
  final StokService _stokService = StokService();
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _namaController;
  late TextEditingController _tglMasukController;
  late TextEditingController _tglRusakController;
  late TextEditingController _deskripsiController;

  late int _selectedKategoriId;
  late bool _notifHariPembusukan;
  late bool _notif1HariSebelum;
  late bool _notif3HariSebelum;

  File? _currentImageFile;
  bool _imageModified = false;

  bool _isEditing = false;
  bool _isSaving = false;
  String? _errorMessage;

  static const Color _borderDefault = Color(0xFFD0D5DD);
  static const Color _primaryBlue = Color(0xFF83AEF0);

  final _kategoriOptions = [
    {'id': 1, 'nama': 'Sayuran'},
    {'id': 2, 'nama': 'Daging'},
    {'id': 3, 'nama': 'Buah'},
    {'id': 4, 'nama': 'Bumbu'},
  ];

  @override
  void initState() {
    super.initState();
    _resetForm();
  }

  void _resetForm() {
    _namaController = TextEditingController(text: widget.stok.namaBahan);
    _tglMasukController = TextEditingController(text: widget.stok.tanggalMasuk);
    _tglRusakController = TextEditingController(
      text: widget.stok.tanggalPembusukan,
    );
    _deskripsiController = TextEditingController(text: widget.stok.deskripsi);
    _selectedKategoriId = widget.stok.idKategori;
    _notifHariPembusukan = widget.stok.notifikasiHariPembusukan;
    _notif1HariSebelum = widget.stok.notifikasi1HariSebelum;
    _notif3HariSebelum = widget.stok.notifikasi3HariSebelum;
    _errorMessage = null;

    final savedPath = StokImageService.instance.getImagePathSync(
      widget.stok.idStok,
    );
    _currentImageFile = savedPath != null ? File(savedPath) : null;
    _imageModified = false;
  }

  ({Color color, IconData icon}) _getKategoriVisual(int idKategori) {
    switch (idKategori) {
      case 1:
        return (color: const Color(0xFF66BB6A), icon: Icons.eco_rounded);
      case 2:
        return (color: const Color(0xFFF66478), icon: Icons.set_meal_rounded);
      case 3:
        return (color: const Color(0xFFFF8A65), icon: Icons.spa_rounded);
      case 4:
        return (
          color: const Color(0xFFFFB74D),
          icon: Icons.local_florist_rounded,
        );
      default:
        return (color: _primaryBlue, icon: Icons.kitchen_rounded);
    }
  }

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
      fillColor: _isEditing ? Colors.white : const Color(0xFFF2F4F7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: borderSide,
      enabledBorder: borderSide,
      focusedBorder: focusedBorderSide,
    );
  }

  Future<void> _pilihSumberGambar() async {
    if (!_isEditing) return;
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
                  'Ubah Foto Bahan',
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
          _currentImageFile = File(pickedFile.path);
          _imageModified = true;
          _errorMessage = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal memuat file gambar.';
        });
      }
    }
  }

  Future<void> _pilihTanggal(TextEditingController controller) async {
    if (!_isEditing) return;
    final initial = DateTime.tryParse(controller.text) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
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

  Future<void> _simpanPerubahan() async {
    final nama = _namaController.text.trim();
    final tglMasuk = _tglMasukController.text;
    final tglRusak = _tglRusakController.text;

    if (nama.isEmpty || tglMasuk.isEmpty || tglRusak.isEmpty) {
      setState(() {
        _errorMessage =
            'Nama bahan, tanggal masuk, dan tanggal rusak wajib diisi!';
      });
      return;
    }

    if (nama.length < 2 || RegExp(r'^[0-9]+$').hasMatch(nama)) {
      setState(() {
        _errorMessage =
            'Nama bahan minimal 2 karakter dan tidak boleh hanya angka!';
      });
      return;
    }

    final dateMasuk = DateTime.parse(tglMasuk);
    final dateRusak = DateTime.parse(tglRusak);
    if (dateRusak.isBefore(dateMasuk)) {
      setState(() {
        _errorMessage =
            'Tanggal rusak tidak boleh lebih awal dari tanggal masuk!';
      });
      return;
    }

    if (widget.stok.idStok == null) return;

    setState(() {
      _errorMessage = null;
      _isSaving = true;
    });

    final stokUpdate = Stok(
      idStok: widget.stok.idStok,
      idUser: widget.stok.idUser,
      idKategori: _selectedKategoriId,
      namaBahan: nama,
      tanggalMasuk: tglMasuk,
      tanggalPembusukan: tglRusak,
      deskripsi: _deskripsiController.text.trim(),
      notifikasi3HariSebelum: _notif3HariSebelum,
      notifikasi1HariSebelum: _notif1HariSebelum,
      notifikasiHariPembusukan: _notifHariPembusukan,
      statusStok: widget.stok.statusStok,
    );

    final sukses = await _stokService.updateStok(
      widget.stok.idStok!,
      stokUpdate,
    );

    if (sukses && _imageModified) {
      if (_currentImageFile != null) {
        await StokImageService.instance.saveImageForStok(
          widget.stok.idStok!,
          _currentImageFile!,
        );
      } else {
        await StokImageService.instance.deleteImageForStok(widget.stok.idStok!);
      }
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (sukses) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perubahan berhasil disimpan!')),
      );
      Navigator.pop(context, true);
    } else {
      setState(() {
        _errorMessage = 'Gagal memperbarui data ke server';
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

  Widget _buildHeaderImageSection() {
    final visual = _getKategoriVisual(_selectedKategoriId);

    if (_currentImageFile != null && _currentImageFile!.existsSync()) {
      return GestureDetector(
        onTap: _isEditing ? _pilihSumberGambar : null,
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _primaryBlue.withOpacity(0.45),
              width: 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(_currentImageFile!, fit: BoxFit.cover),
                if (_isEditing)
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
                            setState(() {
                              _currentImageFile = null;
                              _imageModified = true;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    if (_isEditing) {
      return GestureDetector(
        onTap: _pilihSumberGambar,
        child: CustomPaint(
          painter: _DashedRRectPainter(
            color: _primaryBlue,
            strokeWidth: 1.6,
            radius: 16,
          ),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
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
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: visual.color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: visual.color.withOpacity(0.35), width: 1.2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            visual.icon,
            size: 40,
            color: Color.lerp(visual.color, Colors.black, 0.25),
          ),
          const SizedBox(height: 6),
          Text(
            widget.stok.namaKategori ?? 'Kategori Bahan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color.lerp(visual.color, Colors.black, 0.35),
            ),
          ),
        ],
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
        title: Text(
          _isEditing ? 'Edit Daftar' : 'Detail Bahan',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                if (_isEditing) {
                  _resetForm();
                }
                _isEditing = !_isEditing;
              });
            },
            icon: Icon(
              _isEditing ? Icons.close : Icons.edit_outlined,
              size: 18,
              color: _isEditing ? Colors.red : Colors.black,
            ),
            label: Text(
              _isEditing ? 'Batal' : 'Edit',
              style: TextStyle(
                color: _isEditing ? Colors.red : Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderImageSection(),
              const SizedBox(height: 18),
              const Text(
                'Nama Bahan',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _namaController,
                readOnly: !_isEditing,
                decoration: _buildInputDecoration(),
              ),
              const SizedBox(height: 14),
              const Text(
                'Kategori',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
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
                onChanged: _isEditing
                    ? (val) {
                        if (val != null) {
                          setState(() => _selectedKategoriId = val);
                        }
                      }
                    : null,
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
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tglMasukController,
                          readOnly: true,
                          onTap: () => _pilihTanggal(_tglMasukController),
                          decoration: _buildInputDecoration(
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
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tglRusakController,
                          readOnly: true,
                          onTap: () => _pilihTanggal(_tglRusakController),
                          decoration: _buildInputDecoration(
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
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _deskripsiController,
                readOnly: !_isEditing,
                maxLines: 3,
                maxLength: _isEditing ? 200 : null,
                decoration: _buildInputDecoration(
                  hintText: 'Tidak ada deskripsi',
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
                          onChanged: _isEditing
                              ? (val) =>
                                    setState(() => _notifHariPembusukan = val)
                              : null,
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
                          onChanged: _isEditing
                              ? (val) =>
                                    setState(() => _notif1HariSebelum = val)
                              : null,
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
                          onChanged: _isEditing
                              ? (val) =>
                                    setState(() => _notif3HariSebelum = val)
                              : null,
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
              if (_isEditing)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _simpanPerubahan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Simpan Perubahan',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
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
