import 'package:flutter/material.dart';

/// LifeOS Design System — Color Tokens
/// Source: The Repo God / ui-ux-pro-max-skill design system
abstract final class AppColors {
  // ── Background ──
  static const Color background = Color(0xFF030712); // gray-950
  static const Color surface = Color(0xFF111827); // gray-900
  static const Color surfaceHigh = Color(0xFF1F2937); // gray-800
  static const Color surfaceHigher = Color(0xFF374151); // gray-700

  // ── Text ──
  static const Color textPrimary = Color(0xFFF9FAFB); // gray-50
  static const Color textSecondary = Color(0xFF9CA3AF); // gray-400
  static const Color textTertiary = Color(0xFF6B7280); // gray-500
  static const Color textDisabled = Color(0xFF4B5563); // gray-600

  // ── Primary (Blue) ──
  static const Color primary = Color(0xFF2563EB); // blue-600
  static const Color primaryHover = Color(0xFF1D4ED8); // blue-700
  static const Color primaryLight = Color(0xFF3B82F6); // blue-500
  static const Color primarySurface = Color(0x1A2563EB); // blue-600/10

  // ── Secondary (Emerald) ──
  static const Color secondary = Color(0xFF10B981); // emerald-500
  static const Color secondaryHover = Color(0xFF059669); // emerald-600
  static const Color secondarySurface = Color(0x1A10B981); // emerald-500/10

  // ── Tertiary (Violet) ──
  static const Color tertiary = Color(0xFF8B5CF6); // violet-500
  static const Color tertiaryHover = Color(0xFF7C3AED); // violet-600
  static const Color tertiarySurface = Color(0x1A8B5CF6); // violet-500/10

  // ── Semantic ──
  static const Color success = Color(0xFF22C55E); // green-500
  static const Color successSurface = Color(0x1A22C55E);
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color warningSurface = Color(0x1AF59E0B);
  static const Color error = Color(0xFFEF4444); // red-500
  static const Color errorSurface = Color(0x1AEF4444);
  static const Color info = Color(0xFF3B82F6); // blue-500
  static const Color infoSurface = Color(0x1A3B82F6);

  // ── Border ──
  static const Color border = Color(0xFF1F2937); // gray-800
  static const Color borderHover = Color(0xFF374151); // gray-700
  static const Color borderFocus = Color(0xFF2563EB); // blue-600

  // ── Glassmorphism ──
  static const Color glassBg = Color(0x1AFFFFFF); // white/10
  static const Color glassBorder = Color(0x33FFFFFF); // white/20
  static const Color glassHighlight = Color(0x0DFFFFFF); // white/5

  // ── Gradient ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFF111827), Color(0xFF030712)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Chart Colors ──
  static const List<Color> chartPalette = [
    Color(0xFF2563EB), // blue
    Color(0xFF10B981), // emerald
    Color(0xFF8B5CF6), // violet
    Color(0xFFF59E0B), // amber
    Color(0xFFEF4444), // red
    Color(0xFF06B6D4), // cyan
    Color(0xFFEC4899), // pink
    Color(0xFFF97316), // orange
  ];
}
