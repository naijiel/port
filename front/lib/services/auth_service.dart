import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';

class AuthResponse {
  final bool success;
  final String message;
  final User? user;
  final bool isNewUser;

  AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.isNewUser = false,
  });
}

class AuthService {
  final String baseUrl = 'http://192.168.1.116:8080/v1/auth';

  static const String googleServerClientId =
      '1042097971776-k5i95an41dcpstk7rbteinmok3e1b5tp.apps.googleusercontent.com';

  static Future<AuthResponse> registerStatic(
    String username,
    String email,
    String password,
  ) async {
    return AuthService().register(username, email, password);
  }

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

      print('=== DEBUG REGISTER ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        User? user;

        if (data['data'] != null) {
          user = User.fromJson(data['data']);
        }

        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Registrasi berhasil',
          user: user,
          isNewUser: true,
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Registrasi gagal',
      );
    } catch (e) {
      print('=== ERROR REGISTER ===');
      print(e);

      return AuthResponse(success: false, message: 'Gagal terhubung ke server');
    }
  }

  static Future<AuthResponse> loginStatic(String email, String password) async {
    return AuthService().login(email, password);
  }

  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('=== DEBUG LOGIN ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        User? user;

        if (data['data'] != null) {
          user = User.fromJson(data['data']);
        }

        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Login berhasil',
          user: user,
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Email atau password salah',
      );
    } catch (e) {
      print('=== ERROR LOGIN ===');
      print(e);

      return AuthResponse(success: false, message: 'Gagal terhubung ke server');
    }
  }

  static Future<AuthResponse> loginWithGoogleStatic() async {
    return AuthService().loginWithGoogle();
  }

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

      print('=== DEBUG GOOGLE LOGIN ===');
      print('Google email: ${googleUser.email}');
      print('Google ID: ${googleUser.id}');
      print('ID token berhasil didapat');

      final response = await http.post(
        Uri.parse('$baseUrl/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_token': idToken}),
      );

      print('=== DEBUG GOOGLE BACKEND ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        User? user;

        if (data['data'] != null) {
          user = User.fromJson(data['data']);
        }

        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Login Google berhasil',
          user: user,
          isNewUser: data['is_new_user'] ?? false,
        );
      }

      return AuthResponse(
        success: false,
        message: data['message'] ?? 'Login Google gagal',
      );
    } on GoogleSignInException catch (e) {
      print('=== GOOGLE SIGN-IN ERROR ===');
      print('Code: ${e.code}');
      print('Description: ${e.description}');

      return AuthResponse(
        success: false,
        message: e.description ?? 'Google Sign-In gagal',
      );
    } catch (e) {
      print('=== ERROR GOOGLE LOGIN ===');
      print(e);

      return AuthResponse(
        success: false,
        message: 'Gagal melakukan login dengan Google',
      );
    }
  }

  Future<AuthResponse> updateUsername(int idUser, String newUsername) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/username'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_user': idUser, 'username': newUsername}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        User? user;
        if (data['data'] != null) {
          user = User.fromJson(data['data']);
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

  Future<AuthResponse> updatePassword(
    int idUser,
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id_user': idUser,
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
