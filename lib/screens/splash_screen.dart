import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../config/app_info.dart';
import '../widgets/app_logo.dart';
import 'auth_gate.dart';

/// Animasi pembuka, lalu otomatis lanjut ke AuthGate:
/// sudah login -> Beranda, belum login -> halaman Login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _in,
    curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
  );
  late final Animation<double> _logoScale = Tween<double>(
    begin: 0.6,
    end: 1.0,
  ).animate(CurvedAnimation(
    parent: _in,
    curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
  ));
  late final Animation<double> _titleFade = CurvedAnimation(
    parent: _in,
    curve: const Interval(0.4, 0.75, curve: Curves.easeOut),
  );
  late final Animation<Offset> _titleSlide = Tween<Offset>(
    begin: const Offset(0, 0.3),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _in,
    curve: const Interval(0.4, 0.75, curve: Curves.easeOutCubic),
  ));
  late final Animation<double> _tagFade = CurvedAnimation(
    parent: _in,
    curve: const Interval(0.65, 1.0, curve: Curves.easeOut),
  );

  // Saat keluar: isi splash memudar dan sedikit membesar.
  late final Animation<double> _outFade =
      Tween<double>(begin: 1, end: 0).animate(_out);
  late final Animation<double> _outScale =
      Tween<double>(begin: 1, end: 1.05).animate(_out);

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await _in.forward();
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    await _out.forward();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const AuthGate(),
      ),
    );
  }

  @override
  void dispose() {
    _in.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: FadeTransition(
          opacity: _outFade,
          child: ScaleTransition(
            scale: _outScale,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(width: double.infinity),
                  const Spacer(),
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: const AppLogo(size: 160),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeTransition(
                    opacity: _titleFade,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: const Text(
                        kAppName,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FadeTransition(
                    opacity: _tagFade,
                    child: const Text(
                      kAppTagline,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const Spacer(),
                  FadeTransition(
                    opacity: _tagFade,
                    child: const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.heather,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}