// L2-222: the measuring program stays runnable and measures real work.
import 'package:flutter_test/flutter_test.dart';

import '../../tool/bench/insight_scan_bench.dart';

void main() {
  test('synthetic series are deterministic and the scan finds the built '
      'relations', () async {
    const size = BenchSize(6, 60);
    expect(syntheticSeries(size), syntheticSeries(size));
    final r = await measure(size, runs: 1);
    // m2 and m5 are built from the metric before them a day later.
    expect(r.cards, 2);
    expect(r.tests, 6 * 5 ~/ 2 + 6 * 5 * 7);
    expect(r.scanUs, hasLength(1));
    expect(r.familyUs, hasLength(1));
  });

  test('sizes parse as metrics:days', () {
    final s = BenchSize.parse('12:365');
    expect((s.kinds, s.days), (12, 365));
    expect(() => BenchSize.parse('12'), throwsFormatException);
  });
}
