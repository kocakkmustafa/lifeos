import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/life_score_dao.dart';

final lifeScoreDaoProvider = Provider<LifeScoreDao>((ref) {
  return LifeScoreDao(ref.watch(databaseProvider));
});

final todayLifeScoreProvider = FutureProvider<LifeScore?>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  return ref.watch(lifeScoreDaoProvider).getByDate(userId, DateTime.now().toUtc());
});

final lifeScoreTrendProvider =
    FutureProvider.family<List<LifeScore>, int>((ref, days) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  final now = DateTime.now().toUtc();
  final start = now.subtract(Duration(days: days));
  return ref.watch(lifeScoreDaoProvider).getRange(userId, start, now);
});
