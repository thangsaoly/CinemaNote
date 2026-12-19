import 'package:flutter/material.dart';

// Dark "Afterglow" theme.
class AppTheme {
  // colors
  static const Color background = Color(0xFF0E0E14);
  static const Color card = Color(0xFF1E1E2A);
  static const Color border = Color(0xFF2E2E3D);
  static const Color primary = Color(0xFFFF8A5B);
  static const Color textPrimary = Color(0xFFF5F5F8);
  static const Color textSecondary = Color(0xFFB8B8C7);
  static const Color mutedText = Color(0xFF8A8A9C);
  static const Color danger = Color(0xFFEF5350);
  static const Color success = Color(0xFF66BB6A);

  // spacing
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;

  // corners
  static const double radiusSm = 8;
  static const double radiusMd = 12;

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: primary,
        surface: background,
        error: danger,
      ),
      appBarTheme: const AppBarTheme(backgroundColor: background),
      cardTheme: const CardThemeData(color: card),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(radiusMd)),
        ),
      ),
    );
  }
}
