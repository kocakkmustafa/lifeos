import 'package:flutter/material.dart';

class GlassTheme {
  static const Color darkGreen = Color(0xFF0F2B1F);
  static const Color black = Color(0xFF000000);
  static const Color accentGreen = Color(0xFF34A853);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color white = Colors.white;

  static const Color glassWhite = Color(0x1AFFFFFF); // 10% white
  static const Color glassBorder = Color(0x33FFFFFF); // 20% white

  // Light theme colors
  static const Color lightBg = Color(0xFFF5F7F5);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightGlassBorder = Color(0x1A000000); // 10% black

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: accentGreen,
      secondary: accentOrange,
      surface: Colors.transparent,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: 'Inter',
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: white, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(color: white, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: white),
      bodyMedium: TextStyle(color: Colors.white70),
    ),
    useMaterial3: true,
  );

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: accentGreen,
      secondary: accentOrange,
      surface: lightCard,
    ),
    scaffoldBackgroundColor: lightBg,
    fontFamily: 'Inter',
    textTheme: TextTheme(
      displayLarge: TextStyle(
          color: Colors.grey.shade900, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(
          color: Colors.grey.shade900, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: Colors.grey.shade900),
      bodyMedium: TextStyle(color: Colors.grey.shade700),
    ),
    useMaterial3: true,
  );

  static BoxDecoration get backgroundGradient => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darkGreen, black, darkGreen],
          stops: [0.0, 0.5, 1.0],
        ),
      );

  static BoxDecoration get lightBackgroundGradient => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lightBg, Color(0xFFE8F0E8), lightBg],
          stops: [0.0, 0.5, 1.0],
        ),
      );
}
