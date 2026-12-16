// LIFE-119 dilim 1 — gecikme penceresi 0–2 → 0–7: yanlış pozitif ve güç testi.
// Deterministik (sabit tohum). Aile, üretimdeki BrainInsightService ile AYNI
// koddan hesaplanır (confidenceFamilyForLags); mantık burada kopyalanmaz.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';

const _kinds = ['m0', 'm1', 'm2', 'm3'];
const _oldLags = [0, 1, 2];
const _newLags = [0, 1, 2, 3, 4, 5, 6, 7];

double _gauss(math.Random rng) {
  final u = 1 - rng.nextDouble();
  final v = rng.nextDouble();
  return math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * v);
}

String _key(int i) {
  final d = DateTime.utc(2026, 5, 1).add(Duration(days: i));
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

Map<String, double> _series(List<double> v) => {
  for (var i = 0; i < v.length; i++) _key(i): v[i],
};

Map<String, Map<String, double>> _nullSeries(math.Random rng, int days) => {
  for (final k in _kinds)
    k: _series([for (var i = 0; i < days; i++) _gauss(rng)]),
};

class _Tally {
  int anyGated = 0;
  int gatedTests = 0;
  int low = 0, medium = 0, high = 0;
  void add(Iterable<LagTestResult> results) {
    var any = false;
    for (final r in results) {
      if (confidenceWeight(r) == null) continue;
      any = true;
      gatedTests++;
      switch (r.level) {
        case InsightConfidence.low:
          low++;
        case InsightConfidence.medium:
          medium++;
        case InsightConfidence.high:
          high++;
        default:
          break;
      }
    }
    if (any) anyGated++;
  }
}

Future<InMemoryBrainRepository> _repoFrom(
  Map<String, Map<String, double>> series,
) async {
  final repo = InMemoryBrainRepository();
  for (final e in series.entries) {
    var i = 0;
    for (final v in e.value.values) {
      final at = DateTime(2026, 5, 1 + i, 21);
      await repo.upsertCell(
        Cell(
          id: '${e.key}-$i',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: e.key,
          label: e.key,
          occurredAt: at,
          recordedAt: at,
          provenance: Provenance.userStated,
          data: {'value': v},
        ),
      );
      i++;
    }
  }
  return repo;
}

void main() {
  // S = 1000: eski/yeni oranlar aynı serilerde eşlenik ölçülür; S = 300'de
  // eşlenik fark gürültüsü (≈ ±0.015) +0.02 payını aşabiliyordu.
  const scans = 1000;
  const days = 42;
  final tol = 0.10 + 3 * math.sqrt(0.09 / scans);

  test(
    'global null: genişletilmiş pencere, kapıdan geçen test oranını şişirmez',
    timeout: const Timeout(Duration(minutes: 4)),
    () {
      final rng = math.Random(119106);
      final oldT = _Tally();
      final newT = _Tally();
      for (var s = 0; s < scans; s++) {
        final series = _nullSeries(rng, days);
        oldT.add(
          BrainInsightService.confidenceFamilyForLags(
            _kinds,
            series,
            _oldLags,
          ).values,
        );
        newT.add(
          BrainInsightService.confidenceFamilyForLags(
            _kinds,
            series,
            _newLags,
          ).values,
        );
      }
      final oldRate = oldT.anyGated / scans;
      final newRate = newT.anyGated / scans;
      // ignore: avoid_print
      print(
        'NULL S=$scans k=${_kinds.length} days=$days  '
        'lags[0-2]: scans>=1 gated=${oldT.anyGated} ($oldRate), tests gated='
        '${oldT.gatedTests} (low ${oldT.low}/med ${oldT.medium}/high ${oldT.high})  |  '
        'lags[0-7]: scans>=1 gated=${newT.anyGated} ($newRate), tests gated='
        '${newT.gatedTests} (low ${newT.low}/med ${newT.medium}/high ${newT.high})',
      );
      expect(newRate, lessThanOrEqualTo(tol));
      expect(newRate, lessThanOrEqualTo(oldRate + 0.02));
    },
  );

  // Kart kapısı Pearson |r| >= 0.6 ister; 42 günde saf gürültüde bu hiç
  // olmaz, bu yüzden kapıyı yalnız KISA geçmiş (20 gün) ayırt eder: orada
  // lag 2..6 testleri n = 14..18 ile ayarsız Pearson'dan sızar, BH-FDR tutar.
  for (final d in [20, 42]) {
    test(
      'global null: scanV2 lag>=2 kartı yanlış pozitif oranı sınırlı ($d gün)',
      timeout: const Timeout(Duration(minutes: 4)),
      () async {
        final rng = math.Random(119207 + d);
        const s2 = 300;
        var scansWithLateCard = 0;
        var scansWithAnyCard = 0;
        for (var s = 0; s < s2; s++) {
          final repo = await _repoFrom(_nullSeries(rng, d));
          final scan = await BrainInsightService(repo).scanV2(_kinds);
          if (scan.insights.isNotEmpty) scansWithAnyCard++;
          final late = scan.insights.where((i) => i.lagDays >= 2).toList();
          if (late.isNotEmpty) scansWithLateCard++;
          for (final i in late) {
            expect(confidenceWeight(i.confidence), isNotNull);
          }
        }
        final rate = scansWithLateCard / s2;
        // ignore: avoid_print
        print(
          'NULL scanV2 days=$d S=$s2: scans with lag>=2 card='
          '$scansWithLateCard ($rate), scans with any card (incl. unchanged '
          'lag 0/1 gate)=$scansWithAnyCard',
        );
        expect(rate, lessThanOrEqualTo(0.10 + 3 * math.sqrt(0.09 / s2)));
      },
    );
  }

  test(
    'kısa geçmiş (12 gün): lag>=2 kartı hiç çıkmaz (n < 14 kapıda)',
    () async {
      final rng = math.Random(12);
      for (var s = 0; s < 100; s++) {
        final repo = await _repoFrom(_nullSeries(rng, 12));
        final scan = await BrainInsightService(repo).scanV2(_kinds);
        expect(scan.insights.where((i) => i.lagDays >= 2), isEmpty);
      }
    },
  );

  test(
    'güç: y(d+7) = x(d) + küçük gürültü → lag 7 kartı, kapıdan geçer',
    () async {
      final rng = math.Random(7);
      const n = 45;
      final x = [for (var i = 0; i < n; i++) _gauss(rng)];
      final y = [
        for (var i = 0; i < n; i++)
          i < 7 ? _gauss(rng) : x[i - 7] + 0.2 * _gauss(rng),
      ];
      final repo = await _repoFrom({'x': _series(x), 'y': _series(y)});
      final scan = await BrainInsightService(repo).scanV2(['x', 'y']);
      final late = scan.insights.where((i) => i.lagDays == 7).toList();
      expect(late, hasLength(1));
      final ins = late.single;
      expect(ins.metricA, 'x');
      expect(ins.metricB, 'y');
      expect(ins.r, greaterThan(0.9));
      expect(confidenceWeight(ins.confidence), isNotNull);
      expect(ins.confidence!.level, InsightConfidence.high);
      expect(ins.key, 'x__y__lag7');

      final facts = deriveInsightFacts(
        [ins],
        domains: const {},
        enabledSensitive: const {'health', 'finance', 'relationships'},
        now: DateTime(2026, 7, 1),
      );
      expect(facts, hasLength(1));
      expect(facts.single.content, contains(', 7 days later "y"'));
      expect(facts.single.content, isNot(contains('next day')));
    },
  );

  test(
    'yankı: lag 7 ilişkisi komşu gecikmelerde de görünse çift başına tek kart',
    () async {
      // Yavaş değişen (özilintili) x; y(d+7) = x(d). Komşu lag'ler de güçlü
      // ilişkili çıkar; ekranda/bellekte çift için yalnız bir lag>=2 kartı.
      final rng = math.Random(71);
      const n = 60;
      final x = <double>[];
      var cur = 0.0;
      for (var i = 0; i < n; i++) {
        cur = 0.8 * cur + _gauss(rng);
        x.add(cur);
      }
      final y = [
        for (var i = 0; i < n; i++)
          i < 7 ? _gauss(rng) : x[i - 7] + 0.2 * _gauss(rng),
      ];
      final repo = await _repoFrom({'x': _series(x), 'y': _series(y)});
      final scan = await BrainInsightService(repo).scanV2(['x', 'y']);
      final late = scan.insights.where((i) => i.lagDays >= 2).toList();
      expect(late, hasLength(1));
      expect(late.single.lagDays, 7);
    },
  );

  test(
    'haftalık döngü: lag 0 kartı olan çifte lag 7 yankı kartı eklenmez',
    () async {
      final rng = math.Random(77);
      const n = 56;
      double week(int i) => i % 7 >= 5 ? 2.0 : 0.0;
      final a = [for (var i = 0; i < n; i++) week(i) + 0.3 * _gauss(rng)];
      final b = [for (var i = 0; i < n; i++) week(i) + 0.3 * _gauss(rng)];
      final repo = await _repoFrom({'a': _series(a), 'b': _series(b)});
      final scan = await BrainInsightService(repo).scanV2(['a', 'b']);
      expect(scan.insights.where((i) => i.lagDays == 0), isNotEmpty);
      expect(scan.insights.where((i) => i.lagDays >= 2), isEmpty);
    },
  );

  test('aile aynı kod yolundan: 0–7 ailesi 0–2 ailesinin üst kümesi', () {
    final rng = math.Random(5);
    final series = _nullSeries(rng, days);
    final old = BrainInsightService.confidenceFamilyForLags(
      _kinds,
      series,
      _oldLags,
    );
    final wide = BrainInsightService.confidenceFamilyForLags(
      _kinds,
      series,
      _newLags,
    );
    expect(old.length, 3 * 12 - 6); // 6 çift lag0 + 12 yönlü × lag 1,2
    expect(wide.length, 8 * 12 - 6);
    expect(wide.keys.toSet().containsAll(old.keys), isTrue);
  });

  test('ölçüm: lag 0/1 testlerinin q değeri geniş ailede nasıl değişir', () {
    // Gerçek lag-0 ve lag-1 ilişkileri olan sentetik 4 metrik.
    final rng = math.Random(42);
    const n = 42;
    final a = [for (var i = 0; i < n; i++) _gauss(rng)];
    final b = [for (var i = 0; i < n; i++) 0.7 * a[i] + 0.9 * _gauss(rng)];
    final c = [
      for (var i = 0; i < n; i++)
        i == 0 ? _gauss(rng) : 0.6 * a[i - 1] + 1.0 * _gauss(rng),
    ];
    final d = [for (var i = 0; i < n; i++) _gauss(rng)];
    final series = {
      'm0': _series(a),
      'm1': _series(b),
      'm2': _series(c),
      'm3': _series(d),
    };
    final old = BrainInsightService.confidenceFamilyForLags(
      _kinds,
      series,
      _oldLags,
    );
    final wide = BrainInsightService.confidenceFamilyForLags(
      _kinds,
      series,
      _newLags,
    );
    final ratios = <double>[];
    var oldGated = 0, newGated = 0;
    for (final e in old.entries) {
      final lag = int.parse(e.key.split('\u0000').last);
      if (lag > 1) continue;
      final w = wide[e.key]!;
      if (e.value.q != null && w.q != null && e.value.q! > 0) {
        ratios.add(w.q! / e.value.q!);
      }
      if (confidenceWeight(e.value) != null) oldGated++;
      if (confidenceWeight(w) != null) newGated++;
    }
    ratios.sort();
    final median = ratios[ratios.length ~/ 2];
    // ignore: avoid_print
    print(
      'NONNULL lag0/1 tests: old gated=$oldGated new gated=$newGated '
      'median q_new/q_old=${median.toStringAsFixed(3)} '
      'max=${ratios.last.toStringAsFixed(3)} min=${ratios.first.toStringAsFixed(3)} '
      '(n tests=${ratios.length})',
    );
    // Güçlü gerçek ilişkiler geniş ailede de kapıdan geçer.
    expect(newGated, greaterThanOrEqualTo(2));
    expect(newGated, lessThanOrEqualTo(oldGated));
  });
}
