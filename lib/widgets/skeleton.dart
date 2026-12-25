import 'package:material_ui/material_ui.dart';

const _base = Color(0xFFE4DAEF);
const _highlight = Color(0xFFF8F4FC);

/// Efek kilau yang bergerak melintasi semua widget "tulang" di dalamnya.
class Shimmer extends StatefulWidget {
  final Widget child;
  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (rect) {
          final x = -2.4 + 4.4 * _c.value;
          return LinearGradient(
            begin: Alignment(x, -0.3),
            end: Alignment(x + 1.2, 0.3),
            colors: const [_base, _highlight, _base],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(rect);
        },
        child: child,
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final double height;
  const _SkeletonCard({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

/// Placeholder daftar tugas saat data masih dimuat.
class TaskListSkeleton extends StatelessWidget {
  final int count;
  const TaskListSkeleton({super.key, this.count = 5});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: List.generate(count, (_) => const _SkeletonTaskRow()),
        ),
      ),
    );
  }
}

class _SkeletonTaskRow extends StatelessWidget {
  const _SkeletonTaskRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            SkeletonBox(width: 26, height: 26, radius: 13),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 170, height: 14),
                  SizedBox(height: 8),
                  SkeletonBox(width: 100, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder satu halaman penuh (dipakai di Statistik).
class SkeletonPage extends StatelessWidget {
  const SkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 150, height: 32),
            SizedBox(height: 16),
            _SkeletonCard(height: 120),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _SkeletonCard(height: 64)),
                SizedBox(width: 8),
                Expanded(child: _SkeletonCard(height: 64)),
                SizedBox(width: 8),
                Expanded(child: _SkeletonCard(height: 64)),
                SizedBox(width: 8),
                Expanded(child: _SkeletonCard(height: 64)),
              ],
            ),
            SizedBox(height: 12),
            _SkeletonCard(height: 190),
            SizedBox(height: 12),
            _SkeletonCard(height: 150),
          ],
        ),
      ),
    );
  }
}