import 'dart:ui';
import 'package:flutter/material.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';

enum ElevationLevel {
  low,
  medium,
  high,
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final double blur;
  final Color baseColor;
  final Color borderColor;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final ElevationLevel elevation;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.borderRadius = GlassTheme.radiusLg,
    this.blur = 8.0,
    this.baseColor = GlassTheme.cardGlass,
    this.borderColor = GlassTheme.cardBorder,
    this.onTap,
    this.semanticLabel,
    this.elevation = ElevationLevel.medium,
  });

  /// Get blur intensity based on elevation level
  double _getBlurIntensity() {
    switch (elevation) {
      case ElevationLevel.low:
        return 4.0;
      case ElevationLevel.medium:
        return 8.0;
      case ElevationLevel.high:
        return 12.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBlur = _getBlurIntensity();

    Widget card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: effectiveBlur, sigmaY: effectiveBlur),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      card = GestureDetector(
        onTap: onTap,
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
