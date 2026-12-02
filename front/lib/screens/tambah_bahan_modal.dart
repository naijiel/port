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

  static const Color _borderGrey = Color(0xFF5A5A5A);
  static const Color _switchBlue = Color(0xFF83AEF0);

  InputDecoration _buildInputDecoration({
    String? hintText,
    Widget? suffixIcon,
  }) {
    final borderSide = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _borderGrey, width: 1.2),
    );

    final focusedBorderSide = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _borderGrey, width: 1.8),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: borderSide,
      enabledBorder: borderSide,
      focusedBorder: focusedBorderSide,
    );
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
                decoration: _buildInputDecoration(
                  hintText: 'Example: Filet Paha 1kg',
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
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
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
                              Icons.calendar_today,
                              size: 18,
                              color: _borderGrey,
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
                          decoration: _buildInputDecoration(
                            hintText: 'YYYY-MM-DD',
                            suffixIcon: const Icon(
                              Icons.calendar_today,
                              size: 18,
                              color: _borderGrey,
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
                decoration: _buildInputDecoration(
                  hintText: 'Deskripsikan bahan mu...',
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
                    activeThumbColor: Colors.white,
                    activeTrackColor: _switchBlue,
                    inactiveThumbColor: Colors.grey.shade400,
                    inactiveTrackColor: Colors.grey.shade200,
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
                    activeThumbColor: Colors.white,
                    activeTrackColor: _switchBlue,
                    inactiveThumbColor: Colors.grey.shade400,
                    inactiveTrackColor: Colors.grey.shade200,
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
                      notifikasiHariPembusukan: _notifHariPembusukan,
                      statusStok: 'AKTIF',
                    );

                    Navigator.pop(context, stokBaru);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B9CE4),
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

// class TambahBahanPage extends StatefulWidget {
//   final int idUser;

//   const TambahBahanPage({super.key, required this.idUser});

//   @override
//   State<TambahBahanPage> createState() => _TambahBahanPageState();
// }

// class _TambahBahanPageState extends State<TambahBahanPage> {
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
//   String? _errorMessage;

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
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F8F8),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFFF8F8F8),
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text(
//           'Tambah Daftar',
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Container(
//                 height: 120,
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade300,
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: const Icon(
//                   Icons.crop_free,
//                   size: 44,
//                   color: Colors.grey,
//                 ),
//               ),
//               const SizedBox(height: 18),
//               const Text(
//                 'Nama Bahan',
//                 style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//               ),
//               const SizedBox(height: 6),
//               TextField(
//                 controller: _namaController,
//                 decoration: InputDecoration(
//                   hintText: 'Example: Filet Paha 1kg',
//                   filled: true,
//                   fillColor: Colors.white,
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 12,
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                     borderSide: BorderSide(color: Colors.grey.shade300),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 14),
//               const Text(
//                 'Kategori',
//                 style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//               ),
//               const SizedBox(height: 6),
//               DropdownButtonFormField<int>(
//                 value: _selectedKategoriId,
//                 decoration: InputDecoration(
//                   filled: true,
//                   fillColor: Colors.white,
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 12,
//                   ),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                     borderSide: BorderSide(color: Colors.grey.shade300),
//                   ),
//                 ),
//                 items: _kategoriOptions.map((kat) {
//                   return DropdownMenuItem<int>(
//                     value: kat['id'] as int,
//                     child: Text(kat['nama'] as String),
//                   );
//                 }).toList(),
//                 onChanged: (val) {
//                   if (val != null) {
//                     setState(() => _selectedKategoriId = val);
//                   }
//                 },
//               ),
//               const SizedBox(height: 14),
//               Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Tanggal Masuk',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _tglMasukController,
//                           readOnly: true,
//                           onTap: () => _pilihTanggal(_tglMasukController),
//                           decoration: InputDecoration(
//                             hintText: 'YYYY-MM-DD',
//                             suffixIcon: const Icon(
//                               Icons.calendar_today,
//                               size: 18,
//                             ),
//                             filled: true,
//                             fillColor: Colors.white,
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Tanggal Rusak',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: _tglRusakController,
//                           readOnly: true,
//                           onTap: () => _pilihTanggal(_tglRusakController),
//                           decoration: InputDecoration(
//                             hintText: 'YYYY-MM-DD',
//                             suffixIcon: const Icon(
//                               Icons.calendar_today,
//                               size: 18,
//                             ),
//                             filled: true,
//                             fillColor: Colors.white,
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 14),
//               TextField(
//                 controller: _deskripsiController,
//                 maxLines: 3,
//                 maxLength: 200,
//                 decoration: InputDecoration(
//                   hintText: 'Deskripsikan bahan mu...',
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     'Notifikasi hari pembusukan',
//                     style: TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                   Switch(
//                     value: _notifHariPembusukan,
//                     onChanged: (val) =>
//                         setState(() => _notifHariPembusukan = val),
//                   ),
//                 ],
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     'Ingatkan 3 hari sebelumnya',
//                     style: TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                   Switch(
//                     value: _notif3HariSebelum,
//                     onChanged: (val) =>
//                         setState(() => _notif3HariSebelum = val),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               if (_errorMessage != null)
//                 Container(
//                   margin: const EdgeInsets.only(bottom: 14),
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.red.shade300),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Icons.error_outline,
//                         color: Colors.red.shade700,
//                         size: 18,
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           _errorMessage!,
//                           style: TextStyle(
//                             color: Colors.red.shade800,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     final nama = _namaController.text.trim();
//                     final tglMasuk = _tglMasukController.text;
//                     final tglRusak = _tglRusakController.text;

//                     if (nama.isEmpty || tglMasuk.isEmpty || tglRusak.isEmpty) {
//                       setState(() {
//                         _errorMessage = 'Nama bahan, tanggal masuk, dan tanggal rusak wajib diisi!';
//                       });
//                       return;
//                     }

//                     if (nama.length < 3 || RegExp(r'^[0-9]+$').hasMatch(nama)) {
//                       setState(() {
//                         _errorMessage = 'Nama bahan minimal 3 karakter dan tidak boleh hanya angka!';
//                       });
//                       return;
//                     }

//                     final dateMasuk = DateTime.parse(tglMasuk);
//                     final dateRusak = DateTime.parse(tglRusak);
//                     if (dateRusak.isBefore(dateMasuk)) {
//                       setState(() {
//                         _errorMessage = 'Tanggal rusak tidak boleh lebih awal dari tanggal masuk!';
//                       });
//                       return;
//                     }

//                     setState(() => _errorMessage = null);

//                     final stokBaru = Stok(
//                       idUser: widget.idUser,
//                       idKategori: _selectedKategoriId,
//                       namaBahan: nama,
//                       tanggalMasuk: tglMasuk,
//                       tanggalPembusukan: tglRusak,
//                       deskripsi: _deskripsiController.text.trim(),
//                       notifikasi3HariSebelum: _notif3HariSebelum,
//                       notifikasiHariPembusukan: _notifHariPembusukan,
//                       statusStok: 'AKTIF',
//                     );

//                     Navigator.pop(context, stokBaru);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Color(0xFF6B9CE4),
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   child: const Text(
//                     'Simpan',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
