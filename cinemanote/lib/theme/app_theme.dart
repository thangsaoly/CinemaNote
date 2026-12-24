import 'package:flutter/material.dart';

class AppTheme {
  static const primary = Colors.deepOrangeAccent;
  static const card = Colors.white12;
  static const mutedText = Colors.white60;

  static final dark = ThemeData(
    fontFamily: 'Inter',
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: primary,
      surface: Colors.black,
      error: Colors.redAccent,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(),
    ),
  );
}
