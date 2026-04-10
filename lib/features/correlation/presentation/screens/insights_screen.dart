import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/correlation_providers.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(insightsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Insights')),
      body: SafeArea(
        child: insightsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (insights) {
            if (insights.isEmpty) {
              return Center(
                child: Text(
                  'Henüz insight yok.\nBirkaç gün veri girdikten sonra\nkorelasyonlar burada görünecek.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: insights.length,
              itemBuilder: (context, i) => _InsightCard(insight: insights[i]),
            );
          },
        ),
      ),
    );
  }
}

class _InsightCard extends ConsumerWidget {
  const _InsightCard({required this.insight});
  final Insight insight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = switch (insight.insightType) {
      'correlation' => Icons.trending_up,
      'warning' => Icons.warning_amber,
      'pattern' => Icons.insights,
      _ => Icons.lightbulb,
    };
    final color = switch (insight.insightType) {
      'warning' => AppColors.tertiary,
      _ => AppColors.secondary,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: ListTile(
          leading: Icon(icon, color: color),
          title: Text(insight.title, style: AppTextStyles.titleSmall),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(insight.body, style: AppTextStyles.bodySmall),
          ),
          trailing: insight.isRead
              ? null
              : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
          onTap: () {
            if (!insight.isRead) {
              ref
                  .read(correlationDaoProvider)
                  .markInsightRead(insight.id);
              ref.invalidate(insightsProvider);
              ref.invalidate(unreadInsightsProvider);
            }
          },
        ),
      ),
    );
  }
}
