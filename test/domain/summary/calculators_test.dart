import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';
import 'package:lifeos/domain/summary/services/monthly_summary_calculator.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart';
import 'package:lifeos/domain/core/clock.dart';
import '../../helpers/data_factories.dart';

void main() {
  group('WeeklySummaryCalculator Pure Compute', () {
    final healthLog1 = testHealthDailyLog(
      date: '2023-01-02',
      waterMl: 1250, // 5 glasses * 250ml
      sleepHours: 8.0,
      caloriesConsumed: 2000,
      protein: 100,
      carbs: 200,
      fats: 60,
      workoutCompleted: false,
      cardioMinutes: 0,
      stretchCompleted: false,
    );
    // Overriding the previous activeCalories logic to match Drift schema:
    final healthLog2 = testHealthDailyLog(
      date: '2023-01-03',
      waterMl: 750, // 3 glasses
      sleepHours: 7.0,
      caloriesConsumed: 1800,
      protein: 80,
      carbs: 150,
      fats: 50,
      workoutCompleted: true,
      cardioMinutes: 30,
      stretchCompleted: true,
    );

    final routineLog1 = testRoutineLog(
      id: 'r1',
      routineId: 'rout1',
      date: '2023-01-02',
      completed: true,
    );
    final routineLog2 = testRoutineLog(
      id: 'r2',
      routineId: 'rout2',
      date: '2023-01-03',
      completed: false, // skipped
    );

    test(
        '1. Same input logs twice -> identical summary with same hash (Idempotent)',
        () {
      final summaryA = WeeklySummaryCalculator.compute(
        weekStartDate: '2023-01-02',
        healthLogs: [healthLog1, healthLog2],
        studyLogs: [],
        routineLogs: [routineLog1, routineLog2],
        dailyEntries: [],
        clock: const SystemClock(),
      );

      // Even if order is different
      final summaryB = WeeklySummaryCalculator.compute(
        weekStartDate: '2023-01-02',
        healthLogs: [healthLog2, healthLog1],
        studyLogs: [],
        routineLogs: [routineLog2, routineLog1],
        dailyEntries: [],
        clock: const SystemClock(),
      );

      // JSON and logic checks
      expect(summaryA.metrics['health_water_sum'], 2000); // 1250 + 750 ml
      expect(summaryA.metrics['health_sleep_avg'], 7.5); // (8 + 7) / 2 hours
      expect(summaryA.metrics['routines_completed'], 1);
      expect(summaryA.metrics['routines_skipped'], 1);
      expect(summaryA.metrics['routines_completion_rate'], 0.5);

      // Hash strict deterministic equality check
      expect(summaryA.sourceVersionHash, isNotEmpty);
      expect(summaryA.sourceVersionHash, equals(summaryB.sourceVersionHash));
      expect(summaryA.metricsJson, equals(summaryB.metricsJson));
    });

    test('2. Insert then delete -> returns to original state', () {
      final emptySummary = WeeklySummaryCalculator.compute(
        weekStartDate: '2023-01-02',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: const SystemClock(),
      );

      final withLog = WeeklySummaryCalculator.compute(
        weekStartDate: '2023-01-02',
        healthLogs: [healthLog1],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: const SystemClock(),
      );

      // "Delete" by computing again with empty array
      final reverted = WeeklySummaryCalculator.compute(
        weekStartDate: '2023-01-02',
        healthLogs: [],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: const SystemClock(),
      );

      expect(withLog.metrics['health_water_sum'], 1250);
      expect(emptySummary.metrics['health_water_sum'], 0);
      expect(reverted.metrics['health_water_sum'], 0);
      expect(reverted.metricsJson, equals(emptySummary.metricsJson));
      expect(
          reverted.sourceVersionHash, equals(emptySummary.sourceVersionHash));

      // Floating division by zero is safely caught
      expect(emptySummary.metrics['health_sleep_avg'], 0.0);
    });
  });

  group('MonthlySummaryCalculator Pure Compute', () {
    final t1 = DateTime(2023, 1, 1);
    final w1 = WeeklySummary(
      id: '2023-01-02',
      weekStartDate: '2023-01-02',
      weekEndDate: '2023-01-08',
      metrics: const {
        'health_water_sum': 10,
        'health_sleep_avg': 480.0,
        'health_log_count': 5,
        'routines_completed': 10,
        'routines_skipped': 2,
      },
      sourceVersionHash: 'hash1',
      createdAt: t1,
      updatedAt: t1,
    );
    final w2 = WeeklySummary(
      id: '2023-01-09',
      weekStartDate: '2023-01-09',
      weekEndDate: '2023-01-15',
      metrics: const {
        'health_water_sum': 20,
        'health_sleep_avg': 400.0, // Avg dropped
        'health_log_count': 7,
        'routines_completed': 14,
        'routines_skipped': 0,
      },
      sourceVersionHash: 'hash2',
      createdAt: t1,
      updatedAt: t1,
    );

    test('1. Predictable monthly map-reduce from weeks', () {
      final monthly = MonthlySummaryCalculator.compute(
        month: '2023-01',
        weeks: [w1, w2],
        clock: const SystemClock(),
      );

      expect(monthly.metrics['health_water_sum'], 30); // 10 + 20
      expect(monthly.metrics['health_sleep_avg'], 440.0); // (480 + 400) / 2
      expect(monthly.metrics['routines_completed'], 24); // 10 + 14
      expect(monthly.metrics['routines_skipped'], 2); // 2 + 0

      // Completion rate: 24 completed out of 26 total = 0.9230... -> rounds to 0.92
      expect(monthly.metrics['routines_completion_rate'], 0.92);

      expect(monthly.sourceWeekHash, isNotEmpty);
    });
  });
}
