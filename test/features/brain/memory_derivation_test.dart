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

  // YENI-80a: the service keys rows '<scope>::<id>' (guest scope here);
  // `data` stays keyed by the plain id so the assertions read the same.
  static String _n(dynamic key) => key.toString().replaceFirst('guest::', '');

  @override
  Iterable<dynamic> get keys => data.keys.map((k) => 'guest::$k').toList();

  @override
  bool containsKey(dynamic key) => data.containsKey(_n(key));

  @override
  Iterable<Map> get values => data.values.toList();

  @override
  Map? get(dynamic key, {Map? defaultValue}) => data[_n(key)] ?? defaultValue;

  @override
  Future<void> put(dynamic key, Map value) async => data[_n(key)] = value;

  @override
  Future<void> delete(dynamic key) async => data.remove(_n(key));
}

CrossMetricInsight _ins(
  String a,
  String b, {
  double r = 0.9,
  int lag = 0,
  int n = 30,
  LagTestResult? confidence = _gatedHigh,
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

/// FDR + gecikme kapısından geçmiş varsayılan sonuç (olgu türetilir).
const _gatedHigh = LagTestResult(
  n: 30,
  lag: 0,
  status: LagTestStatus.ok,
  rho: 0.7,
  p: 0.001,
  q: 0.001,
  level: InsightConfidence.high,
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

      expect(conf(_lagRes(InsightConfidence.high)), 0.9);
      expect(conf(_lagRes(InsightConfidence.medium)), 0.75);
      expect(conf(_lagRes(InsightConfidence.low)), 0.6);
    });

    test('kapıdan geçmeyen ilişkiden olgu türetilmez', () {
      List<MemoryFact> derive(LagTestResult? c) =>
          _derive([_ins('sleep', 'mood', confidence: c)]);

      // (a) verdict strong ama FDR sonrası belirsiz.
      final strongIns = _ins(
        'sleep',
        'mood',
        confidence: _lagRes(InsightConfidence.uncertain),
      );
      expect(strongIns.verdict, CorrelationVerdict.strong);
      expect(_derive([strongIns]), isEmpty);
      // (b) yetersiz veri.
      expect(derive(_lagRes(InsightConfidence.insufficient)), isEmpty);
      // (c) hesaplanmamış güven.
      expect(derive(null), isEmpty);
      // (d) status != ok → düzey high olsa da kapıdan geçmez.
      const bad = LagTestResult(
        n: 30,
        lag: 0,
        status: LagTestStatus.constantSeries,
        level: InsightConfidence.high,
      );
      expect(confidenceWeight(bad), isNull);
      expect(derive(bad), isEmpty);
      // Kapıdan geçen yanındaki ilişki yine türetilir.
      expect(
        _derive([
          _ins('steps', 'mood', confidence: null),
          _ins('sleep', 'mood'),
        ]).map((f) => f.derivedKey),
        ['sleep__mood'],
      );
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
      svc = MemoryFactsService.forTesting(() => box, legacyOwner: (s) => s);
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

    test('artık kapıdan geçmeyen ilişkinin eski olgusu eşitlemede kalkar; '
        'kullanıcı olgusu kalır', () async {
      await svc.add(content: 'Sleeps better after walks.', category: 'insight');
      await svc.syncDerived(
        _derive([_ins('sleep', 'mood'), _ins('steps', 'mood')]),
      );
      // Eski sürümün (kapısız, 0.7) yazdığı olgu da kutuda.
      box.data['derived:study__mood'] = MemoryFact(
        id: 'derived:study__mood',
        content: 'old ungated fact',
        category: 'insight',
        confidence: 0.7,
        addedAt: _now.toIso8601String(),
        derivedKey: 'study__mood',
        sourceRefs: const ['study', 'mood'],
      ).toMap();
      expect(svc.all(), hasLength(4));

      // steps × mood artık FDR sonrası belirsiz; study × mood kapısız.
      final n = await svc.syncDerived(
        _derive([
          _ins('sleep', 'mood'),
          _ins(
            'steps',
            'mood',
            confidence: _lagRes(InsightConfidence.uncertain),
          ),
          _ins('study', 'mood', r: 0.75, confidence: null),
        ]),
      );
      expect(n, 2);
      expect(svc.all().map((f) => f.derivedKey ?? f.content).toSet(), {
        'sleep__mood',
        'Sleeps better after walks.',
      });
    });

    test('mezar taşı, ilişki geçici olarak kapı dışına düşünce silinmez; '
        'ilişki geri gelince olgu geri gelmez', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(await svc.delete('derived:sleep__mood'), isTrue);
      // Aile büyüdü, q kötüleşti → bu taramada kapı dışı.
      await svc.syncDerived(
        _derive([
          _ins(
            'sleep',
            'mood',
            confidence: _lagRes(InsightConfidence.uncertain),
          ),
        ]),
      );
      expect(box.data.containsKey('derived:sleep__mood'), isTrue);
      // Sonraki taramada yeniden geçiyor.
      expect(await svc.syncDerived(_derive([_ins('sleep', 'mood')])), 0);
      expect(svc.all(), isEmpty);
    });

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

  group('MemoryCategoryPreferences (K3, L2-096 asks first)', () {
    test('unanswered = off and asked; an answer is kept', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(await c.read(memoryCategoryPreferencesProvider.future), isEmpty);
      expect(await c.read(memoryUnansweredCategoriesProvider.future), {
        'health',
        'finance',
        'relationships',
      });
      await c
          .read(memoryCategoryPreferencesProvider.notifier)
          .setEnabled('finance', true);
      await c
          .read(memoryCategoryPreferencesProvider.notifier)
          .setEnabled('health', false);
      expect(c.read(memoryCategoryPreferencesProvider).value, {'finance'});
      expect(await c.read(memoryUnansweredCategoriesProvider.future), {
        'relationships',
      });
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(MemoryCategoryPreferences.key('finance')), isTrue);
      expect(prefs.getBool(MemoryCategoryPreferences.key('health')), isFalse);
      expect(
        () => c
            .read(memoryCategoryPreferencesProvider.notifier)
            .setEnabled('music', true),
        throwsArgumentError,
      );
    });

    test('all learning: on by default, off is kept', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(await c.read(memoryLearningProvider.future), isTrue);
      await c.read(memoryLearningProvider.notifier).set(false);
      expect(c.read(memoryLearningProvider).value, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(MemoryLearningPreference.isOn(prefs), isFalse);
    });
  });

  group('L2-096: nothing new without an answer, nothing stored lost', () {
    late _Box box;
    late MemoryFactsService svc;
    setUp(() {
      box = _Box();
      svc = MemoryFactsService.forTesting(() => box, legacyOwner: (s) => s);
    });

    final all = [
      _ins('sleep', 'mood'),
      _ins('spending', 'mood', r: 0.7),
      _ins('spending', 'sleep', r: -0.8),
      _ins('study', 'mood', r: 0.75),
    ];

    ({List<MemoryFact> derived, bool Function(MemoryFact) hold})? plan({
      bool learning = true,
      Set<String> enabled = const {},
      Set<String> unanswered = const {},
      List<CrossMetricInsight>? insights,
    }) => planInsightFacts(
      insights ?? all,
      domains: _domains,
      learning: learning,
      enabledSensitive: enabled,
      unanswered: unanswered,
      now: _now,
    );

    Set<String> held({
      Set<String> enabled = const {},
      Set<String> unanswered = const {},
    }) => heldInsightFactIds(
      all,
      domains: _domains,
      unanswered: unanswered,
      enabledSensitive: enabled,
    );

    test('unanswered category: no new fact, its insights are held', () {
      final p = plan(unanswered: {'health', 'finance', 'relationships'})!;
      expect(p.derived.map((f) => f.derivedKey), ['study__mood']);
      expect(held(unanswered: {'health', 'finance', 'relationships'}), {
        'derived:sleep__mood',
        'derived:spending__mood',
        'derived:spending__sleep',
      });
    });

    test(
      'an insight that also touches a switched-off category is not held',
      () {
        expect(held(enabled: {'finance'}, unanswered: {'health'}), {
          'derived:sleep__mood',
          'derived:spending__sleep',
        });
        // finance answered no: spending x sleep is removed, not held.
        expect(held(unanswered: {'health'}), {'derived:sleep__mood'});
        expect(held(enabled: {'health', 'finance'}), isEmpty);
      },
    );

    test('a stored fact of an unanswered category stays as it was', () async {
      await svc.syncDerived(
        _derive([_ins('sleep', 'mood'), _ins('study', 'mood', r: 0.75)]),
      );
      final before = svc.all().firstWhere((f) => f.derivedKey == 'sleep__mood');
      // Health is now unanswered (an older install); the numbers changed.
      final p = plan(
        unanswered: {'health', 'finance', 'relationships'},
        insights: [
          _ins('sleep', 'mood', n: 20),
          _ins('study', 'mood', r: 0.75),
        ],
      )!;
      await svc.syncDerived(p.derived, hold: p.hold);
      final after = svc.all().firstWhere((f) => f.derivedKey == 'sleep__mood');
      expect(after.deleted, isFalse);
      expect(after.content, before.content);
    });

    test('a stored fact of an unanswered category stays when its insight '
        'is gone', () async {
      await svc.syncDerived(
        _derive([_ins('sleep', 'mood'), _ins('study', 'mood', r: 0.75)]),
      );
      final p = plan(
        unanswered: {'health', 'finance', 'relationships'},
        insights: [_ins('study', 'mood', r: 0.75)],
      )!;
      await svc.syncDerived(p.derived, hold: p.hold);
      expect(
        svc.all().map((f) => f.derivedKey),
        containsAll(['sleep__mood', 'study__mood']),
      );
      // Answered: the same sync removes it (its insight is gone).
      final q = plan(
        enabled: {'health'},
        insights: [_ins('study', 'mood', r: 0.75)],
      )!;
      await svc.syncDerived(q.derived, hold: q.hold);
      expect(svc.all().map((f) => f.derivedKey), ['study__mood']);
    });

    test('a stored fact that also comes from a category answered no is not '
        'kept', () async {
      // finance x health, marked finance; finance unanswered, health no.
      await svc.syncDerived(_derive([_ins('spending', 'sleep', r: -0.8)]));
      expect(svc.all().single.sensitive, 'finance');
      final p = plan(unanswered: {'finance', 'relationships'}, insights: [])!;
      await svc.syncDerived(p.derived, hold: p.hold);
      expect(svc.all(), isEmpty);
      // Health unanswered too: then it waits for the answer.
      await svc.syncDerived(_derive([_ins('spending', 'sleep', r: -0.8)]));
      final q = plan(
        unanswered: {'health', 'finance', 'relationships'},
        insights: [],
      )!;
      await svc.syncDerived(q.derived, hold: q.hold);
      expect(svc.all().map((f) => f.derivedKey), ['spending__sleep']);
    });

    test('all learning off: no plan, so nothing is added or removed', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(
        plan(learning: false, enabled: MemorySensitive.all.toSet()),
        isNull,
      );
      expect(svc.all().map((f) => f.derivedKey), ['sleep__mood']);
    });
  });
}
