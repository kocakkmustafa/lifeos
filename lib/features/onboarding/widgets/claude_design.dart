/// Compatibility shim — the original `ClaudeDesign` tokens that shipped with
/// the onboarding rewrite have been promoted into the canonical
/// `lib/shared/design/tokens.dart` (`LifeTokens` + `LifeType`). This file
/// preserves the legacy API surface so the existing onboarding widgets keep
/// compiling without churn. New screens should import the new path directly.
library;

import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

class ClaudeDesign {
  ClaudeDesign._();

  // Surfaces / ink / accent — forwarded to LifeTokens.
  static const Color bgPrimary = LifeTokens.bgPrimary;
  static const Color bgElevated = LifeTokens.bgElevated;
  static const Color bgInset = LifeTokens.bgInset;
  static const Color line = LifeTokens.line;

  static const Color inkPrimary = LifeTokens.inkPrimary;
  static const Color inkSecondary = LifeTokens.inkSecondary;
  static const Color inkTertiary = LifeTokens.inkTertiary;

  static const Color accent = LifeTokens.accent;
  static const Color accentSoft = LifeTokens.accentSoft;
  static const Color success = LifeTokens.success;
  static const Color warning = LifeTokens.warning;
  static const Color danger = LifeTokens.danger;

  // Domain tokens — kept for the onboarding flow's older imports.
  static const Color health = LifeTokens.domainHealth;
  static const Color finance = LifeTokens.domainFinance;
  static const Color education = LifeTokens.domainEducation;
  static const Color life = LifeTokens.domainLife;
  static const Color vehicle = LifeTokens.domainVehicle;

  static TextStyle h1(BuildContext c) => LifeType.h1(c);
  static TextStyle h2(BuildContext c) => LifeType.h2(c);
  static TextStyle sectionLabel(BuildContext c) => LifeType.sectionLabel(c);
  static TextStyle body(BuildContext c) => LifeType.body(c);
  static TextStyle caption(BuildContext c) => LifeType.caption(c);
  static TextStyle numericLarge(BuildContext c) => LifeType.numLarge(c);
  static TextStyle numericInline(BuildContext c) => LifeType.numInline(c);
}
