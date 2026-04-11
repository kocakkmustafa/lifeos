import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/health_dao.dart';

final healthDaoProvider = Provider<HealthDao>((ref) {
  return HealthDao(ref.watch(databaseProvider));
});

final sleepLogsProvider = FutureProvider.autoDispose<List<SleepLog>>((ref) async {
  final dao = ref.watch(healthDaoProvider);
  final now = DateTime.now().toUtc();
  final start = now.subtract(const Duration(days: 30));
  return dao.getSleepLogs(1, start, now);
});

final workoutLogsProvider = FutureProvider.autoDispose<List<WorkoutLog>>((ref) async {
  final dao = ref.watch(healthDaoProvider);
  final now = DateTime.now().toUtc();
  final start = now.subtract(const Duration(days: 30));
  return dao.getWorkoutLogs(1, start, now);
});

final nutritionLogsProvider = FutureProvider.autoDispose<List<NutritionLog>>((ref) async {
  final dao = ref.watch(healthDaoProvider);
  final now = DateTime.now().toUtc();
  final start = DateTime.utc(now.year, now.month, now.day);
  return dao.getNutritionLogs(1, start, now);
});
