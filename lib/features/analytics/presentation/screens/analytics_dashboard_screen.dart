import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../life_score/presentation/providers/life_score_providers.dart';
import '../../../correlation/presentation/providers/correlation_providers.dart';

class AnalyticsDashboardScreen extends ConsumerStatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  ConsumerState<AnalyticsDashboardScreen> createState() =>
      _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState
    extends ConsumerState<AnalyticsDashboardScreen> {
  int _selectedDays = 7;

  @override
  Widget build(BuildContext context) {
    final trendAsync = ref.watch(lifeScoreTrendProvider(_selectedDays));
    final insightsAsync = ref.watch(unreadInsightsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Analytics')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Period selector
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [7, 14, 30, 90].map((d) {
                final selected = _selectedDays == d;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text('$d gün'),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    onSelected: (_) => setState(() => _selectedDays = d),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Life Score trend
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Life Score Trendi', style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  trendAsync.when(
                    loading: () => const SizedBox(height: 150),
                    error: (_, _) => const SizedBox(height: 150),
                    data: (scores) {
                      if (scores.isEmpty) {
                        return SizedBox(
                          height: 150,
                          child: Center(
                            child: Text(
                              'Henüz yeterli veri yok.',
                              style: AppTextStyles.bodySmall,
                            ),
                          ),
                        );
                      }
                      // Simple text-based summary
                      final first = scores.first.score;
                      final last = scores.last.score;
                      final diff = last - first;
                      final arrow =
                          diff > 0 ? '↑' : (diff < 0 ? '↓' : '→');
                      return Column(
                        children: [
                          Text(
                            '${last.toStringAsFixed(0)} $arrow',
                            style: AppTextStyles.displayLarge.copyWith(
                              color: diff >= 0
                                  ? AppColors.primary
                                  : AppColors.tertiary,
                            ),
                          ),
                          Text(
                            '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)} son $_selectedDays gün',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Week comparison
            if (_selectedDays >= 14)
              trendAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (scores) {
                  if (scores.length < 14) return const SizedBox.shrink();
                  final midPoint = scores.length ~/ 2;
                  final firstHalf =
                      scores.sublist(0, midPoint);
                  final secondHalf = scores.sublist(midPoint);
                  final avg1 = firstHalf.isEmpty
                      ? 0.0
                      : firstHalf
                              .map((s) => s.score)
                              .reduce((a, b) => a + b) /
                          firstHalf.length;
                  final avg2 = secondHalf.isEmpty
                      ? 0.0
                      : secondHalf
                              .map((s) => s.score)
                              .reduce((a, b) => a + b) /
                          secondHalf.length;

                  return GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dönem Karşılaştırması',
                            style: AppTextStyles.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _PeriodStat(
                                label: 'İlk yarı',
                                value: avg1.toStringAsFixed(1)),
                            Icon(Icons.arrow_forward,
                                color: AppColors.textSecondary),
                            _PeriodStat(
                                label: 'Son yarı',
                                value: avg2.toStringAsFixed(1)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: AppSpacing.md),

            // Unread insights
            insightsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (insights) {
                if (insights.isEmpty) return const SizedBox.shrink();
                return GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Yeni Insights (${insights.length})',
                        style: AppTextStyles.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...insights.take(3).map(
                            (i) => Padding(
                              padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm),
                              child: Row(
                                children: [
                                  const Icon(Icons.lightbulb,
                                      color: AppColors.secondary, size: 16),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(i.title,
                                        style: AppTextStyles.bodySmall),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodStat extends StatelessWidget {
  const _PeriodStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style:
                AppTextStyles.titleLarge.copyWith(color: AppColors.primary)),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}
