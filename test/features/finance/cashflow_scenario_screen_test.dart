import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/domain/services/cashflow_scenario_engine.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/screens/cashflow_scenario_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

CurrencyProjection _proj(String c, double load, double inc, double v) =>
    CurrencyProjection(
      currency: c,
      days: const [],
      weeks: const [],
      subscriptionLoad: load,
      recurringIncome: inc,
      variableSpend: v,
    );

CashflowScenarioResult _result(
  int horizon,
  List<CurrencyProjection> cur, {
  List<String> unmapped = const [],
  List<String> skipped = const [],
}) => CashflowScenarioResult(
  scenario: CashflowScenario(
    startDate: DateTime.utc(2026, 11, 14),
    horizonDays: horizon,
    currencies: cur,
    skippedIds: skipped,
  ),
  unmappedIds: unmapped,
);

Future<void> _pump(
  WidgetTester tester, {
  required CashflowScenarioResult r30,
  CashflowScenarioResult? r90,
  String lang = 'en',
  double scale = 1.0,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cashflowScenario30Provider.overrideWith((ref) async => r30),
        cashflowScenario90Provider.overrideWith((ref) async => r90 ?? r30),
      ],
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.dark),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const CashflowScenarioScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bos veri: bos durum + tahmin notu', (tester) async {
    await _pump(tester, r30: _result(30, const []));
    expect(find.byKey(const Key('forecast-empty')), findsOneWidget);
    expect(find.byKey(const Key('forecast-skipped')), findsNothing);
    expect(find.byKey(const Key('forecast-disclaimer')), findsOneWidget);
    expect(find.textContaining('not a certainty'), findsOneWidget);
  });

  testWidgets('tek para birimi: dort satir ve net', (tester) async {
    await _pump(tester, r30: _result(30, [_proj('USD', 100, 1000, 250)]));
    expect(find.byKey(const Key('forecast-block-USD')), findsOneWidget);
    expect(find.text('Subscriptions and bills'), findsOneWidget);
    expect(find.text(r'$100.00'), findsOneWidget);
    expect(find.text(r'$1,000.00'), findsOneWidget);
    expect(find.text(r'$250.00'), findsOneWidget);
    expect(find.text(r'$650.00'), findsOneWidget);
    expect(find.byKey(const Key('forecast-empty')), findsNothing);
  });

  testWidgets('cok para birimi: ayri bloklar, negatif net', (tester) async {
    await _pump(
      tester,
      r30: _result(30, [_proj('EUR', 10, 0, 5), _proj('TRY', 500, 100, 100)]),
    );
    expect(find.byKey(const Key('forecast-block-EUR')), findsOneWidget);
    expect(find.byKey(const Key('forecast-block-TRY')), findsOneWidget);
    expect(find.textContaining('−'), findsNWidgets(2));
  });

  testWidgets('atlanan kayit uyarisi: tekrarsiz sayim', (tester) async {
    await _pump(
      tester,
      r30: _result(
        30,
        [_proj('USD', 1, 0, 0)],
        unmapped: ['a', 'b'],
        skipped: ['b', 'c'],
      ),
    );
    expect(find.byKey(const Key('forecast-skipped')), findsOneWidget);
    expect(find.textContaining('Left out of the estimate: 3'), findsOneWidget);
  });

  testWidgets('30 <-> 90 gecisi', (tester) async {
    await _pump(
      tester,
      r30: _result(30, [_proj('USD', 100, 0, 0)]),
      r90: _result(90, [_proj('USD', 300, 0, 0)]),
    );
    expect(find.text(r'$100.00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('forecast-range-90')));
    await tester.pumpAndSettle();
    expect(find.text(r'$300.00'), findsWidgets);
    expect(find.text(r'$100.00'), findsNothing);
    await tester.tap(find.byKey(const Key('forecast-range-30')));
    await tester.pumpAndSettle();
    expect(find.text(r'$100.00'), findsOneWidget);
  });

  testWidgets('buyuk yazi 2.0: tasma yok (en)', (tester) async {
    await _pump(
      tester,
      scale: 2.0,
      r30: _result(
        30,
        [
          _proj('USD', 12345678.9, 98765432.1, 1234567.8),
          _proj('TRY', 1, 2, 3),
        ],
        unmapped: ['a'],
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tr: dogal metin, buyuk yazi 2.0 tasma yok', (tester) async {
    await _pump(
      tester,
      lang: 'tr',
      scale: 2.0,
      r30: _result(30, [_proj('TRY', 1500, 20000, 3200)], unmapped: ['x']),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Önümüzdeki 30/90 gün'), findsOneWidget);
    expect(find.textContaining('Hesaba katılmayan kayıt: 1'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('kesin değildir'), findsOneWidget);
  });
}
