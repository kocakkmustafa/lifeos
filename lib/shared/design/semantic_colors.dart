import 'package:flutter/material.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Immutable, context-bound color roles. Geometry and light constants remain
/// in LifeTokens. No global brightness state: nested themes stay independent.
@immutable
class LifePalette extends ThemeExtension<LifePalette> {
  final double darkProgress;
  final bool highContrast;
  const LifePalette({this.darkProgress = 0, this.highContrast = false});
  static const light = LifePalette();
  static const dark = LifePalette(darkProgress: 1);
  bool get isDark => darkProgress >= .5;

  static LifePalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<LifePalette>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  Color _mix(Color light, Color dark) => Color.lerp(light, dark, darkProgress)!;
  Color get bgPrimary => _mix(LifeTokens.bgPrimary, const Color(0xFF141824));
  Color get bgElevated => _mix(LifeTokens.bgElevated, const Color(0xFF202433));
  Color get bgInset => _mix(LifeTokens.bgInset, const Color(0xFF181D2C));
  Color get line => _mix(LifeTokens.line, const Color(0xFF4D475F));
  Color get glassHighlight =>
      _mix(LifeTokens.glassHighlight, const Color(0xFF2B3042));
  Color get glassShadow =>
      _mix(LifeTokens.glassShadow, const Color(0xFF000000));
  Color get auroraBlue => _mix(LifeTokens.auroraBlue, const Color(0x5046639E));
  Color get auroraLilac =>
      _mix(LifeTokens.auroraLilac, const Color(0x3D8062A2));
  Color get inkPrimary => _mix(LifeTokens.inkPrimary, const Color(0xFFEEEAF5));
  Color get inkSecondary =>
      _mix(LifeTokens.inkSecondary, const Color(0xFFB4AEC4));
  Color get inkTertiary =>
      _mix(LifeTokens.inkTertiary, const Color(0xFFADA5BC));
  Color get accent => _mix(LifeTokens.accent, const Color(0xFFC3A6E5));
  Color get accentSoft => _mix(LifeTokens.accentSoft, const Color(0xFF493C5D));
  Color get onAccent => _mix(LifeTokens.onAccent, const Color(0xFF261F32));
  Color get success => _mix(LifeTokens.success, const Color(0xFF98C4AC));
  Color get warning => _mix(LifeTokens.warning, const Color(0xFFDFC08A));
  Color get danger => _mix(LifeTokens.danger, const Color(0xFFE6A0AD));
  Color get domainHealth =>
      _mix(LifeTokens.domainHealth, const Color(0xFF98C4AC));
  Color get domainFinance =>
      _mix(LifeTokens.domainFinance, const Color(0xFFDFC08A));
  Color get domainEducation =>
      _mix(LifeTokens.domainEducation, const Color(0xFF9FBAE5));
  Color get domainLife => _mix(LifeTokens.domainLife, const Color(0xFFC3A6E5));
  Color get domainVehicle =>
      _mix(LifeTokens.domainVehicle, const Color(0xFF9AC5CD));
  Color get accentDark => _mix(LifeTokens.accentDark, const Color(0xFFC3A6E5));

  /// Stored custom colors keep their identity; only the icon ink is adapted.
  static Color contrastingInk(Color opaqueFill) =>
      opaqueFill.computeLuminance() > .179 ? Colors.black : Colors.white;
  Color domain(LifeDomain domain) => switch (domain) {
    LifeDomain.health => domainHealth,
    LifeDomain.finance => domainFinance,
    LifeDomain.education => domainEducation,
    LifeDomain.life => domainLife,
    LifeDomain.vehicle => domainVehicle,
  };

  /// Legacy catalog accents are presentation metadata, never user colors.
  Color catalogAccent(Color lightColor) {
    if (lightColor == LifeTokens.success) return success;
    if (lightColor == LifeTokens.domainEducation) return domainEducation;
    if (lightColor == LifeTokens.accent) return accent;
    return lightColor;
  }

  /// Meaningful control borders are stronger than decorative separators.
  Color get outline => highContrast
      ? inkSecondary
      : _mix(LifeTokens.inkTertiary, const Color(0xFF817C92));
  Color get separator => highContrast ? outline : line;
  List<Color> get chartSeries => [
    domainFinance,
    domainHealth,
    domainEducation,
    domainLife,
    accent,
    domainVehicle,
  ];
  List<Color> get primaryGradient => [
    accent,
    _mix(LifeTokens.accentSoft, const Color(0xFF9FBAE5)),
  ];

  @override
  LifePalette copyWith({double? darkProgress, bool? highContrast}) =>
      LifePalette(
        darkProgress: darkProgress ?? this.darkProgress,
        highContrast: highContrast ?? this.highContrast,
      );

  @override
  LifePalette lerp(covariant LifePalette? other, double t) {
    if (other == null) return this;
    return LifePalette(
      darkProgress: darkProgress + (other.darkProgress - darkProgress) * t,
      highContrast: t < .5 ? highContrast : other.highContrast,
    );
  }
}
