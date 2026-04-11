import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/atoms/app_slider.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class DigitalDetoxScreen extends ConsumerStatefulWidget {
  const DigitalDetoxScreen({super.key});
  @override
  ConsumerState<DigitalDetoxScreen> createState() => _DigitalDetoxScreenState();
}

class _DigitalDetoxScreenState extends ConsumerState<DigitalDetoxScreen> {
  double _screenFreeHours = 4;
  static const double _goal = 8;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Dijital Detoks'),
      body: Padding(padding: AppSpacing.screenPadding, child: Column(children: [
        AppCard(elevation: CardElevation.medium, child: Column(children: [
          AppCircularProgress(value: _screenFreeHours / _goal, size: 120, strokeWidth: 12, color: AppColors.warning,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('${_screenFreeHours.round()}', style: AppTypography.monoLarge.copyWith(color: AppColors.warning)),
              Text('/ ${_goal.round()} saat', style: AppTypography.bodySmall),
            ])),
          const SizedBox(height: AppSpacing.sm),
          Text('Ekransiz Saat', style: AppTypography.titleSmall),
        ])),
        const SizedBox(height: AppSpacing.xl),
        AppCard(child: AppSlider(label: 'Bugunun Ekransiz Saati', value: _screenFreeHours, max: 16,
          onChanged: (v) => setState(() => _screenFreeHours = v), activeColor: AppColors.warning)),
      ])),
    );
  }
}
