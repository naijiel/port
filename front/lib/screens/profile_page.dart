import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import 'login_page.dart';

/// Menampilkan halaman profil pengguna serta pengaturan username, kata sandi, dan logout.
class ProfilePage extends StatefulWidget {
  final User user;

  /// Membuat halaman [ProfilePage] untuk mengelola informasi akun [user].
  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  late User _currentUser;
  bool _isSaving = false;

  static const Color _accentColor = Color.fromARGB(255, 131, 174, 240);

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
  }

  void _kembaliKeHome() {
    Navigator.pop(context, _currentUser);
  }

  void _bukaDialogUbahUsername() {
    final controller = TextEditingController(text: _currentUser.username);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Ubah Username',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Username baru',
                hintText: 'Masukkan username',
                filled: true,
                fillColor: const Color(0xFFF8F8F8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _accentColor, width: 1.5),
                ),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Username tidak boleh kosong';
                }
                if (val.trim().length < 3) {
                  return 'Username minimal 3 karakter';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Batal',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final newUsername = controller.text.trim();
                Navigator.pop(ctx);

                await _prosesUpdateUsername(newUsername);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E1E1E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Simpan',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _prosesUpdateUsername(String newUsername) async {
    if (newUsername == _currentUser.username) return;
    if (_currentUser.idUser == null) return;

    setState(() => _isSaving = true);

    final response = await _authService.updateUsername(
      _currentUser.idUser!,
      newUsername,
    );

    if (!mounted) return;

    if (response.success) {
      final updatedUser =
          response.user ?? _currentUser.copyWith(username: newUsername);

      await SessionService.saveUser(updatedUser);

      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _currentUser = updatedUser;
      });
    } else {
      setState(() {
        _isSaving = false;
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response.message),
        backgroundColor: response.success
            ? Colors.blue.shade400
            : Colors.red.shade500,
      ),
    );
  }

  void _bukaDialogPassword() {
    final bool hasPassword = _currentUser.hasPassword;
    final oldPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                hasPassword ? 'Ubah Kata Sandi' : 'Tambahkan Kata Sandi',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!hasPassword) ...[
                        Text(
                          'Atur kata sandi agar kamu juga bisa masuk secara manual menggunakan email.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (hasPassword) ...[
                        TextFormField(
                          controller: oldPassController,
                          obscureText: obscureOld,
                          decoration: InputDecoration(
                            labelText: 'Kata sandi lama',
                            filled: true,
                            fillColor: const Color(0xFFF8F8F8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscureOld
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 20,
                              ),
                              onPressed: () =>
                                  setModalState(() => obscureOld = !obscureOld),
                            ),
                          ),
                          validator: (val) => (val == null || val.isEmpty)
                              ? 'Masukkan kata sandi lama'
                              : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: newPassController,
                        obscureText: obscureNew,
                        decoration: InputDecoration(
                          labelText: 'Kata sandi baru',
                          filled: true,
                          fillColor: const Color(0xFFF8F8F8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscureNew
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20,
                            ),
                            onPressed: () =>
                                setModalState(() => obscureNew = !obscureNew),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Masukkan kata sandi baru';
                          }
                          if (val.length < 6) {
                            return 'Minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: confirmPassController,
                        obscureText: obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Konfirmasi kata sandi baru',
                          filled: true,
                          fillColor: const Color(0xFFF8F8F8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20,
                            ),
                            onPressed: () => setModalState(
                              () => obscureConfirm = !obscureConfirm,
                            ),
                          ),
                        ),
                        validator: (val) {
                          if (val != newPassController.text) {
                            return 'Konfirmasi kata sandi tidak cocok';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final oldPass = hasPassword ? oldPassController.text : '';
                    final newPass = newPassController.text;
                    Navigator.pop(ctx);

                    await _prosesUpdatePassword(oldPass, newPass);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E1E1E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _prosesUpdatePassword(String oldPass, String newPass) async {
    if (_currentUser.idUser == null) return;

    final bool wasAddingPassword = !_currentUser.hasPassword;
    setState(() => _isSaving = true);

    final response = await _authService.updatePassword(
      _currentUser.idUser!,
      oldPass,
      newPass,
    );

    if (!mounted) return;

    if (response.success && wasAddingPassword) {
      final updatedUser = _currentUser.copyWith(hasPassword: true);
      await SessionService.saveUser(updatedUser);

      if (!mounted) return;
      setState(() {
        _currentUser = updatedUser;
        _isSaving = false;
      });
    } else {
      setState(() => _isSaving = false);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          response.success && wasAddingPassword
              ? 'Kata sandi berhasil ditambahkan'
              : response.message,
        ),
        backgroundColor: response.success
            ? Colors.green.shade700
            : Colors.red.shade700,
      ),
    );
  }

  void _konfirmasiLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari sesi aplikasi SisaIn?',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: Colors.grey.shade700)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await SessionService.clearSession();
              try {
                await GoogleSignIn.instance.signOut();
              } catch (_) {}

              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPassword = _currentUser.hasPassword;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _kembaliKeHome();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),
        body: Stack(
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _accentColor.withOpacity(0.35),
                    const Color(0xFFF8F8F8),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            size: 26,
                            color: Colors.black,
                          ),
                          onPressed: _kembaliKeHome,
                        ),
                        const Expanded(
                          child: Text(
                            'Profil',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  if (_isSaving)
                    const LinearProgressIndicator(
                      minHeight: 2,
                      color: _accentColor,
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 12.0,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _accentColor.withOpacity(0.6),
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 52,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _currentUser.username,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _currentUser.email,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _buildProfileActionTile(
                                  icon: Icons.badge_outlined,
                                  title: 'Username',
                                  subtitle: _currentUser.username,
                                  actionLabel: 'Ubah',
                                  onTap: _bukaDialogUbahUsername,
                                ),
                                Divider(
                                  height: 1,
                                  indent: 56,
                                  endIndent: 16,
                                  color: Colors.grey.shade200,
                                ),
                                _buildProfileActionTile(
                                  icon: Icons.email_outlined,
                                  title: 'Email',
                                  subtitle: _currentUser.email,
                                  actionLabel: null,
                                  onTap: null,
                                ),
                                Divider(
                                  height: 1,
                                  indent: 56,
                                  endIndent: 16,
                                  color: Colors.grey.shade200,
                                ),
                                _buildProfileActionTile(
                                  icon: Icons.lock_outline,
                                  title: 'Kata Sandi',
                                  subtitle: hasPassword
                                      ? '••••••••'
                                      : 'Belum diatur',
                                  isMutedSubtitle: !hasPassword,
                                  actionLabel: hasPassword
                                      ? 'Ubah'
                                      : 'Tambahkan',
                                  isPrimaryAction: !hasPassword,
                                  onTap: _bukaDialogPassword,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: _konfirmasiLogout,
                              icon: const Icon(
                                Icons.logout,
                                color: Colors.white,
                                size: 20,
                              ),
                              label: const Text(
                                'Logout',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade600,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String? actionLabel,
    required VoidCallback? onTap,
    bool isMutedSubtitle = false,
    bool isPrimaryAction = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _accentColor.withOpacity(0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.black87, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isMutedSubtitle
                          ? FontWeight.w500
                          : FontWeight.w600,
                      fontStyle: isMutedSubtitle
                          ? FontStyle.italic
                          : FontStyle.normal,
                      color: isMutedSubtitle
                          ? Colors.grey.shade500
                          : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            if (actionLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isPrimaryAction
                      ? _accentColor.withOpacity(0.22)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPrimaryAction
                        ? const Color(0xFF1E3A5F)
                        : Colors.black87,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
