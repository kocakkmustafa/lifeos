import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/correlation_dao.dart';

final correlationDaoProvider = Provider<CorrelationDao>((ref) {
  return CorrelationDao(ref.watch(databaseProvider));
});

final insightsProvider = FutureProvider.autoDispose<List<Insight>>((ref) async {
  final dao = ref.watch(correlationDaoProvider);
  return dao.getAllInsights(1);
});

final unreadInsightsProvider = FutureProvider.autoDispose<List<Insight>>((ref) async {
  final dao = ref.watch(correlationDaoProvider);
  return dao.getUnreadInsights(1);
});

final correlationsProvider = FutureProvider.autoDispose<List<Correlation>>((ref) async {
  final dao = ref.watch(correlationDaoProvider);
  return dao.getCorrelations(1);
});
