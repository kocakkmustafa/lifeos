// L2-222: the measuring program stays runnable and measures real work.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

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

  test('the measured family is the family the scan uses', () {
    const size = BenchSize(6, 60);
    final byKind = syntheticSeries(size);
    final kinds = byKind.keys.toList();
    final mine = confidenceFamily(kinds, byKind);
    final engine = BrainInsightService.confidenceFamilyForLags(
      kinds,
      byKind,
      kInsightLags,
    ).values.toList();
    expect(mine, hasLength(engine.length));
    for (var i = 0; i < mine.length; i++) {
      expect(
        (mine[i].n, mine[i].lag, mine[i].rho, mine[i].q, mine[i].level),
        (
          engine[i].n,
          engine[i].lag,
          engine[i].rho,
          engine[i].q,
          engine[i].level,
        ),
        reason: 'test $i',
      );
    }
  });

  test('sizes parse as metrics:days', () {
    final s = BenchSize.parse('12:365');
    expect((s.kinds, s.days), (12, 365));
    expect(() => BenchSize.parse('12'), throwsFormatException);
  });
}
