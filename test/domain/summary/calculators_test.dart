import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';
import 'package:lifeos/domain/summary/services/monthly_summary_calculator.dart';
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
      },
    );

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
        reverted.sourceVersionHash,
        equals(emptySummary.sourceVersionHash),
      );

      // Floating division by zero is safely caught
      expect(emptySummary.metrics['health_sleep_avg'], 0.0);
    });
  });

  // v2 L-078: aylık özet artık haftalık satırlardan DEĞİL, takvim ayının
  // HAM loglarından hesaplanır (gün-bazlı). Metrik gövdesi haftalıkla ortak.
  group('MonthlySummaryCalculator.computeFromRawLogs (L-078)', () {
    final h1 = testHealthDailyLog(
      date: '2023-01-02',
      waterMl: 1250,
      sleepHours: 8.0,
      caloriesConsumed: 2000,
      protein: 100,
      carbs: 200,
      fats: 60,
      workoutCompleted: false,
      cardioMinutes: 0,
      stretchCompleted: false,
    );
    final h2 = testHealthDailyLog(
      date: '2023-01-31',
      waterMl: 750,
      sleepHours: 7.0,
      caloriesConsumed: 1800,
      protein: 80,
      carbs: 150,
      fats: 50,
      workoutCompleted: true,
      cardioMinutes: 30,
      stretchCompleted: true,
    );
    final r1 = testRoutineLog(
      id: 'r1',
      routineId: 'rout1',
      date: '2023-01-02',
      completed: true,
    );
    final r2 = testRoutineLog(
      id: 'r2',
      routineId: 'rout2',
      date: '2023-01-31',
      completed: false,
    );

    test('1. Ham loglardan deterministik ay toplamı — sıra bağımsız hash', () {
      final a = MonthlySummaryCalculator.computeFromRawLogs(
        month: '2023-01',
        healthLogs: [h1, h2],
        studyLogs: [],
        routineLogs: [r1, r2],
        dailyEntries: [],
        clock: const SystemClock(),
      );
      final b = MonthlySummaryCalculator.computeFromRawLogs(
        month: '2023-01',
        healthLogs: [h2, h1],
        studyLogs: [],
        routineLogs: [r2, r1],
        dailyEntries: [],
        clock: const SystemClock(),
      );

      expect(a.metrics['health_water_sum'], 2000); // 1250 + 750
      expect(a.metrics['health_sleep_avg'], 7.5);
      expect(a.metrics['health_active_minutes'], 30);
      expect(a.metrics['routines_completed'], 1);
      expect(a.metrics['routines_skipped'], 1);
      expect(a.metrics['routines_completion_rate'], 0.5);

      expect(a.sourceWeekHash, isNotEmpty);
      expect(a.sourceWeekHash, equals(b.sourceWeekHash));
      expect(a.metricsJson, equals(b.metricsJson));
    });

    test('2. Hash İÇERİĞE duyarlı — log değeri değişince hash değişir', () {
      // L-044 dersi aylıkta da geçerli: kullanıcı "3 saat uyudum"u "8 saat"e
      // düzeltince kayıt SAYISI değişmez; hash içerikten türemezse
      // orkestratör yazmayı atlar ve özet sessizce donar.
      final before = MonthlySummaryCalculator.computeFromRawLogs(
        month: '2023-01',
        healthLogs: [h1],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: const SystemClock(),
      );
      final edited = testHealthDailyLog(
        date: '2023-01-02',
        waterMl: 1250,
        sleepHours: 3.0, // yalnız DEĞER değişti
        caloriesConsumed: 2000,
        protein: 100,
        carbs: 200,
        fats: 60,
        workoutCompleted: false,
        cardioMinutes: 0,
        stretchCompleted: false,
      );
      final after = MonthlySummaryCalculator.computeFromRawLogs(
        month: '2023-01',
        healthLogs: [edited],
        studyLogs: [],
        routineLogs: [],
        dailyEntries: [],
        clock: const SystemClock(),
      );
      expect(after.sourceWeekHash, isNot(equals(before.sourceWeekHash)));
    });
  });
}
