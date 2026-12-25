import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Latar gradien lembut dengan tiga "blob" warna yang melayang pelan.
class GradientBackground extends StatefulWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  State<GradientBackground> createState() => _GradientBackgroundState();
}

class _GradientBackgroundState extends State<GradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _blob(Color color, double size, Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.38),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFBF8FF),
                Color(0xFFF1EAF8),
                Color(0xFFFBEFF2),
              ],
            ),
          ),
        ),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) {
              final t = _c.value * 2 * math.pi;
              return Stack(
                fit: StackFit.expand,
                children: [
                  _blob(
                    AppColors.heather,
                    420,
                    Alignment(-0.95 + 0.25 * math.sin(t), -0.85 + 0.2 * math.cos(t)),
                  ),
                  _blob(
                    AppColors.driedRose,
                    360,
                    Alignment(0.95 + 0.2 * math.cos(t), -0.1 + 0.25 * math.sin(t)),
                  ),
                  _blob(
                    AppColors.verdigris,
                    340,
                    Alignment(-0.3 + 0.3 * math.sin(t + 2), 0.95 + 0.15 * math.cos(t)),
                  ),
                ],
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}