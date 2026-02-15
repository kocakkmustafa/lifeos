import '../../core/storage/hive_service.dart';

import '../../core/storage/hive_service.dart';

class MetricService {
  static const int defaultDailyGoal = 2000;

  static List<Map<String, dynamic>> getDayLogs(DateTime date) {
    return HiveService.readDailyLogs(date);
  }

  // Returns { "Calories": 1200, "Coffee": 3, "Water": 2.5 ... }
  static Map<String, num> getDailyAggregates(DateTime date) {
    final logs = getDayLogs(date);
    final aggregates = <String, num>{};

    for (final log in logs) {
      // 1. Aggregate Calories (Standard)
      if (log['calories'] is num) {
        final cals = log['calories'] as num;
        if (cals != 0) {
          aggregates.update('Calories', (value) => value + cals, ifAbsent: () => cals);
        }
      }

      // 2. Aggregate Generic Label (Dynamic)
      final label = log['label'] as String?;
      final value = log['value'] as num?;
      
      // If we have a label/value, sum it up. 
      // Exclude "Food" generic label if it's just a container for calories, 
      // but usually "Burger" or "Coffee" is useful.
      if (label != null && value != null && label.isNotEmpty) {
        aggregates.update(label, (v) => v + value, ifAbsent: () => value);
      }
    }
    return aggregates;
  }

  static Future<void> addMetric({
    required String label,
    required num value,
    required String unit,
    int calories = 0,
    String? details,
    DateTime? timestamp,
  }) async {
    final now = timestamp ?? DateTime.now();
    final uniqueNow = DateTime.now();
    final id = '${uniqueNow.millisecondsSinceEpoch}_${(uniqueNow.microsecond % 1000)}_${(uniqueNow.hashCode)}';
    
    final entry = {
      'id': id,
      'label': label,
      'value': value,
      'unit': unit,
      'calories': calories,
      'details': details ?? '',
      'timestamp': now.toIso8601String(),
    };
    await HiveService.addDailyLog(entry);
  }

  static Future<void> deleteLog(String id) async {
    await HiveService.deleteDailyLog(id);
  }
}

