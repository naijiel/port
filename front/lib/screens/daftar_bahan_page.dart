import 'package:flutter/material.dart';

import '../models/user.dart';
import '../models/bahan_makanan.dart';
import 'tambah_bahan_modal.dart';

class DaftarBahanPage extends StatefulWidget {
  final User user;

  const DaftarBahanPage({super.key, required this.user});

  @override
  State<DaftarBahanPage> createState() => _DaftarBahanPageState();
}

class _DaftarBahanPageState extends State<DaftarBahanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // List data dinamis. Di sini tempat nanti memasukkan data dari API / Database Go!
  List<BahanMakanan> listBahan = [];

  // Fungsi penambahan sementara sebelum terhubung ke Database
  void _tambahBahanBaru(BahanMakanan bahan) {
    setState(() {
      listBahan.add(bahan);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8F8F8),

      // GAMBAR 4: Hamburger Drawer Menu Navigation
      drawer: Drawer(
        backgroundColor: const Color(0xFFF8F8F8),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Aplikasi SisaIn (Klik untuk kembali ke HomePage)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context); // Tutup drawer
                    Navigator.pop(context); // Kembali ke HomePage
                  },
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
              const SizedBox(height: 12),

              // Menu Options
              ListTile(
                leading: const Icon(
                  Icons.format_list_bulleted,
                  color: Colors.black,
                ),
                title: const Text(
                  'Daftar bahan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                selected: true,
                selectedTileColor: Colors.black12,
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.history, color: Colors.grey),
                title: const Text(
                  'Riwayat',
                  style: TextStyle(color: Colors.grey),
                ),
                onTap: () {}, // Ditutup sementara
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart, color: Colors.grey),
                title: const Text(
                  'Statistik penyimpanan',
                  style: TextStyle(color: Colors.grey),
                ),
                onTap: () {}, // Ditutup sementara
              ),
            ],
          ),
        ),
      ),

      body: Stack(
        children: [
          // Gradasi Warna Soft Green Lembut di Bagian Atas
          Container(
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF81C784).withOpacity(0.35),
                  const Color(0xFFF8F8F8),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar (Hamburger Menu + Search Bar)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, size: 28),
                        onPressed: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.search, color: Colors.black54),
                              SizedBox(width: 8),
                              Text(
                                'Cari...',
                                style: TextStyle(color: Colors.black38),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Area Filter (Hanya tampil jika ada daftar)
                if (listBahan.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 8.0,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.tune, color: Colors.white, size: 16),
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
                  ),

                // BODY CONTENT: Menyesuaikan (Tampilan Kosong vs Tampilan List)
                Expanded(
                  child: listBahan.isEmpty
                      ? _buildTampilanKosong() // GAMBAR 1
                      : _buildTampilanDaftarAda(), // GAMBAR 3
                ),
              ],
            ),
          ),
        ],
      ),

      // Tombol Floating "+ Tambah Daftar"
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // GAMBAR 2: Membuka Form Tambah Bahan
          final result = await showModalBottomSheet<BahanMakanan>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const TambahBahanModal(),
          );

          if (result != null) {
            _tambahBahanBaru(result);
          }
        },
        backgroundColor: const Color(0xFF1E1E1E),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tambah Daftar',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  // GAMBAR 1: Tampilan Ketika Belum Memiliki Daftar (Kosong)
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

  // GAMBAR 3: Tampilan Ketika Pengguna Memiliki Daftar (Dinamis dari List/DB)
  Widget _buildTampilanDaftarAda() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      itemCount: listBahan.length,
      itemBuilder: (context, index) {
        final item = listBahan[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Placeholder Foto Bahan
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.crop_free, color: Colors.grey),
              ),
              const SizedBox(width: 12),

              // Detail Bahan Makanan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          item.tanggalRusak,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'xx hari yang lalu',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.more_horiz, color: Colors.grey),
            ],
          ),
        );
      },
    );
  }
}
