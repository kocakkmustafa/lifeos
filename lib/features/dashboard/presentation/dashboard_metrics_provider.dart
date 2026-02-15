import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/app_refresh.dart';
import '../../../core/services/streak_service.dart';
import '../../../core/utils/date_keys.dart';
import '../../../core/services/category_providers.dart';

class DashboardMetrics {
  final double todayProgress; // 0..1
  final int gymStreak;
  final int dietStreak;
  final int financeStreak;

  const DashboardMetrics({
    required this.todayProgress,
    required this.gymStreak,
    required this.dietStreak,
    required this.financeStreak,
  });
}

final dashboardMetricsProvider = Provider<DashboardMetrics>((ref) {
  ref.watch(appRefreshProvider);

  final todayKey = dateKeyFromDate(DateTime.now());
  final categories = ref.watch(categoriesProvider);
  final entries = ref.watch(categoryEntriesByDateProvider(todayKey));

  double progress = 0.0;
  if (categories.isNotEmpty) {
    final doneIds = entries.map((e) => e.categoryId).toSet();
    progress = doneIds.length / categories.length;
  }

  final builtIn = ref.watch(builtInCategoryMapProvider);
  final workoutId = builtIn['workout'];
  final dietId = builtIn['diet'];
  final financeId = builtIn['finance'];

  final workoutStreak = workoutId == null
      ? 0
      : StreakService.computeCategoryStreak(categoryId: workoutId);
  final dietStreak =
      dietId == null ? 0 : StreakService.computeCategoryStreak(categoryId: dietId);
  final financeStreak = financeId == null
      ? 0
      : StreakService.computeCategoryStreak(categoryId: financeId);

  return DashboardMetrics(
    todayProgress: progress,
    gymStreak: workoutStreak,
    dietStreak: dietStreak,
    financeStreak: financeStreak,
  );
});
