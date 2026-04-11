import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../home/presentation/providers/dashboard_providers.dart';
import 'morning_checkin_screen.dart';
import 'evening_reflection_screen.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checklistAsync = ref.watch(todayChecklistProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text('Bugun', style: AppTypography.headlineLarge),
            Text(
              _formattedDate(),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── Quick Actions ──
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Sabah Check-in',
                    icon: Icons.wb_sunny,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => const MorningCheckinScreen()),
                    ),
                    variant: AppButtonVariant.secondary,
                    size: 44,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Aksam Yansitma',
                    icon: Icons.nights_stay,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => const EveningReflectionScreen()),
                    ),
                    variant: AppButtonVariant.secondary,
                    size: 44,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── Progress Banner ──
            checklistAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.checklist,
                    title: 'Henuz rutin yok',
                    description: 'Ayarlardan rutin ekleyerek basla.',
                  );
                }
                final done = items.where((e) => e.isCompleted).length;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Ilerleme', style: AppTypography.titleSmall),
                              Text('$done/${items.length}', style: AppTypography.mono),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          AppProgressBar(value: done / items.length, height: 8),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ── Checklist ──
                    ...items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: AppCard(
                        onTap: () {},
                        child: Row(
                          children: [
                            Icon(
                              item.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: item.isCompleted ? AppColors.success : AppColors.textTertiary,
                              size: 24,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                item.routineId.toString(),
                                style: AppTypography.bodyLarge.copyWith(
                                  decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                                  color: item.isCompleted ? AppColors.textTertiary : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Hata: $e')),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  String _formattedDate() {
    final now = DateTime.now();
    const months = ['Ocak','Subat','Mart','Nisan','Mayis','Haziran','Temmuz','Agustos','Eylul','Ekim','Kasim','Aralik'];
    const days = ['Pazartesi','Sali','Carsamba','Persembe','Cuma','Cumartesi','Pazar'];
    return '${now.day} ${months[now.month - 1]}, ${days[now.weekday - 1]}';
  }
}
