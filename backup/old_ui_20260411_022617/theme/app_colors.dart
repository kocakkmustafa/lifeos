import 'package:flutter/material.dart';

/// LifeOS Dark Glassmorphism color palette.
abstract final class AppColors {
  // Backgrounds
  static const background = Color(0xFF050810);
  static const surface = Color(0xFF0A0E1A);

  // Glass surfaces
  static final surfaceLow = Colors.white.withValues(alpha: 0.03);
  static final surfaceMedium = Colors.white.withValues(alpha: 0.06);
  static final surfaceHigh = Colors.white.withValues(alpha: 0.08);

  // Borders
  static final borderSubtle = Colors.white.withValues(alpha: 0.08);
  static final borderActive = Colors.white.withValues(alpha: 0.18);

  // Accents
  static const primary = Color(0xFF4ADE80); // Green
  static const secondary = Color(0xFF60A5FA); // Blue
  static const tertiary = Color(0xFFE879F9); // Purple

  // Semantic
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFFBBF24);
  static const success = Color(0xFF22C55E);
  static const info = Color(0xFF38BDF8);

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static final textSecondary = Colors.white.withValues(alpha: 0.7);
  static final textTertiary = Colors.white.withValues(alpha: 0.5);
  static final textDisabled = Colors.white.withValues(alpha: 0.3);

  // Shadow
  static final shadowDark = Colors.black.withValues(alpha: 0.3);
}
