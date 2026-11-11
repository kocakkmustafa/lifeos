import 'package:lifeos/shared/design/semantic_colors.dart';
export 'package:lifeos/shared/design/semantic_colors.dart';
import 'package:flutter/material.dart';

/// Canonical Aurora Glass tokens, approved V6 design.
///
/// Source: `lifeos2/project/Design System.html` (Delivery 1) and
/// `lifeos2/project/Flutter Handoff.html`. Treat this file as the single
/// source of truth for the whole app — every screen, atom, and theme bridge
/// reads from here. Tokens are exposed as `const` so they round-trip into
/// `const` widget constructors without losing equality.
///
/// Philosophy snapshot (also pinned at the top of the design package):
///   * Readable data over decoration; translucent chrome, denser data cards.
///   * Three accents, no more. Status colors are restrained — sage, amber,
///     muted red.
///   * Every choice maps to a Flutter widget, or it isn't made.
class LifeTokens {
  LifeTokens._();

  // ── Surfaces ───────────────────────────────────────────────────────
  static const Color bgPrimary = Color(0xFFF4F2F7); // cool Aurora base
  static const Color bgElevated = Color(0xFFFAF8FD); // hint of rise
  static const Color bgInset = Color(0xFFEEE8F4); // input / quoted blocks
  static const Color line = Color(0xFFE0D9E7); // 1px hairline

  static const Color glassHighlight = Color(0xFFFFFFFF);
  static const Color glassShadow = Color(0xFF655276);
  static const Color auroraBlue = Color(0x80C8D6F5);
  static const Color auroraLilac = Color(0x70D7BDEA);

  // ── Ink ────────────────────────────────────────────────────────────
  static const Color inkPrimary = Color(0xFF302C3C);
  static const Color inkSecondary = Color(0xFF62596F);
  // Darkened from #8A887F (≈3.4:1, below WCAG AA) to ≈5.0:1 on paper so the
  // 11-13px caption/label/section roles meet AA 4.5:1 for normal text.
  static const Color inkTertiary = Color(0xFF70677D);

  // ── Accent + status ────────────────────────────────────────────────
  static const Color accent = Color(0xFF76558F); // muted violet
  static const Color accentSoft = Color(0xFFE9DDF2);
  // Text/icon color that sits ON an accent fill (buttons, chips). Canonical
  // replacement for the scattered `Colors.white`-on-accent literals.
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF49745F); // sage
  static const Color warning = Color(0xFF8A642C); // amber
  static const Color danger = Color(0xFFA54555); // restrained red

  // ── Domain dots (used as 8px markers, never as fills) ──────────────
  static const Color domainHealth = Color(0xFF49745F); // sage
  static const Color domainFinance = Color(0xFF8A642C); // amber
  static const Color domainEducation = Color(0xFF586DA0); // slate blue
  static const Color domainLife = Color(0xFF876399); // dusty plum
  static const Color domainVehicle = Color(0xFF547B88); // ocean grey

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
  static const Color accentDark = Color(0xFFC2A6D7);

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
  static const double radiusSm = 12; // chip border
  static const double radiusInput = 14;
  static const double radiusCard = 20;
  static const double radiusSheet = 24;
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

/// System typography helpers derived from the current platform text theme.
/// Display, body and numeric roles keep their platform family and optical role.
/// Geometry stays stable; numeric roles retain tabular figures.
class LifeType {
  LifeType._();

  /// UX-05f: sistem "Kalın metin" tercihi açıkken yazı kalınlığı artar;
  /// kapalıyken stil değişmez (mevcut davranış korunur).
  static TextStyle _bold(BuildContext context, TextStyle style) =>
      MediaQuery.boldTextOf(context)
      ? style.copyWith(fontWeight: FontWeight.bold)
      : style;

  /// Platform display style for primary headings.
  static TextStyle h1(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.displayMedium!.copyWith(
      fontSize: 28,
      height: 1.15,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.56, // -0.02em at 28px
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  static TextStyle h2(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.headlineMedium!.copyWith(
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.2,
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  /// Platform display style for large page titles.
  static TextStyle hero(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.displayLarge!.copyWith(
      fontSize: 36,
      height: 1.08,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.72,
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  /// 11px uppercase tertiary label — section markers.
  static TextStyle sectionLabel(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.labelSmall!.copyWith(
      fontSize: 11,
      height: 1.0,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.88, // ~0.08em at 11px
      color: LifePalette.of(context).inkTertiary,
    ),
  );

  /// 15px body using the platform text family.
  static TextStyle body(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 15,
      height: 1.55,
      color: LifePalette.of(context).inkPrimary,
    ),
  );

  /// 13px secondary caption.
  static TextStyle caption(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 13,
      height: 1.45,
      color: LifePalette.of(context).inkSecondary,
    ),
  );

  /// Italic platform text for explanatory content.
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

  /// 36px platform display style with tabular figures.
  static TextStyle numLarge(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.displayLarge!.copyWith(
      fontSize: 36,
      height: 1.0,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
      color: LifePalette.of(context).inkPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  /// 15px platform text style for aligned inline metrics.
  static TextStyle numInline(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 15,
      height: 1.4,
      letterSpacing: 0,
      color: LifePalette.of(context).inkPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  /// 12px platform text style for times and metric subtext.
  static TextStyle numCaption(BuildContext context) => _bold(
    context,
    Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 12,
      height: 1.4,
      letterSpacing: 0,
      color: LifePalette.of(context).inkTertiary,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}
