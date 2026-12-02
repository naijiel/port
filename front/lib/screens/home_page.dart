import 'package:flutter/material.dart';

import '../models/user.dart';
import 'daftar_bahan_page.dart';
import 'profile_page.dart';
import 'riwayat_page.dart';
import 'statistik_page.dart';

class HomePage extends StatefulWidget {
  final User user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late User _currentUser;
  bool _hasUnreadNotif = true; // Bisa dihubungkan ke state/API notifikasi nanti

  static const Color pastelDaftarBahan = Color(0xFF83AEF0);
  static const Color pastelRiwayat = Color(0xFFF66478);
  static const Color pastelResep = Color(0xFFFFB74D);
  static const Color pastelStatistik = Color(0xFFBA68C8);

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
  }

  String get displayName => _currentUser.username;

  void _showPageSnackbar(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka halaman: $title'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _bukaProfile() async {
    final updatedUser = await Navigator.push<User>(
      context,
      MaterialPageRoute(builder: (context) => ProfilePage(user: _currentUser)),
    );

    if (updatedUser != null && mounted) {
      setState(() {
        _currentUser = updatedUser;
      });
    }
  }

  void _bukaNotifikasi() {
    setState(() {
      _hasUnreadNotif = false;
    });
    // Ganti baris ini dengan Navigator.push(...) jika sudah ada halaman NotifikasiPage
    _showPageSnackbar(context, 'Notifikasi');
  }

  @override
  Widget build(BuildContext context) {
    final Color darkAccentDaftarBahan = Color.lerp(
      pastelDaftarBahan,
      Colors.black,
      0.35,
    )!;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: Stack(
        children: [
          // Sentuhan gradasi lembut di bagian atas layar
          Container(
            height: 240,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  pastelDaftarBahan.withOpacity(0.22),
                  const Color(0xFFF6F7F9),
                ],
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar: Profil Pill & Ikon Notifikasi di pojok kanan atas
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        elevation: 0,
                        child: InkWell(
                          onTap: _bukaProfile,
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.black.withOpacity(0.06),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor: pastelDaftarBahan
                                      .withOpacity(0.24),
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 20,
                                    color: darkAccentDaftarBahan,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 160,
                                  ),
                                  child: Text(
                                    displayName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E1E1E),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_right_rounded,
                                  size: 18,
                                  color: Colors.grey.shade500,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Tombol Ikon Notifikasi Pojok Kanan Atas
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        elevation: 0,
                        child: InkWell(
                          onTap: _bukaNotifikasi,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.black.withOpacity(0.06),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  Icons.notifications_none_rounded,
                                  size: 23,
                                  color: darkAccentDaftarBahan,
                                ),
                                if (_hasUnreadNotif)
                                  Positioned(
                                    top: 11,
                                    right: 12,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: pastelRiwayat,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Header Brand & Tagline
                  const Text(
                    'SisaIn',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF141414),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kelola stok bahan makanan mentah Anda dalam satu aplikasi agar tetap segar dan minim terbuang.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Colors.grey.shade600,
                      height: 1.45,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Label Bagian Menu
                  Text(
                    'Menu Utama',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 1. Hero Card: Daftar Bahan (Full Width)
                  _buildHeroMenuCard(
                    title: 'Daftar Bahan',
                    subtitle: 'Pantau masa simpan & kelola stok bahan aktif',
                    icon: Icons.kitchen_rounded,
                    accentColor: pastelDaftarBahan,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DaftarBahanPage(user: _currentUser),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  // 2. Bento Row: Riwayat & Resep (2 Kolom)
                  Row(
                    children: [
                      Expanded(
                        child: _buildBentoSquareCard(
                          title: 'Riwayat',
                          subtitle: 'Catatan bahan selesai & terabaikan',
                          icon: Icons.history_rounded,
                          accentColor: pastelRiwayat,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    RiwayatPage(user: _currentUser),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildBentoSquareCard(
                          title: 'Resep',
                          subtitle: 'Ide olahan dari bahan yang tersedia',
                          icon: Icons.restaurant_menu_rounded,
                          accentColor: pastelResep,
                          onTap: () => _showPageSnackbar(context, 'Resep'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 3. Wide Card: Statistik (Full Width)
                  _buildWideMenuCard(
                    title: 'Statistik Penyimpanan',
                    subtitle: 'Analisis efisiensi pengelolaan bahan bulanan',
                    icon: Icons.bar_chart_rounded,
                    accentColor: pastelStatistik,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              StatistikPage(user: _currentUser),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu Utama (Daftar Bahan) dengan highlight warna lembut & watermark ikon
  Widget _buildHeroMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accentColor,
                Color.lerp(accentColor, Colors.black, 0.14)!,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // Dekorasi ikon besar transparan di latar kanan bawah
                Positioned(
                  right: -14,
                  bottom: -18,
                  child: Icon(
                    icon,
                    size: 115,
                    color: Colors.white.withOpacity(0.16),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.24),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(icon, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.white.withOpacity(0.92),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: Color.lerp(accentColor, Colors.black, 0.25),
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
    );
  }

  /// Kartu Kotak Bento 2 Kolom (Riwayat & Resep)
  Widget _buildBentoSquareCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: accentColor.withOpacity(0.15),
        child: Container(
          height: 162,
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accentColor.withOpacity(0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      color: Color.lerp(accentColor, Colors.black, 0.28),
                      size: 24,
                    ),
                  ),
                  Icon(
                    Icons.north_east_rounded,
                    size: 18,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E1E1E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Kartu Lebar (Statistik Penyimpanan)
  Widget _buildWideMenuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: accentColor.withOpacity(0.15),
        child: Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accentColor.withOpacity(0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: Color.lerp(accentColor, Colors.black, 0.28),
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';

// import '../models/user.dart';
// import '../widgets/menu_card.dart';
// import 'daftar_bahan_page.dart';
// import 'profile_page.dart';
// import 'riwayat_page.dart';
// import 'statistik_page.dart';

// class HomePage extends StatefulWidget {
//   final User user;

//   const HomePage({super.key, required this.user});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   late User _currentUser;

//   static const Color pastelDaftarBahan = Color(0xFF81C784);
//   static const Color pastelRiwayat = Color(0xFF64B5F6);
//   static const Color pastelResep = Color(0xFFFFB74D);
//   static const Color pastelStatistik = Color(0xFFBA68C8);

//   @override
//   void initState() {
//     super.initState();
//     _currentUser = widget.user;
//   }

//   String get displayName => _currentUser.username;

//   void _showPageSnackbar(BuildContext context, String title) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Membuka halaman: $title'),
//         duration: const Duration(seconds: 1),
//       ),
//     );
//   }

//   Future<void> _bukaProfile() async {
//     final updatedUser = await Navigator.push<User>(
//       context,
//       MaterialPageRoute(builder: (context) => ProfilePage(user: _currentUser)),
//     );

//     if (updatedUser != null && mounted) {
//       setState(() {
//         _currentUser = updatedUser;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F8F8),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Row(
//                 children: [
//                   InkWell(
//                     onTap: _bukaProfile,
//                     borderRadius: BorderRadius.circular(24),
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(
//                         vertical: 4.0,
//                         horizontal: 4.0,
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           CircleAvatar(
//                             radius: 20,
//                             backgroundColor: Colors.grey.shade300,
//                             child: const Icon(Icons.person, color: Colors.grey),
//                           ),
//                           const SizedBox(width: 12),
//                           Text(
//                             displayName,
//                             style: const TextStyle(
//                               fontSize: 15,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
//               const Text(
//                 'SisaIn',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Kelola stok bahan makanan mentah anda\ndalam satu aplikasi',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.grey.shade600,
//                   height: 1.3,
//                 ),
//               ),
//               const SizedBox(height: 32),
//               Expanded(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       // Card Daftar Bahan
//                       SizedBox(
//                         height: 120,
//                         width: double.infinity,
//                         child: MenuCard(
//                           title: 'Daftar Bahan',
//                           color: pastelDaftarBahan,
//                           onTap: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) =>
//                                     DaftarBahanPage(user: _currentUser),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: SizedBox(
//                               height: 140,
//                               child: MenuCard(
//                                 title: 'Riwayat',
//                                 color: pastelRiwayat,
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) =>
//                                           RiwayatPage(user: _currentUser),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 16),
//                           Expanded(
//                             child: SizedBox(
//                               height: 140,
//                               child: MenuCard(
//                                 title: 'Resep',
//                                 color: pastelResep,
//                                 onTap: () =>
//                                     _showPageSnackbar(context, 'Resep'),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//                       SizedBox(
//                         height: 120,
//                         width: double.infinity,
//                         child: MenuCard(
//                           title: 'Statistik',
//                           color: pastelStatistik,
//                           onTap: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) =>
//                                     StatistikPage(user: _currentUser),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
