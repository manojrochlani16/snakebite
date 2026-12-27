import 'package:flutter/material.dart';

class SnakeBiteTheme {
  static const primary = Color(0xFF1B5E20);
  static const primaryLight = Color(0xFF4C8C4A);
  static const primaryDark = Color(0xFF003300);
  static const accent = Color(0xFFFF6F00);
  static const accentLight = Color(0xFFFFA040);
  static const surface = Color(0xFFFAFAF5);
  static const boardBg = Color(0xFFEFEFD0);
  static const snakeColor = Color(0xFF2E7D32);
  static const ladderColor = Color(0xFFBF360C);
  static const textDark = Color(0xFF1A1A1A);
  static const textLight = Color(0xFFFAFAFA);
  static const error = Color(0xFFD32F2F);
  static const warning = Color(0xFFF57C00);
  static const success = Color(0xFF388E3C);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: primary,
          onPrimary: textLight,
          secondary: accent,
          onSecondary: textLight,
          surface: surface,
          onSurface: textDark,
          error: error,
          outline: Color(0xFFBDBDBD),
        ),
        scaffoldBackgroundColor: surface,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: textLight,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: textLight,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primary,
            side: const BorderSide(color: primary),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: primaryLight,
          onPrimary: textLight,
          secondary: accentLight,
          onSecondary: textDark,
          surface: Color(0xFF1A1A2E),
          onSurface: Color(0xFFE0E0E0),
          error: Color(0xFFEF5350),
          outline: Color(0xFF424242),
        ),
        scaffoldBackgroundColor: const Color(0xFF121220),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryDark,
          foregroundColor: textLight,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryLight,
            foregroundColor: textLight,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
}
