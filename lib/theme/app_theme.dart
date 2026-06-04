import 'package:flutter/material.dart';

class AppTheme {
  // Dark colors
  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color darkSurface = Color(0xFF1A1A1A);
  static const Color darkCard = Color(0xFF242424);

  // Light colors
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFEEEEEE);

  // Common
  static const Color primary = Color(0xFFE8FA5B);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF9E9E9E);

  // Backward compat — dark mode defaults
  static const Color background = darkBackground;
  static const Color surface = darkSurface;
  static const Color card = darkCard;
  static const Color divider = Color(0xFF2C2C2C);

  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor:
      isDark ? darkBackground : lightBackground,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: Colors.black,
        secondary: primary,
        onSecondary: Colors.black,
        error: Colors.red,
        onError: Colors.white,
        surface: isDark ? darkSurface : lightSurface,
        onSurface: isDark ? textPrimary : textPrimaryLight,
      ),
      cardColor: isDark ? darkCard : lightCard,
      fontFamily: 'SF Pro Display',
      appBarTheme: AppBarTheme(
        backgroundColor:
        isDark ? darkBackground : lightBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: isDark ? textPrimary : textPrimaryLight,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(
          color: isDark ? textPrimary : textPrimaryLight,
        ),
      ),
    );
  }
}