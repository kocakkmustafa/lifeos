import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Future<void> _pumpHub(WidgetTester tester, {required bool enabled}) async {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currencySymbolProvider.overrideWith((_) async => r'$'),
        netWorthProvider.overrideWith((_) async => 100.0),
        dueSubscriptionsProvider.overrideWith(
          (_) async => const <SubscriptionView>[],
        ),
        weeklyReflectionProvider.overrideWith(
          (_) async => const WeeklyReflectionData(
            total: 0,
            topCategory: null,
            done: true,
          ),
        ),
        todayTransactionsProvider.overrideWith((_) async => []),
        cashflowForecastEnabledProvider.overrideWithValue(enabled),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FinanceScreen(),
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  final l10n = await AppLocalizations.delegate.load(const Locale('en'));
  await tester.tap(find.text(l10n.financeAddTransactionTemplateChip));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<bool> _rotaHatali(WidgetTester t, GoRouter r, String yol) async {
  await t.pumpWidget(const SizedBox());
  final ctx = t.element(find.byType(SizedBox));
  final m = await r.routeInformationParser
      .parseRouteInformationWithDependencies(
        RouteInformation(uri: Uri.parse(yol)),
        ctx,
      );
  return m.isError;
}

List<String> _ustYollar(GoRouter r) => [
  for (final x in r.configuration.routes)
    if (x is GoRoute) x.path,
];

void main() {
  test('bayrak varsayılanı KAPALI', () {
    expect(kCashflowForecast, isFalse);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(cashflowForecastEnabledProvider), isFalse);
  });

  testWidgets('bayrak kapalı: finans ekranında giriş satırı yok', (t) async {
    await _pumpHub(t, enabled: false);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.financeForecastTitle), findsNothing);
    expect(find.text(l10n.financeHubRulesTitle), findsOneWidget);
  });

  testWidgets('bayrak açık: finans ekranında giriş satırı var', (t) async {
    await _pumpHub(t, enabled: true);
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.financeForecastTitle), findsOneWidget);
  });

  testWidgets('bayrak kapalı: /finance/forecast erişilemez', (t) async {
    final r = buildAppRouter(cashflowForecastEnabled: false);
    addTearDown(r.dispose);
    expect(await _rotaHatali(t, r, '/finance/forecast'), isTrue);
  });

  testWidgets('bayrak açık: /finance/forecast çözülür', (t) async {
    final r = buildAppRouter(cashflowForecastEnabled: true);
    addTearDown(r.dispose);
    expect(await _rotaHatali(t, r, '/finance/forecast'), isFalse);
  });

  testWidgets('varsayılan router = kapalı rota tablosu', (t) async {
    final a = buildAppRouter();
    final b = buildAppRouter(cashflowForecastEnabled: false);
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    expect(_ustYollar(a), _ustYollar(b));
  });
}
