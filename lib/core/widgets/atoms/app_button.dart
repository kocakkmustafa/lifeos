import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isExpanded = true,
    this.size = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isExpanded;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _resolveColors();

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fg,
            ),
          )
        : Row(
            mainAxisSize:
                isExpanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(label, style: AppTypography.labelLarge.copyWith(color: fg)),
            ],
          );

    return SizedBox(
      width: isExpanded ? double.infinity : null,
      height: size,
      child: Material(
        color: bg,
        borderRadius: AppSpacing.borderRadiusMd,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: AppSpacing.borderRadiusMd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            decoration: BoxDecoration(
              borderRadius: AppSpacing.borderRadiusMd,
              border: Border.all(color: border),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }

  (Color bg, Color fg, Color border) _resolveColors() {
    return switch (variant) {
      AppButtonVariant.primary => (
          AppColors.primary,
          AppColors.textPrimary,
          AppColors.primary,
        ),
      AppButtonVariant.secondary => (
          Colors.transparent,
          AppColors.primary,
          AppColors.border,
        ),
      AppButtonVariant.ghost => (
          Colors.transparent,
          AppColors.textSecondary,
          Colors.transparent,
        ),
      AppButtonVariant.danger => (
          AppColors.error,
          AppColors.textPrimary,
          AppColors.error,
        ),
    };
  }
}
