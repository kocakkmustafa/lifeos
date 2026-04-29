import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// LifeOS V2 typography. Three families:
/// • **Fraunces** — headings, AI italic lines
/// • **Inter** — body, captions, labels
/// • **JetBrains Mono** — numerics (tabular figures), code, technical metadata
class AppTypography {
  AppTypography._();

  /// Tabular-nums numeric style — used wherever digits appear in columns
  /// (km, currency, weight, time).
  static TextStyle mono({
    double size = 13,
    FontWeight weight = FontWeight.w500,
    Color? color,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        height: 1.4,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// AI italic line — Fraunces italic, used in `AiLineCard`.
  static TextStyle aiLine({double size = 16, Color? color}) =>
      GoogleFonts.fraunces(
        fontSize: size,
        fontStyle: FontStyle.italic,
        height: 1.45,
        color: color,
      );

  /// 11px UPPERCASE label, letter-spaced — section headers, breadcrumbs.
  static TextStyle label({Color? color}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.88, // ≈ 0.08em on 11px
        color: color,
      );

  /// Build the canonical [TextTheme]. Source: `Flutter Handoff.html §4`.
  static TextTheme build({required Color ink, required Color inkSecondary}) {
    return TextTheme(
      // Display: 44 px Fraunces (hero greetings, marketing)
      displayLarge: GoogleFonts.fraunces(
        fontSize: 44,
        height: 1.05,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      displayMedium: GoogleFonts.fraunces(
        fontSize: 32,
        height: 1.1,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      // Title large: 26 px (section headers)
      titleLarge: GoogleFonts.fraunces(
        fontSize: 26,
        height: 1.15,
        letterSpacing: -0.3,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      // Title medium: 17 px (card titles, screen subheads)
      titleMedium: GoogleFonts.fraunces(
        fontSize: 17,
        height: 1.2,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      titleSmall: GoogleFonts.fraunces(
        fontSize: 15,
        height: 1.25,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      // Body: Inter
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        height: 1.55,
        color: ink,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        height: 1.5,
        color: inkSecondary,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 13,
        height: 1.45,
        color: inkSecondary,
      ),
      // Labels: small Inter, optional uppercase via .label() above.
      labelLarge: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: ink,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.88,
        color: inkSecondary,
      ),
    );
  }
}
