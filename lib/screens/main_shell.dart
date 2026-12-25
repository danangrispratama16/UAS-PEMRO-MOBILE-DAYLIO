import 'package:material_ui/material_ui.dart';
import '../widgets/drop_in.dart';
import '../widgets/wheel_nav.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _pageController = PageController();
  int _index = 0;

  static const _items = [
    NavItem(Icons.checklist_rounded, 'Beranda'),
    NavItem(Icons.calendar_month_rounded, 'Kalender'),
    NavItem(Icons.bar_chart_rounded, 'Statistik'),
    NavItem(Icons.person_rounded, 'Profil'),
  ];

  static const _pages = <Widget>[
    HomeScreen(),
    CalendarScreen(),
    StatsScreen(),
    ProfileScreen(),
  ];

  void _go(int i) {
    setState(() => _index = i);
    _pageController.animateToPage(
      i,
      duration: kNavDuration,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < _pages.length; i++)
                PageScope(
                  active: _index == i,
                  child: _KeepAlive(child: _pages[i]),
                ),
            ],
          ),
          WheelNav(items: _items, currentIndex: _index, onSelected: _go),
        ],
      ),
    );
  }
}

/// Menjaga state tiap halaman saat berpindah halaman.
class _KeepAlive extends StatefulWidget {
  final Widget child;
  const _KeepAlive({required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}