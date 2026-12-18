import 'package:flutter/material.dart';

class AppColors {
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

  static const bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ink, Color(0xFF2A2040), Color(0xFF43284A)],
  );
}