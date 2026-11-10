import 'package:flutter/material.dart';

import 'register_page.dart';
import 'home_page.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/google_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _authService = AuthService();

  bool _isObscure = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOGIN EMAIL & PASSWORD
  // ============================================================

  Future<void> _handleLogin() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;
    if (_isGoogleLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (response.success && response.user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePage(user: response.user!)),
        );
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
  // GOOGLE LOGIN
  // ============================================================

  Future<void> _handleGoogleLogin() async {
    setState(() {
      _errorMessage = null;
    });

    if (_isLoading) return;

    setState(() {
      _isGoogleLoading = true;
    });

    try {
      final response = await _authService.loginWithGoogle();

      if (!mounted) return;

      if (response.success && response.user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePage(user: response.user!)),
        );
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
                    'Login ke Akun mu',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Masukkan email dan password untuk masuk',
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
                  // EMAIL INPUT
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
                  // PASSWORD INPUT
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

                  // ==================================================
                  // FORGOT PASSWORD
                  // ==================================================
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: isAnyLoading
                          ? null
                          : () {
                              // TODO:
                              // Sambungkan ke Forgot Password
                              // setelah page tersedia.
                            },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================================================
                  // LOGIN BUTTON
                  // ==================================================
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isAnyLoading ? null : _handleLogin,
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
                              'Login',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ==================================================
                  // REGISTER
                  // ==================================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'belum punya akun? ',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      GestureDetector(
                        onTap: isAnyLoading
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RegisterPage(),
                                  ),
                                );
                              },
                        child: const Text(
                          'Register',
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
                  // DIVIDER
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
                  // GOOGLE LOGIN
                  // ==================================================
                  GoogleButton(
                    onPressed: isAnyLoading ? null : _handleGoogleLogin,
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

// import 'package:flutter/material.dart';

// import '../services/auth_service.dart';
// import '../widgets/custom_text_field.dart';
// import '../widgets/google_button.dart';
// import 'home_page.dart';
// import 'register_page.dart';

// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});

//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends State<LoginPage> {
//   final _formKey = GlobalKey<FormState>();

//   final TextEditingController _emailController = TextEditingController();

//   final TextEditingController _passwordController = TextEditingController();

//   final AuthService _authService = AuthService();

//   bool _obscurePassword = true;
//   bool _isLoading = false;
//   bool _isGoogleLoading = false;

//   String? _errorMessage;

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   Future<void> _handleLogin() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final response = await _authService.login(
//         _emailController.text.trim(),
//         _passwordController.text,
//       );

//       if (!mounted) return;

//       if (response.success) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text(response.message)));

//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => HomePage(user: response.user),
//           ),
//         );
//       } else {
//         setState(() {
//           _errorMessage = response.message;
//         });
//       }
//     } catch (e) {
//       if (!mounted) return;

//       setState(() {
//         _errorMessage = 'Terjadi kesalahan saat login';
//       });
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _handleGoogleLogin() async {
//     setState(() {
//       _isGoogleLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final response = await _authService.loginWithGoogle();

//       if (!mounted) return;

//       if (response.success) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => HomePage(user: response.user),
//           ),
//         );
//       } else {
//         setState(() {
//           _errorMessage = response.message;
//         });
//       }
//     } catch (e) {
//       if (!mounted) return;

//       setState(() {
//         _errorMessage = 'Gagal melakukan login dengan Google';
//       });
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isGoogleLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const SizedBox(height: 20),

//                   const Text(
//                     'SisaIn',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
//                   ),

//                   const SizedBox(height: 8),

//                   Text(
//                     'Kelola stok bahan makanan mentah\ndalam satu aplikasi',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey.shade600,
//                       height: 1.4,
//                     ),
//                   ),

//                   const SizedBox(height: 40),

//                   const Text(
//                     'Login',
//                     style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                   ),

//                   const SizedBox(height: 8),

//                   Text(
//                     'Masuk ke akun SisaIn kamu',
//                     style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
//                   ),

//                   const SizedBox(height: 24),

//                   CustomTextField(
//                     controller: _emailController,
//                     labelText: 'Email',
//                     hintText: 'Masukkan email',
//                     keyboardType: TextInputType.emailAddress,
//                     prefixIcon: const Icon(Icons.email_outlined),
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return 'Email wajib diisi';
//                       }

//                       if (!value.contains('@')) {
//                         return 'Masukkan email yang valid';
//                       }

//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 16),

//                   CustomTextField(
//                     controller: _passwordController,
//                     labelText: 'Password',
//                     hintText: 'Masukkan password',
//                     obscureText: _obscurePassword,
//                     prefixIcon: const Icon(Icons.lock_outline),
//                     suffixIcon: IconButton(
//                       onPressed: () {
//                         setState(() {
//                           _obscurePassword = !_obscurePassword;
//                         });
//                       },
//                       icon: Icon(
//                         _obscurePassword
//                             ? Icons.visibility_outlined
//                             : Icons.visibility_off_outlined,
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Password wajib diisi';
//                       }

//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 12),

//                   if (_errorMessage != null)
//                     Container(
//                       width: double.infinity,
//                       margin: const EdgeInsets.only(bottom: 16),
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.red.shade50,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Text(
//                         _errorMessage!,
//                         style: TextStyle(
//                           color: Colors.red.shade700,
//                           fontSize: 13,
//                         ),
//                       ),
//                     ),

//                   SizedBox(
//                     height: 50,
//                     child: ElevatedButton(
//                       onPressed: _isLoading ? null : _handleLogin,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.black,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: _isLoading
//                           ? const SizedBox(
//                               width: 22,
//                               height: 22,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : const Text(
//                               'Login',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   Row(
//                     children: [
//                       Expanded(child: Divider(color: Colors.grey.shade300)),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: Text(
//                           'atau',
//                           style: TextStyle(color: Colors.grey.shade600),
//                         ),
//                       ),
//                       Expanded(child: Divider(color: Colors.grey.shade300)),
//                     ],
//                   ),

//                   const SizedBox(height: 20),

//                   GoogleButton(
//                     onPressed: _isGoogleLoading ? null : _handleGoogleLogin,
//                     isLoading: _isGoogleLoading,
//                   ),

//                   const SizedBox(height: 24),

//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         'Belum punya akun? ',
//                         style: TextStyle(color: Colors.grey.shade600),
//                       ),
//                       TextButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => const RegisterPage(),
//                             ),
//                           );
//                         },
//                         child: const Text(
//                           'Register',
//                           style: TextStyle(fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 20),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
