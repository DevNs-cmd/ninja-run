import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Primary neon palette
  static const Color neonCyan = Color(0xFF00F5FF);
  static const Color neonPurple = Color(0xFFBF00FF);
  static const Color neonPink = Color(0xFFFF0080);
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color neonOrange = Color(0xFFFF6B00);
  static const Color neonYellow = Color(0xFFFFE000);

  // Background layers
  static const Color bgDark = Color(0xFF020812);
  static const Color bgMedium = Color(0xFF060D1A);
  static const Color bgLight = Color(0xFF0A1628);
  static const Color bgCard = Color(0xFF0D1B30);
  static const Color bgCardGlow = Color(0xFF112040);

  // Glow variants
  static const Color glowCyan = Color(0x5500F5FF);
  static const Color glowPurple = Color(0x55BF00FF);
  static const Color glowPink = Color(0x55FF0080);
  static const Color glowGreen = Color(0x5539FF14);

  // Text
  static const Color textPrimary = Color(0xFFE8F4FD);
  static const Color textSecondary = Color(0xFF8BA4C8);
  static const Color textMuted = Color(0xFF3D5A7A);

  // Game UI
  static const Color healthGreen = Color(0xFF00FF88);
  static const Color dangerRed = Color(0xFFFF2244);
  static const Color coinGold = Color(0xFFFFD700);
  static const Color nitroBlueDark = Color(0xFF001AFF);
  static const Color nitroBlueLight = Color(0xFF00C8FF);

  // Road
  static const Color roadDark = Color(0xFF080E1E);
  static const Color roadStripe = Color(0xFF1A2E4A);
  static const Color laneMarker = Color(0xFF00F5FF);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neonCyan,
        secondary: AppColors.neonPurple,
        tertiary: AppColors.neonPink,
        surface: AppColors.bgCard,
        onPrimary: AppColors.bgDark,
        onSecondary: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
        error: AppColors.dangerRed,
      ),
      textTheme: GoogleFonts.rajdhaniTextTheme().copyWith(
        displayLarge: _orbitron(48, FontWeight.w900, AppColors.neonCyan),
        displayMedium: _orbitron(36, FontWeight.w700, AppColors.textPrimary),
        displaySmall: _orbitron(28, FontWeight.w700, AppColors.textPrimary),
        headlineLarge: _orbitron(24, FontWeight.w700, AppColors.neonCyan),
        headlineMedium: _orbitron(20, FontWeight.w700, AppColors.textPrimary),
        headlineSmall: _orbitron(18, FontWeight.w600, AppColors.textPrimary),
        titleLarge: _rajdhani(20, FontWeight.w600, AppColors.textPrimary),
        titleMedium: _rajdhani(18, FontWeight.w600, AppColors.textSecondary),
        bodyLarge: _rajdhani(16, FontWeight.w400, AppColors.textPrimary),
        bodyMedium: _rajdhani(14, FontWeight.w400, AppColors.textSecondary),
        labelLarge: _rajdhani(14, FontWeight.w600, AppColors.neonCyan),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.neonCyan,
          foregroundColor: AppColors.bgDark,
          textStyle: _orbitron(16, FontWeight.w700, AppColors.bgDark),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.neonCyan, width: 0.5),
        ),
        elevation: 0,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  static TextStyle _orbitron(double size, FontWeight weight, Color color) {
    return GoogleFonts.orbitron(fontSize: size, fontWeight: weight, color: color);
  }

  static TextStyle _rajdhani(double size, FontWeight weight, Color color) {
    return GoogleFonts.rajdhani(fontSize: size, fontWeight: weight, color: color);
  }
}
