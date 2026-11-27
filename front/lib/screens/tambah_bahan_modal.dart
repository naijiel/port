import 'package:flutter/material.dart';

import '../models/stok.dart';

class TambahBahanPage extends StatefulWidget {
  final int idUser;

  const TambahBahanPage({super.key, required this.idUser});

  @override
  State<TambahBahanPage> createState() => _TambahBahanPageState();
}

class _TambahBahanPageState extends State<TambahBahanPage> {
  final _namaController = TextEditingController();
  final _tglMasukController = TextEditingController();
  final _tglRusakController = TextEditingController();
  final _deskripsiController = TextEditingController();

  int _selectedKategoriId = 1;
  final _kategoriOptions = [
    {'id': 1, 'nama': 'Sayuran'},
    {'id': 2, 'nama': 'Daging'},
    {'id': 3, 'nama': 'Buah'},
    {'id': 4, 'nama': 'Bumbu'},
  ];

  bool _notifHariPembusukan = true;
  bool _notif3HariSebelum = true;
  String? _errorMessage;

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
                decoration: InputDecoration(
                  hintText: 'Example: Filet Paha 1kg',
                  filled: true,
                  fillColor: Colors.white,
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
                  fillColor: Colors.white,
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
                            hintText: 'YYYY-MM-DD',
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
                          readOnly: true,
                          onTap: () => _pilihTanggal(_tglRusakController),
                          decoration: InputDecoration(
                            hintText: 'YYYY-MM-DD',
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
              const SizedBox(height: 14),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifikasi hari pembusukan',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Switch(
                    value: _notifHariPembusukan,
                    onChanged: (val) =>
                        setState(() => _notifHariPembusukan = val),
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
                    onChanged: (val) =>
                        setState(() => _notif3HariSebelum = val),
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

                    if (nama.length < 2 || RegExp(r'^[0-9]+$').hasMatch(nama)) {
                      setState(() {
                        _errorMessage = 'Nama bahan minimal 2 karakter dan tidak boleh hanya angka!';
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
                      notifikasiHariPembusukan: _notifHariPembusukan,
                      statusStok: 'AKTIF',
                    );

                    Navigator.pop(context, stokBaru);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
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

// import 'package:flutter/material.dart';

// import '../models/stok.dart';

// class TambahBahanModal extends StatefulWidget {
//   final int idUser;

//   const TambahBahanModal({super.key, required this.idUser});

//   @override
//   State<TambahBahanModal> createState() => _TambahBahanModalState();
// }

// class _TambahBahanModalState extends State<TambahBahanModal> {
//   final _namaController = TextEditingController();
//   final _tglMasukController = TextEditingController();
//   final _tglRusakController = TextEditingController();
//   final _deskripsiController = TextEditingController();

//   int _selectedKategoriId = 1;
//   final _kategoriOptions = [
//     {'id': 1, 'nama': 'Sayuran'},
//     {'id': 2, 'nama': 'Daging'},
//     {'id': 3, 'nama': 'Buah'},
//     {'id': 4, 'nama': 'Bumbu'},
//   ];

//   bool _notifHariPembusukan = true;
//   bool _notif3HariSebelum = true;

//   Future<void> _pilihTanggal(TextEditingController controller) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2024),
//       lastDate: DateTime(2030),
//     );
//     if (picked != null) {
//       final formatted =
//           '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
//       setState(() {
//         controller.text = formatted;
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _namaController.dispose();
//     _tglMasukController.dispose();
//     _tglRusakController.dispose();
//     _deskripsiController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Color(0xFFF8F8F8),
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       padding: EdgeInsets.only(
//         top: 16,
//         left: 20,
//         right: 20,
//         bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Row(
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.arrow_back),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//                 const Expanded(
//                   child: Text(
//                     'Tambah Daftar',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 const SizedBox(width: 48),
//               ],
//             ),
//             const SizedBox(height: 16),

//             Container(
//               height: 100,
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade300,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const Icon(Icons.crop_free, size: 40, color: Colors.grey),
//             ),
//             const SizedBox(height: 16),

//             const Text(
//               'Nama Bahan',
//               style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 6),
//             TextField(
//               controller: _namaController,
//               decoration: InputDecoration(
//                 hintText: 'Example: Filet Paha 1kg',
//                 filled: true,
//                 fillColor: Colors.white,
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 10,
//                 ),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: BorderSide(color: Colors.grey.shade300),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),

//             const Text(
//               'Kategori',
//               style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 6),
//             DropdownButtonFormField<int>(
//               value: _selectedKategoriId,
//               decoration: InputDecoration(
//                 filled: true,
//                 fillColor: Colors.white,
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 10,
//                 ),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: BorderSide(color: Colors.grey.shade300),
//                 ),
//               ),
//               items: _kategoriOptions.map((kat) {
//                 return DropdownMenuItem<int>(
//                   value: kat['id'] as int,
//                   child: Text(kat['nama'] as String),
//                 );
//               }).toList(),
//               onChanged: (val) {
//                 if (val != null) {
//                   setState(() => _selectedKategoriId = val);
//                 }
//               },
//             ),
//             const SizedBox(height: 12),

//             Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Tanggal Masuk',
//                         style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       TextField(
//                         controller: _tglMasukController,
//                         readOnly: true,
//                         onTap: () => _pilihTanggal(_tglMasukController),
//                         decoration: InputDecoration(
//                           hintText: 'YYYY-MM-DD',
//                           suffixIcon: const Icon(
//                             Icons.calendar_today,
//                             size: 18,
//                           ),
//                           filled: true,
//                           fillColor: Colors.white,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Tanggal Rusak',
//                         style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       TextField(
//                         controller: _tglRusakController,
//                         readOnly: true,
//                         onTap: () => _pilihTanggal(_tglRusakController),
//                         decoration: InputDecoration(
//                           hintText: 'YYYY-MM-DD',
//                           suffixIcon: const Icon(
//                             Icons.calendar_today,
//                             size: 18,
//                           ),
//                           filled: true,
//                           fillColor: Colors.white,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),

//             TextField(
//               controller: _deskripsiController,
//               maxLines: 3,
//               maxLength: 200,
//               decoration: InputDecoration(
//                 hintText: 'Deskripsikan bahan mu...',
//                 filled: true,
//                 fillColor: Colors.white,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),

//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Notifikasi hari pembusukan',
//                   style: TextStyle(fontSize: 12, color: Colors.grey),
//                 ),
//                 Switch(
//                   value: _notifHariPembusukan,
//                   onChanged: (val) =>
//                       setState(() => _notifHariPembusukan = val),
//                 ),
//               ],
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Ingatkan 3 hari sebelumnya',
//                   style: TextStyle(fontSize: 12, color: Colors.grey),
//                 ),
//                 Switch(
//                   value: _notif3HariSebelum,
//                   onChanged: (val) => setState(() => _notif3HariSebelum = val),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text(
//                       'Batal',
//                       style: TextStyle(color: Colors.black),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () {
//                       if (_namaController.text.trim().isEmpty ||
//                           _tglMasukController.text.isEmpty ||
//                           _tglRusakController.text.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text(
//                               'Nama bahan, tanggal masuk, dan tanggal rusak wajib diisi!',
//                             ),
//                           ),
//                         );
//                         return;
//                       }

//                       final stokBaru = Stok(
//                         idUser: widget.idUser,
//                         idKategori: _selectedKategoriId,
//                         namaBahan: _namaController.text.trim(),
//                         tanggalMasuk: _tglMasukController.text,
//                         tanggalPembusukan: _tglRusakController.text,
//                         deskripsi: _deskripsiController.text.trim(),
//                         notifikasi3HariSebelum: _notif3HariSebelum,
//                         notifikasiHariPembusukan: _notifHariPembusukan,
//                         statusStok: 'AKTIF',
//                       );

//                       Navigator.pop(context, stokBaru);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.black,
//                     ),
//                     child: const Text(
//                       'Simpan',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';

// import '../models/bahan_makanan.dart';

// class TambahBahanModal extends StatefulWidget {
//   const TambahBahanModal({super.key});

//   @override
//   State<TambahBahanModal> createState() => _TambahBahanModalState();
// }

// class _TambahBahanModalState extends State<TambahBahanModal> {
//   final _namaController = TextEditingController();
//   final _tglMasukController = TextEditingController();
//   final _tglRusakController = TextEditingController();
//   final _deskripsiController = TextEditingController();

//   bool _notifikasi = true;
//   bool _ingatkan3Hari = true;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Color(0xFFF8F8F8),
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       padding: EdgeInsets.only(
//         top: 16,
//         left: 20,
//         right: 20,
//         bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Header Form
//             Row(
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.arrow_back),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//                 const Expanded(
//                   child: Text(
//                     'Tambah Daftar',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 const SizedBox(width: 48),
//               ],
//             ),
//             const SizedBox(height: 16),

//             // Card Upload Gambar / Scan
//             Container(
//               height: 100,
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade300,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const Icon(Icons.crop_free, size: 40, color: Colors.grey),
//             ),
//             const SizedBox(height: 16),

//             // Field Nama Bahan
//             const Text(
//               'Nama Bahan',
//               style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 6),
//             TextField(
//               controller: _namaController,
//               decoration: InputDecoration(
//                 hintText: 'Example: Filet Paha 1kg',
//                 filled: true,
//                 fillColor: Colors.white,
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 10,
//                 ),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: BorderSide(color: Colors.grey.shade300),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),

//             // Row Tanggal Masuk & Tanggal Rusak
//             Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Tanggal Masuk',
//                         style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       TextField(
//                         controller: _tglMasukController,
//                         decoration: InputDecoration(
//                           hintText: 'DD/MM/TTTT',
//                           suffixIcon: const Icon(
//                             Icons.calendar_today,
//                             size: 18,
//                           ),
//                           filled: true,
//                           fillColor: Colors.white,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Tanggal Rusak',
//                         style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       TextField(
//                         controller: _tglRusakController,
//                         decoration: InputDecoration(
//                           hintText: 'DD/MM/TTTT',
//                           suffixIcon: const Icon(
//                             Icons.calendar_today,
//                             size: 18,
//                           ),
//                           filled: true,
//                           fillColor: Colors.white,
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),

//             // Field Deskripsi Bahan
//             TextField(
//               controller: _deskripsiController,
//               maxLines: 3,
//               maxLength: 200,
//               decoration: InputDecoration(
//                 hintText: 'Deskripsikan bahan mu...',
//                 filled: true,
//                 fillColor: Colors.white,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),

//             // Switches Notifikasi
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Aktifkan notifikasi',
//                   style: TextStyle(fontSize: 12, color: Colors.grey),
//                 ),
//                 Switch(
//                   value: _notifikasi,
//                   onChanged: (val) => setState(() => _notifikasi = val),
//                 ),
//               ],
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Ingatkan 3 hari sebelumnya',
//                   style: TextStyle(fontSize: 12, color: Colors.grey),
//                 ),
//                 Switch(
//                   value: _ingatkan3Hari,
//                   onChanged: (val) => setState(() => _ingatkan3Hari = val),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // Action Buttons (Batal & Simpan)
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text(
//                       'Batal',
//                       style: TextStyle(color: Colors.black),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () {
//                       if (_namaController.text.isNotEmpty) {
//                         final bahanBaru = BahanMakanan(
//                           nama: _namaController.text,
//                           tanggalMasuk: _tglMasukController.text.isEmpty
//                               ? 'DD/MM/TTTT'
//                               : _tglMasukController.text,
//                           tanggalRusak: _tglRusakController.text.isEmpty
//                               ? 'DD/MM/TTTT'
//                               : _tglRusakController.text,
//                           deskripsi: _deskripsiController.text,
//                         );
//                         // Kembali dan bawa data baru (Siap diposting ke API Go)
//                         Navigator.pop(context, bahanBaru);
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.black,
//                     ),
//                     child: const Text(
//                       'Simpan',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
