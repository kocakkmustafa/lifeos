import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../atoms/app_card.dart';
import '../atoms/app_progress_bar.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.score,
    this.color,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final double score; // 0–100
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;

    return AppCard(
      elevation: CardElevation.medium,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: activeColor.withValues(alpha: 0.15),
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Icon(icon, size: 20, color: activeColor),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${score.round()}',
            style: AppTypography.monoLarge.copyWith(color: activeColor),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppProgressBar(
            value: score / 100,
            color: activeColor,
            height: 4,
          ),
        ],
      ),
    );
  }
}
