import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class EnergyBudgetScreen extends ConsumerWidget {
  const EnergyBudgetScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Enerji Butcesi'),
      body: Padding(padding: AppSpacing.screenPadding, child: Column(children: [
        AppCard(elevation: CardElevation.medium, child: Column(children: [
          AppCircularProgress(value: 0.65, size: 120, strokeWidth: 12, color: AppColors.warning,
            child: Text('65%', style: AppTypography.monoLarge.copyWith(color: AppColors.warning))),
          const SizedBox(height: AppSpacing.sm),
          Text('Kalan Enerji', style: AppTypography.titleSmall),
        ])),
      ])),
    );
  }
}
