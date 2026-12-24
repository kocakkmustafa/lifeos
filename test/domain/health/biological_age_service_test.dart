import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/health/biological_age_service.dart';

void main() {
  const service = BiologicalAgeService();

  group('BiologicalAgeService — input handling', () {
    test('returns null when only one signal is provided', () {
      final result = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 30,
          gender: 'male',
          vo2max: 45,
        ),
      );
      expect(result, isNull);
    });

    test('returns null when both signals are missing', () {
      final result = service.estimate(
        const BiologicalAgeInput(chronologicalAge: 30, gender: 'male'),
      );
      expect(result, isNull);
    });

    test('returns null on zero/negative signals', () {
      final result = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 30,
          gender: 'male',
          vo2max: 0,
          hrvRmssdMs: -5,
        ),
      );
      expect(result, isNull);
    });
  });

  group('BiologicalAgeService — math direction', () {
    test('higher than median markers produce a younger bio age', () {
      // 30y male, VO2max well above median (55 vs ~44), RMSSD above median.
      final result = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 30,
          gender: 'male',
          vo2max: 55,
          hrvRmssdMs: 65,
        ),
      )!;
      expect(result.delta, lessThan(0));
      expect(result.biologicalAge, lessThan(30));
    });

    test('lower than median markers produce an older bio age', () {
      final result = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 30,
          gender: 'male',
          vo2max: 28,
          hrvRmssdMs: 28,
        ),
      )!;
      expect(result.delta, greaterThan(0));
      expect(result.biologicalAge, greaterThan(30));
    });

    test('at-median markers yield approximately on-par bio age', () {
      // 30y male falls into the 30–40 bucket → median VO2max = 40 ml/kg/min,
      // and RMSSD median (25–35 bucket) = 50 ms → expected delta ≈ 0.
      final result = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 30,
          gender: 'male',
          vo2max: 40,
          hrvRmssdMs: 50,
        ),
      )!;
      expect(result.delta.abs(), lessThan(1.5));
      expect(result.band, BiologicalAgeBand.onPar);
    });
  });

  group('BiologicalAgeService — gender sensitivity', () {
    test('same numbers map to different deltas across genders', () {
      const input = BiologicalAgeInput(
        chronologicalAge: 35,
        gender: 'male',
        vo2max: 40,
        hrvRmssdMs: 50,
      );
      const inputF = BiologicalAgeInput(
        chronologicalAge: 35,
        gender: 'female',
        vo2max: 40,
        hrvRmssdMs: 50,
      );
      final male = service.estimate(input)!;
      final female = service.estimate(inputF)!;
      // Same VO2max means a 35y female sits further above her cohort median
      // → her cardio delta should be MORE negative than the male's.
      expect(female.cardioContribution, lessThan(male.cardioContribution));
    });
  });

  group('BiologicalAgeService — caps and bounds', () {
    test('total delta is hard-capped at ±15 years', () {
      final result = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 50,
          gender: 'male',
          vo2max: 80, // astronomical
          hrvRmssdMs: 200, // astronomical
        ),
      )!;
      expect(result.delta, inInclusiveRange(-15.0, 15.0));
    });

    test('biological age stays inside the [15, 120] envelope', () {
      final result = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 18,
          gender: 'female',
          vo2max: 70,
          hrvRmssdMs: 130,
        ),
      )!;
      expect(result.biologicalAge, greaterThanOrEqualTo(15));
      expect(result.biologicalAge, lessThanOrEqualTo(120));
    });
  });

  group('BiologicalAgeService — band classification', () {
    test('classifies significantly younger correctly', () {
      final r = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 40,
          gender: 'male',
          vo2max: 60,
          hrvRmssdMs: 80,
        ),
      )!;
      expect(r.band, BiologicalAgeBand.significantlyYounger);
    });

    test('classifies significantly older correctly', () {
      final r = service.estimate(
        const BiologicalAgeInput(
          chronologicalAge: 40,
          gender: 'male',
          vo2max: 18,
          hrvRmssdMs: 10,
        ),
      )!;
      expect(r.band, BiologicalAgeBand.significantlyOlder);
    });
  });
}
