import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/routines_providers.dart';
import 'create_routine_screen.dart';

class RoutineListScreen extends ConsumerWidget {
  const RoutineListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routinesAsync = ref.watch(activeRoutinesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Rutinler')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        onPressed: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const CreateRoutineScreen()),
          );
          ref.invalidate(activeRoutinesProvider);
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: routinesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (routines) {
            if (routines.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: GlassCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.repeat,
                            size: 48, color: AppColors.textTertiary),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Henuz rutin eklenmedi.\nSag alttaki butona dokunarak yeni bir rutin olustur.',
                          style: AppTextStyles.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Group routines by dashboardId
            final grouped = <int?, List<Routine>>{};
            for (final r in routines) {
              grouped.putIfAbsent(r.dashboardId, () => []).add(r);
            }

            final groups = grouped.entries.toList();

            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: groups.length,
              itemBuilder: (_, i) {
                final entry = groups[i];
                final dashLabel = entry.key == null
                    ? 'Genel'
                    : 'Dashboard #${entry.key}';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (i > 0) const SizedBox(height: AppSpacing.lg),
                    Text(dashLabel, style: AppTextStyles.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    ...entry.value.map(
                      (routine) => Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _RoutineCard(
                          routine: routine,
                          onTap: () async {
                            await Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => CreateRoutineScreen(
                                  editRoutine: routine,
                                ),
                              ),
                            );
                            ref.invalidate(activeRoutinesProvider);
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({required this.routine, required this.onTap});

  final Routine routine;
  final VoidCallback onTap;

  String _frequencyLabel(String freq) {
    switch (freq) {
      case 'daily':
        return 'Gunluk';
      case 'weekly':
        return 'Haftalik';
      case 'monthly':
        return 'Aylik';
      default:
        return freq;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(routine.title, style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(Icons.schedule,
                          size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        _frequencyLabel(routine.frequency),
                        style: AppTextStyles.bodySmall,
                      ),
                      if (routine.scheduledTime != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          routine.scheduledTime!,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.secondary),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
