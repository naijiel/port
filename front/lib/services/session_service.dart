import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

class SessionService {
  static const String _userKey = 'logged_in_user';

  // Simpan data user saat berhasil login
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode({
      'id_user': user.idUser,
      'username': user.username,
      'email': user.email,
    });
    await prefs.setString(_userKey, userJson);
  }

  // Ambil data user saat aplikasi dibuka
  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);
    if (userString == null || userString.isEmpty) return null;

    final Map<String, dynamic> data = jsonDecode(userString);
    return User.fromJson(data);
  }

  // Hapus data user saat tombol Logout ditekan
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
}
