import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/correlation/domain/usecases/correlation_engine.dart';

void main() {
  late CorrelationEngine engine;

  setUp(() {
    engine = CorrelationEngine();
  });

  group('Pearson correlation', () {
    test('perfect positive correlation', () {
      final r = engine.pearson([1, 2, 3, 4, 5], [2, 4, 6, 8, 10]);
      expect(r, closeTo(1.0, 0.001));
    });

    test('perfect negative correlation', () {
      final r = engine.pearson([1, 2, 3, 4, 5], [10, 8, 6, 4, 2]);
      expect(r, closeTo(-1.0, 0.001));
    });

    test('no correlation', () {
      final r = engine.pearson([1, 2, 3, 4, 5], [5, 3, 5, 3, 5]);
      expect(r.abs(), lessThan(0.5));
    });

    test('returns 0 for insufficient data', () {
      expect(engine.pearson([1, 2], [3, 4]), 0.0);
      expect(engine.pearson([], []), 0.0);
    });

    test('mismatched lengths return 0', () {
      expect(engine.pearson([1, 2, 3], [1, 2]), 0.0);
    });
  });

  group('Negative spiral detection', () {
    test('detects 3+ consecutive declines', () {
      expect(
        engine.detectNegativeSpiral([8, 7, 6, 5]),
        isTrue,
      );
    });

    test('no spiral when values rise', () {
      expect(
        engine.detectNegativeSpiral([5, 6, 7, 8]),
        isFalse,
      );
    });

    test('no spiral for mixed values', () {
      expect(
        engine.detectNegativeSpiral([7, 6, 8, 5]),
        isFalse,
      );
    });

    test('returns false for short data', () {
      expect(
        engine.detectNegativeSpiral([7, 6]),
        isFalse,
      );
    });
  });

  group('All pairwise correlations', () {
    test('returns significant correlations', () {
      final matrix = {
        'mood': [7.0, 8.0, 6.0, 9.0, 7.0],
        'sleep': [7.0, 8.0, 5.0, 9.0, 6.0],
        'random': [3.0, 1.0, 4.0, 1.0, 5.0],
      };

      final results = engine.allPairwise(matrix);
      // mood and sleep should be strongly correlated
      expect(results.any((r) =>
          (r.$1 == 'mood' && r.$2 == 'sleep') ||
          (r.$1 == 'sleep' && r.$2 == 'mood')), isTrue);
    });
  });
}
