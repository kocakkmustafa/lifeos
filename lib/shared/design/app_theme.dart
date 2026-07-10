// LifeOS application theme — Claude Design V2 (warm paper / terracotta).
//
// Builds the app's single `ThemeData` from the canonical `LifeTokens`.
// Claude Design V2 is light-only: there is no dark variant, so `app.dart`
// pins `themeMode: ThemeMode.light` and never references a dark theme.
//
// Extracted from the legacy `GlassTheme.lightTheme` bridge (removed) —
// the values below are unchanged.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lifeos/shared/design/tokens.dart';

/// Builds the canonical LifeOS light theme (Claude Design V2).
ThemeData buildAppTheme() {
  return ThemeData(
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
}
