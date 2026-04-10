import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'custom_metrics_dao.g.dart';

@DriftAccessor(tables: [CustomMetrics, CustomMetricLogs])
class CustomMetricsDao extends DatabaseAccessor<AppDatabase>
    with _$CustomMetricsDaoMixin {
  CustomMetricsDao(super.db);

  // ── Custom Metrics ──

  Future<List<CustomMetric>> getMetrics(int userId) =>
      (select(customMetrics)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<int> insertMetric(CustomMetricsCompanion metric) =>
      into(customMetrics).insert(metric);

  Future<int> deleteMetric(int id) =>
      (delete(customMetrics)..where((t) => t.id.equals(id))).go();

  // ── Custom Metric Logs ──

  Future<List<CustomMetricLog>> getLogs(
    int metricId,
    DateTime start,
    DateTime end,
  ) =>
      (select(customMetricLogs)
            ..where((t) =>
                t.metricId.equals(metricId) &
                t.date.isBiggerOrEqualValue(start) &
                t.date.isSmallerOrEqualValue(end))
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .get();

  Future<int> insertLog(CustomMetricLogsCompanion log) =>
      into(customMetricLogs).insert(log);
}
