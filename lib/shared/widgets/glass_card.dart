import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

/// `GlassCard` — Claude Design V2 alias.
///
/// Originally a glassmorphism BackdropFilter card. Now a flat warm-paper
/// container with a hairline border. The class name is kept for binary
/// compatibility with ~80 callers; behaviour is pure Claude Design.
enum ElevationLevel { low, medium, high }

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final double blur; // ignored — kept for source compat
  final Color? baseColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final ElevationLevel elevation;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.borderRadius = LifeTokens.radiusCard,
    this.blur = 0,
    this.baseColor,
    this.borderColor,
    this.onTap,
    this.semanticLabel,
    this.elevation = ElevationLevel.medium,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: baseColor ?? LifePalette.of(context).bgElevated,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? LifePalette.of(context).separator,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      card = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: card,
      );
    }

    if (semanticLabel != null) {
      return Semantics(
        label: semanticLabel,
        button: onTap != null,
        enabled: onTap != null,
        child: card,
      );
    }

    return card;
  }
}
