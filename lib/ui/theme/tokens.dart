import 'package:flutter/material.dart';

/// LifeOS V2 design tokens.
///
/// Source of truth for colors, spacing, and radii. Mirrors
/// `Flutter Handoff.html §3` exactly. Any new color or sizing decision
/// goes here first, never inline in widgets.
class AppColors {
  AppColors._();

  // ─── Surfaces ─────────────────────────────────────────────────────────
  static const Color bgPrimary = Color(0xFFFAF9F6); // paper
  static const Color bgElevated = Color(0xFFF3F1EC);
  static const Color bgInset = Color(0xFFECE9E2);
  static const Color line = Color(0xFFE2DFD7);

  // ─── Ink scale ────────────────────────────────────────────────────────
  static const Color inkPrimary = Color(0xFF1F1E1B);
  static const Color inkSecondary = Color(0xFF5C5A53);
  static const Color inkTertiary = Color(0xFF8A887F);

  // ─── Accents ──────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFC86B3C); // terracotta
  static const Color accentSoft = Color(0xFFEADFCF);

  // ─── Status ───────────────────────────────────────────────────────────
  static const Color success = Color(0xFF6B8E5A); // sage
  static const Color warning = Color(0xFFB88A3E); // amber
  static const Color danger = Color(0xFFA84A3A);

  // ─── Domain dots ──────────────────────────────────────────────────────
  static const Color health = accent; // sage on health is reserved for status
  static const Color finance = Color(0xFF6B8E5A);
  static const Color education = Color(0xFF5A6B8E);
  static const Color life = Color(0xFF8B6B47);
  static const Color vehicle = Color(0xFF3E4459);

  // ─── Dark mode overrides ──────────────────────────────────────────────
  static const Color bgPrimaryDark = Color(0xFF17160F);
  static const Color bgElevatedDark = Color(0xFF1F1D14);
  static const Color bgInsetDark = Color(0xFF25221A);
  static const Color lineDark = Color(0xFF2A2820);
  static const Color inkPrimaryDark = Color(0xFFEDEAD9);
  static const Color inkSecondaryDark = Color(0xFFB8B4A1);
  static const Color inkTertiaryDark = Color(0xFF807D6F);
  static const Color accentDark = Color(0xFFD88255);
}

/// 4px-grid spacing scale. `EdgeInsets` callers must use these constants —
/// no inline magic numbers.
class AppSpace {
  AppSpace._();

  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 22;
  static const double s6 = 32;
  static const double s7 = 48;
  static const double s8 = 64;

  static const EdgeInsets pageHorizontal = EdgeInsets.symmetric(horizontal: s5);
  static const EdgeInsets pageVertical = EdgeInsets.symmetric(vertical: s4);
  static const EdgeInsets cardPadding = EdgeInsets.all(s4);
}

/// Border radii — five tokens covering chips, buttons, cards, modals, pills.
class AppRadius {
  AppRadius._();

  static const double sm = 6; // chip, input
  static const double md = 10; // button, default card
  static const double lg = 14; // domain card, modal
  static const double xl = 22; // hero card, sheet top
  static const double full = 999; // pill, avatar, dot

  static const Radius radSm = Radius.circular(sm);
  static const Radius radMd = Radius.circular(md);
  static const Radius radLg = Radius.circular(lg);
  static const Radius radXl = Radius.circular(xl);

  static const BorderRadius brSm = BorderRadius.all(radSm);
  static const BorderRadius brMd = BorderRadius.all(radMd);
  static const BorderRadius brLg = BorderRadius.all(radLg);
  static const BorderRadius brXl = BorderRadius.all(radXl);
}

/// Animation durations — calm, restrained. No bounce, no spring.
class AppMotion {
  AppMotion._();

  static const Duration short = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration long = Duration(milliseconds: 800);

  static const Curve easeOut = Curves.easeOutCubic;
}
