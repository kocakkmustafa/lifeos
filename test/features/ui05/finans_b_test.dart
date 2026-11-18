// LIFE-UI-05 Finans-B: Finans kaydı geçidi, Kategori kuralları, Nakit akışı.
// Dürüstlük: "Sohbette ekle" yalnız gider/gelir geçidinde; kural ve tahmin
// ekranlarında "Sohbette sor" ya da hiç sohbet bağlantısı yok; form yok;
// 2x yazıda taşma yok; en küçük yazı 12; dokunma hedefi >= 48.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/features/finance/domain/services/cashflow_scenario_engine.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/screens/cashflow_scenario_screen.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/features/finance/screens/finance_rules_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _Rules extends FinanceRulesService {
  _Rules(this.rules);
  final List<FinanceRule> rules;

  @override
  List<FinanceRule> all({bool includeDisabled = true}) => rules;
}

FinanceRule _rule(String id, {bool enabled = true, int priority = 100}) =>
    FinanceRule(
      id: id,
      name: 'Rule $id',
      field: FinanceRuleField.description,
      op: FinanceRuleOp.contains,
      value: 'market',
      targetCategory: 'Market',
      priority: priority,
      enabled: enabled,
      createdAt: '2026-11-18T00:00:00Z',
    );

CurrencyProjection _proj({
  String currency = 'TRY',
  double load = 4200,
  double income = 20000,
  double variable = 3100,
  List<double> weekOut = const [],
}) => CurrencyProjection(
  currency: currency,
  days: const [],
  weeks: [
    for (var i = 0; i < weekOut.length; i++)
      ProjectedWeek(
        startDate: DateTime.utc(2026, 11, 18).add(Duration(days: 7 * i)),
        days: 7,
        recurringOut: weekOut[i],
        recurringIn: 0,
        variableOut: 0,
      ),
  ],
  subscriptionLoad: load,
  recurringIncome: income,
  variableSpend: variable,
);

CashflowScenarioResult _result(List<CurrencyProjection> cur) =>
    CashflowScenarioResult(
      scenario: CashflowScenario(
        startDate: DateTime.utc(2026, 11, 18),
        horizonDays: 30,
        currencies: cur,
        skippedIds: const [],
      ),
      unmappedIds: const [],
    );

Future<List<String>> _pump(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
  String lang = 'tr',
  double scale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = const Size(390, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final pushed = <String>[];
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      GoRoute(
        path: '/chat',
        builder: (_, _) {
          pushed.add('/chat');
          return const Scaffold(body: Text('chat-page'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return pushed;
}

void _expectMinFont(WidgetTester tester) {
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final size = p.text.style?.fontSize;
    if (size != null && p.text.toPlainText().trim().isNotEmpty) {
      expect(size, greaterThanOrEqualTo(12), reason: p.text.toPlainText());
    }
  }
}

void _expectNoFormOrOverpromise(WidgetTester tester) {
  expect(find.byType(TextField), findsNothing);
  expect(find.byType(TextFormField), findsNothing);
  expect(find.byType(Form), findsNothing);
  expect(find.textContaining('Sohbette değiştir'), findsNothing);
  expect(find.textContaining('Sohbette kur'), findsNothing);
  expect(find.textContaining('Sohbette düzelt'), findsNothing);
  expect(find.textContaining('yakında'), findsNothing);
}

final _pendingEmpty = manualFinancePendingProvider.overrideWith(
  (ref) async => const <ManualFinanceIntent>[],
);

void main() {
  group('Finans kaydı geçidi', () {
    for (final lang in ['tr', 'en']) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$lang x$scale: form yok, yalnız sohbette ekle', (
          tester,
        ) async {
          final pushed = await _pump(
            tester,
            const FinanceQuickEntryScreen(),
            overrides: [_pendingEmpty],
            lang: lang,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          _expectNoFormOrOverpromise(tester);
          expect(
            find.text(lang == 'tr' ? 'Sohbette ekle' : 'Add in chat'),
            findsOneWidget,
          );
          expect(find.textContaining('Sohbette sor'), findsNothing);
          // Eski tuş takımı / kategori ızgarası yok.
          expect(find.byType(GridView), findsNothing);
          expect(find.text('İşlemi kaydet'), findsNothing);
          _expectMinFont(tester);
          final link = find.byKey(const ValueKey('life-chat-link'));
          expect(
            tester.getSize(link).height,
            greaterThanOrEqualTo(48),
            reason: 'dokunma hedefi',
          );
          await tester.tap(link);
          await tester.pumpAndSettle();
          expect(pushed, ['/chat']);
        });
      }
    }

    testWidgets('koyu tema, 2x: taşma yok', (tester) async {
      await _pump(
        tester,
        const FinanceQuickEntryScreen(),
        overrides: [_pendingEmpty],
        scale: 2,
        brightness: Brightness.dark,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Kategori kuralları', () {
    testWidgets('kural var: sohbette SOR, ekle/kur yok; anahtar var', (
      tester,
    ) async {
      final pushed = await _pump(
        tester,
        const FinanceRulesScreen(),
        overrides: [
          financeRulesServiceProvider.overrideWithValue(
            _Rules([_rule('a'), _rule('b', enabled: false, priority: 2)]),
          ),
        ],
      );
      expect(tester.takeException(), isNull);
      _expectNoFormOrOverpromise(tester);
      expect(find.text('Sohbette sor'), findsOneWidget);
      expect(find.textContaining('Sohbette ekle'), findsNothing);
      // Uydurma doğruluk oranı kalktı.
      expect(find.textContaining('%94'), findsNothing);
      expect(find.text('2 kuralın 1 tanesi etkin'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
      expect(find.text('Etkin'), findsOneWidget);
      expect(find.text('Kapalı'), findsOneWidget);
      _expectMinFont(tester);
      for (final s in tester.widgetList<Switch>(find.byType(Switch))) {
        expect(s.onChanged, isNotNull);
      }
      await tester.tap(find.byKey(const ValueKey('life-chat-link')));
      await tester.pumpAndSettle();
      expect(pushed, ['/chat']);
    });

    testWidgets('boş durum nötr: Henüz kural yok.', (tester) async {
      await _pump(
        tester,
        const FinanceRulesScreen(),
        overrides: [
          financeRulesServiceProvider.overrideWithValue(_Rules(const [])),
        ],
      );
      expect(find.text('Henüz kural yok.'), findsOneWidget);
      expect(find.text('Sohbette sor'), findsOneWidget);
      expect(find.textContaining('Yeni kural'), findsNothing);
      _expectNoFormOrOverpromise(tester);
    });

    for (final lang in ['tr', 'en']) {
      testWidgets('$lang 2x koyu: taşma yok', (tester) async {
        await _pump(
          tester,
          const FinanceRulesScreen(),
          overrides: [
            financeRulesServiceProvider.overrideWithValue(
              _Rules([_rule('a'), _rule('b', enabled: false)]),
            ),
          ],
          lang: lang,
          scale: 2,
          brightness: Brightness.dark,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Nakit akışı', () {
    List<Override> data(CurrencyProjection p) => [
      cashflowScenario30Provider.overrideWith((ref) async => _result([p])),
      cashflowScenario90Provider.overrideWith((ref) async => _result([p])),
    ];

    testWidgets('sohbet bağlantısı yok; güven metinleri; TRY biçimi', (
      tester,
    ) async {
      await _pump(
        tester,
        const CashflowScenarioScreen(),
        overrides: data(_proj(weekOut: [1000, 3200, 1400, 900])),
      );
      expect(tester.takeException(), isNull);
      _expectNoFormOrOverpromise(tester);
      expect(find.byKey(const ValueKey('life-chat-link')), findsNothing);
      expect(find.textContaining('Sohbette'), findsNothing);
      expect(find.textContaining('kesin değildir'), findsOneWidget);
      expect(find.text('Yatırım tavsiyesi değildir.'), findsOneWidget);
      expect(find.text('+12.700 ₺'), findsOneWidget);
      expect(find.text('4.200 ₺'), findsOneWidget);
      expect(find.text('DENEME'), findsOneWidget);
      // Haftalık çıkış grafiği + veriden türeyen içgörü.
      expect(find.text('Haftalık çıkış'), findsOneWidget);
      expect(find.textContaining('en çok 2. haftada'), findsOneWidget);
      _expectMinFont(tester);
    });

    testWidgets('negatif net eksi işaretli', (tester) async {
      await _pump(
        tester,
        const CashflowScenarioScreen(),
        overrides: data(_proj(load: 9000, income: 1000, variable: 500)),
      );
      expect(find.text('−8.500 ₺'), findsOneWidget);
    });

    for (final lang in ['tr', 'en']) {
      testWidgets('$lang 2x koyu: taşma yok', (tester) async {
        await _pump(
          tester,
          const CashflowScenarioScreen(),
          overrides: data(
            _proj(
              load: 12345678,
              income: 98765432,
              variable: 1234567,
              weekOut: [1, 2, 3, 4, 5],
            ),
          ),
          lang: lang,
          scale: 2,
          brightness: Brightness.dark,
        );
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
