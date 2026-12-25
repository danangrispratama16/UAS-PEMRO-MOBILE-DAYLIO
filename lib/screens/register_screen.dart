import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../data/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;
  bool _hidePass = true;

  @override
  void dispose() {
    _usernameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final username = _usernameC.text.trim();
    try {
      await _auth.register(
        username: username,
        email: _emailC.text.trim(),
        password: _passC.text,
      );
      if (!mounted) return;
      showAppSnackBar(context, 'Selamat datang, $username!');
      // Balik ke root, AuthGate otomatis nampilin halaman utama
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, AuthService.errorMessage(e),
          type: AppSnackType.error);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'Terjadi kesalahan, coba lagi',
          type: AppSnackType.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _eye(String label) => InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          icon: Icon(_hidePass ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _hidePass = !_hidePass),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Buat akun',
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Datamu tersimpan aman per akun',
                      style: TextStyle(color: AppColors.textMuted)),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _usernameC,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Username'),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.length < 3) return 'Minimal 3 karakter';
                      if (s.contains(' ')) return 'Tidak boleh pakai spasi';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailC,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Email tidak valid'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passC,
                    obscureText: _hidePass,
                    textInputAction: TextInputAction.next,
                    decoration: _eye('Password'),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Minimal 6 karakter'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmC,
                    obscureText: _hidePass,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _loading ? null : _submit(),
                    decoration: _eye('Konfirmasi password'),
                    validator: (v) =>
                        v != _passC.text ? 'Password tidak sama' : null,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _loading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.heather,
                        foregroundColor: AppColors.ink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.ink,
                              ),
                            )
                          : const Text('Daftar',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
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