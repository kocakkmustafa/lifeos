import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../correlation/presentation/providers/correlation_providers.dart';
import '../../../life_score/presentation/providers/life_score_providers.dart';
import '../../../../shared/database/app_database.dart';

/// Analytics tabs screen with 4 tabs: Korelasyonlar, Öneriler, Geçen Sene, Trendler.
class AnalyticsTabsScreen extends ConsumerStatefulWidget {
  const AnalyticsTabsScreen({super.key});

  @override
  ConsumerState<AnalyticsTabsScreen> createState() =>
      _AnalyticsTabsScreenState();
}

class _AnalyticsTabsScreenState extends ConsumerState<AnalyticsTabsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Analytics', style: AppTextStyles.titleLarge),
        backgroundColor: AppColors.background,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Korelasyonlar'),
            Tab(text: 'Öneriler'),
            Tab(text: 'Geçen Sene'),
            Tab(text: 'Trendler'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _CorrelationsTab(),
          _InsightsTab(),
          _YearAgoTab(),
          _TrendsTab(),
        ],
      ),
    );
  }
}

/// Tab 1: Top correlations.
class _CorrelationsTab extends ConsumerWidget {
  const _CorrelationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(insightsProvider);

    return insightsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('Hata: $e', style: AppTextStyles.bodyMedium),
      ),
      data: (insights) {
        if (insights.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.show_chart,
                      size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Henüz korelasyon verisi yok.\nGünlük check-in yaparak veri biriktir.',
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
          itemCount: insights.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final insight = insights[index];
            return _InsightCard(insight: insight);
          },
        );
      },
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});
  final Insight insight;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _iconForType(insight.insightType),
                color: _colorForType(insight.insightType),
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  insight.title,
                  style: AppTextStyles.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(insight.body, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'correlation':
        return Icons.compare_arrows;
      case 'pattern':
        return Icons.auto_graph;
      case 'warning':
        return Icons.warning_amber;
      case 'suggestion':
        return Icons.lightbulb_outline;
      default:
        return Icons.info_outline;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'correlation':
        return AppColors.secondary;
      case 'pattern':
        return AppColors.primary;
      case 'warning':
        return AppColors.warning;
      case 'suggestion':
        return AppColors.tertiary;
      default:
        return AppColors.info;
    }
  }
}

/// Tab 2: AI-generated insights / suggestions.
class _InsightsTab extends ConsumerWidget {
  const _InsightsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(insightsProvider);

    return insightsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text('Hata: $e', style: AppTextStyles.bodyMedium),
      ),
      data: (insights) {
        final suggestions = insights
            .where((i) => i.insightType == 'suggestion')
            .toList();

        if (suggestions.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lightbulb_outline,
                      size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Henüz AI önerisi yok.\nVeriler biriktikçe öneriler oluşacak.',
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
          itemCount: suggestions.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final s = suggestions[index];
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb,
                          color: AppColors.tertiary, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(s.title,
                            style: AppTextStyles.titleSmall),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(s.body, style: AppTextStyles.bodyMedium),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Tab 3: Year-ago comparison (stub data).
class _YearAgoTab extends StatelessWidget {
  const _YearAgoTab();

  @override
  Widget build(BuildContext context) {
    final yearAgo = DateTime.now().subtract(const Duration(days: 365));
    final dateStr =
        '${yearAgo.day}.${yearAgo.month.toString().padLeft(2, '0')}.${yearAgo.year}';

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          'Geçen sene bugün — $dateStr',
          style: AppTextStyles.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.mood, color: AppColors.primary, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Ruh Hali', style: AppTextStyles.titleSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Henüz geçen sene verisi yok.',
                  style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt, color: AppColors.secondary, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Enerji', style: AppTextStyles.titleSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Henüz geçen sene verisi yok.',
                  style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.fitness_center,
                      color: AppColors.tertiary, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Antrenman', style: AppTextStyles.titleSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Henüz geçen sene verisi yok.',
                  style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bedtime, color: AppColors.info, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Uyku', style: AppTextStyles.titleSmall),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Henüz geçen sene verisi yok.',
                  style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tab 4: Trends with period selector.
class _TrendsTab extends ConsumerStatefulWidget {
  const _TrendsTab();

  @override
  ConsumerState<_TrendsTab> createState() => _TrendsTabState();
}

class _TrendsTabState extends ConsumerState<_TrendsTab> {
  int _selectedDays = 7;

  @override
  Widget build(BuildContext context) {
    final trendAsync = ref.watch(lifeScoreTrendProvider(_selectedDays));

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        // Period selector
        Row(
          children: [
            _PeriodChip(
              label: '7 Gün',
              selected: _selectedDays == 7,
              onTap: () => setState(() => _selectedDays = 7),
            ),
            const SizedBox(width: AppSpacing.sm),
            _PeriodChip(
              label: '30 Gün',
              selected: _selectedDays == 30,
              onTap: () => setState(() => _selectedDays = 30),
            ),
            const SizedBox(width: AppSpacing.sm),
            _PeriodChip(
              label: '90 Gün',
              selected: _selectedDays == 90,
              onTap: () => setState(() => _selectedDays = 90),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        trendAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Hata: $e',
              style: AppTextStyles.bodyMedium),
          data: (scores) {
            if (scores.isEmpty) {
              return GlassCard(
                child: Text(
                  'Son $_selectedDays gün için Life Score verisi yok.',
                  style: AppTextStyles.bodyMedium,
                ),
              );
            }

            final avgScore = scores.fold<double>(
                    0, (sum, s) => sum + s.score) /
                scores.length;

            return Column(
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Trend Özeti',
                          style: AppTextStyles.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Ortalama Life Score',
                              style: AppTextStyles.bodyMedium),
                          Text(
                            avgScore.toStringAsFixed(1),
                            style: AppTextStyles.titleLarge.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Veri Sayısı',
                              style: AppTextStyles.bodyMedium),
                          Text('${scores.length} gün',
                              style: AppTextStyles.bodyLarge),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Son Puanlar',
                          style: AppTextStyles.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      ...scores.take(5).map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(
                                  bottom: AppSpacing.xs),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${s.date.day}.${s.date.month.toString().padLeft(2, '0')}.${s.date.year}',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                  Text(
                                    s.score.toStringAsFixed(1),
                                    style:
                                        AppTextStyles.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.2) : AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
