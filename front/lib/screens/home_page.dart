import 'package:flutter/material.dart';

import '../models/user.dart';
import '../widgets/menu_card.dart';
import 'daftar_bahan_page.dart';
import 'riwayat_page.dart';
import 'statistik_page.dart';

class HomePage extends StatelessWidget {
  final User user;

  const HomePage({super.key, required this.user});

  String get displayName => user.username;

  static const Color pastelDaftarBahan = Color(0xFF81C784);
  static const Color pastelRiwayat = Color(0xFF64B5F6);
  static const Color pastelResep = Color(0xFFFFB74D);
  static const Color pastelStatistik = Color(0xFFBA68C8);

  void _showPageSnackbar(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka halaman: $title'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey.shade300,
                    child: const Icon(Icons.person, color: Colors.grey),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'SisaIn',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kelola stok bahan makanan mentah anda\ndalam satu aplikasi',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Card Daftar Bahan
                      SizedBox(
                        height: 120,
                        width: double.infinity,
                        child: MenuCard(
                          title: 'Daftar Bahan',
                          color: pastelDaftarBahan,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DaftarBahanPage(user: user),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 140,
                              child: MenuCard(
                                title: 'Riwayat',
                                color: pastelRiwayat,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          RiwayatPage(user: user),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SizedBox(
                              height: 140,
                              child: MenuCard(
                                title: 'Resep',
                                color: pastelResep,
                                onTap: () =>
                                    _showPageSnackbar(context, 'Resep'),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 120,
                        width: double.infinity,
                        child: MenuCard(
                          title: 'Statistik penyimpanan',
                          color: pastelStatistik,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StatistikPage(user: user),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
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

// class HomePage extends StatelessWidget {
//   final User user;

//   const HomePage({super.key, required this.user});

//   // Username berasal dari User yang dikirim setelah proses login/register.
//   // Data ini nantinya berasal dari backend.
//   String get displayName {
//     return user.username;
//   }

//   static const Color pastelDaftarBahan = Color(0xFF81C784);
//   static const Color pastelRiwayat = Color(0xFF64B5F6);
//   static const Color pastelResep = Color(0xFFFFB74D);
//   static const Color pastelStatistik = Color(0xFFBA68C8);

//   void _showPageSnackbar(BuildContext context, String title) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Membuka halaman: $title'),
//         duration: const Duration(seconds: 1),
//       ),
//     );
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
//                   CircleAvatar(
//                     radius: 20,
//                     backgroundColor: Colors.grey.shade300,
//                     child: const Icon(Icons.person, color: Colors.grey),
//                   ),

//                   const SizedBox(width: 12),

//                   Text(
//                     displayName,
//                     style: const TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),

//                   // Tidak ada tombol Logout di HomePage.
//                   //
//                   // Logout nantinya hanya perlu dibuat jika memang
//                   // ada mekanisme/session logout yang sudah ditentukan.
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
//                 'Kelola stok bahan makanan mentah anda\n'
//                 'dalam satu aplikasi',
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
//                       SizedBox(
//                         height: 120,
//                         width: double.infinity,
//                         child: MenuCard(
//                           title: 'Daftar Bahan',
//                           color: pastelDaftarBahan,

//                           // TODO:
//                           // Ganti SnackBar ini dengan Navigator menuju
//                           // screen Daftar Bahan setelah screen tersebut dibuat.
//                           onTap: () =>
//                               _showPageSnackbar(context, 'Daftar Bahan'),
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

//                                 // TODO:
//                                 // Ganti SnackBar ini dengan Navigator menuju
//                                 // screen Riwayat setelah screen tersebut dibuat.
//                                 onTap: () =>
//                                     _showPageSnackbar(context, 'Riwayat'),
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

//                                 // TODO:
//                                 // Ganti SnackBar ini dengan Navigator menuju
//                                 // screen Resep setelah screen tersebut dibuat.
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
//                           title: 'Statistik penyimpanan',
//                           color: pastelStatistik,

//                           // TODO:
//                           // Ganti SnackBar ini dengan Navigator menuju
//                           // screen Statistik setelah screen tersebut dibuat.
//                           onTap: () => _showPageSnackbar(
//                             context,
//                             'Statistik Penyimpanan',
//                           ),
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

// import 'package:flutter/material.dart';

// import '../models/user.dart';
// import '../widgets/menu_card.dart';
// import 'login_page.dart';

// class HomePage extends StatelessWidget {
//   final User? user;

//   const HomePage({super.key, this.user});

//   String get displayName {
//     if (user != null && user!.username.isNotEmpty) {
//       return user!.username;
//     }

//     return 'NamaUser';
//   }

//   static const Color pastelDaftarBahan = Color(0xFF81C784);
//   static const Color pastelRiwayat = Color(0xFF64B5F6);
//   static const Color pastelResep = Color(0xFFFFB74D);
//   static const Color pastelStatistik = Color(0xFFBA68C8);

//   void _showPageSnackbar(BuildContext context, String title) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Membuka halaman: $title'),
//         duration: const Duration(seconds: 1),
//       ),
//     );
//   }

//   void _handleLogout(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Konfirmasi Logout'),
//         content: const Text('Apakah kamu yakin ingin keluar dari akun ini?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Batal'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);

//               Navigator.pushAndRemoveUntil(
//                 context,
//                 MaterialPageRoute(builder: (context) => const LoginPage()),
//                 (route) => false,
//               );
//             },
//             child: const Text('Logout', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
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
//                   CircleAvatar(
//                     radius: 20,
//                     backgroundColor: Colors.grey.shade300,
//                     child: const Icon(Icons.person, color: Colors.grey),
//                   ),
//                   const SizedBox(width: 12),

//                   Text(
//                     displayName,
//                     style: const TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),

//                   const Spacer(),

//                   IconButton(
//                     icon: const Icon(Icons.logout, color: Colors.grey),
//                     tooltip: 'Logout',
//                     onPressed: () => _handleLogout(context),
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
//                 'Kelola stok bahan makanan mentah anda\n'
//                 'dalam satu aplikasi',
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
//                       SizedBox(
//                         height: 120,
//                         width: double.infinity,
//                         child: MenuCard(
//                           title: 'Daftar Bahan',
//                           color: pastelDaftarBahan,
//                           onTap: () =>
//                               _showPageSnackbar(context, 'Daftar Bahan'),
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
//                                 onTap: () =>
//                                     _showPageSnackbar(context, 'Riwayat'),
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
//                           title: 'Statistik penyimpanan',
//                           color: pastelStatistik,
//                           onTap: () => _showPageSnackbar(
//                             context,
//                             'Statistik Penyimpanan',
//                           ),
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
