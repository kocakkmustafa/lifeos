import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/health/health_compute_service.dart';

void main() {
  late HealthComputeService service;

  setUp(() {
    service = HealthComputeService();
  });

  group('HealthComputeService - BMR & TDEE', () {
    test('calculateBMR accurate for male', () {
      // 80kg, 180cm, 30 years old -> 10(80) + 6.25(180) - 5(30) + 5
      // 800 + 1125 - 150 + 5 = 1780
      final bmr = service.calculateBMR(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        isMale: true,
      );
      expect(bmr, 1780.0);
    });

    test('calculateBMR accurate for female', () {
      // 65kg, 165cm, 28 years old -> 10(65) + 6.25(165) - 5(28) - 161
      // 650 + 1031.25 - 140 - 161 = 1380.25
      final bmr = service.calculateBMR(
        weightKg: 65,
        heightCm: 165,
        age: 28,
        isMale: false,
      );
      expect(bmr, 1380.25);
    });

    test('calculateTDEE applies multiplier', () {
      const bmr = 1500.0;
      final tdee = service.calculateTDEE(bmr, activityFactor: 1.5);
      expect(tdee, 2250.0);
    });
  });

  group('HealthComputeService - Adherence', () {
    test('calculateDailyAdherenceScore perfect day', () {
      final score = service.calculateDailyAdherenceScore(
        caloriesConsumed: 2000,
        targetCalories: 2000,
        waterMlConsumed: 3000,
        targetWaterMl: 3000,
        sleepHours: 8,
        targetSleepHours: 8,
        workoutCompleted: true,
      );
      // 35 + 15 + 25 + 25 = 100
      expect(score, 100.0);
    });

    test('calculateDailyAdherenceScore zero day', () {
      final score = service.calculateDailyAdherenceScore(
        caloriesConsumed: 4000, // 100% diff -> 0 score
        targetCalories: 2000,
        waterMlConsumed: 0,
        targetWaterMl: 3000,
        sleepHours: 0,
        targetSleepHours: 8,
        workoutCompleted: false,
      );
      expect(score, 0.0);
    });

    test('calculateDailyAdherenceScore partial success', () {
      final score = service.calculateDailyAdherenceScore(
        caloriesConsumed:
            2200, // 10% diff -> diffRatio 0.1 -> 1.0 - 0.2 = 0.8 * 35 = 28
        targetCalories: 2000,
        waterMlConsumed: 1500, // 50% target -> 0.5 * 15 = 7.5
        targetWaterMl: 3000,
        sleepHours: 6, // 75% target -> 0.75 * 25 = 18.75
        targetSleepHours: 8,
        workoutCompleted: false, // 0
      );
      // 28 + 7.5 + 18.75 + 0 = 54.25
      expect(score, 54.25);
    });
  });

  group('HealthComputeService - Streak', () {
    test('calculateCurrentStreak counts unbroken success days', () {
      // 70+ is success
      final scores = [80.0, 75.0, 100.0, 69.9, 90.0];
      final streak = service.calculateCurrentStreak(scores);
      expect(streak, 3);
    });

    test('calculateCurrentStreak handles zero streak', () {
      final scores = [65.0, 80.0, 90.0];
      final streak = service.calculateCurrentStreak(scores);
      expect(streak, 0);
    });

    test('calculateCurrentStreak handles empty list', () {
      expect(service.calculateCurrentStreak([]), 0);
    });
  });
}
