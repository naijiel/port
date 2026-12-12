import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

/// Mengelola penyimpanan dan penghapusan sesi pengguna serta token JWT secara lokal.
class SessionService {
  static const String _userKey = 'logged_in_user';
  static const String _tokenKey = 'jwt_token';

  /// Menyimpan data [user] dan opsional [token] JWT ke dalam penyimpanan lokal.
  static Future<void> saveUser(User user, {String? token}) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode({
      'id_user': user.idUser,
      'username': user.username,
      'email': user.email,
    });
    await prefs.setString(_userKey, userJson);

    if (token != null && token.isNotEmpty) {
      await prefs.setString(_tokenKey, token);
    }
  }

  /// Menyimpan [token] JWT ke dalam penyimpanan lokal.
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Mengambil token JWT yang tersimpan secara lokal, atau `null` jika tidak tersedia.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Mengambil data [User] yang sedang login dari penyimpanan lokal, atau `null` jika belum ada.
  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);
    if (userString == null || userString.isEmpty) return null;

    final Map<String, dynamic> data = jsonDecode(userString);
    return User.fromJson(data);
  }

  /// Menghapus seluruh data sesi pengguna dan token JWT saat proses logout.
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);
  }
}
