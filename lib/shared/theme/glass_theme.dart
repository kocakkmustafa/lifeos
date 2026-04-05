import 'package:flutter/material.dart';

class GlassTheme {
  // ── Legacy color aliases (backward compatibility) ──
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

  // ── New Design System Colors ──

  // Backgrounds
  static const Color bgPrimary = Color(0xFF0D1117); // Dark navy/charcoal
  static const Color bgSecondary = Color(0xFF161B22); // Card surfaces
  static const Color bgTertiary = Color(0xFF1C2128); // Elevated surfaces
  static const Color bgElevated = Color(0xFF21262D); // Highest elevation

  // Accent colors
  static const Color primary = Color(0xFF00D1B2); // Vibrant teal
  static const Color secondary = Color(0xFFFF6B6B); // Warm coral
  static const Color primaryMuted = Color(0x3300D1B2); // 20% teal
  static const Color secondaryMuted = Color(0x33FF6B6B); // 20% coral

  // Module colors
  static const Color healthColor = Color(0xFFFF6B6B); // Coral
  static const Color financeColor = Color(0xFF00D1B2); // Emerald/teal
  static const Color educationColor = Color(0xFF4DABF7); // Blue
  static const Color lifeColor = Color(0xFFDA77F2); // Purple

  // ── Semantic Colors ──
  static const Color success = Color(0xFF51CF66); // Green
  static const Color successOnColor = Color(0xFF0D1117); // On success
  static const Color warning = Color(0xFFFFD43B); // Amber
  static const Color warningOnColor = Color(0xFF0D1117); // On warning
  static const Color error = Color(0xFFFF6B6B); // Coral (same as secondary)
  static const Color errorOnColor = Color(0xFFF0F6FC); // On error
  static const Color info = Color(0xFF4DABF7); // Blue
  static const Color infoOnColor = Color(0xFF0D1117); // On info

  // Text colors
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textTertiary = Color(0xFF6E7681);

  // Glass & border (updated for new palette)
  static const Color cardGlass = Color(0x14F0F6FC); // 8% white — slightly more visible
  static const Color cardBorder = Color(0x1FF0F6FC); // 12% white — soft border
  static const Color cardBorderHover = Color(0x33F0F6FC); // 20% white

  // ── Spacing Constants ──
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;

  // ── Border Radius Constants ──
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 20;
  static const double radiusXl = 28;

  // ── Accessibility: Minimum Contrast Ratios ──
  static const Map<String, double> contrastRatios = {
    'AAA': 7.0, // Enhanced contrast (AAA level)
    'AA': 4.5, // Standard contrast (AA level)
    'AALarge': 3.0, // Large text (AA level)
  };

  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF00D1B2),
    Color(0xFF4DABF7),
  ];

  static const List<Color> warmGradient = [
    Color(0xFFFF6B6B),
    Color(0xFFDA77F2),
  ];

  static const List<Color> bgGradientColors = [
    Color(0xFF0D1117),
    Color(0xFF111820),
    Color(0xFF0D1117),
  ];

  // ── Typography helpers ──

  static const TextStyle headingLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle headingMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const TextStyle headingSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textTertiary,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: textSecondary,
    letterSpacing: 0.5,
    height: 1.3,
  );

  // ── Themes ──

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: Colors.transparent,
      onPrimary: bgPrimary,
      onSecondary: Colors.white,
      error: error,
      onError: errorOnColor,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: 'Inter',
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 32,
        letterSpacing: -0.5,
      ),
      displayMedium: TextStyle(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 24,
        letterSpacing: -0.3,
      ),
      bodyLarge: TextStyle(color: textPrimary, fontSize: 16),
      bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
      bodySmall: TextStyle(color: textTertiary, fontSize: 12),
      labelSmall: TextStyle(
        color: textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
    useMaterial3: true,
  );

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: primary,
      secondary: secondary,
      surface: lightCard,
      error: error,
      onError: errorOnColor,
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

  // ── Background decorations ──

  static BoxDecoration get backgroundGradient => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgGradientColors,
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

  // ── Card decoration helpers ──

  static BoxDecoration cardDecoration({
    double radius = 20,
    Color? color,
    Color? border,
  }) {
    return BoxDecoration(
      color: color ?? cardGlass,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: border ?? cardBorder,
        width: 1.0,
      ),
    );
  }

  /// Returns the module color for a given module key.
  static Color moduleColor(String module) {
    switch (module.toLowerCase()) {
      case 'health':
        return healthColor;
      case 'finance':
        return financeColor;
      case 'education':
        return educationColor;
      case 'life':
        return lifeColor;
      default:
        return primary;
    }
  }
}
