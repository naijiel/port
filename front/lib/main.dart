import 'package:flutter/material.dart';

import 'screens/login_page.dart';

void main() {
  runApp(const NoteStokBahanApp());
}

class NoteStokBahanApp extends StatelessWidget {
  const NoteStokBahanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Note Stok Bahan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto', // Menggunakan font bawaan/standar
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
      ),
      home: const LoginPage(),
    );
  }
}
