import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_chip.dart';
import '../../../../core/widgets/atoms/app_slider.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/health_providers.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key});
  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  String _selectedType = 'Kosu';
  double _duration = 30;
  double _intensity = 5;

  static const _types = ['Kosu', 'Yuruyus', 'Bisiklet', 'Yuzme', 'Yoga', 'Agirlik', 'HIIT', 'Dans'];

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(workoutLogsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Antrenman'),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Aktivite Tipi', style: AppTypography.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: _types.map((t) => AppChip(
              label: t,
              isSelected: _selectedType == t,
              onTap: () => setState(() => _selectedType = t),
            )).toList()),
            const SizedBox(height: AppSpacing.md),
            AppSlider(label: 'Sure (dk)', value: _duration, max: 120, onChanged: (v) => setState(() => _duration = v), activeColor: AppColors.error),
            const SizedBox(height: AppSpacing.sm),
            AppSlider(label: 'Yogunluk', value: _intensity, onChanged: (v) => setState(() => _intensity = v), activeColor: AppColors.warning),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Kaydet', onPressed: () {}),
          ])),
          const SizedBox(height: AppSpacing.xl),
          Text('Gecmis', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          logsAsync.when(
            data: (logs) => logs.isEmpty
                ? const EmptyState(icon: Icons.fitness_center, title: 'Henuz antrenman yok')
                : Column(children: logs.take(10).map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: AppCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(l.activityType, style: AppTypography.bodyLarge),
                      Text('${l.durationMinutes} dk', style: AppTypography.mono),
                    ])),
                  )).toList()),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(child: Text('Hata')),
          ),
        ],
      ),
    );
  }
}
