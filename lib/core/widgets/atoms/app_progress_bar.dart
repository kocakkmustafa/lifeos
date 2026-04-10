import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.color,
    this.trackColor,
    this.borderRadius,
    this.showLabel = false,
  });

  /// 0.0 to 1.0
  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;
  final BorderRadius? borderRadius;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppSpacing.borderRadiusFull;
    final activeColor = color ?? AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: radius,
          child: SizedBox(
            height: height,
            child: LinearProgressIndicator(
              value: value.clamp(0, 1),
              backgroundColor: trackColor ?? AppColors.surfaceHigh,
              valueColor: AlwaysStoppedAnimation(activeColor),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 2),
          Text(
            '${(value * 100).round()}%',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ],
    );
  }
}

class AppCircularProgress extends StatelessWidget {
  const AppCircularProgress({
    super.key,
    required this.value,
    this.size = 64,
    this.strokeWidth = 6,
    this.color,
    this.trackColor,
    this.child,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: value.clamp(0, 1),
            strokeWidth: strokeWidth,
            backgroundColor: trackColor ?? AppColors.surfaceHigh,
            valueColor:
                AlwaysStoppedAnimation(color ?? AppColors.primary),
            strokeCap: StrokeCap.round,
          ),
          ?child,
        ],
      ),
    );
  }
}
