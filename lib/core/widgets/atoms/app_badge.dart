import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

enum BadgeVariant { info, success, warning, error, neutral }

class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.neutral,
    this.icon,
  });

  final String label;
  final BadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _resolveColors();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppSpacing.borderRadiusFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 2),
          ],
          Text(label, style: AppTypography.labelSmall.copyWith(color: fg)),
        ],
      ),
    );
  }

  (Color, Color) _resolveColors() {
    return switch (variant) {
      BadgeVariant.info => (AppColors.infoSurface, AppColors.info),
      BadgeVariant.success => (AppColors.successSurface, AppColors.success),
      BadgeVariant.warning => (AppColors.warningSurface, AppColors.warning),
      BadgeVariant.error => (AppColors.errorSurface, AppColors.error),
      BadgeVariant.neutral => (AppColors.surfaceHigh, AppColors.textSecondary),
    };
  }
}
