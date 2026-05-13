// LifeOS legacy `GlassTheme` shim.
//
// The original "Night Pulse" theme — pure-black surfaces, neon lime accent,
// glassmorphism panels, Manrope display — has been retired in favour of the
// canonical **Claude Design V2** system (`lib/shared/design/tokens.dart`).
//
// 86 existing screens still reference the old `GlassTheme.*` symbols. Rather
// than rewrite every one of them at once, this file now **acts as a bridge**:
// every public symbol keeps its identifier but resolves to the warm-minimal
// palette (paper backgrounds, terracotta accent, serif headers, mono numbers,
// no glassmorphism, no shadows). New screens should import the canonical
// `LifeTokens` / `LifeType` directly.
//
// The visible result is that every unmigrated screen instantly reads as
// "Claude paper" — no compile churn, no risk of half-migrated visual debt.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lifeos/shared/design/tokens.dart';

class GlassTheme {
  // ── Legacy aliases that some screens still reach for directly ─────
  static const Color darkGreen = LifeTokens.bgPrimary;
  static const Color black = LifeTokens.inkPrimary;
  static const Color accentGreen = LifeTokens.success;
  static const Color accentOrange = LifeTokens.accent;
  static const Color white = LifeTokens.bgPrimary;

  // The old translucent panel surfaces — now folded into paper neutrals.
  static const Color glassWhite = LifeTokens.bgInset;
  static const Color glassBorder = LifeTokens.line;

  // ── Light palette ("Açık Tema") — mapped to canonical paper tokens. ──
  static const Color lightBg = LifeTokens.bgPrimary;
  static const Color lightCard = LifeTokens.bgElevated;
  static const Color lightCardElevated = LifeTokens.bgInset;
  static const Color lightGlassBorder = LifeTokens.line;
  static const Color lightPrimary = LifeTokens.accent;
  static const Color lightPrimaryFixed = LifeTokens.accentSoft;
  static const Color lightSecondary = LifeTokens.success;
  static const Color lightSecondaryFixed = LifeTokens.success;
  static const Color lightTertiary = LifeTokens.danger;
  static const Color lightOnSurface = LifeTokens.inkPrimary;
  static const Color lightOnSurfaceVariant = LifeTokens.inkSecondary;
  static const Color lightOutline = LifeTokens.inkTertiary;
  static const Color lightOutlineVariant = LifeTokens.line;

  // ── Surface scale (replaces Night Pulse blacks) ───────────────────
  // These names are referenced by ~70 screens. Rewriting them here is
  // the cheapest way to recolour the whole app.
  static const Color bgPrimary = LifeTokens.bgPrimary;
  static const Color bgSecondary = LifeTokens.bgElevated;
  static const Color bgTertiary = LifeTokens.bgInset;
  static const Color bgElevated = LifeTokens.bgElevated;

  // ── Accent colours (Night Pulse lime/violet → terracotta/sage) ────
  static const Color primary = LifeTokens.accent;
  static const Color primaryDim = LifeTokens.accentSoft;
  static const Color secondary = LifeTokens.success;
  static const Color primaryMuted = LifeTokens.accentSoft;
  static const Color secondaryMuted = LifeTokens.accentSoft;

  // ── Module colours — re-pointed to the canonical domain dots ──────
  static const Color healthColor = LifeTokens.domainHealth;
  static const Color financeColor = LifeTokens.domainFinance;
  static const Color educationColor = LifeTokens.domainEducation;
  static const Color lifeColor = LifeTokens.domainLife;

  // ── Semantic colours ─────────────────────────────────────────────
  static const Color success = LifeTokens.success;
  static const Color successOnColor = LifeTokens.bgPrimary;
  static const Color warning = LifeTokens.warning;
  static const Color warningOnColor = LifeTokens.bgPrimary;
  static const Color error = LifeTokens.danger;
  static const Color errorOnColor = LifeTokens.bgPrimary;
  static const Color info = LifeTokens.accent;
  static const Color infoOnColor = LifeTokens.bgPrimary;

  // ── Text colours ─────────────────────────────────────────────────
  // The legacy palette had white text on pure black. The bridge inverts
  // these so every screen now reads as ink-on-paper.
  static const Color textPrimary = LifeTokens.inkPrimary;
  static const Color textSecondary = LifeTokens.inkSecondary;
  static const Color textTertiary = LifeTokens.inkTertiary;

  // ── Card / border surfaces ───────────────────────────────────────
  // Cards used to be translucent black with a 5% white border. They now
  // become quietly elevated paper rectangles with a 1px hairline.
  static const Color cardGlass = LifeTokens.bgElevated;
  static const Color cardBorder = LifeTokens.line;
  static const Color cardBorderHover = LifeTokens.accent;

  // ── Spacing scale (kept identical) ───────────────────────────────
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;

  // ── Border radius ────────────────────────────────────────────────
  static const double radiusSm = LifeTokens.radiusInput; // 8
  static const double radiusMd = LifeTokens.radiusSheet; // 16
  static const double radiusLg = 24;
  static const double radiusXl = 32;

  // ── Accessibility helpers (unchanged from legacy spec) ───────────
  static const Map<String, double> contrastRatios = {
    'AAA': 7.0,
    'AA': 4.5,
    'AALarge': 3.0,
  };

  // ── Gradients — neutralised to a single warm tone ────────────────
  // The Night Pulse lime/violet sweep is gone. Every legacy gradient now
  // resolves to a flat paper backdrop so the bridge cannot leak the old
  // cyberpunk feel into any screen.
  static const List<Color> primaryGradient = [
    LifeTokens.accent,
    LifeTokens.accentSoft,
  ];

  static const List<Color> warmGradient = [
    LifeTokens.accentSoft,
    LifeTokens.bgInset,
  ];

  static const List<Color> bgGradientColors = [
    LifeTokens.bgPrimary,
    LifeTokens.bgElevated,
    LifeTokens.bgPrimary,
  ];

  // ── Glow — the spec explicitly forbids decorative shadows, so the
  // bridge returns empty lists. The constants stay so call-sites don't
  // need to change their type annotations.
  static const List<BoxShadow> neonGlowPrimary = [];
  static const List<BoxShadow> neonGlowSecondary = [];

  // ── Typography ───────────────────────────────────────────────────
  // Legacy code references these as `static const TextStyle`. Keeping
  // them `const` is critical — dozens of widgets compose them inside
  // `const TextStyle(...).copyWith(...)` chains. The runtime Fraunces /
  // Inter fonts come from `MaterialApp.textTheme` (set further down in
  // `_baseLightTheme`); the constants below only own the *colour scale*
  // and *size scale*, so every legacy header now reads as ink-on-paper.
  static const TextStyle headingLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: LifeTokens.inkPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: LifeTokens.inkPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: LifeTokens.inkPrimary,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: LifeTokens.inkPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: LifeTokens.inkSecondary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: LifeTokens.inkTertiary,
    height: 1.4,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: LifeTokens.inkTertiary,
    letterSpacing: 0.5,
    height: 1.3,
  );

  // ── Font helpers ─────────────────────────────────────────────────
  /// `GlassTheme.manrope(...)` historically returned a Manrope display
  /// style. We re-route it to Fraunces so every legacy header inherits
  /// the serif voice of the design system without code changes.
  static TextStyle manrope({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.fraunces(
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.w500,
        color: color ?? LifeTokens.inkPrimary,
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
        color: color ?? LifeTokens.inkPrimary,
        letterSpacing: letterSpacing,
        height: height,
      );

  // ── ThemeData ────────────────────────────────────────────────────
  // Light + dark themes both produce the warm minimal look. The "dark"
  // variant is kept so `MaterialApp.themeMode` switches still compile,
  // but visually it now picks up the dark-paper LifeTokens overrides.
  static ThemeData get lightTheme => _baseLightTheme;
  static ThemeData get darkTheme => _baseDarkTheme;

  static final ThemeData _baseLightTheme = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: LifeTokens.bgPrimary,
    colorScheme: const ColorScheme.light(
      primary: LifeTokens.accent,
      onPrimary: LifeTokens.bgPrimary,
      primaryContainer: LifeTokens.accentSoft,
      onPrimaryContainer: LifeTokens.inkPrimary,
      secondary: LifeTokens.success,
      onSecondary: LifeTokens.bgPrimary,
      secondaryContainer: LifeTokens.accentSoft,
      onSecondaryContainer: LifeTokens.inkPrimary,
      tertiary: LifeTokens.warning,
      onTertiary: LifeTokens.bgPrimary,
      surface: LifeTokens.bgPrimary,
      onSurface: LifeTokens.inkPrimary,
      surfaceContainerHighest: LifeTokens.bgInset,
      surfaceContainerHigh: LifeTokens.bgInset,
      surfaceContainer: LifeTokens.bgElevated,
      surfaceContainerLow: LifeTokens.bgElevated,
      outline: LifeTokens.line,
      outlineVariant: LifeTokens.line,
      error: LifeTokens.danger,
      onError: LifeTokens.bgPrimary,
    ),
    textTheme: GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 36,
        letterSpacing: -0.72,
        height: 1.08,
      ),
      displayMedium: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 28,
        letterSpacing: -0.56,
        height: 1.15,
      ),
      headlineLarge: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 24,
        letterSpacing: -0.4,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 20,
        letterSpacing: -0.2,
        height: 1.25,
      ),
      headlineSmall: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 17,
        height: 1.35,
      ),
      bodyLarge: GoogleFonts.inter(
        color: LifeTokens.inkPrimary,
        fontSize: 16,
        height: 1.55,
      ),
      bodyMedium: GoogleFonts.inter(
        color: LifeTokens.inkPrimary,
        fontSize: 15,
        height: 1.55,
      ),
      bodySmall: GoogleFonts.inter(
        color: LifeTokens.inkSecondary,
        fontSize: 13,
        height: 1.45,
      ),
      labelLarge: GoogleFonts.inter(
        color: LifeTokens.inkPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: GoogleFonts.inter(
        color: LifeTokens.inkTertiary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.88,
      ),
    ),
    iconTheme: const IconThemeData(
      color: LifeTokens.inkSecondary,
      size: 18,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: LifeTokens.bgPrimary,
      foregroundColor: LifeTokens.inkPrimary,
      elevation: 0,
      surfaceTintColor: LifeTokens.bgPrimary,
      centerTitle: false,
    ),
    cardTheme: const CardThemeData(
      color: LifeTokens.bgElevated,
      surfaceTintColor: LifeTokens.bgPrimary,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: LifeTokens.line),
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    dividerColor: LifeTokens.line,
  );

  static final ThemeData _baseDarkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: LifeTokens.bgPrimaryDark,
    colorScheme: const ColorScheme.dark(
      primary: LifeTokens.accentDark,
      onPrimary: LifeTokens.bgPrimaryDark,
      primaryContainer: LifeTokens.accentSoftDark,
      onPrimaryContainer: LifeTokens.inkPrimaryDark,
      secondary: LifeTokens.success,
      onSecondary: LifeTokens.bgPrimaryDark,
      surface: LifeTokens.bgPrimaryDark,
      onSurface: LifeTokens.inkPrimaryDark,
      surfaceContainerHighest: LifeTokens.bgInsetDark,
      surfaceContainerHigh: LifeTokens.bgInsetDark,
      surfaceContainer: LifeTokens.bgElevatedDark,
      surfaceContainerLow: LifeTokens.bgElevatedDark,
      outline: LifeTokens.lineDark,
      outlineVariant: LifeTokens.lineDark,
      error: LifeTokens.danger,
      onError: LifeTokens.bgPrimaryDark,
    ),
    textTheme: GoogleFonts.interTextTheme(
      const TextTheme(
        bodyLarge: TextStyle(color: LifeTokens.inkPrimaryDark, fontSize: 16),
        bodyMedium: TextStyle(color: LifeTokens.inkPrimaryDark, fontSize: 15),
        bodySmall: TextStyle(color: LifeTokens.inkSecondaryDark, fontSize: 13),
      ),
    ).copyWith(
      displayLarge: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimaryDark,
        fontWeight: FontWeight.w500,
        fontSize: 36,
      ),
      displayMedium: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimaryDark,
        fontWeight: FontWeight.w500,
        fontSize: 28,
      ),
      headlineLarge: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimaryDark,
        fontWeight: FontWeight.w500,
        fontSize: 24,
      ),
      headlineMedium: GoogleFonts.fraunces(
        color: LifeTokens.inkPrimaryDark,
        fontWeight: FontWeight.w500,
        fontSize: 20,
      ),
    ),
    iconTheme: const IconThemeData(
      color: LifeTokens.inkSecondaryDark,
      size: 18,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: LifeTokens.bgPrimaryDark,
      foregroundColor: LifeTokens.inkPrimaryDark,
      elevation: 0,
    ),
    dividerColor: LifeTokens.lineDark,
  );

  /// Background "gradient" — flat paper now. Kept as `BoxDecoration` so the
  /// 30-or-so callers that wrap their root scaffolds in `Container(decoration:
  /// GlassTheme.backgroundGradient)` keep compiling.
  static BoxDecoration get backgroundGradient => const BoxDecoration(
        color: LifeTokens.bgPrimary,
      );

  static BoxDecoration get lightBackgroundGradient => const BoxDecoration(
        color: LifeTokens.bgPrimary,
      );

  /// Same shape as `lightBackgroundGradient` — kept under both names because
  /// some screens reach for the `Decoration` suffix.
  static BoxDecoration get lightBackgroundGradientDecoration =>
      lightBackgroundGradient;

  // ── Card / panel helpers ─────────────────────────────────────────
  /// Generic card. Bordered, no shadow, paper-elevated.
  static BoxDecoration cardDecoration({
    double radius = 12,
    Color? color,
    Color? border,
    List<BoxShadow>? glow,
  }) {
    return BoxDecoration(
      color: color ?? LifeTokens.bgElevated,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border ?? LifeTokens.line),
    );
  }

  /// Was the Night Pulse frosted-glass panel. Now a quiet bordered paper card.
  static BoxDecoration glassPanel({
    double radius = 12,
    List<BoxShadow>? glow,
  }) {
    return BoxDecoration(
      color: LifeTokens.bgElevated,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: LifeTokens.line),
    );
  }

  /// Pill chip background.
  static BoxDecoration pillDecoration({Color? border}) {
    return BoxDecoration(
      color: LifeTokens.bgInset,
      borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      border: Border.all(color: border ?? LifeTokens.line),
    );
  }

  /// Returns the canonical domain colour for the given module key. The
  /// legacy strings still appear in countless analytics / chip widgets.
  static Color moduleColor(String module) {
    switch (module.toLowerCase()) {
      case 'health':
        return LifeTokens.domainHealth;
      case 'finance':
        return LifeTokens.domainFinance;
      case 'education':
        return LifeTokens.domainEducation;
      case 'life':
        return LifeTokens.domainLife;
      case 'vehicle':
        return LifeTokens.domainVehicle;
      default:
        return LifeTokens.accent;
    }
  }
}
