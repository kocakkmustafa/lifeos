import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

enum CardElevation { low, medium, high }

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.elevation = CardElevation.low,
    this.onTap,
    this.padding,
    this.margin,
    this.borderRadius,
    this.borderColor,
    this.gradient,
  });

  final Widget child;
  final CardElevation elevation;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppSpacing.borderRadiusLg;
    final (bg, blur, shadow) = _resolveElevation();

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Container(
                padding: padding ??
                    const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: bg,
                  gradient: gradient,
                  borderRadius: radius,
                  border: Border.all(
                    color: borderColor ?? AppColors.glassBorder,
                    width: 1,
                  ),
                  boxShadow: shadow,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  (Color, double, List<BoxShadow>) _resolveElevation() {
    return switch (elevation) {
      CardElevation.low => (
          AppColors.glassBg,
          5,
          AppSpacing.shadowSm,
        ),
      CardElevation.medium => (
          AppColors.glassBg,
          10,
          AppSpacing.shadowMd,
        ),
      CardElevation.high => (
          const Color(0x26FFFFFF),
          15,
          AppSpacing.shadowLg,
        ),
    };
  }
}
