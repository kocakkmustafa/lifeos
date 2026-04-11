import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/habits_providers.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(activeHabitsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Aliskanliklar'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: habitsAsync.when(
        data: (habits) => habits.isEmpty
            ? const EmptyState(icon: Icons.repeat, title: 'Aliskanlik yok', actionLabel: 'Ekle')
            : ListView.builder(padding: AppSpacing.screenPadding, itemCount: habits.length, itemBuilder: (_, i) {
                final h = habits[i];
                return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppCard(child: Row(children: [
                  Icon(Icons.check_circle_outline, color: AppColors.primary, size: 28),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(h.name, style: AppTypography.bodyLarge),
                    Text(h.frequency, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ])),
                  Text('0', style: AppTypography.mono.copyWith(color: AppColors.warning)),
                  const SizedBox(width: 2),
                  Icon(Icons.local_fire_department, color: AppColors.warning, size: 16),
                ])));
              }),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Hata')),
      ),
    );
  }
}
