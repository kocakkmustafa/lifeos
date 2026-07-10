import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Canonical Claude Design V2 tokens.
///
/// Source: `lifeos2/project/Design System.html` (Delivery 1) and
/// `lifeos2/project/Flutter Handoff.html`. Treat this file as the single
/// source of truth for the whole app — every screen, atom, and theme bridge
/// reads from here. Tokens are exposed as `const` so they round-trip into
/// `const` widget constructors without losing equality.
///
/// Philosophy snapshot (also pinned at the top of the design package):
///   * Calm over density; paper over glass; typography over icons.
///   * Three accents, no more. Status colors are restrained — sage, amber,
///     muted red.
///   * Every choice maps to a Flutter widget, or it isn't made.
class LifeTokens {
  LifeTokens._();

  // ── Surfaces ───────────────────────────────────────────────────────
  static const Color bgPrimary = Color(0xFFFAF9F6); // paper
  static const Color bgElevated = Color(0xFFF3F1EC); // hint of rise
  static const Color bgInset = Color(0xFFECE9E2); // input / quoted blocks
  static const Color line = Color(0xFFE2DFD7); // 1px hairline

  // ── Ink ────────────────────────────────────────────────────────────
  static const Color inkPrimary = Color(0xFF1F1E1B);
  static const Color inkSecondary = Color(0xFF5C5A53);
  // Darkened from #8A887F (≈3.4:1, below WCAG AA) to ≈5.0:1 on paper so the
  // 11-13px caption/label/section roles meet AA 4.5:1 for normal text.
  static const Color inkTertiary = Color(0xFF6E6C62);

  // ── Accent + status ────────────────────────────────────────────────
  static const Color accent = Color(0xFFC86B3C); // terracotta
  static const Color accentSoft = Color(0xFFEADFCF);
  // Text/icon color that sits ON an accent fill (buttons, chips). Canonical
  // replacement for the scattered `Colors.white`-on-accent literals.
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF6B8E5A); // sage
  static const Color warning = Color(0xFFB88A3E); // amber
  static const Color danger = Color(0xFFA84A3A); // restrained red

  // ── Domain dots (used as 8px markers, never as fills) ──────────────
  static const Color domainHealth = Color(0xFF6B8E5A); // sage
  static const Color domainFinance = Color(0xFFB88A3E); // amber
  static const Color domainEducation = Color(0xFF4A6FA5); // slate blue
  static const Color domainLife = Color(0xFF8E6BA0); // dusty plum
  static const Color domainVehicle = Color(0xFF5C7A8E); // ocean grey

  // ── Categorical chart/series palette ───────────────────────────────
  // Use instead of inventing a per-screen palette (portfolio et al.). Reuses
  // the restrained domain/accent hues, ordered for adjacent-contrast on paper.
  static const List<Color> chartSeries = <Color>[
    domainFinance, // amber
    domainHealth, // sage
    domainEducation, // slate blue
    domainLife, // dusty plum
    accent, // terracotta
    domainVehicle, // ocean grey
  ];

  // ── Dark accent (NowCard inverted variant only) ────────────────────
  // The app is light-only; the only surviving dark token is the accent
  // used by the inverted NowCard surface (`now_card.dart`).
  static const Color accentDark = Color(0xFFD88255);

  // ── Gradients ────────────────────────────────────────────────────
  // Two-stop accent gradient shared by ≥2 call sites (avatar rings, CTA
  // fills). Formerly `GlassTheme.primaryGradient`.
  static const List<Color> primaryGradient = <Color>[accent, accentSoft];

  // ── Spacing scale (8 px grid) ──────────────────────────────────────
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 22; // 8px grid + 6px aesthetic step
  static const double space6 = 32;
  static const double space7 = 48;
  static const double space8 = 64;

  // ── Radii ──────────────────────────────────────────────────────────
  static const double radiusSm = 6; // chip border
  static const double radiusInput = 8;
  static const double radiusCard = 12;
  static const double radiusSheet = 16;
  static const double radiusPill = 999;

  // ── Animation ──────────────────────────────────────────────────────
  static const Duration motionFast = Duration(milliseconds: 120);
  static const Duration motionBase = Duration(milliseconds: 200);
  static const Curve motionEase = Curves.easeOut;

  // ── Domain palette helper ──────────────────────────────────────────
  static Color domain(LifeDomain d) => switch (d) {
        LifeDomain.health => domainHealth,
        LifeDomain.finance => domainFinance,
        LifeDomain.education => domainEducation,
        LifeDomain.life => domainLife,
        LifeDomain.vehicle => domainVehicle,
      };
}

enum LifeDomain { health, finance, education, life, vehicle }

/// Typography helpers — call functions, not constants, so Google Fonts
/// emits the correct localized weights at runtime. Each role pairs with the
/// exact spec from `Design System.html` (Three families, six roles).
class LifeType {
  LifeType._();

  /// Serif headers, optical-sized Fraunces.
  static TextStyle h1(BuildContext _) => GoogleFonts.fraunces(
        fontSize: 28,
        height: 1.15,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.56, // -0.02em at 28px
        color: LifeTokens.inkPrimary,
      );

  static TextStyle h2(BuildContext _) => GoogleFonts.fraunces(
        fontSize: 20,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.2,
        color: LifeTokens.inkPrimary,
      );

  /// Hero serif used for big page titles (e.g. /today greeting). Two lines.
  static TextStyle hero(BuildContext _) => GoogleFonts.fraunces(
        fontSize: 36,
        height: 1.08,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.72,
        color: LifeTokens.inkPrimary,
      );

  /// 11px uppercase tertiary label — section markers.
  static TextStyle sectionLabel(BuildContext _) => GoogleFonts.inter(
        fontSize: 11,
        height: 1.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.88, // ~0.08em at 11px
        color: LifeTokens.inkTertiary,
      );

  /// 15px body — Inter regular.
  static TextStyle body(BuildContext _) => GoogleFonts.inter(
        fontSize: 15,
        height: 1.55,
        color: LifeTokens.inkPrimary,
      );

  /// 13px secondary caption.
  static TextStyle caption(BuildContext _) => GoogleFonts.inter(
        fontSize: 13,
        height: 1.45,
        color: LifeTokens.inkSecondary,
      );

  /// Italic serif — the AI's "voice".
  static TextStyle aiVoice(BuildContext _) => GoogleFonts.fraunces(
        fontSize: 17,
        height: 1.5,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w400,
        color: LifeTokens.inkPrimary,
      );

  /// 36 px JetBrains Mono with tabular-nums for big numbers.
  static TextStyle numLarge(BuildContext _) => GoogleFonts.jetBrainsMono(
        fontSize: 36,
        height: 1.0,
        fontWeight: FontWeight.w500,
        color: LifeTokens.inkPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// 15 px JetBrains Mono — inline metrics.
  static TextStyle numInline(BuildContext _) => GoogleFonts.jetBrainsMono(
        fontSize: 15,
        height: 1.4,
        color: LifeTokens.inkPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// 12 px JetBrains Mono — tertiary metric subtext (times, deltas).
  static TextStyle numCaption(BuildContext _) => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        height: 1.4,
        color: LifeTokens.inkTertiary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
