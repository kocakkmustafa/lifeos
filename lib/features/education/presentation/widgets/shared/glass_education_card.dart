import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

/// `GlassEducationCard` — Claude Design V2 alias.
///
/// Was a dark frosted-glass card. Now a flat warm-paper card with
/// hairline border.
class GlassEducationCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double borderRadius;

  const GlassEducationCard({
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
