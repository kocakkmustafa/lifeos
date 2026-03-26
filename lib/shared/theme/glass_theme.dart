import 'package:flutter/material.dart';

class GlassTheme {
  static const Color darkGreen = Color(0xFF0F2B1F);
  static const Color black = Color(0xFF000000);
  static const Color accentGreen = Color(0xFF34A853);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color white = Colors.white;

  static const Color glassWhite = Color(0x1AFFFFFF); // 10% white
  static const Color glassBorder = Color(0x33FFFFFF); // 20% white

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: accentGreen,
      secondary: accentOrange,
      surface: Colors.transparent,
    ),
    scaffoldBackgroundColor:
        Colors.transparent, // Background handled by gradients
    fontFamily: 'Inter', // Or any modern sans-serif
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: white, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(color: white, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: white),
      bodyMedium: TextStyle(color: Colors.white70),
    ),
    useMaterial3: true,
  );

  static BoxDecoration get backgroundGradient => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            darkGreen,
            black,
            darkGreen, // repeating for soft transition
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      );
}
