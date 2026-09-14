import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// App-level preferences; OS high contrast and reduced motion take precedence.
class AuroraSettings extends InheritedWidget {
  final bool reduceGlass;
  final bool reduceMotion;
  const AuroraSettings({
    super.key,
    this.reduceGlass = false,
    this.reduceMotion = false,
    required super.child,
  });
  static bool solid(BuildContext context) =>
      (context
              .dependOnInheritedWidgetOfExactType<AuroraSettings>()
              ?.reduceGlass ??
          false) ||
      MediaQuery.highContrastOf(context);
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
      reduceMotion != oldWidget.reduceMotion;
}

enum GlassLevel { card, control, navigation }

/// A bounded, clipped glass layer. Data cards are deliberately more opaque.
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
    final palette = LifePalette.of(context);
    final card = level == GlassLevel.card;
    final fill = selected
        ? LifePalette.of(context).accentSoft
        : LifePalette.of(context).bgElevated;
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: solid ? fill : null,
        gradient: solid
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  LifePalette.of(
                    context,
                  ).glassHighlight.withValues(alpha: card ? .96 : .86),
                  fill.withValues(alpha: card ? .91 : .65),
                ],
              ),
        borderRadius: radius,
        border: Border.all(
          color: solid || selected || level != GlassLevel.card
              ? palette.outline
              : (palette.isDark
                    ? palette.line
                    : palette.glassHighlight.withValues(alpha: .94)),
        ),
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
    final blur = level == GlassLevel.navigation ? 24.0 : (card ? 10.0 : 16.0);
    // Keep subtree identity when accessibility toggles. enabled=false skips
    // the compositing filter without destroying an in-progress form's State.
    surface = BackdropFilter(
      enabled: !solid,
      filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: surface,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: solid
            ? const []
            : [
                BoxShadow(
                  color: palette.glassShadow.withValues(
                    alpha: palette.isDark ? .22 : .08,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                  spreadRadius: -6,
                ),
              ],
      ),
      child: ClipRRect(borderRadius: radius, child: surface),
    );
  }
}

/// Static Aurora light; only controls animate, never a perpetual background.
class AuroraBackdrop extends StatelessWidget {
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
                  center: const Alignment(-1, -.75),
                  radius: 1.25,
                  colors: [
                    LifePalette.of(context).auroraBlue,
                    const Color(0x00C8D6F5),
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
                    LifePalette.of(context).auroraLilac,
                    const Color(0x00D7BDEA),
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
                    LifePalette.of(context).auroraBlue,
                    const Color(0x00C8D6F5),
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
