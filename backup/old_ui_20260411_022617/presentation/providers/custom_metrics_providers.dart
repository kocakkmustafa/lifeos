import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/custom_metrics_dao.dart';
import '../../../today/presentation/providers/today_providers.dart';

/// Provides CustomMetricsDao singleton.
final customMetricsDaoProvider = Provider<CustomMetricsDao>((ref) {
  final db = ref.watch(databaseProvider);
  return CustomMetricsDao(db);
});

/// Fetches all custom metrics for the current user.
final customMetricsListProvider =
    FutureProvider.autoDispose<List<CustomMetric>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  return ref.watch(customMetricsDaoProvider).getMetrics(userId);
});

/// Fetches logs for a specific metric (last 30 days).
final customMetricLogsProvider =
    FutureProvider.autoDispose.family<List<CustomMetricLog>, int>(
  (ref, metricId) async {
    final end = DateTime.now().toUtc();
    final start = end.subtract(const Duration(days: 30));
    return ref.watch(customMetricsDaoProvider).getLogs(metricId, start, end);
  },
);
