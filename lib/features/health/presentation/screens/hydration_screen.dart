import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class HydrationScreen extends ConsumerStatefulWidget {
  const HydrationScreen({super.key});
  @override
  ConsumerState<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends ConsumerState<HydrationScreen> {
  int _glasses = 0;
  static const int _goal = 8;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Su Takibi'),
      body: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(children: [
          AppCard(elevation: CardElevation.medium, child: Column(children: [
            AppCircularProgress(value: _glasses / _goal, size: 120, strokeWidth: 12, color: AppColors.info,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('$_glasses', style: AppTypography.monoLarge.copyWith(color: AppColors.info)),
                Text('/ $_goal', style: AppTypography.bodySmall),
              ]),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Gunluk Hedef', style: AppTypography.titleSmall),
          ])),
          const SizedBox(height: AppSpacing.xl),
          Expanded(child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: _goal,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => setState(() => _glasses = i < _glasses ? i : i + 1),
              child: AnimatedContainer(
                duration: AppSpacing.durationFast,
                decoration: BoxDecoration(
                  color: i < _glasses ? AppColors.info.withValues(alpha: 0.2) : AppColors.surface,
                  borderRadius: AppSpacing.borderRadiusMd,
                  border: Border.all(color: i < _glasses ? AppColors.info : AppColors.border),
                ),
                child: Icon(Icons.water_drop, color: i < _glasses ? AppColors.info : AppColors.textTertiary, size: 32),
              ),
            ),
          )),
        ]),
      ),
    );
  }
}
