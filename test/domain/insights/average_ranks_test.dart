// L2-222: the faster average ranks give exactly the numbers of the earlier
// rule (sorted copy, two binary searches per value), which the Rust twin and
// the confidence vectors were built against.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';

List<double> _bySearch(List<double> values) {
  final sorted = [...values]..sort();
  int bound(double v, bool inclusive) {
    var lo = 0;
    var hi = sorted.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      final s = sorted[mid];
      if (inclusive ? s <= v : s < v) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  return [for (final v in values) (bound(v, false) + bound(v, true) + 1) / 2.0];
}

void main() {
  test('known ranks with ties', () {
    expect(averageRanks([3, 1, 3, 2]), [3.5, 1, 3.5, 2]);
    expect(averageRanks([5, 5, 5]), [2, 2, 2]);
    expect(averageRanks(const []), isEmpty);
    expect(averageRanks([-0.0, 0.0, 1]), [1.5, 1.5, 3]);
  });

  test('same numbers as the searching rule on many seeded lists', () {
    var x = 99;
    double next(int spread) {
      x = (1103515245 * x + 12345) % 2147483648;
      return ((x >> 16) % spread) / 4.0 - 3;
    }

    for (var round = 0; round < 300; round++) {
      final n = 1 + round % 97;
      final spread = 2 + round % 40; // few values → many ties, and the reverse
      final v = [
        for (var i = 0; i < n; i++) next(spread),
        // Signed zeros and infinities in every round.
        if (round.isEven) ...[-0.0, 0.0] else ...[0.0, -0.0],
        if (round % 3 == 0) double.infinity,
        if (round % 5 == 0) double.negativeInfinity,
      ];
      expect(averageRanks(v), _bySearch(v), reason: 'round $round: $v');
    }
  });

  test('a NaN does not throw and follows the searching rule', () {
    final v = [2.0, double.nan, 1.0, 2.0];
    expect(averageRanks(v), _bySearch(v));
  });
}
