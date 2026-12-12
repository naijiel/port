import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import 'session_service.dart';

/// Merepresentasikan respons standar dari endpoint autentikasi.
class AuthResponse {
  final bool success;
  final String message;
  final User? user;
  final String? token;
  final bool isNewUser;

  /// Membuat instance [AuthResponse] dengan status dan data hasil autentikasi.
  AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
    this.isNewUser = false,
  });
}

/// Mengelola proses autentikasi pengguna, penyimpanan sesi, dan pembaruan kredensial profil.
class AuthService {
  /// URL dasar untuk endpoint API autentikasi.
  final String baseUrl = 'http://192.168.1.24:8080/v1/auth';

  /// ID klien server OAuth 2.0 untuk verifikasi Google Sign-In.
  static const String googleServerClientId =
      '1042097971776-k5i95an41dcpstk7rbteinmok3e1b5tp.apps.googleusercontent.com';

  Future<dynamic> _authHeaders() async {
    final token = await SessionService.getToken();
    return <String, String>{
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Mendaftarkan akun pengguna baru melalui pemanggilan helper statis.
  static Future<AuthResponse> registerStatic(
    String username,
    String email,
    String password,
  ) async {
    return AuthService().register(username, email, password);
  }

  /// Mendaftarkan pengguna baru dengan [username], [email], dan [password],
  /// lalu menyimpan data sesi serta token JWT secara lokal.
  Future<AuthResponse> register(
    String username,
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        User? user;
        final String? token = data['token'];

        if (data['data'] != null) {
          user = User.fromJson(data['data']);
          await SessionService.saveUser(user, token: token);
        } else if (token != null && token.isNotEmpty) {
          await SessionService.saveToken(token);
        }

        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Registrasi berhasil',
          user: user,
          token: token,
          isNewUser: true,
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Registrasi gagal',
      );
    } catch (e) {
      return AuthResponse(success: false, message: 'Gagal terhubung ke server');
    }
  }

  /// Melakukan login pengguna yang sudah terdaftar melalui pemanggilan helper statis.
  static Future<AuthResponse> loginStatic(String email, String password) async {
    return AuthService().login(email, password);
  }

  /// Mengautentikasi pengguna menggunakan [email] dan [password],
  /// lalu menyimpan profil pengguna serta token JWT ke penyimpanan lokal.
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        User? user;
        final String? token = data['token'];

        if (data['data'] != null) {
          user = User.fromJson(data['data']);
          await SessionService.saveUser(user, token: token);
        } else if (token != null && token.isNotEmpty) {
          await SessionService.saveToken(token);
        }

        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Login berhasil',
          user: user,
          token: token,
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Email atau password salah',
      );
    } catch (e) {
      return AuthResponse(success: false, message: 'Gagal terhubung ke server');
    }
  }

  /// Memulai autentikasi Google Sign-In melalui pemanggilan helper statis.
  static Future<AuthResponse> loginWithGoogleStatic() async {
    return AuthService().loginWithGoogle();
  }

  /// Mengautentikasi pengguna melalui Google Sign-In, menukarkan token ID Google
  /// ke backend, lalu menyimpan data sesi dan token JWT.
  Future<AuthResponse> loginWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;

      await googleSignIn.initialize(serverClientId: googleServerClientId);

      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      final GoogleSignInAuthentication authentication =
          googleUser.authentication;

      final String? idToken = authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        return AuthResponse(
          success: false,
          message: 'Google tidak memberikan ID token',
        );
      }

      final response = await http.post(
        Uri.parse('$baseUrl/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_token': idToken}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        User? user;
        final String? token = data['token'];

        if (data['data'] != null) {
          user = User.fromJson(data['data']);
          await SessionService.saveUser(user, token: token);
        } else if (token != null && token.isNotEmpty) {
          await SessionService.saveToken(token);
        }

        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Login Google berhasil',
          user: user,
          token: token,
          isNewUser: data['is_new_user'] ?? false,
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Login Google gagal',
      );
    } on GoogleSignInException catch (e) {
      return AuthResponse(
        success: false,
        message: e.description ?? 'Google Sign-In gagal',
      );
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Gagal melakukan login dengan Google',
      );
    }
  }

  /// Memperbarui username pengguna yang sedang terautentikasi menjadi [newUsername].
  Future<AuthResponse> updateUsername(int idUser, String newUsername) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/username'),
        headers: await _authHeaders(),
        body: jsonEncode({'username': newUsername}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        User? user;
        if (data['data'] != null) {
          user = User.fromJson(data['data']);
          await SessionService.saveUser(user);
        }
        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Username berhasil diperbarui',
          user: user,
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Gagal memperbarui username',
      );
    } catch (e) {
      return AuthResponse(success: false, message: 'Gagal terhubung ke server');
    }
  }

  /// Memperbarui kata sandi pengguna dari [oldPassword] menjadi [newPassword].
  Future<AuthResponse> updatePassword(
    int idUser,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/password'),
        headers: await _authHeaders(),
        body: jsonEncode({
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Kata sandi berhasil diperbarui',
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Gagal memperbarui kata sandi',
      );
    } catch (e) {
      return AuthResponse(success: false, message: 'Gagal terhubung ke server');
    }
  }
}
