import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/custom_metrics_dao.dart';

final customMetricsDaoProvider = Provider<CustomMetricsDao>((ref) {
  return CustomMetricsDao(ref.watch(databaseProvider));
});

final customMetricsProvider = FutureProvider.autoDispose<List<CustomMetric>>((ref) async {
  final dao = ref.watch(customMetricsDaoProvider);
  return dao.getMetrics(1);
});
