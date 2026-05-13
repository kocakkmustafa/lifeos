import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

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
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: LifeTokens.line),
      ),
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
/// accent dot + serif title.
class GlassCardHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final Widget? trailing;

  const GlassCardHeader({
    super.key,
    required this.title,
    required this.icon,
    this.accentColor = LifeTokens.accent,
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
            color: accentColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Fraunces',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: LifeTokens.inkPrimary,
              letterSpacing: -0.2,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Small metric tile for use inside health widgets — Claude Design.
class MiniMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData? icon;

  const MiniMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.color = LifeTokens.inkPrimary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) Icon(icon, color: color, size: 14),
        if (icon != null) const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Inter',
            color: LifeTokens.inkTertiary,
            fontSize: 10,
            letterSpacing: 0.08 * 10,
          ),
        ),
      ],
    );
  }
}
