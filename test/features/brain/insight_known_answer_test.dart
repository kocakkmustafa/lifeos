// L2-098: known-answer tests of the connection engine. The series are made up
// here with a known relation (or none); the engine must find exactly that.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/insight_series_source.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

/// Day key of day [d] counted from 2026-03-01 (day 1).
String _day(int d) => insightDayKey(DateTime(2026, 3, d));

/// Deterministic values 1..20 (linear congruential generator), so the test
/// does not depend on a platform random source.
List<double> _values(int seed, int count) {
  var x = seed;
  return [
    for (var i = 0; i < count; i++)
      () {
        x = (1103515245 * x + 12345) % 2147483648;
        return 1.0 + (x >> 16) % 20;
      }(),
  ];
}

Map<String, double> _series(List<double> v, {int firstDay = 1}) => {
  for (var i = 0; i < v.length; i++) _day(firstDay + i): v[i],
};

Future<InsightScan> _scan(Map<String, Map<String, double>> byKind) =>
    BrainInsightService(
      InMemoryBrainRepository(),
      series: FixedInsightSeriesSource(byKind),
    ).scanV2(byKind.keys.toList());

void main() {
  group('known answer: B(d) = 2·A(d − L) + 1', () {
    final a = _values(7, 36);
    for (final lag in kInsightLags) {
      test(
        'lag $lag: exactly one card, A → B at lag $lag, level high',
        () async {
          // B is defined on days 1 + L … 36 + L, so n = 36 at the true lag.
          final b = {
            for (var i = 0; i < a.length; i++) _day(1 + i + lag): 2 * a[i] + 1,
          };
          final byKind = {'a': _series(a), 'b': b};
          final out = await _scan(byKind);
          expect(out.insights, hasLength(1), reason: '${out.insights}');
          final card = out.insights.single;
          expect(card.metricA, 'a');
          expect(card.metricB, 'b');
          expect(card.lagDays, lag);
          expect(card.n, 36);
          expect(card.r, closeTo(1, 1e-12));
          expect(card.confidence!.level, InsightConfidence.high);
          // The card carries the same corrected result as the whole family.
          final family = BrainInsightService.confidenceFamilyForLags(
            ['a', 'b'],
            byKind,
            kInsightLags,
          );
          final expected = family['a\u0000b\u0000$lag']!;
          expect(card.confidence!.q, expected.q);
          expect(card.confidence!.n, expected.n);
          expect(out.pending, isEmpty);
        },
      );
    }

    test('n = 27 is at most medium, n = 28 is high', () async {
      for (final (n, level) in [
        (27, InsightConfidence.medium),
        (28, InsightConfidence.high),
      ]) {
        final v = a.take(n).toList();
        final out = await _scan({
          'a': _series(v),
          'b': _series([for (final x in v) 2 * x + 1]),
        });
        expect(out.insights, hasLength(1), reason: 'n=$n');
        expect(out.insights.single.confidence!.level, level, reason: 'n=$n');
      }
    });

    test(
      '13 matched days: no card, one pending pair that needs 1 day',
      () async {
        final v = a.take(13).toList();
        final out = await _scan({
          'a': _series(v),
          'b': _series([for (final x in v) 2 * x + 1]),
        });
        expect(out.insights, isEmpty);
        expect(out.pending.single.n, 13);
        expect(out.pending.single.daysNeeded, 1);
      },
    );

    test('14 matched days: the first card, level not high', () async {
      final v = a.take(14).toList();
      final out = await _scan({
        'a': _series(v),
        'b': _series([for (final x in v) 2 * x + 1]),
      });
      expect(out.insights, hasLength(1));
      expect(out.insights.single.n, 14);
      expect(out.insights.single.confidence!.level, InsightConfidence.medium);
    });

    test('a smaller minN does not lower the 14-day floor', () async {
      final v = a.take(10).toList();
      final out = await BrainInsightService(
        InMemoryBrainRepository(),
        series: FixedInsightSeriesSource({
          'a': _series(v),
          'b': _series([for (final x in v) 2 * x + 1]),
        }),
      ).scanV2(['a', 'b'], minN: 5);
      expect(out.insights, isEmpty);
      expect(out.pending.single.daysNeeded, kMinConfidenceDays - 10);
    });
  });

  group('silent data', () {
    test('a constant series gives no card', () async {
      final out = await _scan({
        'a': _series(List.filled(36, 5)),
        'b': _series(_values(11, 36)),
      });
      expect(out.insights, isEmpty);
    });

    test('near-flat: one outlier day in both series gives no card', () async {
      // Pearson r = 1 here; only the one day differs, so nothing is claimed.
      final flat = List<double>.filled(30, 5);
      final out = await _scan({
        'a': _series([...flat]..[10] = 50),
        'b': _series([...flat]..[10] = 40),
      });
      expect(out.insights, isEmpty);
    });

    test('near-flat boundary: a fifth of the days varying is enough', () {
      // 30 days: 6 differ from the most common value → not flat; 5 → flat.
      List<double> withVarying(int k) => [
        for (var i = 0; i < 30; i++) i < k ? 10.0 + i : 5.0,
      ];
      expect(BrainInsightService.nearlyFlat(withVarying(6)), isFalse);
      expect(BrainInsightService.nearlyFlat(withVarying(5)), isTrue);
      expect(BrainInsightService.nearlyFlat(const []), isTrue);
    });

    test('same day, Pearson strong but ranks unrelated: no card', () async {
      // One extreme day makes Pearson r ≈ 1; the ranks of the other 13 days
      // are unrelated, so the corrected level is "uncertain" → silent.
      final out = await _scan({
        'a': _series([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 1000]),
        'b': _series([7, 2, 12, 5, 10, 1, 13, 4, 9, 6, 11, 3, 8, 1000]),
      });
      expect(out.insights, isEmpty);
    });

    test('lag 1, Pearson strong but ranks unrelated: no card', () async {
      // The same data as above, B one day later: only lag 1 meets the
      // extreme day; its level is "uncertain" → silent (the gate holds at
      // lag 1 too, not only from lag 2 on).
      final out = await _scan({
        'a': _series([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 1000]),
        'b': _series([
          7,
          2,
          12,
          5,
          10,
          1,
          13,
          4,
          9,
          6,
          11,
          3,
          8,
          1000,
        ], firstDay: 2),
      });
      expect(out.insights, isEmpty);
    });

    test('near-flat on one side only gives no card (either side)', () async {
      // A is 5 on 25 of 30 days (5 days vary, under a fifth); B varies and is
      // highest on exactly those 5 days. Ranks then agree enough to pass the
      // corrected level (ρ ≈ 0.65), so only the near-flat rule keeps it
      // silent, whichever side the flat series is on.
      const varying = [2, 7, 15, 19, 26];
      final flat = List<double>.filled(30, 5);
      final varied = _values(1, 30);
      for (var k = 0; k < varying.length; k++) {
        flat[varying[k]] = 10.0 * (k + 1);
        varied[varying[k]] = 30.0 + 5 * k;
      }
      expect(BrainInsightService.nearlyFlat(flat), isTrue);
      expect(BrainInsightService.nearlyFlat(varied), isFalse);
      for (final (x, y) in [(flat, varied), (varied, flat)]) {
        final out = await _scan({'a': _series(x), 'b': _series(y)});
        expect(out.insights, isEmpty);
      }
    });

    test('independent seeded series give no card', () async {
      for (var seed = 1; seed <= 12; seed++) {
        final out = await _scan({
          'a': _series(_values(seed * 101, 40)),
          'b': _series(_values(seed * 977 + 3, 40)),
        });
        expect(out.insights, isEmpty, reason: 'seed $seed: ${out.insights}');
      }
    });
  });
}
