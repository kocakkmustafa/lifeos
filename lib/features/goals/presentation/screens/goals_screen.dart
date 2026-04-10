import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/goals_dao.dart';

final goalsDaoProvider = Provider<GoalsDao>((ref) {
  return GoalsDao(ref.watch(databaseProvider));
});

final activeGoalsProvider = FutureProvider<List<Goal>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(goalsDaoProvider).getActiveGoals(userId);
});

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(activeGoalsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Hedefler')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddGoal(context, ref),
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: goalsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (goals) {
            if (goals.isEmpty) {
              return Center(
                child: Text(
                  'Henüz hedef yok.\n+ butonuyla ekle.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: goals.length,
              itemBuilder: (context, i) {
                final g = goals[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: GlassCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(g.title, style: AppTextStyles.bodyLarge),
                      subtitle: Text(g.area, style: AppTextStyles.bodySmall),
                      trailing: IconButton(
                        icon: const Icon(Icons.check_circle_outline,
                            color: AppColors.primary),
                        onPressed: () async {
                          await ref
                              .read(goalsDaoProvider)
                              .toggleComplete(g.id, true);
                          ref.invalidate(activeGoalsProvider);
                        },
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showAddGoal(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    String area = 'Sağlık';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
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
            Text('Yeni Hedef', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Hedef başlığı'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  if (titleController.text.isEmpty) return;
                  final userId =
                      await ref.read(currentUserIdProvider.future);
                  await ref.read(goalsDaoProvider).insertGoal(
                        GoalsCompanion.insert(
                          userId: userId,
                          title: titleController.text,
                          area: area,
                          createdAt: DateTime.now().toUtc(),
                        ),
                      );
                  ref.invalidate(activeGoalsProvider);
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
