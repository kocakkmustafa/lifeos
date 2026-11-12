// LIFE-P0-07 usability walkthrough: 5 fake personas.
// Each persona: Bugün -> Keşfet tab (1 tap) -> target area (1 tap) = 2 taps,
// back returns to Keşfet, and no forced dialog / sheet / onboarding appears.
// Target screens are route placeholders; the real router's route table is
// verified separately in test/domain/discover/discover_lens_test.dart.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/features/home/widgets/discover_lenses_section.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _Persona {
  final String name;
  final String targetRoute;
  final String targetTitle;
  const _Persona(this.name, this.targetRoute, this.targetTitle);
}

const _personas = [
  _Persona('P1 yeni kullanici (hic veri yok)', '/life-dashboard', 'Yaşam'),
  _Persona('P2 yalniz finans kullanan', '/finance', 'Finans'),
  _Persona('P3 saglik hic acmayan', '/life-dashboard', 'Yaşam'),
  _Persona('P4 ogrenci', '/education', 'Eğitim & İş'),
  _Persona('P5 varlik sahibi', '/assets', 'Varlıklar'),
];

Future<GoRouter> _pumpApp(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/today',
    routes: [
      GoRoute(
        path: '/today',
        builder: (_, _) => const Scaffold(
          body: Text('Bugun ekrani'),
          bottomNavigationBar: LifeMainTabs(activeId: 'today'),
        ),
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => Scaffold(
          body: ListView(
            children: const [DiscoverLensesSection(), Text('mevcut alanlar')],
          ),
          bottomNavigationBar: const LifeMainTabs(activeId: 'home'),
        ),
      ),
      for (final lens in discoverLenses)
        GoRoute(
          path: lens.route,
          builder: (context, _) => Scaffold(
            key: ValueKey('area:${lens.route}'),
            body: TextButton(
              onPressed: () => context.pop(),
              child: const Text('Geri'),
            ),
          ),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: buildAppTheme(),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void _expectNoForcedFlow(WidgetTester tester) {
  expect(find.byType(AlertDialog), findsNothing);
  expect(find.byType(Dialog), findsNothing);
  expect(find.byType(BottomSheet), findsNothing);
  expect(find.textContaining('izin'), findsNothing);
}

void main() {
  for (final p in _personas) {
    testWidgets('walkthrough ${p.name}: Bugün -> Keşfet -> alan in 2 taps', (
      tester,
    ) async {
      final router = await _pumpApp(tester);
      String path() => _loc(router);
      var taps = 0;

      expect(path(), '/today');
      await tester.tap(find.text('Keşfet')); // tap 1
      taps++;
      await tester.pumpAndSettle();
      expect(path(), '/home');
      expect(find.text('Keşfet lensleri'), findsOneWidget);
      _expectNoForcedFlow(tester);

      await tester.tap(find.text(p.targetTitle)); // tap 2
      taps++;
      await tester.pumpAndSettle();
      expect(path(), p.targetRoute);
      expect(find.byKey(ValueKey('area:${p.targetRoute}')), findsOneWidget);
      _expectNoForcedFlow(tester);
      expect(taps, lessThanOrEqualTo(2));

      // Back returns to Keşfet, still no forced flow.
      await tester.tap(find.text('Geri'));
      await tester.pumpAndSettle();
      expect(path(), '/home');
      expect(find.text('Keşfet lensleri'), findsOneWidget);
      expect(find.text('mevcut alanlar'), findsOneWidget);
      _expectNoForcedFlow(tester);
    });
  }

  testWidgets('P3 health-off persona: Sağlık lens neither asks nor gates', (
    tester,
  ) async {
    final router = await _pumpApp(tester);
    await tester.tap(find.text('Keşfet'));
    await tester.pumpAndSettle();
    // Subtitle talks about signals the user turned on, never requires them.
    expect(find.text('Yalnız açtığın sağlık sinyalleri'), findsOneWidget);
    await tester.tap(find.text('Sağlık'));
    await tester.pumpAndSettle();
    expect(_loc(router), '/health');
    _expectNoForcedFlow(tester);
  });

  testWidgets('all five lenses reachable from Keşfet in one tap each', (
    tester,
  ) async {
    final router = await _pumpApp(tester);
    await tester.tap(find.text('Keşfet'));
    await tester.pumpAndSettle();
    for (final lens in discoverLenses) {
      await tester.tap(find.byKey(ValueKey('discover-lens-${lens.id.name}')));
      await tester.pumpAndSettle();
      expect(_loc(router), lens.route);
      await tester.tap(find.text('Geri'));
      await tester.pumpAndSettle();
    }
  });
}

String _loc(GoRouter r) =>
    r.routerDelegate.currentConfiguration.last.matchedLocation;
