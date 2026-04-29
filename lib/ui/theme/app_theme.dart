import 'package:flutter/material.dart';

import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// LifeOS V2 [ThemeData] builder. Light + dark variants share atoms via
/// the [LifeOsTheme] extension exposed below.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final ink = AppColors.inkPrimary;
    final ink2 = AppColors.inkSecondary;
    return _build(
      brightness: Brightness.light,
      bg: AppColors.bgPrimary,
      bgElevated: AppColors.bgElevated,
      bgInset: AppColors.bgInset,
      ink: ink,
      inkSecondary: ink2,
      inkTertiary: AppColors.inkTertiary,
      line: AppColors.line,
      accent: AppColors.accent,
    );
  }

  static ThemeData dark() {
    final ink = AppColors.inkPrimaryDark;
    final ink2 = AppColors.inkSecondaryDark;
    return _build(
      brightness: Brightness.dark,
      bg: AppColors.bgPrimaryDark,
      bgElevated: AppColors.bgElevatedDark,
      bgInset: AppColors.bgInsetDark,
      ink: ink,
      inkSecondary: ink2,
      inkTertiary: AppColors.inkTertiaryDark,
      line: AppColors.lineDark,
      accent: AppColors.accentDark,
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color bg,
    required Color bgElevated,
    required Color bgInset,
    required Color ink,
    required Color inkSecondary,
    required Color inkTertiary,
    required Color line,
    required Color accent,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
      surface: bg,
      onSurface: ink,
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: line,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textTheme: AppTypography.build(ink: ink, inkSecondary: inkSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg,
        selectedItemColor: ink,
        unselectedItemColor: inkTertiary,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        color: bgElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.brLg),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: line,
        space: 1,
        thickness: 1,
      ),
      iconTheme: IconThemeData(color: ink, size: 20),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: AppColors.bgPrimary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s4, vertical: AppSpace.s3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: line),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s4, vertical: AppSpace.s3),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.brMd),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgInset,
        border: OutlineInputBorder(
          borderRadius: AppRadius.brSm,
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s4,
          vertical: AppSpace.s3,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStatePropertyAll(accent),
        trackColor: WidgetStatePropertyAll(bgInset),
      ),
      extensions: [
        LifeOsTheme(
          bgPrimary: bg,
          bgElevated: bgElevated,
          bgInset: bgInset,
          inkPrimary: ink,
          inkSecondary: inkSecondary,
          inkTertiary: inkTertiary,
          line: line,
          accent: accent,
          accentSoft: AppColors.accentSoft,
          health: AppColors.health,
          finance: AppColors.finance,
          education: AppColors.education,
          life: AppColors.life,
          vehicle: AppColors.vehicle,
          success: AppColors.success,
          warning: AppColors.warning,
          danger: AppColors.danger,
        ),
      ],
    );
  }
}

/// Theme extension exposing semantic tokens. Access via
/// `Theme.of(context).extension<LifeOsTheme>()!`.
class LifeOsTheme extends ThemeExtension<LifeOsTheme> {
  final Color bgPrimary;
  final Color bgElevated;
  final Color bgInset;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color line;
  final Color accent;
  final Color accentSoft;
  final Color health;
  final Color finance;
  final Color education;
  final Color life;
  final Color vehicle;
  final Color success;
  final Color warning;
  final Color danger;

  const LifeOsTheme({
    required this.bgPrimary,
    required this.bgElevated,
    required this.bgInset,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.line,
    required this.accent,
    required this.accentSoft,
    required this.health,
    required this.finance,
    required this.education,
    required this.life,
    required this.vehicle,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// Domain → color lookup. Pass a domain key string and get back the
  /// canonical dot/border color.
  Color domainColor(String domain) {
    switch (domain.toLowerCase()) {
      case 'health':
      case 'sağlık':
      case 'saglik':
        return health;
      case 'finance':
      case 'finans':
        return finance;
      case 'education':
      case 'eğitim':
      case 'egitim':
        return education;
      case 'life':
      case 'yaşam':
      case 'yasam':
        return life;
      case 'vehicle':
      case 'araç':
      case 'arac':
        return vehicle;
      default:
        return accent;
    }
  }

  @override
  ThemeExtension<LifeOsTheme> copyWith({
    Color? bgPrimary,
    Color? bgElevated,
    Color? bgInset,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? line,
    Color? accent,
    Color? accentSoft,
    Color? health,
    Color? finance,
    Color? education,
    Color? life,
    Color? vehicle,
    Color? success,
    Color? warning,
    Color? danger,
  }) {
    return LifeOsTheme(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgElevated: bgElevated ?? this.bgElevated,
      bgInset: bgInset ?? this.bgInset,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      line: line ?? this.line,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      health: health ?? this.health,
      finance: finance ?? this.finance,
      education: education ?? this.education,
      life: life ?? this.life,
      vehicle: vehicle ?? this.vehicle,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  ThemeExtension<LifeOsTheme> lerp(
      covariant ThemeExtension<LifeOsTheme>? other, double t) {
    if (other is! LifeOsTheme) return this;
    return LifeOsTheme(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      bgInset: Color.lerp(bgInset, other.bgInset, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      health: Color.lerp(health, other.health, t)!,
      finance: Color.lerp(finance, other.finance, t)!,
      education: Color.lerp(education, other.education, t)!,
      life: Color.lerp(life, other.life, t)!,
      vehicle: Color.lerp(vehicle, other.vehicle, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

/// Convenience extension — `context.lifeos` returns the active `LifeOsTheme`.
extension LifeOsThemeContext on BuildContext {
  LifeOsTheme get lifeos => Theme.of(this).extension<LifeOsTheme>()!;
}
