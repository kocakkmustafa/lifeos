import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import '../ui05/finans_a_harness.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';

Future<void> _pumpHub(WidgetTester tester, {required bool enabled}) async {
  await pumpFinansA(
    tester,
    const FinanceScreen(),
    language: 'en',
    overrides: finansAOverrides(forecast: enabled),
  );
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
    expect(find.text('Cash flow'), findsNothing);
    expect(find.text('Category rules'), findsOneWidget);
  });

  testWidgets('bayrak açık: finans ekranında giriş satırı var', (t) async {
    await _pumpHub(t, enabled: true);
    expect(find.text('Cash flow'), findsOneWidget);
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
