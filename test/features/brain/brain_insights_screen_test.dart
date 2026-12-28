import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';
import 'package:lifeos/features/brain/insight_scan_runner.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

import '../../helpers/synthetic_ai_gateway.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Premium-grant stub: the AI Q&A surface is a paid feature, so widget tests
/// of the flow run as an entitled user.
class _PremiumAll extends PremiumService {
  const _PremiumAll();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

/// Sabit vektör dönen sahte gömme. [calls] proves the insights screen never
/// falls back to local retrieval/embedding behind the gateway.
class _FakeEmbedder implements BrainEmbedder {
  int calls = 0;

  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async {
    calls++;
    return const [1.0, 0.0];
  }
}

/// Güçlü pozitif korelasyonlu (sleep ↔ mood) ölçüm hücreleriyle dolu repo +
/// hücreleri sahte-embed vektörüyle hizalı semantic index üretir.
///
/// sleep/mood değerleri tam aynı yönde (r≈1.0) → BrainInsightService.scan
/// strong verdict döndürür → ekran bir içgörü kartı gösterir.
///
/// LIFE-106 (E7): güçlü iddia için en az 14 ortak gün gerekir; varsayılan 16
/// gün (6 günlük örüntü tekrarlanır). [days] = 6 "yetersiz veri" vakasıdır.
Future<(InMemoryBrainRepository, InMemorySemanticIndex)> _populated({
  int days = 16,
}) async {
  final repo = InMemoryBrainRepository();
  final index = InMemorySemanticIndex();

  const pattern = [6.0, 7.0, 8.0, 5.0, 9.0, 7.0];
  final sleep = {for (var d = 1; d <= days; d++) d: pattern[(d - 1) % 6]};
  final mood = {for (var d = 1; d <= days; d++) d: pattern[(d - 1) % 6]};

  Future<void> add(String kind, Map<int, double> dayToValue) async {
    for (final e in dayToValue.entries) {
      final at = DateTime(2026, 5, e.key, 21);
      final cell = Cell(
        id: '$kind-${e.key}',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.aiInferred,
        data: {'value': e.value},
      );
      await repo.upsertCell(cell);
      // Sahte embed vektörüyle ([1,0]) hizalı → GraphRAG tohumu bulur.
      await index.put(cell.id, const [1.0, 0.0]);
    }
  }

  await add('sleep', sleep);
  await add('mood', mood);
  return (repo, index);
}

AiGatewayClient _gateway({
  required bool enabled,
  List<Map<String, dynamic>>? posts,
  int? maxHistoryMessages,
  Object? Function(Map<String, dynamic> body)? result,
}) => syntheticAiGateway(
  enabled: enabled,
  result: result ?? (_) => 'test cevabı',
  posts: posts,
  maxHistoryMessages: maxHistoryMessages,
);

Widget _harness({
  required InMemoryBrainRepository repo,
  required SemanticIndex index,
  required BrainEmbedder embedder,
  AiGatewayClient? gateway,
  BrainInsightsView? view,
  MemoryFactsService? memory,
}) {
  return ProviderScope(
    overrides: [
      if (memory != null) memoryFactsServiceProvider.overrideWithValue(memory),
      if (view != null)
        brainCrossMetricInsightsProvider.overrideWith((ref) async => view),
      aiGatewayClientProvider.overrideWithValue(
        gateway ?? _gateway(enabled: false),
      ),
      brainRepositoryProvider.overrideWithValue(repo),
      insightScanRunnerProvider.overrideWithValue(scanInsightsHere),
      semanticIndexProvider.overrideWithValue(index),
      brainEmbedderProvider.overrideWithValue(embedder),
      premiumServiceProvider.overrideWithValue(const _PremiumAll()),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BrainInsightsScreen(),
    ),
  );
}

/// Uzun test yüzeyi → tüm ListView içeriği (hero + örüntüler + BEYNE SOR +
/// dipnot) tek karede render olur (lazy ListView off-screen build etmez).
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 7000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// L2-099: memory as the screen reads it; keep and no are recorded.
class _Memory extends MemoryFactsService {
  _Memory(this.facts);
  final List<MemoryFact> facts;
  final kept = <String>[];
  final rejected = <String>[];

  @override
  List<MemoryFact> all() => List.of(facts);

  @override
  List<MemoryFact>? snapshotIfAvailable() => List.of(facts);

  @override
  Future<int> syncDerived(
    List<MemoryFact> derived, {
    bool Function(MemoryFact fact)? hold,
  }) async => 0;

  @override
  Future<bool> approveDerived(String id) async {
    kept.add(id);
    final i = facts.indexWhere((f) => f.id == id);
    facts[i] = facts[i].copyWith(pending: false);
    return true;
  }

  @override
  Future<bool> delete(String id, {String? onlyScope}) async {
    rejected.add(id);
    facts.removeWhere((f) => f.id == id);
    return true;
  }
}

MemoryFact _relation(String key, {bool pending = false}) => MemoryFact(
  id: 'derived:$key',
  content: key,
  addedAt: '2026-09-01T00:00:00Z',
  derivedKey: key,
  pending: pending,
);

void main() {
  // Ekran mentör hafızası için tercih okur; kanal yoksa hata test
  // bittikten sonra raporlanıp testi düşürebiliyordu.
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('ekran exception\'sız render olur ve içgörü kartı görünür', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    await tester.pumpWidget(
      _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
    );
    // FutureProvider taraması çözülür.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Hero + bölüm etiketleri render oldu (Cross-Domain Insights v2 tasarımı).
    expect(find.text('ÇAPRAZ ÖRÜNTÜLER.'), findsOneWidget);
    expect(find.text('KAYDEDİLEN VERİLER'), findsOneWidget);
    expect(find.text('SON 90 GÜN'), findsNothing);
    // LIFE-UI-03: ekranda soru alanı yok; tek yol logolu sohbet satırı.
    expect(find.text('BEYNE SOR'), findsNothing);
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
    expect(find.text('Sohbette sor'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // sleep × mood güçlü örüntü satırı: tag (okunur kanonik etiket) + yön-cümle +
    // güç değeri (|r|≈1.00) + "Güçlü · N" filtre çipi.
    expect(find.text('UYKU × RUH HÂLI'), findsOneWidget);
    expect(find.textContaining('yükselme eğiliminde'), findsOneWidget);
    expect(find.textContaining('Güçlü · 1'), findsOneWidget);

    // Disclaimer dipnotu daima var.
    expect(find.textContaining('teşhis/yatırım tavsiyesi'), findsOneWidget);
  });

  testWidgets('L2-099: every offer not kept yet is asked, also after a '
      'restart; keep keeps it, no rejects it; a kept one is not asked', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    final memory = _Memory([
      _relation('a', pending: true),
      _relation('b', pending: true),
      _relation('kept'),
    ]);
    await tester.pumpWidget(
      _harness(
        repo: repo,
        index: index,
        embedder: _FakeEmbedder(),
        memory: memory,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    const keepA = ValueKey('memory-proposal-keep-derived:a');
    const noB = ValueKey('memory-proposal-no-derived:b');
    expect(find.byKey(keepA), findsOneWidget);
    expect(find.byKey(noB), findsOneWidget);
    expect(
      find.byKey(const ValueKey('memory-proposal-keep-derived:kept')),
      findsNothing,
    );

    await tester.tap(find.byKey(keepA));
    await tester.pump();
    await tester.tap(find.byKey(noB));
    await tester.pump();
    expect(memory.kept, ['derived:a']);
    expect(memory.rejected, ['derived:b']);
    expect(find.byKey(keepA), findsNothing);
    expect(find.byKey(noB), findsNothing);
  });

  testWidgets('sohbet bağlantı satırı görünür ve /chat\'e gider', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    String? gidilen;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const BrainInsightsScreen(asTab: true),
        ),
        GoRoute(
          path: '/chat',
          builder: (_, _) {
            gidilen = '/chat';
            return const Scaffold(body: Text('sohbet sayfası'));
          },
        ),
        GoRoute(path: '/weekly', builder: (_, _) => const Scaffold()),
        GoRoute(path: '/monthly', builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiGatewayClientProvider.overrideWithValue(_gateway(enabled: true)),
          brainRepositoryProvider.overrideWithValue(repo),
          insightScanRunnerProvider.overrideWithValue(scanInsightsHere),
          semanticIndexProvider.overrideWithValue(index),
          brainEmbedderProvider.overrideWithValue(_FakeEmbedder()),
          premiumServiceProvider.overrideWithValue(const _PremiumAll()),
        ],
        child: MaterialApp.router(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await settleAiGateway(tester);
    // AI açık olsa da ekranda soru alanı/düğmesi yok.
    expect(find.byType(TextField), findsNothing);
    expect(find.widgetWithText(LifeButton, 'Beyne sor'), findsNothing);
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('life-chat-link')));
    await tester.pumpAndSettle();
    expect(gidilen, '/chat');
    expect(find.text('sohbet sayfası'), findsOneWidget);
  });

  testWidgets('boş repo → nazik boş-durum görünür, ekran patlamaz', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = InMemoryBrainRepository();
    final index = InMemorySemanticIndex();
    await tester.pumpWidget(
      _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Faz 1.4: boş durum eşiği görünür kılar ve şablon kütüphanesine CTA
    // verir. L2-098: the number shown is the engine's real floor.
    expect(
      find.textContaining(
        'en az $kMinConfidenceDays günlük ortak veri gerekir',
      ),
      findsOneWidget,
    );
    expect(find.text('Şablonla başla'), findsOneWidget);
    expect(
      find.textContaining('örüntü bulunması garanti edilmez'),
      findsOneWidget,
    );
    // İçgörü kartı YOK.
    expect(find.text('sleep ↔ mood'), findsNothing);
  });

  testWidgets('AI kapalı: soru alanı yok, satır ve içgörü durur', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    final embedder = _FakeEmbedder();
    await tester.pumpWidget(
      _harness(repo: repo, index: index, embedder: embedder),
    );
    await settleAiGateway(tester);

    expect(find.text('BEYNE SOR'), findsNothing);
    expect(find.text('KAYITLARINA SOR'), findsNothing);
    expect(find.byKey(const ValueKey('brain-ask-field')), findsNothing);
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
    expect(find.textContaining('Güçlü · 1'), findsOneWidget);
    expect(embedder.calls, 0);
  });

  testWidgets('v2: satır açılınca %95 aralığı ve medyan açıklaması görünür', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    await tester.pumpWidget(
      _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('UYKU × RUH HÂLI'));
    await tester.pump();

    expect(find.textContaining('r için %95 aralığı'), findsOneWidget);
    expect(find.textContaining('yüksek günler (n=10)'), findsOneWidget);
    expect(find.textContaining('nedensellik değil'), findsWidgets);
  });

  testWidgets('v2: yetersiz veri dürüstçe söylenir, içgörü uydurulmaz', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = InMemoryBrainRepository();
    final index = InMemorySemanticIndex();
    for (final d in [1, 2, 3]) {
      for (final kind in ['sleep', 'mood']) {
        final at = DateTime(2026, 5, d, 21);
        await repo.upsertCell(
          Cell(
            id: '$kind-$d',
            family: CellFamily.measurement,
            domain: LifeDomain.health,
            kind: kind,
            label: kind,
            occurredAt: at,
            recordedAt: at,
            provenance: Provenance.userStated,
            data: {'value': 5.0 + d},
          ),
        );
      }
    }
    await tester.pumpWidget(
      _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // L2-098: the floor is 14 matched days (was minN 5 → "2 more days").
    expect(find.textContaining('gereken ek gün: 11'), findsOneWidget);
    expect(find.text('UYKU × RUH HÂLI'), findsNothing);
  });

  testWidgets(
    'LIFE-106: güven düzeyi + veri günü + "ilişki, neden değil" görünür',
    (tester) async {
      _useTallView(tester);
      final (repo, index) = await _populated(); // 16 ortak gün
      await tester.pumpWidget(
        _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final line = find.byKey(const ValueKey('insight-confidence'));
      expect(line, findsOneWidget);
      final text = tester.widget<Text>(line).data!;
      // ρ=1, q=0 ama n=16 < 28 → "orta" (yüksek için n ≥ 28 gerekir).
      expect(text, contains('Orta güven'));
      expect(text, contains('16 gün veri'));
      expect(text, contains('İlişki, neden değil'));
      expect(find.textContaining('yükselme eğiliminde'), findsOneWidget);
    },
  );

  // L2-098: under 14 days no card at all (was: a card marked "insufficient
  // (6 days)"); only the pending note says how many days are missing.
  testWidgets(
    'LIFE-106 + L2-098: n<14 → kart yok, eksik gün söylenir, iddia yok',
    (tester) async {
      _useTallView(tester);
      final (repo, index) = await _populated(days: 6); // r=1 ama yalnız 6 gün
      await tester.pumpWidget(
        _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('UYKU × RUH HÂLI'), findsNothing);
      expect(find.textContaining('gereken ek gün: 8'), findsOneWidget);
      expect(find.byKey(const ValueKey('insight-confidence')), findsNothing);
      // İlişki cümlesi, "güçlü/olası" hükmü, güçlü sayacı ve güven düzeyi YOK.
      expect(find.textContaining('yükselme eğiliminde'), findsNothing);
      expect(find.text('güçlü'), findsNothing);
      expect(find.text('olası'), findsNothing);
      expect(find.textContaining('Güçlü · 1'), findsNothing);
      expect(find.textContaining('güven ·'), findsNothing);
      expect(find.textContaining('Orta güven'), findsNothing);
      expect(find.textContaining('Yüksek güven'), findsNothing);
      // No card, so no card footer either: nothing about a relation is said.
      expect(find.textContaining('İlişki, neden değil'), findsNothing);
    },
  );

  // Pearson r ≈ 1 (14. günde iki seride de aşırı değer) ama Spearman zayıf:
  // 13 günlük sıralar arasında ilişki yok → q ≥ 0.10 → güven "belirsiz".
  // L2-098: an uncertain level shows no card at all (was: a card with the
  // "uncertain" badge that does not say "strong").
  testWidgets(
    'LIFE-106 + L2-098: belirsiz güvende kart yok, "güçlü"/"olası" yok',
    (tester) async {
      _useTallView(tester);
      final (repo, index) = await _populatedSeries(
        sleep: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 1000],
        mood: [7, 2, 12, 5, 10, 1, 13, 4, 9, 6, 11, 3, 8, 1000],
      );
      await tester.pumpWidget(
        _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('UYKU × RUH HÂLI'), findsNothing);
      expect(find.byKey(const ValueKey('insight-confidence')), findsNothing);
      expect(find.text('olası'), findsNothing);
      expect(find.text('güçlü'), findsNothing);
      expect(find.textContaining('Güçlü · 1'), findsNothing);
      expect(find.textContaining('yükselme eğiliminde'), findsNothing);
    },
  );

  // Pearson + (aşırı değer), Spearman − → işaret uyuşmazlığı: q < 0.05 olsa da
  // güven en çok "belirsiz". L2-098: so no card (was: a card that only did not
  // say "strong").
  testWidgets('LIFE-106 + L2-098: Pearson/Spearman zıt işaret → kart yok', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populatedSeries(
      sleep: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 1000],
      mood: [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 1000],
    );
    await tester.pumpWidget(
      _harness(repo: repo, index: index, embedder: _FakeEmbedder()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('UYKU × RUH HÂLI'), findsNothing);
    expect(find.byKey(const ValueKey('insight-confidence')), findsNothing);
    expect(find.textContaining('Orta güven'), findsNothing);
    expect(find.text('güçlü'), findsNothing);
    expect(find.text('olası'), findsNothing);
    expect(find.textContaining('Güçlü · 1'), findsNothing);
  });

  // L2-098: the engine no longer hands an uncertain card to the screen, but
  // the card itself still must never say "strong" for one (defence in depth;
  // this is what the two LIFE-106 tests above protected before the gate).
  testWidgets('LIFE-106: belirsiz güvenli kart verilse de "güçlü" demez', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    final view = BrainInsightsView(
      insights: [
        CrossMetricInsight(
          metricA: 'sleep',
          metricB: 'mood',
          r: 0.95,
          n: 16,
          verdict: CorrelationVerdict.strong,
          note: 'test',
          firstDay: DateTime(2026, 5, 1),
          lastDay: DateTime(2026, 5, 16),
          ciLow: 0.8,
          ciHigh: 0.99,
          confidence: const LagTestResult(
            n: 16,
            lag: 0,
            status: LagTestStatus.ok,
            rho: 0.2,
            p: 0.4,
            q: 0.4,
            level: InsightConfidence.uncertain,
          ),
        ),
      ],
      labels: const {},
      domains: const {'sleep': LifeDomain.health, 'mood': LifeDomain.health},
      series: const {},
    );
    await tester.pumpWidget(
      _harness(repo: repo, index: index, embedder: _FakeEmbedder(), view: view),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final line = find.byKey(const ValueKey('insight-confidence'));
    expect(line, findsOneWidget);
    expect(tester.widget<Text>(line).data!, contains('Belirsiz'));
    expect(find.text('olası'), findsOneWidget);
    expect(find.text('güçlü'), findsNothing);
    expect(find.textContaining('Güçlü · 1'), findsNothing);
    expect(find.textContaining('Orta güven'), findsNothing);
  });
}

/// Verilen günlük değerlerle sleep/mood hücreleri (2026-05-01 …).
Future<(InMemoryBrainRepository, InMemorySemanticIndex)> _populatedSeries({
  required List<double> sleep,
  required List<double> mood,
}) async {
  final repo = InMemoryBrainRepository();
  final index = InMemorySemanticIndex();
  Future<void> add(String kind, List<double> values) async {
    for (var i = 0; i < values.length; i++) {
      final at = DateTime(2026, 5, i + 1, 21);
      final cell = Cell(
        id: '$kind-$i',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.aiInferred,
        data: {'value': values[i]},
      );
      await repo.upsertCell(cell);
      await index.put(cell.id, const [1.0, 0.0]);
    }
  }

  await add('sleep', sleep);
  await add('mood', mood);
  return (repo, index);
}
