import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Extension on BuildContext to provide quick access to theme-related utilities.
extension ThemeContextExtensions on BuildContext {
  /// Quick access to the color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Quick access to the text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Check if the current theme is dark mode
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Get the module color for a given module key (health, finance, education, life)
  Color moduleColor(String module) => GlassTheme.moduleColor(module);

  /// Quick access to GlassTheme semantic colors
  Color get successColor => GlassTheme.success;
  Color get warningColor => GlassTheme.warning;
  Color get errorColor => GlassTheme.error;
  Color get infoColor => GlassTheme.info;

  /// Quick access to GlassTheme text colors
  Color get textPrimary => GlassTheme.textPrimary;
  Color get textSecondary => GlassTheme.textSecondary;
  Color get textTertiary => GlassTheme.textTertiary;

  /// Quick access to GlassTheme spacing constants
  double get spacingXs => GlassTheme.spacingXs;
  double get spacingSm => GlassTheme.spacingSm;
  double get spacingMd => GlassTheme.spacingMd;
  double get spacingLg => GlassTheme.spacingLg;
  double get spacingXl => GlassTheme.spacingXl;

  /// Quick access to GlassTheme radius constants
  double get radiusSm => GlassTheme.radiusSm;
  double get radiusMd => GlassTheme.radiusMd;
  double get radiusLg => GlassTheme.radiusLg;
  double get radiusXl => GlassTheme.radiusXl;

  /// Quick access to GlassTheme background colors
  Color get bgPrimary => GlassTheme.bgPrimary;
  Color get bgSecondary => GlassTheme.bgSecondary;
  Color get bgTertiary => GlassTheme.bgTertiary;
  Color get bgElevated => GlassTheme.bgElevated;

  /// Quick access to GlassTheme accent colors
  Color get primaryColor => GlassTheme.primary;
  Color get secondaryColor => GlassTheme.secondary;
}
