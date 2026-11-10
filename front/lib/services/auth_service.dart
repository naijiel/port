import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';

class AuthResponse {
  final bool success;
  final String message;
  final User? user;

  AuthResponse({required this.success, required this.message, this.user});
}

class AuthService {
  final String baseUrl = 'http://192.168.1.35:8080/v1/auth';

  // Web OAuth Client ID.
  // Digunakan sebagai serverClientId agar ID token
  // yang diterima backend memiliki audience yang benar.
  static const String googleServerClientId =
      '1042097971776-k5i95an41dcpstk7rbteinmok3e1b5tp.apps.googleusercontent.com';

  // ============================================================
  // REGISTER
  // ============================================================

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

  // ============================================================
  // LOGIN
  // ============================================================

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

  // ============================================================
  // GOOGLE LOGIN / GOOGLE REGISTER
  // ============================================================

  static Future<AuthResponse> loginWithGoogleStatic() async {
    return AuthService().loginWithGoogle();
  }

  Future<AuthResponse> loginWithGoogle() async {
    try {
      // ----------------------------------------------------------
      // 1. Ambil instance Google Sign-In
      // ----------------------------------------------------------

      final GoogleSignIn googleSignIn = GoogleSignIn.instance;

      // ----------------------------------------------------------
      // 2. Initialize Google Sign-In
      // ----------------------------------------------------------

      await googleSignIn.initialize(serverClientId: googleServerClientId);

      // ----------------------------------------------------------
      // 3. Tampilkan proses login Google
      // ----------------------------------------------------------

      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      // ----------------------------------------------------------
      // 4. Ambil ID Token
      // ----------------------------------------------------------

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

      // ----------------------------------------------------------
      // 5. Kirim ID Token ke backend Go
      // ----------------------------------------------------------

      final response = await http.post(
        Uri.parse('$baseUrl/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_token': idToken}),
      );

      print('=== DEBUG GOOGLE BACKEND ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      final data = jsonDecode(response.body);

      // ----------------------------------------------------------
      // 6. Backend berhasil login / register Google
      // ----------------------------------------------------------

      if (response.statusCode == 200) {
        User? user;

        if (data['data'] != null) {
          user = User.fromJson(data['data']);
        }

        return AuthResponse(
          success: true,
          message: data['message'] ?? 'Login Google berhasil',
          user: user,
        );
      }

      // ----------------------------------------------------------
      // 7. Backend menolak Google login
      // ----------------------------------------------------------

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
}

// import 'dart:convert';

// import 'package:http/http.dart' as http;

// import '../models/user.dart';

// class AuthResponse {
//   final bool success;
//   final String message;
//   final User? user;

//   AuthResponse({required this.success, required this.message, this.user});
// }

// class AuthService {
//   final String baseUrl = 'http://192.168.1.35:8080/v1/auth';

//   // ============================================================
//   // REGISTER
//   // ============================================================

//   static Future<AuthResponse> registerStatic(
//     String username,
//     String email,
//     String password,
//   ) async {
//     return AuthService().register(username, email, password);
//   }

//   Future<AuthResponse> register(
//     String username,
//     String email,
//     String password,
//   ) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/register'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'username': username,
//           'email': email,
//           'password': password,
//         }),
//       );

//       print('=== DEBUG REGISTER ===');
//       print('Status: ${response.statusCode}');
//       print('Body: ${response.body}');

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         User? user;

//         if (data['data'] != null) {
//           user = User.fromJson(data['data']);
//         }

//         return AuthResponse(
//           success: true,
//           message: data['message'] ?? 'Registrasi berhasil',
//           user: user,
//         );
//       }

//       return AuthResponse(
//         success: false,
//         message: data['message'] ?? 'Registrasi gagal',
//       );
//     } catch (e) {
//       print('=== ERROR REGISTER ===');
//       print(e);

//       return AuthResponse(success: false, message: 'Gagal terhubung ke server');
//     }
//   }

//   // ============================================================
//   // LOGIN
//   // ============================================================

//   static Future<AuthResponse> loginStatic(String email, String password) async {
//     return AuthService().login(email, password);
//   }

//   Future<AuthResponse> login(String email, String password) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/login'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'email': email, 'password': password}),
//       );

//       print('=== DEBUG LOGIN ===');
//       print('Status: ${response.statusCode}');
//       print('Body: ${response.body}');

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200) {
//         User? user;

//         /*
//          * Backend diharapkan mengirim data user seperti:
//          *
//          * data: {
//          *   id_user: ...,
//          *   username: ...,
//          *   email: ...
//          * }
//          *
//          * Data tersebut kemudian diubah menjadi User.
//          */
//         if (data['data'] != null) {
//           user = User.fromJson(data['data']);
//         }

//         return AuthResponse(
//           success: true,
//           message: data['message'] ?? 'Login berhasil',
//           user: user,
//         );
//       }

//       return AuthResponse(
//         success: false,
//         message: data['message'] ?? 'Email atau password salah',
//       );
//     } catch (e) {
//       print('=== ERROR LOGIN ===');
//       print(e);

//       return AuthResponse(success: false, message: 'Gagal terhubung ke server');
//     }
//   }

//   // ============================================================
//   // GOOGLE LOGIN / GOOGLE REGISTER
//   // ============================================================

//   static Future<AuthResponse> loginWithGoogleStatic() async {
//     return AuthService().loginWithGoogle();
//   }

//   Future<AuthResponse> loginWithGoogle() async {
//     /*
//      * TODO:
//      *
//      * Google Sign-In belum disambungkan ke backend.
//      *
//      * Alur yang nantinya digunakan:
//      *
//      * Google Sign-In
//      *       ↓
//      * Google credential / ID token
//      *       ↓
//      * AuthService
//      *       ↓
//      * POST ke backend Go
//      *       ↓
//      * Backend memverifikasi Google token
//      *       ↓
//      * Backend mencari / membuat user
//      *       ↓
//      * Backend mengembalikan data User
//      *       ↓
//      * AuthResponse.user
//      *
//      * Endpoint dan format request Google belum ditentukan
//      * karena backend Go belum kita sesuaikan.
//      */

//     return AuthResponse(
//       success: false,
//       message: 'Google Sign-In belum tersedia',
//     );
//   }
// }
// ```

// import 'dart:convert';

// import 'package:http/http.dart' as http;

// import '../models/user.dart';

// class AuthResponse {
//   final bool success;
//   final String message;
//   final User? user;

//   AuthResponse({required this.success, required this.message, this.user});
// }

// class AuthService {
//   final String baseUrl = 'http://192.168.1.35:8080/v1/auth';

//   static Future<AuthResponse> registerStatic(
//     String username,
//     String email,
//     String password,
//   ) async {
//     return AuthService().register(username, email, password);
//   }

//   Future<AuthResponse> register(
//     String username,
//     String email,
//     String password,
//   ) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/register'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'username': username,
//           'email': email,
//           'password': password,
//         }),
//       );

//       print('=== DEBUG REGISTER ===');
//       print('Status: ${response.statusCode}');
//       print('Body: ${response.body}');

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200) {
//         User? user;

//         if (data['data'] != null) {
//           user = User.fromJson(data['data']);
//         }

//         return AuthResponse(
//           success: true,
//           message: data['message'] ?? 'Registrasi berhasil',
//           user: user,
//         );
//       }

//       return AuthResponse(
//         success: false,
//         message: data['message'] ?? 'Registrasi gagal',
//       );
//     } catch (e) {
//       print('=== ERROR REGISTER ===');
//       print(e);

//       return AuthResponse(success: false, message: 'Gagal terhubung ke server');
//     }
//   }

//   static Future<AuthResponse> loginStatic(String email, String password) async {
//     return AuthService().login(email, password);
//   }

//   Future<AuthResponse> login(String email, String password) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/login'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'email': email, 'password': password}),
//       );

//       print('=== DEBUG LOGIN ===');
//       print('Status: ${response.statusCode}');
//       print('Body: ${response.body}');

//       final data = jsonDecode(response.body);

//       if (response.statusCode == 200) {
//         User? user;

//         // Backend mengirim:
//         // data: {
//         //   id_user: ...,
//         //   username: ...,
//         //   email: ...
//         // }
//         if (data['data'] != null) {
//           user = User.fromJson(data['data']);
//         }

//         return AuthResponse(
//           success: true,
//           message: data['message'] ?? 'Login berhasil',
//           user: user,
//         );
//       }

//       return AuthResponse(
//         success: false,
//         message: data['message'] ?? 'Email atau password salah',
//       );
//     } catch (e) {
//       print('=== ERROR LOGIN ===');
//       print(e);

//       return AuthResponse(success: false, message: 'Gagal terhubung ke server');
//     }
//   }

//   static Future<AuthResponse> loginWithGoogleStatic() async {
//     return AuthService().loginWithGoogle();
//   }

//   Future<AuthResponse> loginWithGoogle() async {
//     return AuthResponse(
//       success: false,
//       message: 'Google Sign-In belum tersedia',
//     );
//   }
// }
