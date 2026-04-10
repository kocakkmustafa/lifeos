import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../routines/presentation/providers/routines_providers.dart';

class TodayChecklistScreen extends ConsumerWidget {
  const TodayChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checklistAsync = ref.watch(todayChecklistProvider);
    final routinesAsync = ref.watch(activeRoutinesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Gunluk Kontrol Listesi')),
      body: SafeArea(
        child: checklistAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (items) {
            if (items.isEmpty) {
              return _EmptyState(
                onCreateRoutine: () {
                  Navigator.of(context).pushNamed('/routines');
                },
              );
            }

            final completed = items.where((i) => i.isCompleted).length;
            final total = items.length;
            final progress = total > 0 ? completed / total : 0.0;

            // Build a map from routineId to routine for lookup
            final routineMap = <int, Routine>{};
            routinesAsync.whenData((routines) {
              for (final r in routines) {
                routineMap[r.id] = r;
              }
            });

            return Column(
              children: [
                // Progress bar
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$completed/$total rutin tamamlandi',
                          style: AppTextStyles.titleMedium
                              .copyWith(color: AppColors.primary),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceHigh,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Checklist items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      final routine = routineMap[item.routineId];

                      return Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _ChecklistItemCard(
                          item: item,
                          routine: routine,
                          onToggle: () async {
                            if (!item.isCompleted) {
                              await ref
                                  .read(routinesDaoProvider)
                                  .markComplete(item.id);
                              ref.invalidate(todayChecklistProvider);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ChecklistItemCard extends StatelessWidget {
  const _ChecklistItemCard({
    required this.item,
    required this.routine,
    required this.onToggle,
  });

  final TodayChecklistData item;
  final Routine? routine;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final title = routine?.title ?? 'Rutin #${item.routineId}';
    final duration = routine?.durationMinutes ?? 0;

    return GlassCard(
      active: item.isCompleted,
      child: Row(
        children: [
          // Dashboard color dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: item.isCompleted
                  ? AppColors.primary
                  : AppColors.secondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleSmall.copyWith(
                    decoration: item.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (duration > 0)
                  Text(
                    '$duration dk',
                    style: AppTextStyles.bodySmall,
                  ),
              ],
            ),
          ),

          // Checkbox
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              child: Icon(
                item.isCompleted
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: item.isCompleted
                    ? AppColors.primary
                    : AppColors.textTertiary,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreateRoutine});

  final VoidCallback onCreateRoutine;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.checklist,
                  size: 48, color: AppColors.textTertiary),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Bugun icin rutin yok',
                style: AppTextStyles.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Once bir rutin olustur, ardindan gunluk kontrol listesi otomatik olusturulacak.',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: onCreateRoutine,
                child: const Text('Rutin Olustur'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
