// F3.1 / F3.2 — mentör hafızası: içgörüden türetme, silme zinciri, K3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';

class _Box extends Fake implements Box<Map> {
  final data = <String, Map>{};

  @override
  bool get isOpen => true;

  @override
  Iterable<Map> get values => data.values.toList();

  @override
  Map? get(dynamic key, {Map? defaultValue}) => data[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, Map value) async => data[key as String] = value;

  @override
  Future<void> delete(dynamic key) async => data.remove(key);
}

CrossMetricInsight _ins(
  String a,
  String b, {
  double r = 0.9,
  int lag = 0,
  int n = 30,
  LagTestResult? confidence,
}) => CrossMetricInsight(
  metricA: a,
  metricB: b,
  r: r,
  n: n,
  verdict: r.abs() >= 0.85
      ? CorrelationVerdict.strong
      : CorrelationVerdict.candidate,
  note: '',
  lagDays: lag,
  confidence: confidence,
);

LagTestResult _lagRes(InsightConfidence level) => LagTestResult(
  n: 30,
  lag: 0,
  status: LagTestStatus.ok,
  rho: 0.7,
  p: 0.001,
  q: 0.001,
  level: level,
);

const _domains = {
  'sleep': LifeDomain.health,
  'mood': LifeDomain.life,
  'steps': LifeDomain.health,
  'spending': LifeDomain.finance,
  'study': LifeDomain.education,
};

final _now = DateTime(2026, 10, 31, 22);

List<MemoryFact> _derive(
  List<CrossMetricInsight> insights, {
  Set<String> enabled = const {'health', 'finance', 'relationships'},
}) => deriveInsightFacts(
  insights,
  domains: _domains,
  enabledSensitive: enabled,
  now: _now,
);

void main() {
  group('deriveInsightFacts', () {
    test('kaynağa bağlı, kanonik İngilizce içerik, kararlı kimlik', () {
      final f = _derive([
        _ins(
          'sleep',
          'mood',
          lag: 1,
          r: -0.88,
          confidence: _lagRes(InsightConfidence.high),
        ),
      ]).single;
      expect(f.id, 'derived:sleep__mood__lag1');
      expect(f.derivedKey, 'sleep__mood__lag1');
      expect(f.sourceRefs, ['sleep', 'mood']);
      expect(f.lagDays, 1);
      expect(f.positive, isFalse);
      expect(f.sensitive, 'health');
      expect(f.content, contains('the next day'));
      expect(f.content, contains('Correlation, not causation'));
      expect(f.confidence, 0.9);
    });

    test('güven LIFE-106 düzeyinden gelir; ham verdict 0.9 vermez', () {
      double conf(LagTestResult? c) =>
          _derive([_ins('sleep', 'mood', confidence: c)]).single.confidence;

      // (a) verdict strong ama FDR sonrası belirsiz.
      final strongIns = _ins(
        'sleep',
        'mood',
        confidence: _lagRes(InsightConfidence.uncertain),
      );
      expect(strongIns.verdict, CorrelationVerdict.strong);
      expect(_derive([strongIns]).single.confidence, kUngatedFactConfidence);
      // (b) strong + high.
      expect(conf(_lagRes(InsightConfidence.high)), 0.9);
      // (c) medium / low.
      expect(conf(_lagRes(InsightConfidence.medium)), 0.75);
      expect(conf(_lagRes(InsightConfidence.low)), 0.6);
      // (d) hesaplanmamış güven.
      expect(conf(null), kUngatedFactConfidence);
      expect(kUngatedFactConfidence, lessThan(kLowConfidenceWeight));
      // status != ok → düzey high olsa da kapıdan geçmez.
      const bad = LagTestResult(
        n: 30,
        lag: 0,
        status: LagTestStatus.constantSeries,
        level: InsightConfidence.high,
      );
      expect(confidenceWeight(bad), isNull);
      expect(conf(bad), kUngatedFactConfidence);
    });

    test('K3: hassas kategoriler varsayılan açık; kapalı kategori atlanır', () {
      final all = [
        _ins('sleep', 'mood'),
        _ins('spending', 'mood', r: 0.7),
        _ins('spending', 'sleep', r: -0.8),
        _ins('study', 'mood', r: 0.75),
      ];
      expect(_derive(all), hasLength(4));

      final noHealth = _derive(all, enabled: {'finance', 'relationships'});
      expect(noHealth.map((f) => f.derivedKey), [
        'spending__mood',
        'study__mood',
      ]);
      // Finans × sağlık her iki kategori açıkken yazılır, birincil = finans.
      expect(_derive(all)[2].sensitive, 'finance');
      expect(_derive(all)[3].sensitive, isNull);
    });

    test('üst sınır uygulanır', () {
      final many = [for (var i = 0; i < 30; i++) _ins('m$i', 'mood')];
      expect(_derive(many), hasLength(kMaxDerivedFacts));
    });
  });

  group('MemoryFactsService.syncDerived', () {
    late _Box box;
    late MemoryFactsService svc;
    setUp(() {
      box = _Box();
      svc = MemoryFactsService.forTesting(() => box);
    });

    test('kullanıcı olgularına dokunmaz; yeni olgular yazılır', () async {
      await svc.add(content: 'Prefers morning runs.');
      final n = await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(n, 1);
      expect(
        svc.all().map((f) => f.isDerived).toList()
          ..sort((a, b) => a == b ? 0 : (a ? 1 : -1)),
        [false, true],
      );
    });

    test(
      'silme zinciri: kaynak artık içgörü üretmiyorsa olgu kalıcı silinir',
      () async {
        await svc.syncDerived(
          _derive([_ins('sleep', 'mood'), _ins('steps', 'mood')]),
        );
        expect(svc.all(), hasLength(2));
        // Adım kayıtları silindi → içgörü kayboldu → olgu gider.
        final n = await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
        expect(n, 1);
        expect(svc.all().single.derivedKey, 'sleep__mood');
        expect(box.data.containsKey('derived:steps__mood'), isFalse);
      },
    );

    test('kullanıcının sildiği türetilmiş olgu geri gelmez', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(await svc.delete('derived:sleep__mood'), isTrue);
      await svc.syncDerived(_derive([_ins('sleep', 'mood', r: 0.95)]));
      expect(svc.all(), isEmpty);
    });

    test(
      'aynı içerik + farklı güven → yeniden yazılır; aynı güven → 0',
      () async {
        final low = _lagRes(InsightConfidence.low);
        final high = _lagRes(InsightConfidence.high);
        await svc.syncDerived(
          _derive([_ins('sleep', 'mood', confidence: low)]),
        );
        final addedAt = svc.all().single.addedAt;
        expect(svc.all().single.confidence, 0.6);
        expect(
          await svc.syncDerived(
            _derive([_ins('sleep', 'mood', confidence: low)]),
          ),
          0,
        );
        expect(
          await svc.syncDerived(
            _derive([_ins('sleep', 'mood', confidence: high)]),
          ),
          1,
        );
        expect(svc.all().single.confidence, 0.9);
        expect(svc.all().single.addedAt, addedAt);
      },
    );

    test('değişmeyen olgu yeniden yazılmaz; değişen güncellenir', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      final addedAt = svc.all().single.addedAt;
      expect(await svc.syncDerived(_derive([_ins('sleep', 'mood')])), 0);
      expect(await svc.syncDerived(_derive([_ins('sleep', 'mood', n: 20)])), 1);
      expect(svc.all().single.content, contains('n=20'));
      expect(svc.all().single.addedAt, addedAt);
    });

    test('kategori kapatma o kategorinin olgularını hemen siler', () async {
      await svc.add(content: 'Allergic to peanuts.', category: 'health');
      await svc.syncDerived(
        _derive([_ins('sleep', 'mood'), _ins('spending', 'mood', r: 0.7)]),
      );
      expect(await svc.removeDerivedWithSensitive('health'), 1);
      expect(svc.all().map((f) => f.derivedKey ?? f.content).toSet(), {
        'spending__mood',
        'Allergic to peanuts.',
      });
    });

    test(
      'hepsini sıfırla her şeyi siler ve türetilmişleri geri getirmez',
      () async {
        await svc.add(content: 'Prefers morning runs.');
        await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
        expect(await svc.resetAll(), 2);
        expect(svc.all(), isEmpty);
        await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
        expect(svc.all(), isEmpty);
      },
    );

    test('kutu yoksa sessizce 0', () async {
      final none = MemoryFactsService.forTesting(() => null);
      expect(await none.syncDerived(_derive([_ins('sleep', 'mood')])), 0);
      expect(await none.resetAll(), 0);
    });
  });

  group('MemoryCategoryPreferences (K3)', () {
    test('varsayılan hepsi açık; kapatma kalıcı', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(await c.read(memoryCategoryPreferencesProvider.future), {
        'health',
        'finance',
        'relationships',
      });
      await c
          .read(memoryCategoryPreferencesProvider.notifier)
          .setEnabled('finance', false);
      expect(c.read(memoryCategoryPreferencesProvider).value, {
        'health',
        'relationships',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(MemoryCategoryPreferences.key('finance')), isFalse);
    });
  });
}
