import 'package:material_ui/material_ui.dart';

class AppColors {
  // Palet utama
  static const ink = Color(0xFF15121C);
  static const dusk = Color(0xFF201B2B);
  static const plumSmoke = Color(0xFF2E2740);
  static const mist = Color(0xFFEAE4F0);
  static const ash = Color(0xFF9B93AB);
  static const heather = Color(0xFF9C84C4);
  static const driedRose = Color(0xFFC77D92);
  static const verdigris = Color(0xFF5E9A98);
  static const amber = Color(0xFFD2A05E);
  static const brick = Color(0xFFC25560);

  // Turunan untuk tema terang
  static const textMuted = Color(0xFF6E6680);
  static const track = Color(0xFFE6DFF0);
  static const chip = Color(0xFFEDE7F5);
  static const card = Color(0xCCFFFFFF);
  static const cardBorder = Color(0xFFE6DFF0);

  // Putih lembut dengan campuran tipis heather, rose, dan verdigris
  static const bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFDFCFF),
      Color(0xFFF3EEFA),
      Color(0xFFFAEEF2),
      Color(0xFFEAF3F2),
    ],
    stops: [0.0, 0.45, 0.8, 1.0],
  );
}