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
  // Dark values: Gümüş Erik design system table (📐 Tasarım Sistemi).
  Color get bgPrimary => _mix(LifeTokens.bgPrimary, const Color(0xFF0D0E12));
  Color get bgElevated => _mix(LifeTokens.bgElevated, const Color(0xFF15161C));
  Color get bgInset => _mix(LifeTokens.bgInset, const Color(0xFF181A21));
  Color get line => _mix(LifeTokens.line, const Color(0x12FFFFFF));
  Color get glassHighlight =>
      _mix(LifeTokens.glassHighlight, const Color(0xFF1E1F26));
  Color get glassShadow =>
      _mix(LifeTokens.glassShadow, const Color(0xFF000000));

  /// Backdrop glow radials (silver-blue, plum, copper).
  Color get auroraBlue => _mix(LifeTokens.auroraBlue, const Color(0xCC3856A8));
  Color get auroraLilac =>
      _mix(LifeTokens.auroraLilac, const Color(0xAD8C3478));
  Color get auroraCopper =>
      _mix(LifeTokens.auroraCopper, const Color(0x6BA85E32));

  /// Light card glass (no blur) rgba(255,255,255,.46) / rgba(32,34,44,.40).
  Color get glassCard => _mix(LifeTokens.glassCard, const Color(0x6620222C));

  /// Real-blur glass (dock, hero) rgba(255,255,255,.30) / rgba(30,31,38,.30).
  Color get glassFill => _mix(LifeTokens.glassFill, const Color(0x4D1E1F26));

  /// Chat page / bottom sheet glass.
  Color get glassChat => _mix(LifeTokens.glassChat, const Color(0x8016171C));

  /// Progress bar track and gradient fill stops (light / dark).
  Color get barTrack => _mix(LifeTokens.barTrack, const Color(0x14FFFFFF));
  List<Color> get barGradient => [
    _mix(LifeTokens.barGradient[0], const Color(0xFF6F8DE6)),
    _mix(LifeTokens.barGradient[1], const Color(0xFFC58FC0)),
    _mix(LifeTokens.barGradient[2], const Color(0xFFE3A27A)),
  ];

  Color get inkPrimary => _mix(LifeTokens.inkPrimary, const Color(0xFFEEF0F4));
  Color get inkSecondary =>
      _mix(LifeTokens.inkSecondary, const Color(0xFFA3A8B3));

  /// Permanent alias of [inkSecondary] (the system has no third ink).
  Color get inkTertiary => inkSecondary;
  Color get accent => _mix(LifeTokens.accent, const Color(0xFFD4A5C6));
  Color get accentSoft => _mix(LifeTokens.accentSoft, const Color(0x21D4A5C6));

  /// Plum used as text/icon on glass; lighter in dark mode.
  Color get accentText => _mix(LifeTokens.accentText, const Color(0xFFE6C3DB));
  Color get onAccent => _mix(LifeTokens.onAccent, const Color(0xFF0D0E12));

  /// Copper (data emphasis) as fill/graphic and as text.
  Color get copper => _mix(LifeTokens.copper, const Color(0xFFE0A07A));
  Color get copperText => _mix(LifeTokens.copperText, const Color(0xFFE8AE88));

  /// Opaque version of a translucent glass [tint] over the ground. Used by
  /// "reduce glass / high contrast / low power": same tone, no transparency.
  Color solidOf(Color tint) => Color.alphaBlend(tint, bgPrimary);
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
  Color get accentDark => _mix(LifeTokens.accentDark, const Color(0xFFD4A5C6));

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
      : _mix(LifeTokens.inkSecondary, const Color(0xFF7A808C));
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
    _mix(LifeTokens.primaryGradient[1], const Color(0xFF9FBAE5)),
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
