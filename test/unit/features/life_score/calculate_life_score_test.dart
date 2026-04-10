import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/life_score/domain/usecases/calculate_life_score.dart';

void main() {
  late CalculateLifeScore calc;

  setUp(() {
    calc = CalculateLifeScore();
  });

  group('CalculateLifeScore', () {
    test('equal weights average', () {
      final score = calc(scores: {
        'health': 80,
        'finance': 60,
        'habits': 70,
        'mood': 90,
        'sleep': 50,
        'fitness': 100,
      });
      expect(score, closeTo(75.0, 0.1));
    });

    test('custom weights', () {
      final score = calc(
        scores: {'health': 100, 'finance': 0},
        weights: {'health': 3.0, 'finance': 1.0},
      );
      expect(score, closeTo(75.0, 0.1));
    });

    test('clamps to 0-100', () {
      final score = calc(scores: {'health': 150});
      expect(score, lessThanOrEqualTo(100));
    });

    test('empty scores returns 0', () {
      final score = calc(scores: {});
      expect(score, 0);
    });
  });

  group('Score converters', () {
    test('moodToScore', () {
      expect(CalculateLifeScore.moodToScore(10), 100);
      expect(CalculateLifeScore.moodToScore(1), 10);
      expect(CalculateLifeScore.moodToScore(null), 50);
    });

    test('sleepToScore', () {
      expect(CalculateLifeScore.sleepToScore(5), 100);
      expect(CalculateLifeScore.sleepToScore(1), 20);
    });

    test('fitnessToScore', () {
      expect(CalculateLifeScore.fitnessToScore(30), 100);
      expect(CalculateLifeScore.fitnessToScore(0), 0);
      expect(CalculateLifeScore.fitnessToScore(60), 100); // clamped
    });
  });
}
