import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/predictive/domain/usecases/burnout_calculator.dart';

void main() {
  late BurnoutCalculator calc;

  setUp(() {
    calc = BurnoutCalculator();
  });

  group('BurnoutCalculator', () {
    test('low risk for good metrics', () {
      final risk = calc.calculateRisk(
        avgMood: 5.0, // best mood (1-5 scale)
        avgSleep: 8.0, // good sleep
        workloadScore: 2.0, // low workload
      );
      expect(risk, lessThan(30));
    });

    test('high risk for bad metrics', () {
      final risk = calc.calculateRisk(
        avgMood: 1.0, // worst mood
        avgSleep: 4.0, // poor sleep
        workloadScore: 9.0, // high workload
      );
      expect(risk, greaterThan(70));
    });

    test('risk is clamped to 0-100', () {
      final risk = calc.calculateRisk(
        avgMood: 5.0,
        avgSleep: 10.0,
        workloadScore: 0,
      );
      expect(risk, greaterThanOrEqualTo(0));
      expect(risk, lessThanOrEqualTo(100));
    });
  });

  group('projectMotivation', () {
    test('detects increasing trend', () {
      final result = calc.projectMotivation([3, 4, 5, 6, 7]);
      expect(result.toLowerCase(), contains('yuksel'));
    });

    test('detects decreasing trend', () {
      final result = calc.projectMotivation([7, 6, 5, 4, 3]);
      expect(result.toLowerCase(), contains('dus'));
    });
  });
}
