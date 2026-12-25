import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Diisi oleh MainShell supaya tiap halaman tahu kapan dia sedang aktif.
class PageScope extends InheritedWidget {
  final bool active;
  const PageScope({super.key, required this.active, required super.child});

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PageScope>()?.active ?? true;

  @override
  bool updateShouldNotify(PageScope old) => old.active != active;
}

/// Widget "jatuh" dari atas dan memantul. Animasinya diulang setiap kali
/// halaman tempatnya berada dibuka lagi lewat roda navigasi.
class DropIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double fall; // jarak jatuh dalam piksel
  final bool bounce;

  const DropIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.fall = 80,
    this.bounce = true,
  });

  @override
  State<DropIn> createState() => _DropInState();
}

class _DropInState extends State<DropIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
  );
  late final Animation<double> _drop = CurvedAnimation(
    parent: _c,
    curve: widget.bounce ? Curves.bounceOut : Curves.easeOutCubic,
  );
  Timer? _timer;
  bool? _wasActive;

  void _play() {
    _timer?.cancel();
    _c.value = 0;
    _timer = Timer(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = PageScope.isActive(context);
    if (_wasActive == null) {
      if (active) _play();
    } else if (active && !_wasActive!) {
      _play();
    }
    _wasActive = active;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(
          offset: Offset(0, -(1 - _drop.value) * widget.fall),
          child: child,
        ),
      ),
    );
  }
}

/// Pengganti ListView biasa: setiap anaknya jatuh bergantian dari atas.
class DropListView extends StatelessWidget {
  final EdgeInsetsGeometry? padding;
  final List<Widget> children;
  final Duration step;

  const DropListView({
    super.key,
    this.padding,
    required this.children,
    this.step = const Duration(milliseconds: 80),
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: padding,
      children: [
        for (var i = 0; i < children.length; i++)
          DropIn(delay: step * math.min(i, 8), child: children[i]),
      ],
    );
  }
}