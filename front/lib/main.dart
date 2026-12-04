import 'package:flutter/material.dart';

import 'models/user.dart';
import 'services/notification_service.dart';
import 'services/session_service.dart';
import 'screens/login_page.dart';
import 'screens/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  final User? savedUser = await SessionService.getUser();
  runApp(NoteStokBahanApp(initialUser: savedUser));
}

class NoteStokBahanApp extends StatelessWidget {
  final User? initialUser;

  const NoteStokBahanApp({super.key, this.initialUser});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Note Stok Bahan',
      debugShowCheckedModeBanner: false,
      navigatorKey: NotificationService.navigatorKey,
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
      home: initialUser != null
          ? HomePage(user: initialUser!)
          : const LoginPage(),
    );
  }
}
