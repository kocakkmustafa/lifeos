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
  Set<String> decided = const {},
}) => deriveInsightFacts(
  insights,
  domains: _domains,
  enabledSensitive: enabled,
  now: _now,
  decided: decided,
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
      // L2-099: the offer nobody kept (steps x mood) goes, it was never
      // memory; the old fact written without a question (study x mood, as
      // 1.6.1 wrote it) was kept, so it stays visible, marked and unused.
      expect(svc.all().map((f) => f.derivedKey ?? f.content).toSet(), {
        'sleep__mood',
        'study__mood',
        'Sleeps better after walks.',
      });
      final old = svc.all().firstWhere((f) => f.derivedKey == 'study__mood');
      expect(old.unsupported, isTrue);
      expect(old.content, 'old ungated fact');
      expect(
        (await svc.topForPrompt()).map((f) => f.id),
        isNot(contains('derived:study__mood')),
      );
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

  group('L2-099: only kept relations the numbers carry are memory', () {
    late _Box box;
    late MemoryFactsService svc;
    setUp(() {
      box = _Box();
      svc = MemoryFactsService.forTesting(() => box, legacyOwner: (s) => s);
    });

    MemoryFact fact(String key) =>
        svc.all().firstWhere((f) => f.derivedKey == key);

    test('a new relation is offered: visible, not in the prompt', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(fact('sleep__mood').pending, isTrue);
      expect(fact('sleep__mood').inUse, isFalse);
      expect(await svc.topForPrompt(), isEmpty);
      expect(await svc.promptContextBlock(), isEmpty);
    });

    test(
      'the yes keeps it; a second yes or a yes to nothing is false',
      () async {
        await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
        expect(await svc.approveDerived('derived:sleep__mood'), isTrue);
        expect(fact('sleep__mood').pending, isFalse);
        expect((await svc.topForPrompt()).map((f) => f.id), [
          'derived:sleep__mood',
        ]);
        expect(await svc.approveDerived('derived:sleep__mood'), isFalse);
        expect(await svc.approveDerived('derived:none'), isFalse);
        final own = await svc.add(content: 'Own words.');
        expect(await svc.approveDerived(own.id), isFalse);
      },
    );

    test('a rejected offer is never kept and never offered again', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(await svc.delete('derived:sleep__mood'), isTrue);
      expect(await svc.approveDerived('derived:sleep__mood'), isFalse);
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(svc.all(), isEmpty);
    });

    test('an offer nobody kept goes when the numbers drop it', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      await svc.syncDerived(const []);
      expect(svc.all(), isEmpty);
    });

    test('a kept one the numbers drop stays, marked, unused; carried again '
        'it is in use again and never lapses as an offer', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      await svc.approveDerived('derived:sleep__mood');
      await svc.syncDerived(const []);
      expect(fact('sleep__mood').unsupported, isTrue);
      expect(fact('sleep__mood').pending, isFalse);
      expect(await svc.topForPrompt(), isEmpty);
      // A second sync without it changes nothing more.
      expect(await svc.syncDerived(const []), 0);

      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(fact('sleep__mood').unsupported, isFalse);
      expect(fact('sleep__mood').pending, isFalse);
      expect(fact('sleep__mood').inUse, isTrue);
      await svc.syncDerived(const []);
      expect(fact('sleep__mood').unsupported, isTrue);
    });

    test(
      'a relation stored by 1.6.1 (no flag) stays kept and in use',
      () async {
        box.data['derived:sleep__mood'] = MemoryFact(
          id: 'derived:sleep__mood',
          content: 'old',
          category: 'insight',
          confidence: 0.7,
          addedAt: _now.toIso8601String(),
          derivedKey: 'sleep__mood',
          sourceRefs: const ['sleep', 'mood'],
        ).toMap();
        await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
        expect(fact('sleep__mood').pending, isFalse);
        expect((await svc.topForPrompt()).map((f) => f.id), [
          'derived:sleep__mood',
        ]);
      },
    );

    test('an offer that is updated stays an offer', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      await svc.syncDerived(_derive([_ins('sleep', 'mood', r: 0.75)]));
      expect(fact('sleep__mood').pending, isTrue);
    });

    test('own words equal to an offer are the person\'s own fact', () async {
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      final offered = fact('sleep__mood').content;
      final own = await svc.add(content: offered);
      expect(own.isDerived, isFalse);
      expect((await svc.topForPrompt()).map((f) => f.id), [own.id]);
    });

    test('the limit cuts only new offers; a decided relation always passes '
        'and a kept one is not marked unsupported by it', () async {
      final many = [for (var i = 0; i < 30; i++) _ins('m$i', 'mood')];
      final last = derivedFactId(many.last.key);
      await svc.syncDerived(_derive([many.last]));
      expect(await svc.approveDerived(last), isTrue);
      expect(svc.decidedDerivedIds(), {last});
      final derived = _derive(many, decided: svc.decidedDerivedIds());
      expect(derived, hasLength(kMaxDerivedFacts + 1));
      await svc.syncDerived(derived);
      final kept = svc.all().firstWhere((f) => f.id == last);
      expect(kept.unsupported, isFalse);
      expect(kept.inUse, isTrue);
      expect(svc.all().where((f) => f.pending), hasLength(kMaxDerivedFacts));
    });

    test(
      'a kept relation whose direction turns is not rewritten: it stays '
      'as kept, marked and unused; the old direction back = in use',
      () async {
        await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
        await svc.approveDerived('derived:sleep__mood');
        final kept = fact('sleep__mood').content;
        expect(fact('sleep__mood').positive, isTrue);

        await svc.syncDerived(_derive([_ins('sleep', 'mood', r: -0.9)]));
        expect(fact('sleep__mood').content, kept);
        expect(fact('sleep__mood').positive, isTrue);
        expect(fact('sleep__mood').unsupported, isTrue);
        expect(await svc.topForPrompt(), isEmpty);
        expect(
          await svc.syncDerived(_derive([_ins('sleep', 'mood', r: -0.9)])),
          0,
        );

        await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
        expect(fact('sleep__mood').inUse, isTrue);
      },
    );

    test('an old kept row without a stored direction is read from its '
        'sentence: a turned direction is not written over it', () async {
      box.data['derived:sleep__mood'] = {
        ..._derive([_ins('sleep', 'mood')]).single.toMap(),
      }..remove('positive');
      final kept = MemoryFact.fromMap(box.data['derived:sleep__mood']!);
      expect(kept.positive, isNull);
      await svc.syncDerived(_derive([_ins('sleep', 'mood', r: -0.9)]));
      expect(fact('sleep__mood').content, kept.content);
      expect(fact('sleep__mood').unsupported, isTrue);
    });

    test('keeping an offer respects the cap like any other fact', () async {
      for (var i = 0; i < MemoryFactsService.maxFacts; i++) {
        await svc.add(content: 'own $i');
      }
      await svc.syncDerived(_derive([_ins('sleep', 'mood')]));
      expect(await svc.approveDerived('derived:sleep__mood'), isTrue);
      expect(svc.all(), hasLength(MemoryFactsService.maxFacts));
      expect(fact('sleep__mood').inUse, isTrue);
    });

    test('offers never push a kept fact out of memory', () async {
      for (var i = 0; i < MemoryFactsService.maxFacts - 1; i++) {
        await svc.add(content: 'own $i');
      }
      // Two offers that look most recently used, so an eviction that
      // counted them would push out kept own facts instead.
      for (final k in ['sleep__mood', 'steps__mood']) {
        box.data['derived:$k'] = MemoryFact(
          id: 'derived:$k',
          content: k,
          addedAt: '2999-01-01T00:00:00.000',
          derivedKey: k,
          pending: true,
        ).toMap();
      }
      await svc.add(content: 'last own');
      expect(svc.all().where((f) => f.pending), hasLength(2));
      expect(
        svc.all().where((f) => !f.isDerived),
        hasLength(MemoryFactsService.maxFacts),
      );
    });
  });
}
