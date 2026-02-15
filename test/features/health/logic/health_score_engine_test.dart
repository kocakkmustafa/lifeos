import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/logic/health_score_engine.dart';
import 'package:lifeos/features/health/models/health_score_models.dart';

void main() {
  late HealthScoreEngine engine;

  setUp(() {
    engine = HealthScoreEngine();
  });

  group('Health Score Engine Tests', () {
    
    test('eCRF (Fitness) Calculation - Standard Case', () {
      final inputs = HealthInputsDaily(
        date: DateTime.now(),
        ageYears: 30,
        sexAtBirth: 1, // Male
        // bmi: 24.0 (Calculated from height/weight)
        // 45 min moderate + 20 vig = 45 + 40 = 85 daily eq -> 595 weekly
        activeMinutesModerate: 45,
        activeMinutesVigorous: 20,
        strengthTrainingDone: true,
        heightCm: 180,
        weightKg: 77.7, // BMI ~24
      );

      // Weekly proj = 595 -> PA-R = 6 (450-599 range)
      // VO2 = 57.402 + 1.396(6) - 0.372(30) - 0.683(24) + 8.596(1)
      // = 57.402 + 8.376 - 11.16 - 16.392 + 8.596
      // = 46.822
      
      // Norm: (46.8 - 20) / 35 * 100 = 76.6
      // Bonus: +5 (WHO), +3 (Strength) = +8
      // Final: ~84.6
      
      final result = engine.computeDailyScore(
        inputs: inputs,
        baselines: Baselines30d(),
      );

      expect(result.fitnessScore, closeTo(84.5, 2.0));
    });

    test('Sleep Score - Perfect 8h', () {
      final inputs = HealthInputsDaily(
        date: DateTime.now(),
        totalSleepMinutes: 480, // 8h
        timeInBedMinutes: 505,  // 95% eff
      );
      // Duration Score: 8h -> 100
      // Efficiency Score: 95% -> 95
      // Weighted: 0.6*100 + 0.4*95 = 60 + 38 = 98

      final result = engine.computeDailyScore(
        inputs: inputs,
        baselines: Baselines30d(),
      );

      expect(result.sleepScore, closeTo(98.0, 1.0));
    });

    test('Recovery Score - rMSSD Drop', () {
      final inputs = HealthInputsDaily(
        date: DateTime.now(),
        rmssdProvided: 30,
      );
      final baselines = Baselines30d(rmssdBaseline: 50); // Ratio 0.6

      // Ratio 0.6 (<=0.7) -> Score 20
      
      final result = engine.computeDailyScore(
        inputs: inputs,
        baselines: baselines,
      );

      expect(result.recoveryScore, 20.0);
    });

    test('Stress Score - PSS 20/40', () {
      final inputs = HealthInputsDaily(
        date: DateTime.now(),
        pss10Total: 20,
      );
      // Score = 100 - (20/40 * 100) = 50
      
      final result = engine.computeDailyScore(
        inputs: inputs,
        baselines: Baselines30d(),
      );

      expect(result.stressScore, 50.0);
    });

    test('Overall Score Weights', () {
      // Create inputs that give predictable subscores if possible, 
      // or derive strict check.
      // Let's rely on internal weights documentation:
      // 30% Fit, 20% Sleep, 20% Nut, 20% Rec, 10% Stress
      
      // We will mock values by ensuring inputs trigger max scores
      final inputs = HealthInputsDaily(
        date: DateTime.now(),
        // Fitness -> High
        ageYears: 20, sexAtBirth: 1, activeMinutesModerate: 300, weightKg: 70, heightCm: 180, strengthTrainingDone: true,
        // Sleep -> 8h, 90%
        totalSleepMinutes: 480, timeInBedMinutes: 500,
        // Recovery -> Higher than baseline for max score
        rmssdProvided: 65,
        // Stress -> 0
        pss10Total: 0,
        // Nutrition -> Perfect
        caloriesConsumed: 2000, caloriesTarget: 2000,
        proteinConsumedG: 150, proteinTargetG: 150,
        carbConsumedG: 200, carbTargetG: 200,
        fatConsumedG: 60, fatTargetG: 60,
      );
      
      final baselines = Baselines30d(rmssdBaseline: 50);

      final result = engine.computeDailyScore(inputs: inputs, baselines: baselines);
      
      // All should be near 100
      expect(result.overallScore, greaterThan(95));
      expect(result.confidence, 1.0);
    });
  });
}
