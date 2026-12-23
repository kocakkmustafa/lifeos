import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/app/shell/dock_sections.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/life_kit.dart';

Widget _app(GoRouter router, {GuestMemoryOffer? offer}) => ProviderScope(
  overrides: [
    if (offer != null)
      guestMemoryOfferProvider.overrideWith((_) async => offer),
  ],
  child: MaterialApp.router(
    routerConfig: router,
    theme: buildAppTheme(),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  ),
);

GoRouter _router(String initial) => GoRouter(
  initialLocation: initial,
  routes: [
    GoRoute(path: '/chat', builder: (_, _) => const Text('CHAT-SAYFASI')),
    ShellRoute(
      builder: (_, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        for (final p in [
          '/today',
          '/home',
          '/health',
          '/insights/cross-domain',
          '/settings',
          '/routines',
        ])
          GoRoute(
            path: p,
            builder: (_, _) => Scaffold(
              body: SafeArea(child: Center(child: Text('EKRAN $p'))),
            ),
          ),
      ],
    ),
  ],
);

String? _selected(WidgetTester t) =>
    t.widget<LifeDock>(find.byType(LifeDock)).selectedId;

void main() {
  test('dok eşlemesi: eski sekmeler ve alt ekranlar doğru bölüme gider', () {
    expect(dockSectionForPath('/today'), 'today');
    expect(dockSectionForPath('/today/lifecenter'), 'today');
    expect(dockSectionForPath('/search'), 'today');
    for (final p in [
      '/home',
      '/health',
      '/finance',
      '/finance/budget',
      '/finance/goals',
      '/finance/portfolio',
      '/finance/subscriptions',
      '/finance/forecast',
      '/finance/quick-entry',
      '/education',
      '/life-dashboard',
      '/assets',
    ]) {
      expect(dockSectionForPath(p), 'home', reason: p);
    }
    for (final p in [
      '/insights/cross-domain',
      '/brain/insights',
      '/weekly',
      '/monthly',
    ]) {
      expect(dockSectionForPath(p), 'insights', reason: p);
    }
    for (final p in [
      '/settings',
      '/settings/finance-rules',
      '/legal/privacy',
      '/categories',
    ]) {
      expect(dockSectionForPath(p), 'me', reason: p);
    }
    expect(dockSectionForPath('/settings/'), 'me');
    expect(dockSectionForPath('/chat'), isNull);
    expect(dockSectionForPath('/routines'), isNull);
    expect(dockSectionForPath('/log/edit'), isNull);
  });

  testWidgets('dok: beş öğe, etkin sekme bölüme göre, geçiş çalışır', (
    tester,
  ) async {
    final router = _router('/health');
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();
    expect(find.byType(LifeDock), findsOneWidget);
    expect(_selected(tester), 'home'); // Sağlık → Keşfet
    for (final l in ['Bugün', 'Keşfet', 'İçgörü', 'Ben']) {
      expect(find.text(l), findsOneWidget);
    }
    await tester.tap(find.text('Ben'));
    await tester.pumpAndSettle();
    expect(find.text('EKRAN /settings'), findsOneWidget);
    expect(_selected(tester), 'me');
    await tester.tap(find.text('İçgörü'));
    await tester.pumpAndSettle();
    expect(_selected(tester), 'insights');
    await tester.tap(find.text('Bugün'));
    await tester.pumpAndSettle();
    expect(_selected(tester), 'today');
  });

  testWidgets('kabuk misafir hafızası sorusunu gösterir', (tester) async {
    ScopeService.setCurrentUserId('a');
    addTearDown(() => ScopeService.setCurrentUserId(null));
    final router = _router('/today');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _app(
        router,
        offer: const GuestMemoryOffer(
          scope: 'a',
          cells: 1,
          facts: 0,
          answered: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('guestMemoryMove')), findsOneWidget);
  });

  testWidgets('dok eşlemesi dışındaki ekranda dok yok', (tester) async {
    final router = _router('/routines');
    addTearDown(router.dispose);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();
    expect(find.byType(LifeDock), findsNothing);
  });

  testWidgets(
    'logo düğmesi sohbeti tam sayfa açar, dok gizlenir, kapanınca döner',
    (tester) async {
      final router = _router('/today');
      addTearDown(router.dispose);
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('LifeOS').first);
      await tester.pumpAndSettle();
      expect(find.text('CHAT-SAYFASI'), findsOneWidget);
      expect(find.byType(LifeDock), findsNothing);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(LifeDock), findsOneWidget);
      expect(_selected(tester), 'today');
    },
  );

  testWidgets('a11y: dok dokunma hedefleri 48 dp ve etiketli; 2x metin', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final router = _router('/today');
    addTearDown(router.dispose);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.takeException(), isNull);
    expect(
      LifeMainTabs.extentOf(tester.element(find.byType(LifeDock))),
      greaterThanOrEqualTo(kLifeDockHeight),
    );
    handle.dispose();
  });
}
