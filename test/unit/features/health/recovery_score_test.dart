import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/usecases/recovery_score_calculator.dart';

void main() {
  group('calculateRecovery', () {
    test('perfect inputs (10, 10, 10) returns 10.0', () {
      final result = calculateRecovery(
        sleepQuality: 10,
        mood: 10,
        restDays: 10,
      );
      expect(result, 10.0);
    });

    test('zero inputs (0, 0, 0) returns 0.0', () {
      final result = calculateRecovery(
        sleepQuality: 0,
        mood: 0,
        restDays: 0,
      );
      expect(result, 0.0);
    });

    test('mixed inputs (8, 6, 4) returns 6.2', () {
      final result = calculateRecovery(
        sleepQuality: 8,
        mood: 6,
        restDays: 4,
      );
      expect(result, closeTo(6.2, 0.001));
    });

    test('inputs above 10 are clamped to max 10.0', () {
      final result = calculateRecovery(
        sleepQuality: 15,
        mood: 20,
        restDays: 25,
      );
      expect(result, 10.0);
    });
  });
}
