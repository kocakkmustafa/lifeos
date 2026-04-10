import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/habits_providers.dart';

class HabitGridScreen extends ConsumerWidget {
  const HabitGridScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(activeHabitsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Alışkanlıklar')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddHabit(context, ref),
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: habitsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (habits) {
            if (habits.isEmpty) {
              return Center(
                child: Text(
                  'Henüz alışkanlık yok.\n+ butonuyla ekle.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: habits.length,
              itemBuilder: (context, i) =>
                  _HabitTile(habit: habits[i]),
            );
          },
        ),
      ),
    );
  }

  void _showAddHabit(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Yeni Alışkanlık', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Alışkanlık adı'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  if (nameController.text.isEmpty) return;
                  final userId =
                      await ref.read(currentUserIdProvider.future);
                  await ref.read(habitsDaoProvider).insertHabit(
                        HabitsCompanion.insert(
                          userId: userId,
                          name: nameController.text,
                          frequency: 'daily',
                          createdAt: DateTime.now().toUtc(),
                        ),
                      );
                  ref.invalidate(activeHabitsProvider);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Ekle'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends ConsumerWidget {
  const _HabitTile({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Simple: show 90-day grid
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(habit.icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(habit.name, style: AppTextStyles.titleMedium),
                ),
                // Quick log button
                IconButton(
                  icon: const Icon(Icons.check_circle_outline,
                      color: AppColors.primary),
                  onPressed: () async {
                    await ref.read(habitsDaoProvider).logHabit(
                          HabitLogsCompanion.insert(
                            habitId: habit.id,
                            performedAt: DateTime.now().toUtc(),
                            createdAt: DateTime.now().toUtc(),
                          ),
                        );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('${habit.name} tamamlandı!')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // 90-day contribution grid placeholder
            _ContributionGrid(habitId: habit.id),
          ],
        ),
      ),
    );
  }
}

class _ContributionGrid extends ConsumerWidget {
  const _ContributionGrid({required this.habitId});
  final int habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(_habitLogsLast90Provider(habitId));

    return logsAsync.when(
      loading: () => const SizedBox(height: 60),
      error: (_, _) => const SizedBox(height: 60),
      data: (completedDays) {
        return SizedBox(
          height: 60,
          child: GridView.builder(
            scrollDirection: Axis.horizontal,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: 90,
            itemBuilder: (context, i) {
              final day = DateTime.now()
                  .toUtc()
                  .subtract(Duration(days: 89 - i));
              final dayKey =
                  '${day.year}-${day.month}-${day.day}';
              final done = completedDays.contains(dayKey);
              return Container(
                decoration: BoxDecoration(
                  color: done
                      ? AppColors.primary
                      : AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

final _habitLogsLast90Provider =
    FutureProvider.family<Set<String>, int>((ref, habitId) async {
  final now = DateTime.now().toUtc();
  final start = now.subtract(const Duration(days: 90));
  final logs =
      await ref.watch(habitsDaoProvider).getHabitLogs(habitId, start, now);
  return logs
      .map((l) => '${l.performedAt.year}-${l.performedAt.month}-${l.performedAt.day}')
      .toSet();
});
