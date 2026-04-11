import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/goals_providers.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(activeGoalsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Hedefler'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: goalsAsync.when(
        data: (goals) => goals.isEmpty
            ? const EmptyState(icon: Icons.flag, title: 'Hedef yok', actionLabel: 'Hedef Ekle')
            : ListView.builder(padding: AppSpacing.screenPadding, itemCount: goals.length, itemBuilder: (_, i) {
                final g = goals[i];
                return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(g.title, style: AppTypography.bodyLarge),
                  Text(g.area, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: AppSpacing.xs),
                  AppProgressBar(value: g.isCompleted ? 1.0 : 0.0, showLabel: true, color: AppColors.secondary),
                  if (g.deadline != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text('Son: ${g.deadline!.day}/${g.deadline!.month}/${g.deadline!.year}', style: AppTypography.labelSmall.copyWith(color: AppColors.textTertiary)),
                  ],
                ])));
              }),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Hata')),
      ),
    );
  }
}
