// SEC-LIFE-03 "hayali tutar yok" — GARANTİNİN KAPSAMI (dürüst):
//  * Telefonda model yok (LIFE-093): yerel `answer()` yolu kaldırıldı; tek
//    cevap yolu bulut `answerApproved()`dur.
//  * Bulut `answerApproved()` yolu model metnini FİLTRELEMEZ (ADR-0008: genel
//    sorularda meşru rakam olabilir). Garanti: grounded:false + usedCells boş +
//    "yalnız sorunuza dayanır" etiketi + tutar-benzeri metinde kaynaksız-tutar
//    uyarısı. Tutarın kendisi gizlenmez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/synthetic_ai_gateway.dart';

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

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('ön koşul: örnek tablo >=10 ve hepsi rakam/para içerir', () {
    expect(_amounts.length, greaterThanOrEqualTo(10));
    for (final a in _amounts) {
      expect(_digitOrCurrency.hasMatch(a), isTrue, reason: a);
    }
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
