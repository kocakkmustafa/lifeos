import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../providers/custom_metrics_providers.dart';
import 'create_metric_screen.dart';
import 'metric_log_screen.dart';

/// Lists all user-defined custom metrics.
class CustomMetricScreen extends ConsumerWidget {
  const CustomMetricScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(customMetricsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Özel Metrikler', style: AppTextStyles.titleLarge),
        backgroundColor: AppColors.background,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const CreateMetricScreen(),
            ),
          );
          ref.invalidate(customMetricsListProvider);
        },
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: metricsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Hata: $e', style: AppTextStyles.bodyMedium),
        ),
        data: (metrics) {
          if (metrics.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.dashboard_customize,
                        size: 64, color: AppColors.textTertiary),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Henüz özel metrik yok.\n+ ile yeni metrik ekle.',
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
            itemCount: metrics.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final m = metrics[index];
              return GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.tune, color: AppColors.secondary),
                  title: Text(m.name, style: AppTextStyles.titleSmall),
                  subtitle: Text(
                    '${m.unit} | ${m.icon}',
                    style: AppTextStyles.bodySmall,
                  ),
                  trailing: Icon(Icons.chevron_right,
                      color: AppColors.textSecondary),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => MetricLogScreen(metric: m),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
