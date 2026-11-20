import 'dart:ui' show PlatformDispatcher;
import 'package:lifeos/shared/design/semantic_colors.dart';
export 'package:lifeos/shared/design/semantic_colors.dart';
import 'package:flutter/material.dart';

/// Canonical Gümüş Erik tokens (LIFE-UI-00).
///
/// Single source: vault `20 Şirketler/LifeOS/📐 Tasarım Sistemi — Gümüş
/// Erik.md`. Light values live here as `const`; the dark counterparts live in
/// `LifePalette` (semantic_colors.dart). Widgets should read colors through
/// `LifePalette.of(context)` so dark mode and high contrast work.
///
/// Legacy names (bgPrimary, inkPrimary, accent, …) are kept as permanent
/// aliases so screens that have not moved to the new kit still compile; they
/// now resolve to the Gümüş Erik values.
///
/// Philosophy: cold silver ground, one warm trace. Action and selection are
/// plum (erik); data emphasis is copper (bakır).
class LifeTokens {
  LifeTokens._();

  // ── Surfaces ───────────────────────────────────────────────────────
  static const Color bgPrimary = Color(0xFFEDEFF3); // zemin
  // Opaque equivalent of the light card glass over the ground.
  static const Color bgElevated = Color(0xFFF5F6F8);
  static const Color bgInset = Color(0xFFE5E8EE); // input / quoted blocks
  static const Color line = Color(0x1415171C); // rgba(21,23,28,.08)

  static const Color glassHighlight = Color(0xFFFFFFFF);
  static const Color glassShadow = Color(0xFF15171C);

  /// Backdrop glow, three radials: silver-blue top-left, plum right, copper
  /// bottom (light values from the design system).
  static const Color auroraBlue = Color(0xF28AA4E8); // rgba(138,164,232,.95)
  static const Color auroraLilac = Color(0xE6CC92C4); // rgba(204,146,196,.9)
  static const Color auroraCopper = Color(0xB3E8B288); // rgba(232,178,136,.7)

  // ── Glass fills (translucent) ──────────────────────────────────────
  static const Color glassCard = Color(0x75FFFFFF); // rgba(255,255,255,.46)
  static const Color glassFill = Color(0x4DFFFFFF); // rgba(255,255,255,.30)
  static const Color glassChat = Color(0x73F0F2F6); // rgba(240,242,246,.45)

  // ── Ink ────────────────────────────────────────────────────────────
  static const Color inkPrimary = Color(0xFF15171C);
  static const Color inkSecondary = Color(0xFF545B68);
  // The design system has no third ink; tertiary is a permanent alias of
  // secondary so every text pair stays >= 4.5:1.
  static const Color inkTertiary = inkSecondary;

  // ── Accent + status ────────────────────────────────────────────────
  static const Color accent = Color(0xFF5B2A4E); // erik (action)
  static const Color accentSoft = Color(0x145B2A4E); // rgba(91,42,78,.08)
  static const Color accentText = Color(0xFF5B2A4E);
  // Text/icon color that sits ON an accent fill (buttons, chips).
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color copper = Color(0xFFA8603A); // bakır (data emphasis)
  static const Color copperText = Color(0xFF9A5532);
  static const Color success = Color(0xFF49745F); // sage
  static const Color warning = Color(0xFF8A642C); // amber
  static const Color danger = Color(0xFF9E3B4C);

  // ── Progress bar ───────────────────────────────────────────────────
  static const Color barTrack = Color(0x1215171C); // rgba(21,23,28,.07)
  static const List<Color> barGradient = <Color>[
    Color(0xFF8FA6E6),
    Color(0xFFB58BC6),
    Color(0xFFC98A62),
  ];

  // ── Domain dots (used as 8px markers, never as fills) ──────────────
  static const Color domainHealth = Color(0xFF49745F); // sage
  static const Color domainFinance = Color(0xFF8A642C); // amber
  static const Color domainEducation = Color(0xFF586DA0); // slate blue
  static const Color domainLife = Color(0xFF876399); // dusty plum
  static const Color domainVehicle = Color(0xFF547B88); // ocean grey

  // ── Categorical chart/series palette ───────────────────────────────
  static const List<Color> chartSeries = <Color>[
    domainFinance, // amber
    domainHealth, // sage
    domainEducation, // slate blue
    domainLife, // dusty plum
    accent, // plum
    domainVehicle, // ocean grey
  ];

  // ── Dark accent (NowCard inverted variant only) ────────────────────
  static const Color accentDark = Color(0xFFD4A5C6);

  // ── Gradients ────────────────────────────────────────────────────
  // Two-stop accent gradient shared by >=2 call sites (avatar rings, CTA
  // fills). Both stops carry white text >= 4.5:1.
  static const List<Color> primaryGradient = <Color>[accent, Color(0xFF7A3E69)];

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
  static const double radiusSm = 12; // chip border
  static const double radiusInput = 14;
  static const double radiusCard = 20;
  static const double radiusSheet = 24;
  static const double radiusHero = 24; // hero card
  static const double radiusDock = 32; // dock
  static const double radiusSheetTop = 34; // bottom sheet
  static const double radiusPill = 999;

  // ── Animation ──────────────────────────────────────────────────────
  // Full motion set lives in motion.dart (LifeMotion).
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

/// Gümüş Erik type scale on the platform system font (SF Pro / Roboto).
/// Roles: hero number 40/600 · page title 20/600 · setup title 32 · body
/// 15-17 · helper 13 · label 12/600 uppercase +.06em. **Nothing below 12.**
/// Numeric roles use tabular figures. Geometry is fixed; only the system
/// "bold text" preference raises weight.
class LifeType {
  LifeType._();

  /// Smallest allowed font size in the design system.
  static const double minSize = 12;

  /// UX-05f: with the system "Bold text" preference on, weight increases;
  /// otherwise the style is unchanged.
  static TextStyle _bold(BuildContext context, TextStyle style) =>
      MediaQuery.boldTextOf(context)
      ? style.copyWith(fontWeight: FontWeight.bold)
      : style;

  static const _tabular = <FontFeature>[FontFeature.tabularFigures()];

  /// Upper-cases [s] for [label]. Turkish rules (i -> İ, ı -> I) apply only
  /// for Turkish/Azerbaijani [locale]; other languages use plain upper case.
  /// Without [locale] the device locale is used.
  static String upper(String s, [Locale? locale]) {
    final lang = (locale ?? PlatformDispatcher.instance.locale).languageCode;
    if (lang == 'tr' || lang == 'az') {
      return s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
    }
    return s.toUpperCase();
  }

  /// [upper] with the app's current locale.
  static String upperOf(BuildContext context, String s) =>
      upper(s, Localizations.maybeLocaleOf(context));

  /// 32/600 setup (onboarding) title.
  static TextStyle h1(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.displayMedium!.copyWith(
      fontSize: 32,
      height: 1.15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.64,
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  /// 20/600 page title.
  static TextStyle h2(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.headlineMedium!.copyWith(
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  /// 40/600 hero number/title.
  static TextStyle hero(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.displayLarge!.copyWith(
      fontSize: 40,
      height: 1.05,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.8,
      color: LifePalette.of(context).inkPrimary,
      fontFeatures: _tabular,
    ),
  );

  /// 12/600 label, +.06em. Pass text through [upper].
  static TextStyle label(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.labelSmall!.copyWith(
      fontSize: 12,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.72, // .06em at 12px
      color: LifePalette.of(context).inkSecondary,
    ),
  );

  /// Section marker; same as [label] (the old 11 px role is gone).
  static TextStyle sectionLabel(BuildContext context) => label(context);

  /// 15/600 card title.
  static TextStyle cardTitle(BuildContext context) =>
      body(context).copyWith(fontWeight: FontWeight.w600, height: 1.35);

  /// 15px body using the platform text family.
  static TextStyle body(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 15,
      height: 1.55,
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  /// 13px helper text.
  static TextStyle caption(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 13,
      height: 1.45,
      color: LifePalette.of(context).inkSecondary,
    ),
  );

  /// 17px italic text for explanatory content (chat messages are 17 too).
  static TextStyle aiVoice(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 17,
      height: 1.5,
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w400,
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  /// 40/600 number with tabular figures.
  static TextStyle numLarge(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.displayLarge!.copyWith(
      fontSize: 40,
      height: 1.0,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
      color: LifePalette.of(context).inkPrimary,
      fontFeatures: _tabular,
    ),
  );

  /// 15px text style for aligned inline metrics.
  static TextStyle numInline(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 15,
      height: 1.4,
      letterSpacing: 0,
      color: LifePalette.of(context).inkPrimary,
      fontFeatures: _tabular,
    ),
  );

  /// 12px text style for times and metric subtext.
  static TextStyle numCaption(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 12,
      height: 1.4,
      letterSpacing: 0,
      color: LifePalette.of(context).inkSecondary,
      fontFeatures: _tabular,
    ),
  );
}
