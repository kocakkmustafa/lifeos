import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/semantic_colors.dart';

/// Builds both Aurora themes from the same geometry and system typography.
ThemeData buildAppTheme({
  Brightness brightness = Brightness.light,
  bool highContrast = false,
}) {
  final p =
      (brightness == Brightness.dark ? LifePalette.dark : LifePalette.light)
          .copyWith(highContrast: highContrast);
  return ThemeData(
    brightness: brightness,
    extensions: [p],
    useMaterial3: true,
    scaffoldBackgroundColor: p.bgPrimary,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      primaryContainer: p.accentSoft,
      onPrimaryContainer: p.inkPrimary,
      secondary: p.success,
      onSecondary: p.bgPrimary,
      secondaryContainer: p.accentSoft,
      onSecondaryContainer: p.inkPrimary,
      tertiary: p.warning,
      onTertiary: p.bgPrimary,
      surface: p.bgPrimary,
      onSurface: p.inkPrimary,
      surfaceContainerHighest: p.bgInset,
      surfaceContainerHigh: p.bgInset,
      surfaceContainer: p.bgElevated,
      surfaceContainerLow: p.bgElevated,
      outline: p.outline,
      outlineVariant: p.line,
      error: p.danger,
      onError: p.bgPrimary,
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        color: p.inkPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 40,
        letterSpacing: -0.8,
        height: 1.05,
      ),
      displayMedium: TextStyle(
        color: p.inkPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 32,
        letterSpacing: -0.64,
        height: 1.15,
      ),
      headlineLarge: TextStyle(
        color: p.inkPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 24,
        letterSpacing: -0.4,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        color: p.inkPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 20,
        letterSpacing: -0.2,
        height: 1.25,
      ),
      headlineSmall: TextStyle(
        color: p.inkPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 17,
        height: 1.35,
      ),
      bodyLarge: TextStyle(color: p.inkPrimary, fontSize: 16, height: 1.55),
      bodyMedium: TextStyle(color: p.inkPrimary, fontSize: 15, height: 1.55),
      bodySmall: TextStyle(color: p.inkSecondary, fontSize: 13, height: 1.45),
      labelLarge: TextStyle(
        color: p.inkPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(
        color: p.inkSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.72,
      ),
    ),
    iconTheme: IconThemeData(color: p.inkSecondary, size: 18),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bgPrimary,
      foregroundColor: p.inkPrimary,
      elevation: 0,
      surfaceTintColor: p.bgPrimary,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: p.bgElevated,
      surfaceTintColor: p.bgPrimary,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: p.line),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
    ),
    dividerColor: p.separator,
  );
}
