import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Durasi putaran roda dan geser halaman dibuat sama supaya sinkron.
const kNavDuration = Duration(milliseconds: 550);

class NavItem {
  final IconData icon;
  final String label;
  const NavItem(this.icon, this.label);
}

class WheelNav extends StatefulWidget {
  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const WheelNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  @override
  State<WheelNav> createState() => _WheelNavState();
}

class _WheelNavState extends State<WheelNav> with TickerProviderStateMixin {
  static const double _minR = 34; // radius saat mengecil
  static const double _maxR = 160; // radius saat terbuka
  static const double _step = 0.46; // jarak sudut antar ikon (radian)

  late final AnimationController _open;
  late final CurvedAnimation _openAnim;
  late final AnimationController _rot;

  @override
  void initState() {
    super.initState();
    _open = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      reverseDuration: const Duration(milliseconds: 300),
    );
    _openAnim = CurvedAnimation(
      parent: _open,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInOutCubic,
    );
    // nilai _rot = indeks item yang sedang berada di posisi aktif
    _rot = AnimationController(
      vsync: this,
      duration: kNavDuration,
      lowerBound: 0,
      upperBound: (widget.items.length - 1).toDouble(),
      value: widget.currentIndex.toDouble(),
    );
  }

  @override
  void dispose() {
    _openAnim.dispose();
    _open.dispose();
    _rot.dispose();
    super.dispose();
  }

  bool get _isOpen =>
      _open.status == AnimationStatus.forward ||
      _open.status == AnimationStatus.completed;

  void _toggle() => _isOpen ? _open.reverse() : _open.forward();

  Future<void> _select(int i) async {
    if (i != widget.currentIndex) {
      widget.onSelected(i);
      await _rot.animateTo(
        i.toDouble(),
        duration: kNavDuration,
        curve: Curves.easeInOutCubic,
      );
    }
    await Future.delayed(const Duration(milliseconds: 150));
    if (mounted) _open.reverse();
  }

  Widget _buildItem(int i, double rot, double r, double ringR, double tc) {
    final a = (i - rot) * _step; // sudut ikon, 0 = posisi aktif (kanan)
    final cx = ringR * math.cos(a);
    final cy = r + ringR * math.sin(a);
    final near = (1 - (a.abs() / _step)).clamp(0.0, 1.0); // 1 saat aktif
    final size = 38 + 10 * near;
    final opacity = ((tc - 0.35) / 0.65).clamp(0.0, 1.0);

    return Positioned(
      left: cx - size / 2,
      top: cy - size / 2,
      child: Opacity(
        opacity: opacity,
        child: IgnorePointer(
          ignoring: tc < 0.9,
          child: Semantics(
            button: true,
            label: widget.items[i].label,
            child: GestureDetector(
              onTap: () => _select(i),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(Colors.transparent, AppColors.heather, near),
                ),
                child: Icon(
                  widget.items[i].icon,
                  size: 20 + 4 * near,
                  color: Color.lerp(AppColors.mist, AppColors.ink, near),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_openAnim, _rot]),
      builder: (context, _) {
        final t = _openAnim.value;
        final tc = t.clamp(0.0, 1.0);
        final r = _minR + (_maxR - _minR) * t;
        final ringR = r * 0.70;
        final rot = _rot.value;

        return Stack(
          fit: StackFit.expand,
          children: [
            if (!_open.isDismissed)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggle,
                child: ColoredBox(
                  color: AppColors.ink.withValues(alpha: 0.10 * tc),
                ),
              ),
            Align(
              alignment: const Alignment(-1, 0.1),
              child: ClipPath(
                clipper: const _HalfDiscClipper(),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggle,
                  child: SizedBox(
                    width: r,
                    height: 2 * r,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _WheelPainter(
                              radius: r,
                              rotation: rot,
                              openT: tc,
                              step: _step,
                            ),
                          ),
                        ),
                        // ikon halaman aktif saat roda mengecil
                        Positioned(
                          left: r * 0.5 - 12,
                          top: r - 12,
                          child: Opacity(
                            opacity: (1 - tc * 2).clamp(0.0, 1.0),
                            child: Icon(
                              widget.items[widget.currentIndex].icon,
                              size: 24,
                              color: AppColors.heather,
                            ),
                          ),
                        ),
                        if (tc > 0.3)
                          for (var i = 0; i < widget.items.length; i++)
                            _buildItem(i, rot, r, ringR, tc),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Memotong area sentuh jadi setengah lingkaran (bukan kotak).
class _HalfDiscClipper extends CustomClipper<Path> {
  const _HalfDiscClipper();

  @override
  Path getClip(Size size) => Path()
    ..addOval(Rect.fromCircle(
      center: Offset(0, size.height / 2),
      radius: size.height / 2,
    ));

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.radius,
    required this.rotation,
    required this.openT,
    required this.step,
  });

  final double radius;
  final double rotation;
  final double openT;
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(0, radius);
    final rect = Rect.fromCircle(center: c, radius: radius);

    // badan roda
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.center,
          radius: 0.5,
          colors: [Color(0xFF3B2F57), AppColors.ink],
        ).createShader(rect),
    );
    canvas.drawCircle(
      c,
      radius - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.heather.withValues(alpha: 0.55),
    );

    if (openT > 0.3) {
      final a = ((openT - 0.3) / 0.7).clamp(0.0, 1.0);

      // garis skala ikut berputar bersama ikon
      final tick = Paint()
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = AppColors.ash.withValues(alpha: 0.55 * a);
      const n = 48;
      for (var k = 0; k < n; k++) {
        final ang = k * 2 * math.pi / n - rotation * step;
        final long = k % 4 == 0;
        canvas.drawLine(
          c + Offset.fromDirection(ang, radius - 7),
          c + Offset.fromDirection(ang, radius - (long ? 17 : 12)),
          tick,
        );
      }

      // penunjuk posisi aktif
      final pointer = Path()
        ..moveTo(radius - 1, radius - 8)
        ..lineTo(radius - 1, radius + 8)
        ..lineTo(radius - 13, radius)
        ..close();
      canvas.drawPath(
        pointer,
        Paint()..color = AppColors.driedRose.withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) =>
      old.radius != radius ||
      old.rotation != rotation ||
      old.openT != openT;
}