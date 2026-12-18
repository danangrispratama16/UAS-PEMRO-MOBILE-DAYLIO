import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.heather,
        onPrimary: AppColors.ink,
        secondary: AppColors.driedRose,
        surface: AppColors.dusk,
        onSurface: AppColors.mist,
        error: AppColors.brick,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.mist,
        displayColor: AppColors.mist,
      ),
    );
  }
}