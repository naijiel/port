import 'package:flutter/material.dart';

import '../models/bahan_makanan.dart';

class TambahBahanModal extends StatefulWidget {
  const TambahBahanModal({super.key});

  @override
  State<TambahBahanModal> createState() => _TambahBahanModalState();
}

class _TambahBahanModalState extends State<TambahBahanModal> {
  final _namaController = TextEditingController();
  final _tglMasukController = TextEditingController();
  final _tglRusakController = TextEditingController();
  final _deskripsiController = TextEditingController();

  bool _notifikasi = true;
  bool _ingatkan3Hari = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8F8F8),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Form
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    'Tambah Daftar',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 16),

            // Card Upload Gambar / Scan
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.crop_free, size: 40, color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Field Nama Bahan
            const Text(
              'Nama Bahan',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _namaController,
              decoration: InputDecoration(
                hintText: 'Example: Filet Paha 1kg',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Row Tanggal Masuk & Tanggal Rusak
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
                        decoration: InputDecoration(
                          hintText: 'DD/MM/TTTT',
                          suffixIcon: const Icon(
                            Icons.calendar_today,
                            size: 18,
                          ),
                          filled: true,
                          fillColor: Colors.white,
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
                        decoration: InputDecoration(
                          hintText: 'DD/MM/TTTT',
                          suffixIcon: const Icon(
                            Icons.calendar_today,
                            size: 18,
                          ),
                          filled: true,
                          fillColor: Colors.white,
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
            const SizedBox(height: 12),

            // Field Deskripsi Bahan
            TextField(
              controller: _deskripsiController,
              maxLines: 3,
              maxLength: 200,
              decoration: InputDecoration(
                hintText: 'Deskripsikan bahan mu...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Switches Notifikasi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Aktifkan notifikasi',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Switch(
                  value: _notifikasi,
                  onChanged: (val) => setState(() => _notifikasi = val),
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
                  value: _ingatkan3Hari,
                  onChanged: (val) => setState(() => _ingatkan3Hari = val),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Action Buttons (Batal & Simpan)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (_namaController.text.isNotEmpty) {
                        final bahanBaru = BahanMakanan(
                          nama: _namaController.text,
                          tanggalMasuk: _tglMasukController.text.isEmpty
                              ? 'DD/MM/TTTT'
                              : _tglMasukController.text,
                          tanggalRusak: _tglRusakController.text.isEmpty
                              ? 'DD/MM/TTTT'
                              : _tglRusakController.text,
                          deskripsi: _deskripsiController.text,
                        );
                        // Kembali dan bawa data baru (Siap diposting ke API Go)
                        Navigator.pop(context, bahanBaru);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                    ),
                    child: const Text(
                      'Simpan',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
