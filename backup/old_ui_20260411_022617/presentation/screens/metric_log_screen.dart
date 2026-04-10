import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../providers/custom_metrics_providers.dart';

/// Shows logs for a custom metric + allows adding new entries.
class MetricLogScreen extends ConsumerStatefulWidget {
  const MetricLogScreen({super.key, required this.metric});
  final CustomMetric metric;

  @override
  ConsumerState<MetricLogScreen> createState() => _MetricLogScreenState();
}

class _MetricLogScreenState extends ConsumerState<MetricLogScreen> {
  double _value = 5;

  Future<void> _addLog() async {
    await ref.read(customMetricsDaoProvider).insertLog(
          CustomMetricLogsCompanion.insert(
            metricId: widget.metric.id,
            date: DateTime.now().toUtc(),
            value: _value,
            createdAt: DateTime.now().toUtc(),
          ),
        );
    ref.invalidate(customMetricLogsProvider(widget.metric.id));
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(customMetricLogsProvider(widget.metric.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.metric.name, style: AppTextStyles.titleLarge),
        backgroundColor: AppColors.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Add new log
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Yeni Kayıt Ekle', style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Text(
                      _value.toStringAsFixed(1),
                      style: AppTextStyles.titleLarge
                          .copyWith(color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(widget.metric.unit, style: AppTextStyles.bodySmall),
                  ],
                ),
                Slider(
                  value: _value,
                  min: 0,
                  max: 100,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _value = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _addLog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Kaydet'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Log history
          Text('Son 30 Gün', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          logsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Hata: $e', style: AppTextStyles.bodyMedium),
            data: (logs) {
              if (logs.isEmpty) {
                return GlassCard(
                  child: Text(
                    'Henüz kayıt yok.',
                    style: AppTextStyles.bodyMedium,
                  ),
                );
              }

              return Column(
                children: logs.reversed.map((log) {
                  final d = log.date;
                  final dateStr =
                      '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: GlassCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(dateStr, style: AppTextStyles.bodySmall),
                          Text(
                            '${log.value.toStringAsFixed(1)} ${widget.metric.unit}',
                            style: AppTextStyles.bodyLarge
                                .copyWith(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
