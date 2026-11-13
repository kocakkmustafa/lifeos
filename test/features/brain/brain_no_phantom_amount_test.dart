// SEC-LIFE-03 "hayali tutar yok" — GARANTİNİN KAPSAMI (dürüst):
//  * Yerel `answer()` yolu gateway yokken çalışır ve UI'dan ULAŞILAMAZ
//    (Beyne-sor bölümü yalnız canlı gateway ile görünür). Orada kayıt/embed
//    yokken model hiç çağrılmaz, metin boş olur: tutar üretilmez.
//  * Bulut `answerApproved()` yolu (gerçek kullanıcının tek yolu) model metnini
//    FİLTRELEMEZ (ADR-0008: genel sorularda meşru rakam olabilir). Garanti:
//    grounded:false + usedCells boş + "yalnız sorunuza dayanır" etiketi +
//    tutar-benzeri metinde kaynaksız-tutar uyarısı. Tutarın kendisi gizlenmez.
//  * Pozitif kontrol: hücre VARKEN yerel yol modeli çağırır, grounded:true.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/shared/design/atoms.dart';

import '../../helpers/synthetic_ai_gateway.dart';

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

/// Yerel AI sahtesi: [embedVec] ve [gen] ayarlanabilir; çağrıları sayar.
class _Ai implements LocalAiService {
  _Ai({
    this.embedVec = const [1.0, 0.0],
    this.gen = 'Bu ay 4.250 TL harcadınız',
  });
  final List<double> embedVec;
  final String gen;
  int generateCalls = 0;
  int embedCalls = 0;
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
    generateCalls++;
    return gen;
  }

  @override
  Future<List<double>> embed(String text) async {
    embedCalls++;
    return embedVec;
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

/// Tutar / para birimi / yüzde benzeri örnekler (TR + EN).
const _amounts = <String>[
  'Bu ay 4.250 TL harcadınız',
  r'You spent $120 this month',
  '€ 15,50 market harcaması',
  '1,200.00 USD total',
  '₺99 abonelik',
  'Harcamanız yüzde 12 arttı',
  'Toplam 3.999,90 TL',
  'Spent 45 EUR on food',
  '£8.75 for coffee',
  'Gelirin %12 kadarını harcadın',
  'Rent is 15,000 TRY',
  'Bakiye 250 lira',
];

final _digitOrCurrency = RegExp(
  r'[0-9]|TL|TRY|USD|EUR|₺|\$|€|£|lira|yüzde|percent|%',
  caseSensitive: false,
);

BrainService _local(_Ai ai) => BrainService(
  repo: InMemoryBrainRepository(),
  index: InMemorySemanticIndex(),
  ai: ai,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('ön koşul: örnek tablo >=10 ve hepsi rakam/para içerir', () {
    expect(_amounts.length, greaterThanOrEqualTo(10));
    for (final a in _amounts) {
      expect(_digitOrCurrency.hasMatch(a), isTrue, reason: a);
    }
  });

  group('ulaşılamaz yerel yol (gateway yokken) — tutar üretilmez', () {
    for (final amount in _amounts) {
      test('hücre yok, model "$amount" derdi → boş + grounded:false', () async {
        final ai = _Ai(gen: amount);
        final a = await _local(ai).answer('bu ay ne kadar harcadım?');
        expect(a.grounded, isFalse);
        expect(a.usedCells, isEmpty);
        expect(a.text, isEmpty);
        expect(_digitOrCurrency.hasMatch(a.text), isFalse);
        expect(
          ai.generateCalls,
          0,
          reason: 'bağlam boşken model hiç çağrılmamalı',
        );
      });
    }

    test('embed boş → boş + grounded:false, generate çağrılmaz', () async {
      final ai = _Ai(embedVec: const [], gen: _amounts.first);
      final a = await _local(ai).answer('bu ay ne kadar harcadım?');
      expect(ai.embedVec, isEmpty); // ön koşul
      expect(a.text, isEmpty);
      expect(a.usedCells, isEmpty);
      expect(a.grounded, isFalse);
      expect(ai.generateCalls, 0);
    });
  });

  group(
    'bulut yolu — tutar filtrelenmez; grounded:false + etiket + kaynaksız-tutar uyarısı',
    () {
      for (final amount in _amounts) {
        test(
          'kayıtsız bağlam, model "$amount" → grounded:false, usedCells boş',
          () async {
            final posts = <Map<String, dynamic>>[];
            final gw = syntheticAiGateway(result: (_) => amount, posts: posts);
            final brain = BrainService(
              repo: InMemoryBrainRepository(), // kayıt yok
              index: InMemorySemanticIndex(),
              ai: _Ai(),
              gateway: gw,
            );
            const q = 'bu ay ne kadar harcadım?';
            final grant = await gw.prepare(
              AiTextTask.ask,
              q,
              approve: (_) async => true,
            );
            final a = await brain.answerApproved(q, grant);
            // Sahte gateway gerçekten çağrıldı ve yalnız soruyu aldı.
            expect(posts, hasLength(1));
            expect(posts.single['text'], q);
            expect(a.text, amount);
            expect(a.grounded, isFalse);
            expect(a.usedCells, isEmpty);
          },
        );
      }

      test(
        'gateway varken yerel answer() reddeder (sessiz yerel yol yok)',
        () async {
          final gw = syntheticAiGateway(result: (_) => 'x');
          final brain = BrainService(
            repo: InMemoryBrainRepository(),
            index: InMemorySemanticIndex(),
            ai: _Ai(),
            gateway: gw,
          );
          await expectLater(
            brain.answer('q'),
            throwsA(
              isA<AiGatewayException>().having(
                (e) => e.code,
                'code',
                'consent_required',
              ),
            ),
          );
        },
      );
    },
  );

  test(
    'pozitif kontrol: hücre VARKEN model çağrılır ve grounded:true',
    () async {
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      final at = DateTime(2026, 5, 3, 21);
      await repo.upsertCell(
        Cell(
          id: 'c1',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: 'sleep',
          label: 'sleep',
          occurredAt: at,
          recordedAt: at,
          provenance: Provenance.aiInferred,
          data: const {'value': 7.0},
        ),
      );
      await index.put('c1', const [1.0, 0.0]);
      final ai = _Ai(gen: 'Dün 7 saat uyudun');
      final a = await BrainService(
        repo: repo,
        index: index,
        ai: ai,
      ).answer('uyku?');
      expect(ai.embedCalls, 1);
      expect(ai.generateCalls, 1);
      expect(a.grounded, isTrue);
      expect(a.usedCells.map((c) => c.id), ['c1']);
      expect(a.text, 'Dün 7 saat uyudun');
    },
  );

  group('UI: kaynaksız cevap işareti ve tutar uyarısı', () {
    Widget app(
      Locale locale,
      Widget home, {
      List<Override> overrides = const [],
    }) => ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

    for (final locale in const [Locale('tr'), Locale('en')]) {
      final tag = locale.languageCode;
      Future<AppLocalizations> pumpView(
        WidgetTester tester,
        BrainAnswer answer,
      ) async {
        await tester.pumpWidget(
          app(
            locale,
            Scaffold(
              body: SingleChildScrollView(
                child: BrainAnswerView(answer: answer),
              ),
            ),
          ),
        );
        return AppLocalizations.of(
          tester.element(find.byType(BrainAnswerView)),
        )!;
      }

      testWidgets('[$tag] grounded:false + tutar → uyarı var', (tester) async {
        final l10n = await pumpView(
          tester,
          const BrainAnswer(
            text: '4.250 TL harcadın',
            usedCells: [],
            grounded: false,
          ),
        );
        expect(find.text('4.250 TL harcadın'), findsOneWidget);
        expect(find.text(l10n.aiAnswerQuestionOnly), findsOneWidget);
        expect(find.text(l10n.aiAnswerUnsourcedAmountsNote), findsOneWidget);
      });
      testWidgets('[$tag] grounded:false + tutarsız → uyarı yok', (
        tester,
      ) async {
        final l10n = await pumpView(
          tester,
          const BrainAnswer(
            text: '3 bardak su iç',
            usedCells: [],
            grounded: false,
          ),
        );
        expect(find.text(l10n.aiAnswerQuestionOnly), findsOneWidget);
        expect(find.text(l10n.aiAnswerUnsourcedAmountsNote), findsNothing);
      });
      testWidgets('[$tag] grounded:true + tutar → uyarı yok', (tester) async {
        final l10n = await pumpView(
          tester,
          BrainAnswer(
            text: '4.250 TL harcadın',
            usedCells: [
              Cell(
                id: 'c',
                family: CellFamily.measurement,
                domain: LifeDomain.finance,
                kind: 'spend',
                label: 'spend',
                occurredAt: DateTime(2026),
                recordedAt: DateTime(2026),
                provenance: Provenance.userStated,
                data: const {},
              ),
            ],
            grounded: true,
          ),
        );
        expect(find.text(l10n.brainAnswerGroundedCells(1)), findsOneWidget);
        expect(find.text(l10n.aiAnswerUnsourcedAmountsNote), findsNothing);
        expect(find.text(l10n.aiAnswerQuestionOnly), findsNothing);
      });
      testWidgets('[$tag] metin yok → AI kullanılamıyor, uyarı yok', (
        tester,
      ) async {
        final l10n = await pumpView(
          tester,
          const BrainAnswer(text: '', usedCells: [], grounded: false),
        );
        expect(find.text(l10n.brainAnswerNeedsModel), findsOneWidget);
        expect(find.text(l10n.aiAnswerUnsourcedAmountsNote), findsNothing);
      });
    }

    for (final locale in const [Locale('tr'), Locale('en')]) {
      testWidgets(
        '[${locale.languageCode}] tam ekran: tur1 questionOnly, tur2 conversationOnly; ikisinde de uyarı',
        (tester) async {
          tester.view.physicalSize = const Size(1200, 7000);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final posts = <Map<String, dynamic>>[];
          await tester.pumpWidget(
            app(
              locale,
              const BrainInsightsScreen(),
              overrides: [
                aiGatewayClientProvider.overrideWithValue(
                  syntheticAiGateway(
                    result: (_) => _amounts.first,
                    posts: posts,
                    maxHistoryMessages: 8,
                  ),
                ),
                brainRepositoryProvider.overrideWithValue(
                  InMemoryBrainRepository(),
                ),
                semanticIndexProvider.overrideWithValue(
                  InMemorySemanticIndex(),
                ),
                localAiServiceProvider.overrideWithValue(_Ai()),
                premiumServiceProvider.overrideWithValue(const _Premium()),
              ],
            ),
          );
          await settleAiGateway(tester);
          final l10n = AppLocalizations.of(
            tester.element(find.byType(BrainInsightsScreen)),
          )!;
          Future<void> ask(String q) async {
            await tester.enterText(
              find.byKey(const ValueKey('brain-ask-field')),
              q,
            );
            await tester.tap(
              find.widgetWithText(LifeButton, l10n.brainAskButton),
            );
            await settleAiGateway(tester);
            await tester.tap(find.text(l10n.aiShareSend));
            await settleAiGateway(tester);
          }

          await ask('bu ay ne kadar harcadım?');
          expect(posts, hasLength(1));
          expect(find.text(l10n.aiAnswerQuestionOnly), findsOneWidget);
          expect(find.text(l10n.aiAnswerUnsourcedAmountsNote), findsOneWidget);

          await ask('peki geçen ay?');
          expect(posts, hasLength(2));
          expect(posts.last['history'], isNotEmpty);
          expect(find.text(l10n.aiAnswerConversationOnly), findsOneWidget);
          expect(find.text(l10n.aiAnswerQuestionOnly), findsOneWidget);
          expect(
            find.text(l10n.aiAnswerUnsourcedAmountsNote),
            findsNWidgets(2),
          );
          expect(
            find.textContaining(
              l10n.brainAnswerGroundedCells(1).split('1').first,
            ),
            findsNothing,
          );
        },
      );
    }

    testWidgets('textScaler 2.0 + dar ekran: uyarı satırı taşmaz', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: BrainAnswerView(
                answer: BrainAnswer(
                  text: '4.250 TL harcadın',
                  usedCells: [],
                  grounded: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('ai-answer-unsourced-amounts')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull, reason: 'overflow yok');
    });
  });
}
