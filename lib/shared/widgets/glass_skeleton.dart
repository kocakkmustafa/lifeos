import 'package:flutter/material.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';

/// Shimmering placeholder block for loading states.
///
/// Usage:
/// ```dart
/// const GlassSkeleton(height: 120, width: double.infinity);
/// const GlassSkeleton.text(lines: 3);
/// const GlassSkeleton.avatar(size: 40);
/// ```
class GlassSkeleton extends StatefulWidget {
  final double? height;
  final double? width;
  final double radius;
  final EdgeInsetsGeometry margin;

  const GlassSkeleton({
    super.key,
    this.height,
    this.width,
    this.radius = GlassTheme.radiusMd,
    this.margin = EdgeInsets.zero,
  });

  const GlassSkeleton.avatar({
    super.key,
    double size = 40,
    this.margin = EdgeInsets.zero,
  })  : height = size,
        width = size,
        radius = 999;

  /// Multi-line text skeleton. Pass [lines] for stacked bars.
  static Widget text({
    int lines = 3,
    double spacing = 8,
    double lineHeight = 12,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(lines, (i) {
        final isLast = i == lines - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : spacing),
          child: GlassSkeleton(
            height: lineHeight,
            width: isLast ? 140 : double.infinity,
            radius: 6,
          ),
        );
      }),
    );
  }

  @override
  State<GlassSkeleton> createState() => _GlassSkeletonState();
}

class _GlassSkeletonState extends State<GlassSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (ctx, _) {
        return Container(
          height: widget.height,
          width: widget.width,
          margin: widget.margin,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + _ctrl.value * 2, 0),
              end: Alignment(1.0 + _ctrl.value * 2, 0),
              colors: const [
                Color(0x0DFFFFFF), // 5% white
                Color(0x1AFFFFFF), // 10% white
                Color(0x0DFFFFFF),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// Pre-built skeleton for a card-list row layout.
class GlassCardSkeleton extends StatelessWidget {
  final int count;
  final double itemHeight;
  final EdgeInsets padding;

  const GlassCardSkeleton({
    super.key,
    this.count = 3,
    this.itemHeight = 96,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        children: List.generate(count, (i) {
          return Padding(
            padding: EdgeInsets.only(bottom: i == count - 1 ? 0 : 12),
            child: GlassSkeleton(height: itemHeight),
          );
        }),
      ),
    );
  }
}
