import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:drift/drift.dart' show OrderingTerm;

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';

/// Provider for weekly summaries.
final _weeklySummariesProvider =
    FutureProvider.autoDispose<List<WeeklySummary>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  final db = ref.watch(databaseProvider);
  return (db.select(db.weeklySummaries)
        ..where((t) => t.userId.equals(userId))
        ..orderBy([(t) => OrderingTerm.desc(t.weekStart)])
        ..limit(20))
      .get();
});

/// Provider for journal entries (monthly summaries).
final _journalEntriesProvider =
    FutureProvider.autoDispose<List<JournalEntry>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  final db = ref.watch(databaseProvider);
  return (db.select(db.journalEntries)
        ..where((t) => t.userId.equals(userId))
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
        ..limit(12))
      .get();
});

/// Displays past weekly and monthly AI summaries.
class SummaryHistoryScreen extends ConsumerWidget {
  const SummaryHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('Özet Geçmişi', style: AppTextStyles.titleLarge),
          backgroundColor: AppColors.background,
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: const [
              Tab(text: 'Haftalık'),
              Tab(text: 'Aylık'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _WeeklyTab(),
            _MonthlyTab(),
          ],
        ),
      ),
    );
  }
}

class _WeeklyTab extends ConsumerWidget {
  const _WeeklyTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesAsync = ref.watch(_weeklySummariesProvider);

    return summariesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('Hata: $e', style: AppTextStyles.bodyMedium),
      ),
      data: (summaries) {
        if (summaries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_view_week,
                      size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Henüz haftalık özet yok.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: summaries.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final s = summaries[index];
            final startStr =
                '${s.weekStart.day}.${s.weekStart.month.toString().padLeft(2, '0')}';
            final endStr =
                '${s.weekEnd.day}.${s.weekEnd.month.toString().padLeft(2, '0')}.${s.weekEnd.year}';
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.date_range,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Text('$startStr — $endStr',
                          style: AppTextStyles.titleSmall),
                      const Spacer(),
                      if (s.overallScore != null)
                        Text(
                          '${s.overallScore!.toStringAsFixed(1)} puan',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.primary),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(s.summaryText, style: AppTextStyles.bodyMedium),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _MonthlyTab extends ConsumerWidget {
  const _MonthlyTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(_journalEntriesProvider);

    return entriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('Hata: $e', style: AppTextStyles.bodyMedium),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_month,
                      size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Henüz aylık özet yok.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: entries.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final e = entries[index];
            final months = [
              '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
              'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
            ];
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_stories,
                          color: AppColors.tertiary, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Text('${months[e.month]} ${e.year}',
                          style: AppTextStyles.titleSmall),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(e.narrative, style: AppTextStyles.bodyMedium),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
