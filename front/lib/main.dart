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
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF1E1E1E),
          onPrimary: Colors.white,
          secondary: Color(0xFF424242),
          onSecondary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black87,
          surfaceTint: Colors.transparent,
          surfaceContainer: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainerLowest: Colors.white,
          surfaceContainerHigh: Colors.white,
          surfaceContainerHighest: Colors.white,
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: Colors.black87),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

// import 'package:flutter/material.dart';

// import 'screens/login_page.dart';

// void main() {
//   runApp(const NoteStokBahanApp());
// }

// class NoteStokBahanApp extends StatelessWidget {
//   const NoteStokBahanApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Note Stok Bahan',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         useMaterial3: true,
//         fontFamily: 'Roboto', // Menggunakan font bawaan/standar
//         scaffoldBackgroundColor: const Color(0xFFF8F8F8),
//       ),
//       home: const LoginPage(),
//     );
//   }
// }
