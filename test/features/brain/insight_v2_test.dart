// F2.1–F2.3 — ilişki motoru v2 sözleşmesi (docs/design/anlati-alan-mentor.md §5).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

Future<void> _addMetric(
  InMemoryBrainRepository repo,
  String kind,
  Map<int, double> dayToValue, {
  LifeDomain domain = LifeDomain.health,
}) async {
  for (final e in dayToValue.entries) {
    final at = DateTime(2026, 5, e.key, 21);
    await repo.upsertCell(
      Cell(
        id: '$kind-${e.key}',
        family: CellFamily.measurement,
        domain: domain,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.userStated,
        data: {'value': e.value},
      ),
    );
  }
}

// L2-098: a card needs at least [kMinConfidenceDays] matched days and a
// passing corrected level at every lag, so the scans below use 16 days. The
// values jump from day to day, so the series is not related to itself a few
// days later and only the relation each test builds passes the gate.
const List<double> _base = [6, 9, 4, 8, 3, 7, 10, 5, 2, 9, 6, 4, 8, 3, 7, 5];

void main() {
  group('fisherInterval95', () {
    test('n ≤ 3 tanımsız', () {
      expect(fisherInterval95(0.9, 3), isNull);
    });

    test('aralık r etrafında ve [-1,1] içinde; n büyüdükçe daralır', () {
      final small = fisherInterval95(0.7, 8)!;
      final big = fisherInterval95(0.7, 80)!;
      expect(small.low, lessThan(0.7));
      expect(small.high, greaterThan(0.7));
      expect(small.low, greaterThanOrEqualTo(-1));
      expect(small.high, lessThanOrEqualTo(1));
      expect(big.high - big.low, lessThan(small.high - small.low));
    });

    test('bilinen değer: r=0.5, n=28 → yaklaşık (0.16, 0.74)', () {
      final ci = fisherInterval95(0.5, 28)!;
      expect(ci.low, closeTo(0.155, 0.01));
      expect(ci.high, closeTo(0.736, 0.01));
    });

    test('|r| = 1 sonsuz üretmez', () {
      final ci = fisherInterval95(1.0, 6)!;
      expect(ci.low.isFinite && ci.high.isFinite, isTrue);
      expect(intervalExcludesZero(ci), isTrue);
    });

    test('küçük n ile orta r sıfırı keser', () {
      expect(intervalExcludesZero(fisherInterval95(0.7, 6)), isFalse);
      expect(intervalExcludesZero(null), isFalse);
    });
  });

  group('BrainInsightService.scanV2', () {
    late InMemoryBrainRepository repo;
    late BrainInsightService svc;
    setUp(() {
      repo = InMemoryBrainRepository();
      svc = BrainInsightService(repo);
    });

    test(
      'aynı-gün güçlü örüntü: aralık, medyan bölmesi, kaynak penceresi',
      () async {
        await _addMetric(repo, 'sleep', {
          for (var i = 0; i < _base.length; i++) i + 1: _base[i],
        });
        await _addMetric(repo, 'mood', {
          for (var i = 0; i < _base.length; i++) i + 1: _base[i] - 3,
        });

        final out = await svc.scanV2(['sleep', 'mood']);
        final same = out.insights.firstWhere((i) => i.lagDays == 0);
        expect({same.metricA, same.metricB}, {'sleep', 'mood'});
        expect(same.verdict, CorrelationVerdict.strong);
        expect(same.ciLow, greaterThan(0));
        expect(same.highDays! + same.lowDays!, same.n);
        expect(same.meanBWhenAHigh, greaterThan(same.meanBWhenALow!));
        expect(same.firstDay, DateTime(2026, 5, 1));
        expect(same.lastDay, DateTime(2026, 5, 16));
        expect(same.n, 16);
        expect(same.key, '${same.metricA}__${same.metricB}');
      },
    );

    test('gecikmeli örüntü: dünkü A bugünkü B ile hizalanır', () async {
      // caffeine(d) = 10 - sleep(d+1): dünkü kafein ↔ bugünkü uyku ters yönde.
      final sleep = <int, double>{
        for (var i = 0; i < _base.length; i++) i + 2: _base[i],
      };
      final caffeine = <int, double>{
        for (final e in sleep.entries) e.key - 1: 10 - e.value,
      };
      // Aynı gün ilişki olmasın diye kafeini gün içinde karıştırılmış gibi
      // bırakıyoruz; kontrol yalnız gecikmeli çiftte.
      await _addMetric(repo, 'caffeine', caffeine);
      await _addMetric(repo, 'sleep', sleep);

      final out = await svc.scanV2(['caffeine', 'sleep']);
      final lagged = out.insights.where(
        (i) =>
            i.lagDays == 1 && i.metricA == 'caffeine' && i.metricB == 'sleep',
      );
      expect(lagged, hasLength(1));
      final ins = lagged.single;
      expect(ins.r, closeTo(-1, 1e-9));
      expect(ins.n, 16);
      expect(ins.ciHigh, lessThan(0));
      expect(ins.key, 'caffeine__sleep__lag1');
      // B'nin günleri pencereyi belirler (2..17).
      expect(ins.firstDay, DateTime(2026, 5, 2));
      expect(ins.lastDay, DateTime(2026, 5, 17));
    });

    test('ay sınırında gecikme takvim gününe göre kayar', () async {
      Future<void> add(String kind, DateTime at, double v) => repo.upsertCell(
        Cell(
          id: '$kind-${at.toIso8601String()}',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: kind,
          label: kind,
          occurredAt: at,
          recordedAt: at,
          provenance: Provenance.userStated,
          data: {'value': v},
        ),
      );
      // 2026-04-20 … 2026-05-05: the window crosses the month end.
      final start = DateTime(2026, 4, 20, 21);
      final a = _base;
      for (var i = 0; i < a.length; i++) {
        await add('x', start.add(Duration(days: i)), a[i]);
        await add('y', start.add(Duration(days: i + 1)), a[i] * 2);
      }
      final out = await svc.scanV2(['x', 'y']);
      final lagged = out.insights.singleWhere(
        (i) => i.lagDays == 1 && i.metricA == 'x',
      );
      expect(lagged.n, 16);
      expect(lagged.r, closeTo(1, 1e-9));
    });

    // L2-098: at n ≥ 14 a candidate |r| ≥ 0.6 always has an interval above 0,
    // so the 14-day floor is what keeps this n=6 candidate silent now (was: the
    // interval gate alone). The pair is reported as pending instead.
    test('aralığı sıfırı kesen n=6 aday içgörü olmaz, bekleyen olur', () async {
      // n=6, r ≈ 0.7: candidate eşiğini geçer ama %95 aralığı 0'ı keser.
      await _addMetric(repo, 'a', {1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6});
      await _addMetric(repo, 'b', {1: 2, 2: 1, 3: 4, 4: 2, 5: 5, 6: 4});
      final legacy = await svc.scan(['a', 'b']);
      expect(legacy, isNotEmpty, reason: 'eski motor aday sayar');
      expect(
        intervalExcludesZero(fisherInterval95(legacy.single.r, 6)),
        isFalse,
      );
      final out = await svc.scanV2(['a', 'b']);
      expect(out.insights, isEmpty);
      expect(out.pending.single.n, 6);
    });

    test('yetersiz veri: bekleyen çift ve kalan gün sayısı', () async {
      await _addMetric(repo, 'steps', {1: 8000, 2: 9000, 3: 7000});
      await _addMetric(repo, 'water', {2: 2, 3: 3, 4: 2});
      final out = await svc.scanV2(['steps', 'water'], minN: 5);
      expect(out.insights, isEmpty);
      expect(out.pending, hasLength(1));
      expect(out.pending.single.n, 2);
      // L2-098: minN: 5 does not lower the floor of 14 matched days.
      expect(out.pending.single.daysNeeded, kMinConfidenceDays - 2);
    });

    test('tek ortak gün bekleyen sayılmaz', () async {
      await _addMetric(repo, 'steps', {1: 8000});
      await _addMetric(repo, 'water', {1: 2});
      final out = await svc.scanV2(['steps', 'water']);
      expect(out.pending, isEmpty);
    });

    test(
      'finans × sağlık çifti daha güçlü sağlık çiftinin önüne geçer',
      () async {
        final days = [for (var d = 1; d <= _base.length; d++) d];
        final sleep = _base;
        // mood = sleep (r=1); spending sleep ile ters ama tam değil.
        const noise = [
          20,
          -30,
          10,
          -15,
          25,
          -5,
          30,
          -20,
          15,
          -10,
          5,
          -25,
          10,
          -5,
          20,
          -15,
        ];
        final spend = <double>[
          for (var i = 0; i < sleep.length; i++) 600 - 50 * sleep[i] + noise[i],
        ];
        await _addMetric(repo, 'sleep', {
          for (var i = 0; i < days.length; i++) days[i]: sleep[i],
        });
        await _addMetric(repo, 'mood', {
          for (var i = 0; i < days.length; i++) days[i]: sleep[i] - 3,
        });
        await _addMetric(repo, 'spending', {
          for (var i = 0; i < days.length; i++) days[i]: spend[i],
        }, domain: LifeDomain.finance);
        final out = await svc.scanV2(
          ['sleep', 'mood', 'spending'],
          domains: {
            'sleep': LifeDomain.health,
            'mood': LifeDomain.life,
            'spending': LifeDomain.finance,
          },
        );
        expect(out.insights, isNotEmpty);
        expect(out.insights.first.crossesFinance, isTrue);
        final sleepMood = out.insights.firstWhere(
          (i) =>
              i.lagDays == 0 &&
              {i.metricA, i.metricB}.containsAll({'sleep', 'mood'}),
        );
        expect(sleepMood.crossesFinance, isFalse);
        expect(sleepMood.r.abs(), greaterThan(out.insights.first.r.abs()));
      },
    );

    test('bir metrik kendisiyle gecikmeli taranmaz', () async {
      // L2-098: 20 rising days, so the 14-day floor is not what keeps it silent
      // (a series against itself a day later would have r = 1).
      await _addMetric(repo, 'sleep', {
        for (var d = 1; d <= 20; d++) d: 5.0 + d,
      });
      final out = await svc.scanV2(['sleep']);
      expect(out.insights, isEmpty);
    });
  });
}
