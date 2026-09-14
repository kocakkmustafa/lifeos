import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// `GlassHealthCard` — Claude Design V2 alias.
///
/// Was a frosted glassmorphism BackdropFilter card with dark surfaces.
/// Now a flat warm-paper card with hairline border so every legacy
/// health-dashboard widget gets the Claude Design surface for free.
class GlassHealthCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double borderRadius;

  const GlassHealthCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderRadius = LifeTokens.radiusCard,
  });

  @override
  Widget build(BuildContext context) {
    final card = LifeGlass(
      padding: padding,
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
    return Padding(
      padding: margin,
      child: onTap == null
          ? card
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(borderRadius),
              child: card,
            ),
    );
  }
}

/// Section header used inside `GlassHealthCard`. Claude Design — terracotta
/// accent dot + system-font title.
class GlassCardHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? accentColor;
  final Widget? trailing;

  const GlassCardHeader({
    super.key,
    required this.title,
    required this.icon,
    this.accentColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: accentColor ?? LifePalette.of(context).accent,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: LifePalette.of(context).inkPrimary,
              letterSpacing: -0.2,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Small metric tile for use inside health widgets — Claude Design.
class MiniMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final IconData? icon;

  const MiniMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(
            icon,
            color: color ?? LifePalette.of(context).inkPrimary,
            size: 14,
          ),
        if (icon != null) const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFeatures: const [FontFeature.tabularFigures()],
            color: color ?? LifePalette.of(context).inkPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: LifePalette.of(context).inkTertiary,
            fontSize: 10,
            letterSpacing: 0.08 * 10,
          ),
        ),
      ],
    );
  }
}
