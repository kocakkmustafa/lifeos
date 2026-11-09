import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/features/home/widgets/discover_lenses_section.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

const _titles = {
  '/life-dashboard': 'Yaşam',
  '/finance': 'Finans',
  '/health': 'Sağlık',
  '/education': 'Eğitim & İş',
  '/assets': 'Varlıklar',
};
const _questions = {
  '/life-dashboard': 'Hedefler, rutinler, önemli tarihler',
  '/finance': 'Önümüzdeki 30 gün para nereye gidiyor?',
  '/health': 'Yalnız açtığın sağlık sinyalleri',
  '/education': 'Odak ve öğrenme planın',
  '/assets': 'Garanti, poliçe ve bakım',
};

Future<GoRouter> _pump(WidgetTester tester, {double textScale = 1}) async {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => Scaffold(
          body: ListView(
            children: const [DiscoverLensesSection(), Text('mevcut icerik')],
          ),
        ),
      ),
      for (final lens in discoverLenses)
        GoRoute(
          path: lens.route,
          builder: (context, _) => Scaffold(
            key: ValueKey(lens.route),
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
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('shows 5 lens cards with title and one question each', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Keşfet lensleri'), findsOneWidget);
    for (final lens in discoverLenses) {
      expect(find.text(_titles[lens.route]!), findsOneWidget);
      expect(find.text(_questions[lens.route]!), findsOneWidget);
    }
    // No counts/badges: nothing numeric is rendered by the section.
    expect(
      find.textContaining(RegExp(r'\d+ (kayıt|varlık|adet)')),
      findsNothing,
    );
    expect(find.text('mevcut icerik'), findsOneWidget);
  });

  testWidgets('each card is one button semantics node, >=48dp, and navigates', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final router = await _pump(tester);
    for (final lens in discoverLenses) {
      final label = '${_titles[lens.route]}. ${_questions[lens.route]}';
      final finder = find.bySemanticsLabel(label);
      expect(finder, findsOneWidget, reason: label);
      final node = tester.getSemantics(finder);
      expect(node.flagsCollection.isButton, isTrue, reason: label);
      expect(tester.getSize(finder).height, greaterThanOrEqualTo(48));
      await tester.tap(finder);
      await tester.pumpAndSettle();
      expect(_loc(router), lens.route);
      await tester.tap(find.text('Geri'));
      await tester.pumpAndSettle();
      expect(_loc(router), '/home');
    }
    handle.dispose();
  });

  testWidgets('text scale 2.0: no overflow, card >=48dp and grows with text', (
    tester,
  ) async {
    await _pump(tester);
    final card = find.byKey(const ValueKey('discover-lens-finance'));
    final h1 = tester.getSize(card).height;
    await _pump(tester, textScale: 2.0);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final h2 = tester.getSize(card).height;
    expect(h2, greaterThanOrEqualTo(48));
    expect(h2, greaterThan(h1));
    // Full question text is still laid out (wrapped, not clipped to nothing).
    expect(find.text(_questions['/finance']!), findsOneWidget);
  });
}

String _loc(GoRouter r) =>
    r.routerDelegate.currentConfiguration.last.matchedLocation;
