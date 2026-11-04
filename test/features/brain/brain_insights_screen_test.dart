import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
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

/// Konfigüre edilebilir sahte cihaz-içi AI: model VARMIŞ gibi davranır
/// (embed sabit vektör, generate sabit metin). [calls] proves the ask flow
/// never falls back to local retrieval/generation behind the gateway.
class _FakeAi implements LocalAiService {
  _FakeAi() : gen = 'test cevabı';

  final String gen;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<AiModelInfo> activeModel() async => AiModelInfo.none;
  @override
  Future<String> generate(
    String prompt, {
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async {
    calls++;
    return gen;
  }

  @override
  Future<List<double>> embed(String text) async {
    calls++;
    return const [1.0, 0.0];
  }

  @override
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  ) async => const {};
  @override
  Future<String> transcribe(
    String audioPath, {
    String locale = 'tr-TR',
  }) async => '';
  @override
  Future<String> describeImage(String imagePath, String prompt) async => '';
}

/// Güçlü pozitif korelasyonlu (sleep ↔ mood) ölçüm hücreleriyle dolu repo +
/// hücreleri sahte-embed vektörüyle hizalı semantic index üretir.
///
/// sleep/mood değerleri tam aynı yönde (r≈1.0) → BrainInsightService.scan
/// strong verdict döndürür → ekran bir içgörü kartı gösterir.
Future<(InMemoryBrainRepository, InMemorySemanticIndex)> _populated() async {
  final repo = InMemoryBrainRepository();
  final index = InMemorySemanticIndex();

  const sleep = {1: 6.0, 2: 7.0, 3: 8.0, 4: 5.0, 5: 9.0, 6: 7.0};
  const mood = {1: 6.0, 2: 7.0, 3: 8.0, 4: 5.0, 5: 9.0, 6: 7.0};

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
  required LocalAiService ai,
  AiGatewayClient? gateway,
}) {
  return ProviderScope(
    overrides: [
      aiGatewayClientProvider.overrideWithValue(
        gateway ?? _gateway(enabled: false),
      ),
      brainRepositoryProvider.overrideWithValue(repo),
      semanticIndexProvider.overrideWithValue(index),
      localAiServiceProvider.overrideWithValue(ai),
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

void main() {
  // Ekran mentör hafızası için tercih okur; kanal yoksa hata test
  // bittikten sonra raporlanıp testi düşürebiliyordu.
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('ekran exception\'sız render olur ve içgörü kartı görünür', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    await tester.pumpWidget(_harness(repo: repo, index: index, ai: _FakeAi()));
    // FutureProvider taraması çözülür.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Hero + bölüm etiketleri render oldu (Cross-Domain Insights v2 tasarımı).
    expect(find.text('Çapraz örüntüler.'), findsOneWidget);
    expect(find.text('KAYDEDİLEN VERİLER'), findsOneWidget);
    expect(find.text('SON 90 GÜN'), findsNothing);
    // Default harness: provider not live → the AI ask section is hidden
    // (owner rule 2026-10-23); deterministic insights stay.
    expect(find.text('BEYNE SOR'), findsNothing);

    // sleep × mood güçlü örüntü satırı: tag (okunur kanonik etiket) + yön-cümle +
    // güç değeri (|r|≈1.00) + "Güçlü · N" filtre çipi.
    expect(find.text('UYKU × RUH HALI'), findsOneWidget);
    expect(find.textContaining('yükselme eğiliminde'), findsOneWidget);
    expect(find.textContaining('Güçlü · 1'), findsOneWidget);

    // Disclaimer dipnotu daima var.
    expect(find.textContaining('teşhis/yatırım tavsiyesi'), findsOneWidget);
  });

  // Since ae69541d the ask flow goes only through the AI gateway with an
  // exact-text consent per request; the old on-device grounded path is not
  // reachable from the UI. Only the reviewed question leaves the device.
  testWidgets(
    'beyne-sor akışı (onaylı): yalnız soru gönderilir, cevap + not görünür',
    (tester) async {
      _useTallView(tester);
      final (repo, index) = await _populated();
      final ai = _FakeAi();
      final posts = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        _harness(
          repo: repo,
          index: index,
          ai: ai,
          gateway: _gateway(enabled: true, posts: posts),
        ),
      );
      // The live-provider check (metadata GET, no text) resolves first.
      await settleAiGateway(tester);
      expect(find.text('BEYNE SOR'), findsOneWidget);
      expect(posts, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('brain-ask-field')),
        'nasıl uyuyorum?',
      );
      await tester.tap(find.widgetWithText(LifeButton, 'Beyne sor'));
      await settleAiGateway(tester);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(BrainInsightsScreen)),
      )!;
      expect(find.text(l10n.aiShareTitle), findsOneWidget);
      expect(posts, isEmpty, reason: 'nothing is sent before consent');
      await tester.tap(find.text(l10n.aiShareSend));
      await settleAiGateway(tester);

      expect(find.text('test cevabı'), findsOneWidget);
      expect(find.text(l10n.aiAnswerQuestionOnly), findsOneWidget);
      expect(find.textContaining('Dayandığı'), findsNothing);
      expect(posts.single['text'], 'nasıl uyuyorum?');
      expect(posts.single['task'], 'ask');
      expect(ai.calls, 0, reason: 'no local cell retrieval or generation');
    },
  );

  // Çok turlu mentör (kurucu kararı 2026-11-04): sohbet cihazda bellekte;
  // her istekle yalnız sunucunun izin verdiği pencere gider, rıza her turda.
  group('çok turlu sohbet', () {
    Future<(List<Map<String, dynamic>>, AppLocalizations)> open(
      WidgetTester tester, {
      int? maxHistoryMessages = 8,
    }) async {
      _useTallView(tester);
      final (repo, index) = await _populated();
      final posts = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        _harness(
          repo: repo,
          index: index,
          ai: _FakeAi(),
          gateway: _gateway(
            enabled: true,
            posts: posts,
            maxHistoryMessages: maxHistoryMessages,
            result: (b) => 'yanıt ${(b['history'] as List?)?.length ?? 0}',
          ),
        ),
      );
      await settleAiGateway(tester);
      return (
        posts,
        AppLocalizations.of(tester.element(find.byType(BrainInsightsScreen)))!,
      );
    }

    Future<void> ask(
      WidgetTester tester,
      AppLocalizations l10n,
      String q, {
      bool consent = true,
    }) async {
      await tester.enterText(find.byKey(const ValueKey('brain-ask-field')), q);
      await tester.tap(find.widgetWithText(LifeButton, 'Beyne sor'));
      await settleAiGateway(tester);
      if (consent) {
        await tester.tap(find.text(l10n.aiShareSend));
        await settleAiGateway(tester);
      }
    }

    testWidgets('ikinci tur önceki çifti taşır; rıza bunu açıkça söyler', (
      tester,
    ) async {
      final (posts, l10n) = await open(tester);
      await ask(tester, l10n, 'dün nasıl uyudum?');
      expect(posts.single.containsKey('history'), isFalse);
      expect(find.text('yanıt 0'), findsOneWidget);
      expect(find.text(l10n.aiAnswerQuestionOnly), findsOneWidget);
      expect(find.text(l10n.brainChatDeviceOnly), findsOneWidget);

      await ask(tester, l10n, 'peki neden?', consent: false);
      // Consent dialog names the window before anything is sent.
      expect(find.text(l10n.aiShareHistoryNote(2)), findsOneWidget);
      expect(posts, hasLength(1));
      await tester.tap(find.text(l10n.aiShareSend));
      await settleAiGateway(tester);

      expect(posts, hasLength(2));
      expect(posts.last['text'], 'peki neden?');
      expect(posts.last['history'], [
        {'role': 'user', 'text': 'dün nasıl uyudum?'},
        {'role': 'assistant', 'text': 'yanıt 0'},
      ]);
      expect(find.text('dün nasıl uyudum?'), findsOneWidget);
      expect(find.text('yanıt 2'), findsOneWidget);
      expect(find.text(l10n.aiAnswerConversationOnly), findsOneWidget);
    });

    testWidgets('kriz ifadesi sohbetin ortasında: gönderilmez, sohbet biter', (
      tester,
    ) async {
      final (posts, l10n) = await open(tester);
      await ask(tester, l10n, 'bugün ne yaptım?');
      expect(find.text('yanıt 0'), findsOneWidget);

      await ask(tester, l10n, 'artık yaşamak istemiyorum', consent: false);
      expect(posts, hasLength(1), reason: 'crisis text never leaves');
      expect(find.text(l10n.aiShareTitle), findsNothing);
      expect(find.text(l10n.crisisTitle), findsOneWidget);
      expect(find.text('yanıt 0'), findsNothing, reason: 'thread cleared');
      expect(find.text('bugün ne yaptım?'), findsNothing);
    });

    testWidgets('yeni sohbet geçmişi siler; sonraki soru tek turdur', (
      tester,
    ) async {
      final (posts, l10n) = await open(tester);
      await ask(tester, l10n, 'ilk soru');
      await tester.tap(find.byKey(const ValueKey('brain-chat-new')));
      await tester.pump();
      expect(find.text('yanıt 0'), findsNothing);
      expect(find.byKey(const ValueKey('brain-chat-new')), findsNothing);

      await ask(tester, l10n, 'ikinci soru');
      expect(find.text(l10n.aiShareHistoryNote(2)), findsNothing);
      expect(posts.last.containsKey('history'), isFalse);
    });

    testWidgets('eski gateway (maxHistoryMessages yok) tek turda kalır', (
      tester,
    ) async {
      final (posts, l10n) = await open(tester, maxHistoryMessages: null);
      await ask(tester, l10n, 'ilk soru');
      await ask(tester, l10n, 'ikinci soru');
      expect(posts, hasLength(2));
      expect(posts.every((p) => !p.containsKey('history')), isTrue);
      expect(find.text('ilk soru'), findsOneWidget, reason: 'still shown');
    });
  });

  testWidgets('boş repo → nazik boş-durum görünür, ekran patlamaz', (
    tester,
  ) async {
    _useTallView(tester);
    final repo = InMemoryBrainRepository();
    final index = InMemorySemanticIndex();
    await tester.pumpWidget(_harness(repo: repo, index: index, ai: _FakeAi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Faz 1.4: boş durum eşiği görünür kılar (engine gerçeği: minN=5
    // ortak gün) ve şablon kütüphanesine CTA verir.
    expect(
      find.textContaining('en az 5 günlük ortak veri gerekir'),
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

  testWidgets('AI kapalı: beyne-sor bölümü ve AI vaadi gizli', (tester) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    final ai = _FakeAi();
    await tester.pumpWidget(_harness(repo: repo, index: index, ai: ai));
    await settleAiGateway(tester);

    // Owner rule 2026-10-23: no provider key → no ask field, button or
    // label; nothing can reach a model and the local model is not used.
    expect(find.text('BEYNE SOR'), findsNothing);
    expect(find.widgetWithText(LifeButton, 'Beyne sor'), findsNothing);
    expect(find.byKey(const ValueKey('brain-ask-field')), findsNothing);
    // FK2: kayda dayalı çevrimdışı soru AI değildir; AI kapalıyken de görünür.
    expect(find.text('KAYITLARINA SOR'), findsOneWidget);
    expect(find.text('sleep ↔ mood'), findsNothing);
    expect(find.textContaining('Güçlü · 1'), findsOneWidget);
    expect(ai.calls, 0);
  });

  testWidgets('v2: satır açılınca %95 aralığı ve medyan açıklaması görünür', (
    tester,
  ) async {
    _useTallView(tester);
    final (repo, index) = await _populated();
    await tester.pumpWidget(_harness(repo: repo, index: index, ai: _FakeAi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('UYKU × RUH HALI'));
    await tester.pump();

    expect(find.textContaining('r için %95 aralığı'), findsOneWidget);
    expect(find.textContaining('yüksek günler (n=4)'), findsOneWidget);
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
    await tester.pumpWidget(_harness(repo: repo, index: index, ai: _FakeAi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('gereken ek gün: 2'), findsOneWidget);
    expect(find.text('UYKU × RUH HALI'), findsNothing);
  });
}
