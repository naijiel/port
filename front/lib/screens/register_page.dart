import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/google_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _authService = AuthService();

  bool _isObscure = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // REGISTER EMAIL & PASSWORD
  // ============================================================

  Future<void> _handleRegister() async {
    setState(() {
      _errorMessage = null;
    });

    if (_isGoogleLoading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _authService.register(
        _usernameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } else {
        setState(() {
          _errorMessage = response.message;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _cleanErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // GOOGLE REGISTER / LOGIN
  // ============================================================

  Future<void> _handleGoogleRegister() async {
    // Jangan menjalankan Google ketika register biasa sedang berjalan.
    if (_isLoading) {
      return;
    }

    setState(() {
      _errorMessage = null;
      _isGoogleLoading = true;
    });

    try {
      /*
       * Google menggunakan flow yang sama dengan LoginPage.
       *
       * AuthService.loginWithGoogle() bertugas:
       *
       * 1. User memilih akun Google.
       * 2. Mendapatkan credential/token Google.
       * 3. Mengirim token tersebut ke backend Go.
       * 4. Backend memverifikasi token Google.
       * 5. Jika user belum ada di database -> buat user.
       * 6. Jika user sudah ada -> login.
       * 7. Backend mengembalikan token aplikasi.
       *
       * Jadi tidak perlu membuat fungsi Google Register
       * yang berbeda dari Google Login.
       */
      await _authService.loginWithGoogle();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Google Sign-In berhasil'),
          backgroundColor: Colors.green,
        ),
      );

      /*
       * Untuk sementara tidak melakukan Navigator di sini.
       *
       * Setelah Homepage / auth routing sudah diberikan,
       * hasil Google authentication akan diarahkan ke Homepage
       * hanya jika AuthService berhasil mendapatkan token dari backend.
       */
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _cleanErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
        });
      }
    }
  }

  // ============================================================
  // ERROR HANDLER
  // ============================================================

  String _cleanErrorMessage(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }

    return message;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final bool isAnyLoading = _isLoading || _isGoogleLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ==================================================
                  // APP TITLE
                  // ==================================================

                  const Text(
                    'Sisaln',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==================================================
                  // HEADER
                  // ==================================================
                  const Text(
                    'Buat Akun mu',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Lengkapi format berikut untuk membuat akun',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),

                  const SizedBox(height: 32),

                  // ==================================================
                  // ERROR MESSAGE
                  // ==================================================
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ==================================================
                  // USERNAME
                  // ==================================================
                  CustomTextField(
                    controller: _usernameController,
                    hintText: 'username',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Username wajib diisi';
                      }

                      if (value.trim().length < 3) {
                        return 'Username minimal 3 karakter';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  // ==================================================
                  // EMAIL
                  // ==================================================
                  CustomTextField(
                    controller: _emailController,
                    hintText: 'example@mail.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email wajib diisi';
                      }

                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value.trim())) {
                        return 'Format email tidak valid';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  // ==================================================
                  // PASSWORD
                  // ==================================================
                  CustomTextField(
                    controller: _passwordController,
                    hintText: 'password',
                    obscureText: _isObscure,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password wajib diisi';
                      }

                      if (value.length < 6) {
                        return 'Password minimal 6 karakter';
                      }

                      return null;
                    },
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isObscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: isAnyLoading
                          ? null
                          : () {
                              setState(() {
                                _isObscure = !_isObscure;
                              });
                            },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==================================================
                  // REGISTER BUTTON
                  // ==================================================
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isAnyLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(
                          255,
                          131,
                          174,
                          240,
                        ),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Register',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ==================================================
                  // LOGIN LINK
                  // ==================================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      GestureDetector(
                        onTap: isAnyLoading
                            ? null
                            : () {
                                Navigator.pop(context);
                              },
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 131, 174, 240),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ==================================================
                  // OR DIVIDER
                  // ==================================================
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'or',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade300)),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ==================================================
                  // GOOGLE BUTTON
                  // ==================================================
                  GoogleButton(
                    onPressed: isAnyLoading ? null : _handleGoogleRegister,
                    isLoading: _isGoogleLoading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// ```

// ### Yang berubah dari file kamu

// **Bagian paling penting adalah ini:**

// Sebelumnya Register:

// ```dart
// await Future.delayed(
//   const Duration(seconds: 2),
// );
// ```

// Itu **bukan register sungguhan**. Sekarang diganti menjadi:

// ```dart
// await _authService.register(
//   _usernameController.text.trim(),
//   _emailController.text.trim(),
//   _passwordController.text,
// );
// ```

// Jadi nanti alurnya:

// ```text
// RegisterPage
//      ↓
// AuthService.register()
//      ↓
// HTTP POST
//      ↓
// Go Backend
//      ↓
// Database MySQL
//      ↓
// User berhasil dibuat
//      ↓
// kembali ke LoginPage
// ```

// Sedangkan login:

// ```text
// LoginPage
//      ↓
// AuthService.login()
//      ↓
// HTTP POST
//      ↓
// Go Backend
//      ↓
// MySQL cek email/password
//      ↓
// Token
//      ↓
// Homepage
// ```

// Dan Google **tidak perlu dibuat dua sistem berbeda**. Register Google dan Login Google bisa memakai:

// ```dart
// _authService.loginWithGoogle()
// ```

// karena backend bisa menentukan:

// ```text
// Google account
//       ↓
// Backend verifikasi
//       ↓
// Email Google sudah ada?
//    ↙              ↘
//  YA               TIDAK
//  ↓                  ↓
// LOGIN             BUAT USER
//  ↓                  ↓
//       TOKEN
//         ↓
//     Homepage
// ```

// Itu jauh lebih masuk akal daripada membuat `googleRegister()` yang terpisah.

// **Tapi ada satu hal penting:** kode di atas mengharapkan `AuthService` punya method:

// ```dart
// register(username, email, password)
// ```

// Sedangkan file `AuthService` belum kamu kasih. Jadi **jangan langsung panik kalau sekarang IDE menandai `_authService.register` merah**. Kita memang perlu menyesuaikan `AuthService` berikutnya agar method tersebut benar-benar mengarah ke endpoint Go kamu.

// Kalau kamu kirim **`auth_service.dart` sekarang**, aku bisa koreksi bagian itu supaya **Login + Register benar-benar memakai koneksi yang sama**, bukan cuma memperbaiki UI-nya.

// import 'package:flutter/material.dart';

// import '../services/auth_service.dart';
// import '../widgets/custom_text_field.dart';
// import '../widgets/google_button.dart';

// class RegisterPage extends StatefulWidget {
//   const RegisterPage({super.key});

//   @override
//   State<RegisterPage> createState() => _RegisterPageState();
// }

// class _RegisterPageState extends State<RegisterPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _usernameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _authService = AuthService();

//   bool _isObscure = true;
//   bool _isLoading = false;
//   bool _isGoogleLoading = false;
//   String? _errorMessage;

//   @override
//   void dispose() {
//     _usernameController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   // Handle Register Form
//   Future<void> _handleRegister() async {
//     setState(() => _errorMessage = null);

//     if (_formKey.currentState!.validate()) {
//       setState(() => _isLoading = true);

//       try {
//         // Simulasi hit API register ke Go backend
//         // Payload JSON yang dikirim nantinya:
//         // {
//         //   "username": _usernameController.text,
//         //   "email": _emailController.text,
//         //   "password": _passwordController.text
//         // }

//         await Future.delayed(
//           const Duration(seconds: 2),
//         ); // Simulasi request API

//         if (!mounted) return;
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Registrasi Berhasil! Silakan Login.'),
//             backgroundColor: Colors.green,
//           ),
//         );

//         // Setelah berhasil registrasi, arahkan balik ke Login Page
//         Navigator.pop(context);
//       } catch (e) {
//         setState(() {
//           _errorMessage = e.toString().replaceAll('Exception: ', '');
//         });
//       } finally {
//         if (mounted) setState(() => _isLoading = false);
//       }
//     }
//   }

//   // Handle Google Register
//   Future<void> _handleGoogleRegister() async {
//     setState(() {
//       _errorMessage = null;
//       _isGoogleLoading = true;
//     });

//     try {
//       final response = await _authService.loginWithGoogle();
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Google Sign-In Berhasil! Token: ${response.token}'),
//         ),
//       );
//     } catch (e) {
//       setState(() {
//         _errorMessage = e.toString().replaceAll('Exception: ', '');
//       });
//     } finally {
//       if (mounted) setState(() => _isGoogleLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F8F8),
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   // App Title
//                   const Text(
//                     'Sisaln',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black,
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // Header Text
//                   const Text(
//                     'Buat Akun mu',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     'Lengkapi format berikut untuk membuat akun',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
//                   ),
//                   const SizedBox(height: 32),

//                   // Error Message Banner
//                   if (_errorMessage != null) ...[
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.red.shade50,
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.red.shade200),
//                       ),
//                       child: Text(
//                         _errorMessage!,
//                         style: TextStyle(
//                           color: Colors.red.shade700,
//                           fontSize: 13,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                   ],

//                   // 1. Username Input
//                   CustomTextField(
//                     controller: _usernameController,
//                     hintText: 'username',
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return 'Username wajib diisi';
//                       }
//                       if (value.length < 3) {
//                         return 'Username minimal 3 karakter';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 12),

//                   // 2. Email Input
//                   CustomTextField(
//                     controller: _emailController,
//                     hintText: 'example@mail.com',
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return 'Email wajib diisi';
//                       }
//                       if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
//                           .hasMatch(value)) {
//                         return 'Format email tidak valid';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 12),

//                   // 3. Password Input
//                   CustomTextField(
//                     controller: _passwordController,
//                     hintText: 'password',
//                     obscureText: _isObscure,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Password wajib diisi';
//                       }
//                       if (value.length < 6) {
//                         return 'Password minimal 6 karakter';
//                       }
//                       return null;
//                     },
//                     suffixIcon: IconButton(
//                       icon: Icon(
//                         _isObscure
//                             ? Icons.visibility_off_outlined
//                             : Icons.visibility_outlined,
//                         color: Colors.grey,
//                       ),
//                       onPressed: () => setState(() => _isObscure = !_isObscure),
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // Tombol Register
//                   SizedBox(
//                     height: 48,
//                     child: ElevatedButton(
//                       onPressed: _isLoading ? null : _handleRegister,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Color.fromARGB(255, 131, 174, 240),
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: _isLoading
//                           ? const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : const Text(
//                               'Register',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 15,
//                               ),
//                             ),
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   // Link ke Login
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         'Sudah punya akun? ',
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                       GestureDetector(
//                         onTap: () {
//                           // Kembali ke halaman Login
//                           Navigator.pop(context);
//                         },
//                         child: const Text(
//                           'Login',
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.bold,
//                             color: Color.fromARGB(255, 131, 174, 240),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 28),

//                   // Divider "or"
//                   Row(
//                     children: [
//                       Expanded(child: Divider(color: Colors.grey.shade300)),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: Text(
//                           'or',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.grey.shade500,
//                           ),
//                         ),
//                       ),
//                       Expanded(child: Divider(color: Colors.grey.shade300)),
//                     ],
//                   ),
//                   const SizedBox(height: 28),

//                   // Button Google
//                   GoogleButton(
//                     onPressed: _handleGoogleRegister,
//                     isLoading: _isGoogleLoading,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
