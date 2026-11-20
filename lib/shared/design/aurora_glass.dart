import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// App-level preferences; OS high contrast and reduced motion take precedence.
///
/// [solid] answers "should glass become an opaque surface of the same tone?"
/// (reduce glass / high contrast / low power). [still] answers "reduce
/// motion?".
class AuroraSettings extends InheritedWidget {
  final bool reduceGlass;
  final bool reduceMotion;

  /// App-level low power mode: glass becomes solid, motion unaffected.
  final bool lowPower;
  const AuroraSettings({
    super.key,
    this.reduceGlass = false,
    this.reduceMotion = false,
    this.lowPower = false,
    required super.child,
  });
  static bool solid(BuildContext context) {
    final s = context.dependOnInheritedWidgetOfExactType<AuroraSettings>();
    return (s?.reduceGlass ?? false) ||
        (s?.lowPower ?? false) ||
        MediaQuery.highContrastOf(context);
  }

  static bool still(BuildContext context) =>
      (context
              .dependOnInheritedWidgetOfExactType<AuroraSettings>()
              ?.reduceMotion ??
          false) ||
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);
  @override
  bool updateShouldNotify(AuroraSettings oldWidget) =>
      reduceGlass != oldWidget.reduceGlass ||
      reduceMotion != oldWidget.reduceMotion ||
      lowPower != oldWidget.lowPower;
}

/// Glass kinds. Real blur exists only for [hero] (24), [dock] (28) and
/// [sheet] (32); [card] is translucent without blur. [control] and
/// [navigation] are legacy names kept for screens not yet migrated: they
/// render as [hero] and [dock].
enum GlassLevel {
  card,
  control,
  navigation,
  hero,
  dock,
  sheet;

  /// Gaussian sigma of the real blur; 0 means no BackdropFilter at all.
  double get blur => switch (this) {
    card => 0,
    control || hero => 24,
    navigation || dock => 28,
    sheet => 32,
  };
}

/// Groups all [LifeGlass] blurs below it into one shared backdrop capture
/// (Flutter `BackdropGroup`). Put one near the top of a screen that shows
/// the dock and a hero card together. At most 2 real glasses per screen.
class LifeGlassGroup extends StatelessWidget {
  final Widget child;
  const LifeGlassGroup({super.key, required this.child});
  @override
  Widget build(BuildContext context) => BackdropGroup(child: child);
}

/// A bounded, clipped glass layer.
///
/// Fill by level: [GlassLevel.card] light card glass (no blur), hero/dock
/// the lighter glass fill, sheet the chat glass. When reduce-glass, high
/// contrast or low power is on, the same tone is painted as an opaque
/// surface; sizes never change. Never nest a glass inside another glass.
class LifeGlass extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final GlassLevel level;
  final bool selected;
  final VoidCallback? onTap;
  const LifeGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius,
    this.level = GlassLevel.card,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final solid = AuroraSettings.solid(context);
    final radius = borderRadius ?? BorderRadius.circular(LifeTokens.radiusCard);
    final p = LifePalette.of(context);
    final tint = switch (level) {
      GlassLevel.card => p.glassCard,
      GlassLevel.sheet => p.glassChat,
      _ => p.glassFill,
    };
    // Solid fallback keeps the tone: blend the glass over the ground; the
    // selected state adds the soft plum on top.
    var fill = solid ? p.solidOf(tint) : tint;
    if (selected) fill = Color.alphaBlend(p.accentSoft, fill);
    // Glass on hero/dock/sheet lets the glow through, so pair the translucent
    // fill with a stronger solid-ish base only when opaque is requested.
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(color: solid ? p.outline : p.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    final blur = level.blur;
    if (blur > 0) {
      // Keep subtree identity when accessibility toggles. enabled=false skips
      // the compositing filter without destroying an in-progress State.
      surface = BackdropFilter.grouped(
        enabled: !solid,
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surface,
      );
    }
    return ClipRRect(borderRadius: radius, child: surface);
  }
}

/// Static glow (silver-blue top-left, plum right, copper bottom); the slow
/// 10 s drift is a later screen-level addition. Solid ground when glass is
/// reduced.
class AuroraBackdrop extends StatelessWidget {
  /// Glow peak strength relative to the token alpha. The tokens are the
  /// design values; the backdrop is drawn softer so secondary text keeps
  /// >= 4.5:1 where it sits on the glow (A11Y-03a).
  static const double glowStrength = .5;
  static Color _glow(Color c) => c.withValues(alpha: c.a * glowStrength);

  final Widget child;
  const AuroraBackdrop({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final solid = AuroraSettings.solid(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: LifePalette.of(context).bgPrimary),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!solid) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-1.15, -1),
                  radius: 1.25,
                  colors: [
                    _glow(LifePalette.of(context).auroraBlue),
                    LifePalette.of(context).auroraBlue.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(1.1, -.1),
                  radius: 1.3,
                  colors: [
                    _glow(LifePalette.of(context).auroraLilac),
                    LifePalette.of(context).auroraLilac.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-.2, 1.2),
                  radius: 1.1,
                  colors: [
                    _glow(LifePalette.of(context).auroraCopper),
                    LifePalette.of(context).auroraCopper.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}
