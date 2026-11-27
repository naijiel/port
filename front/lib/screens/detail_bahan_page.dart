import 'package:flutter/material.dart';

import '../models/stok.dart';
import '../services/stok_service.dart';

class DetailBahanPage extends StatefulWidget {
  final Stok stok;

  const DetailBahanPage({super.key, required this.stok});

  @override
  State<DetailBahanPage> createState() => _DetailBahanPageState();
}

class _DetailBahanPageState extends State<DetailBahanPage> {
  final StokService _stokService = StokService();

  late TextEditingController _namaController;
  late TextEditingController _tglMasukController;
  late TextEditingController _tglRusakController;
  late TextEditingController _deskripsiController;

  late int _selectedKategoriId;
  late bool _notifHariPembusukan;
  late bool _notif3HariSebelum;

  bool _isEditing = false;
  bool _isSaving = false;
  String? _errorMessage;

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
    _notif3HariSebelum = widget.stok.notifikasi3HariSebelum;
    _errorMessage = null;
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
      notifikasiHariPembusukan: _notifHariPembusukan,
      statusStok: widget.stok.statusStok,
    );

    final sukses = await _stokService.updateStok(
      widget.stok.idStok!,
      stokUpdate,
    );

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F8F8),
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
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.crop_free,
                  size: 44,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Nama Bahan',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _namaController,
                readOnly: !_isEditing,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _isEditing ? Colors.white : Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Kategori',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _selectedKategoriId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _isEditing ? Colors.white : Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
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
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tglMasukController,
                          readOnly: true,
                          onTap: () => _pilihTanggal(_tglMasukController),
                          decoration: InputDecoration(
                            suffixIcon: const Icon(
                              Icons.calendar_today,
                              size: 18,
                            ),
                            filled: true,
                            fillColor: _isEditing
                                ? Colors.white
                                : Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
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
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _tglRusakController,
                          readOnly: true,
                          onTap: () => _pilihTanggal(_tglRusakController),
                          decoration: InputDecoration(
                            suffixIcon: const Icon(
                              Icons.calendar_today,
                              size: 18,
                            ),
                            filled: true,
                            fillColor: _isEditing
                                ? Colors.white
                                : Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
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
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _deskripsiController,
                readOnly: !_isEditing,
                maxLines: 3,
                maxLength: _isEditing ? 200 : null,
                decoration: InputDecoration(
                  hintText: 'Tidak ada deskripsi',
                  filled: true,
                  fillColor: _isEditing ? Colors.white : Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifikasi hari pembusukan',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Switch(
                    value: _notifHariPembusukan,
                    onChanged: _isEditing
                        ? (val) => setState(() => _notifHariPembusukan = val)
                        : null,
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ingatkan 3 hari sebelumnya',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Switch(
                    value: _notif3HariSebelum,
                    onChanged: _isEditing
                        ? (val) => setState(() => _notif3HariSebelum = val)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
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
                        borderRadius: BorderRadius.circular(10),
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
