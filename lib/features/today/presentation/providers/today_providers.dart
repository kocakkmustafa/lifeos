import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/today_dao.dart';

final todayDaoProvider = Provider<TodayDao>((ref) {
  return TodayDao(ref.watch(databaseProvider));
});

final currentUserIdProvider = FutureProvider<int>((ref) async => 1);

final todayEntryProvider = FutureProvider.autoDispose<TodayEntry?>((ref) async {
  final dao = ref.watch(todayDaoProvider);
  final now = DateTime.now().toUtc();
  return dao.getByDate(1, now);
});

final todayStreakProvider = FutureProvider.autoDispose<int>((ref) async {
  final dao = ref.watch(todayDaoProvider);
  return dao.getStreak(1);
});
