import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GlassTheme {
  // ── Legacy color aliases (backward compatibility) ──
  static const Color darkGreen = Color(0xFF0F2B1F);
  static const Color black = Color(0xFF000000);
  static const Color accentGreen = Color(0xFF34A853);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color white = Colors.white;

  static const Color glassWhite = Color(0x1AFFFFFF); // 10% white
  static const Color glassBorder = Color(0x33FFFFFF); // 20% white

  // ── Light Neon palette ("Açık Tema") ──
  // Source: Stitch light-mode neon variant — deep purple + neon green glow
  static const Color lightBg = Color(0xFFF6F6F6); // surface
  static const Color lightCard = Color(0xFFE7E8E8); // surface-container
  static const Color lightCardElevated = Color(0xFFE1E3E3); // surface-container-high
  static const Color lightGlassBorder = Color(0x1A000000); // 10% black
  static const Color lightPrimary = Color(0xFF8800DE); // deep purple
  static const Color lightPrimaryFixed = Color(0xFFC683FF); // lavender
  static const Color lightSecondary = Color(0xFF006A2E); // deep green
  static const Color lightSecondaryFixed = Color(0xFF2EFD7C); // neon green
  static const Color lightTertiary = Color(0xFFB61321); // crimson
  static const Color lightOnSurface = Color(0xFF2D2F2F);
  static const Color lightOnSurfaceVariant = Color(0xFF5A5C5C);
  static const Color lightOutline = Color(0xFF757777);
  static const Color lightOutlineVariant = Color(0xFFACADAD);

  // ── New Design System Colors ──
  // Source: Stitch "Night Pulse" — cyberpunk/neon dark editorial theme
  // Neon lime primary · Violet secondary · Pure black background · Manrope

  // Backgrounds
  static const Color bgPrimary = Color(0xFF000000); // Pure black
  static const Color bgSecondary = Color(0xFF131313); // Surface
  static const Color bgTertiary = Color(0xFF1B1B1B); // Surface container low
  static const Color bgElevated = Color(0xFF2A2A2A); // Surface container high

  // Accent colors
  static const Color primary = Color(0xFFC3F400); // Neon lime (primary-fixed)
  static const Color primaryDim = Color(0xFFABD600); // Dim lime
  static const Color secondary = Color(0xFFE9B3FF); // Electric violet
  static const Color primaryMuted = Color(0x33C3F400); // 20% lime
  static const Color secondaryMuted = Color(0x33E9B3FF); // 20% violet

  // Module colors (Night Pulse per-sector)
  static const Color healthColor = Color(0xFFC3F400); // Lime — vitals live
  static const Color financeColor = Color(0xFFE9B3FF); // Violet — capital
  static const Color educationColor = Color(0xFFFFB3B5); // Rose — neural
  static const Color lifeColor = Color(0xFFC3F400); // Lime — core

  // ── Semantic Colors ──
  static const Color success = Color(0xFFC3F400); // Lime
  static const Color successOnColor = Color(0xFF161E00); // On primary-fixed
  static const Color warning = Color(0xFFE9B3FF); // Violet
  static const Color warningOnColor = Color(0xFF310048);
  static const Color error = Color(0xFFFFB4AB);
  static const Color errorOnColor = Color(0xFF690005);
  static const Color info = Color(0xFFE9B3FF);
  static const Color infoOnColor = Color(0xFF310048);

  // Text colors (Night Pulse)
  static const Color textPrimary = Color(0xFFFFFFFF); // on-surface pure white
  static const Color textSecondary = Color(0xFFC4C9AC); // on-surface-variant (muted olive-white)
  static const Color textTertiary = Color(0xFF8E9379); // outline (dim)

  // Glass & border
  static const Color cardGlass = Color(0x661F1F1F); // rgba(31,31,31,0.4) — glass-panel
  static const Color cardBorder = Color(0x0DFFFFFF); // border-white/5
  static const Color cardBorderHover = Color(0x33C3F400); // 20% lime

  // ── Spacing Constants ──
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;

  // ── Border Radius Constants ──
  // Stitch design system: ROUND_EIGHT base → scale
  static const double radiusSm = 8;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const double radiusXl = 32;

  // ── Accessibility: Minimum Contrast Ratios ──
  static const Map<String, double> contrastRatios = {
    'AAA': 7.0, // Enhanced contrast (AAA level)
    'AA': 4.5, // Standard contrast (AA level)
    'AALarge': 3.0, // Large text (AA level)
  };

  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFFC3F400), // Lime
    Color(0xFFE9B3FF), // Violet
  ];

  static const List<Color> warmGradient = [
    Color(0xFFE9B3FF), // Violet
    Color(0xFFFFB3B5), // Rose
  ];

  static const List<Color> bgGradientColors = [
    Color(0xFF000000),
    Color(0xFF0A0A0A),
    Color(0xFF000000),
  ];

  // ── Night Pulse signature glows ──
  static const List<BoxShadow> neonGlowPrimary = [
    BoxShadow(
      color: Color(0x26C3F400), // rgba(195,244,0,0.15)
      blurRadius: 30,
      spreadRadius: 0,
    ),
  ];
  static const List<BoxShadow> neonGlowSecondary = [
    BoxShadow(
      color: Color(0x26E9B3FF), // rgba(233,179,255,0.15)
      blurRadius: 30,
      spreadRadius: 0,
    ),
  ];

  // ── Typography helpers ──

  static const TextStyle headingLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textTertiary,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: textSecondary,
    letterSpacing: 0.5,
    height: 1.3,
  );

  // ── Themes ──

  // ── Font helpers ──
  // Stitch design system: Manrope for headlines/display, Inter for body & UI.
  static TextStyle manrope({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.manrope(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle inter({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: Colors.transparent,
      onPrimary: bgPrimary,
      onSecondary: bgPrimary,
      error: error,
      onError: errorOnColor,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: GoogleFonts.interTextTheme(
      const TextTheme(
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
        headlineLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 28,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 22,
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
    ).copyWith(
      displayLarge: GoogleFonts.manrope(
        color: textPrimary,
        fontWeight: FontWeight.w800,
        fontSize: 32,
        letterSpacing: -0.8,
        height: 1.15,
      ),
      displayMedium: GoogleFonts.manrope(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 24,
        letterSpacing: -0.5,
        height: 1.2,
      ),
      headlineLarge: GoogleFonts.manrope(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 28,
        letterSpacing: -0.6,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.manrope(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 22,
        letterSpacing: -0.4,
        height: 1.25,
      ),
    ),
    useMaterial3: true,
  );

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: lightPrimary,
      onPrimary: Color(0xFFFBEEFF),
      primaryContainer: lightPrimaryFixed,
      onPrimaryContainer: Color(0xFF37005F),
      secondary: lightSecondary,
      onSecondary: Color(0xFFCEFFD0),
      secondaryContainer: lightSecondaryFixed,
      onSecondaryContainer: Color(0xFF005B26),
      tertiary: lightTertiary,
      onTertiary: Color(0xFFFFEFEE),
      surface: lightBg,
      onSurface: lightOnSurface,
      surfaceContainerHighest: lightCardElevated,
      surfaceContainerHigh: lightCardElevated,
      surfaceContainer: lightCard,
      surfaceContainerLow: Color(0xFFF0F1F1),
      outline: lightOutline,
      outlineVariant: lightOutlineVariant,
      error: Color(0xFFB41340),
      onError: Color(0xFFFFEFEF),
    ),
    scaffoldBackgroundColor: lightBg,
    textTheme: GoogleFonts.manropeTextTheme(
      const TextTheme(
        displayLarge: TextStyle(
          color: lightOnSurface,
          fontWeight: FontWeight.w800,
          fontSize: 32,
          letterSpacing: -0.8,
        ),
        displayMedium: TextStyle(
          color: lightOnSurface,
          fontWeight: FontWeight.w700,
          fontSize: 24,
          letterSpacing: -0.5,
        ),
        headlineLarge: TextStyle(
          color: lightOnSurface,
          fontWeight: FontWeight.w700,
          fontSize: 28,
          letterSpacing: -0.6,
        ),
        headlineMedium: TextStyle(
          color: lightOnSurface,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          letterSpacing: -0.4,
        ),
        bodyLarge: TextStyle(color: lightOnSurface, fontSize: 16),
        bodyMedium: TextStyle(color: lightOnSurfaceVariant, fontSize: 14),
        bodySmall: TextStyle(color: lightOnSurfaceVariant, fontSize: 12),
        labelSmall: TextStyle(
          color: lightOnSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),
    useMaterial3: true,
  );

  /// Light-mode background gradient — clean surface with subtle purple hint.
  static BoxDecoration get lightBackgroundGradientDecoration =>
      const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lightBg, Color(0xFFF0E8FA), lightBg],
          stops: [0.0, 0.5, 1.0],
        ),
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
          colors: [lightBg, Color(0xFFF0E8FA), lightBg],
          stops: [0.0, 0.5, 1.0],
        ),
      );

  // ── Card decoration helpers ──

  static BoxDecoration cardDecoration({
    double radius = 20,
    Color? color,
    Color? border,
    List<BoxShadow>? glow,
  }) {
    return BoxDecoration(
      color: color ?? cardGlass,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: border ?? cardBorder,
        width: 1.0,
      ),
      boxShadow: glow,
    );
  }

  /// Night Pulse signature — frosted glass panel with subtle white/5 border.
  /// Pair with [neonGlowPrimary] or [neonGlowSecondary] for hero cards.
  static BoxDecoration glassPanel({
    double radius = 16,
    List<BoxShadow>? glow,
  }) {
    return BoxDecoration(
      color: cardGlass,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: cardBorder, width: 1),
      boxShadow: glow,
    );
  }

  /// Night Pulse pill — "SYSTEM ACTIVE" badges with dot + uppercase label.
  static BoxDecoration pillDecoration({Color? border}) {
    return BoxDecoration(
      color: bgElevated,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(
        color: border ?? const Color(0x33444933), // outline-variant/20
        width: 1,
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
