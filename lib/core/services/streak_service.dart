import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/utils/date_keys.dart';

class StreakService {
  // Category entry streak based on value > 0.0
  static int computeCategoryStreak({
    required String categoryId,
    int maxDaysBack = 365,
  }) {
    final today = DateTime.now();
    int streak = 0;

    for (int i = 0; i < maxDaysBack; i++) {
      final dt = today.subtract(Duration(days: i));
      final key = dateKeyFromDate(dt);
      final entries = HiveService.readCategoryEntries()
          .map((e) => CategoryEntry.fromMap(e))
          .where((e) => e.categoryId == categoryId && e.dateKey == key)
          .toList();
      if (entries.isEmpty) break;
      final ok = entries.any((e) => e.value > 0);
      if (!ok) break;

      streak++;
    }

    return streak;
  }
}
