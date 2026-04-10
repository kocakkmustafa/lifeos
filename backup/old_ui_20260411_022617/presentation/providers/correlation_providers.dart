import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/correlation_dao.dart';

final correlationDaoProvider = Provider<CorrelationDao>((ref) {
  return CorrelationDao(ref.watch(databaseProvider));
});

final insightsProvider = FutureProvider<List<Insight>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  return ref.watch(correlationDaoProvider).getAllInsights(userId);
});

final unreadInsightsProvider = FutureProvider<List<Insight>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  return ref.watch(correlationDaoProvider).getUnreadInsights(userId);
});
