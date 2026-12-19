import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import 'main_shell.dart';
import 'package:flutter/foundation.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _loading = false;

  Future<void> _start() async {
    setState(() => _loading = true);
    try {
      // Pertama kali: buat akun anonim. Selanjutnya pakai yang sudah ada.
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('Auth error: ${e.code} | ${e.message}');
      if (!mounted) return;
      setState(() => _loading = false);
      final message = switch (e.code) {
        'operation-not-allowed' ||
        'admin-restricted-operation' =>
          'Aktifkan login Anonymous di Firebase Console',
        'network-request-failed' => 'Tidak ada koneksi ke server Firebase',
        _ => 'Gagal masuk (${e.code})',
      };
      showAppSnackBar(context, message, type: AppSnackType.error);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppSnackBar(
        context,
        'Terjadi kesalahan, coba lagi',
        type: AppSnackType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              SvgPicture.asset('assets/images/doday-icon.svg', width: 160),
              const SizedBox(height: 24),
              const Text(
                'Do Day',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              const Text(
                'Satu hari, satu daftar.',
                style: TextStyle(fontSize: 15, color: AppColors.textMuted),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _loading ? null : _start,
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
                      : const Text(
                          'Mulai',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}