import '../../core/storage/hive_service.dart';
import '../../features/details/calorie_tracker_service.dart';

class MetricAnalysisService {
  
  /// Returns a map of metric labels to their daily values for the last [days] days.
  /// Structure: { "Coffee": { DateTime(2023,10,27): 2, DateTime(2023,10,26): 1 } }
  static Map<String, Map<DateTime, num>> getMetricHistory(int days) {
    final history = <String, Map<DateTime, num>>{};
    final now = DateTime.now();

    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      // Reset time to ensure we match day keys if needed, 
      // but getDailyAggregates uses the date object to lookup. 
      // Let's assume getDailyAggregates handles the day lookup correctly.
      final aggregates = MetricService.getDailyAggregates(date);
      
      for (final entry in aggregates.entries) {
        final label = entry.key;
        final value = entry.value;
        
        if (!history.containsKey(label)) {
          history[label] = {};
        }
        history[label]![date] = value;
      }
    }
    return history;
  }

  /// Calculates week-over-week trends for all metrics.
  /// Returns { "Coffee": { "current": 15, "previous": 10, "pct": 50.0 }, ... }
  static Map<String, dynamic> getWeeklyTrends() {
    final trends = <String, dynamic>{};
    final now = DateTime.now();

    // Current Week (Last 7 days)
    final currentWeekMetrics = <String, num>{};
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      final aggs = MetricService.getDailyAggregates(date);
      for (final e in aggs.entries) {
        currentWeekMetrics.update(e.key, (v) => v + e.value, ifAbsent: () => e.value);
      }
    }

    // Previous Week (Days 8-14)
    final previousWeekMetrics = <String, num>{};
    for (int i = 7; i < 14; i++) {
      final date = now.subtract(Duration(days: i));
      final aggs = MetricService.getDailyAggregates(date);
      for (final e in aggs.entries) {
        previousWeekMetrics.update(e.key, (v) => v + e.value, ifAbsent: () => e.value);
      }
    }

    // Calculate trends
    final allKeys = {...currentWeekMetrics.keys, ...previousWeekMetrics.keys};
    for (final key in allKeys) {
      final current = currentWeekMetrics[key] ?? 0;
      final previous = previousWeekMetrics[key] ?? 0;
      
      double pct = 0.0;
      if (previous > 0) {
        pct = ((current - previous) / previous) * 100;
      } else if (current > 0) {
        pct = 100.0; // New habit or 100% increase from 0
      }

      trends[key] = {
        'current': current,
        'previous': previous,
        'pct': pct,
        'change': current - previous,
      };
    }

    return trends;
  }
}
