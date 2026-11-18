import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

Future<GoRouter> _pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(key: ValueKey('chat')),
      ),
      for (final lens in discoverLenses)
        GoRoute(
          path: lens.route,
          builder: (_, _) => Scaffold(key: ValueKey('area:${lens.route}')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  return router;
}

void main() {
  testWidgets('HomeScreen: 5 alan satırı, anahtarlar ayrı; elle girdi yok', (
    tester,
  ) async {
    await _pumpHome(tester);
    for (final lens in discoverLenses) {
      expect(find.byKey(ValueKey('area-row:${lens.route}')), findsOneWidget);
    }
    expect(find.text('Finans'), findsOneWidget);
    expect(find.text('5 ALAN'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('HealthConnectCard alan listesinin üstünde kalır', (
    tester,
  ) async {
    await _pumpHome(tester);
    final card = find.byType(HealthConnectCard);
    expect(card, findsOneWidget);
    final cardY = tester.getTopLeft(card).dy;
    final rowY = tester
        .getTopLeft(find.byKey(const ValueKey('area-row:/life-dashboard')))
        .dy;
    expect(cardY, lessThan(rowY));
  });

  testWidgets('sohbet bağlantı satırı görünür ve /chat\'e gider', (
    tester,
  ) async {
    final router = await _pumpHome(tester);
    String loc() =>
        router.routerDelegate.currentConfiguration.last.matchedLocation;
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('life-chat-link')));
    await tester.pumpAndSettle();
    expect(loc(), '/chat');
  });

  testWidgets('alan satırı rotasına gider', (tester) async {
    final router = await _pumpHome(tester);
    String loc() =>
        router.routerDelegate.currentConfiguration.last.matchedLocation;
    await tester.tap(find.byKey(const ValueKey('area-row:/finance')));
    await tester.pumpAndSettle();
    expect(loc(), '/finance');
    router.pop();
    await tester.pumpAndSettle();
    expect(loc(), '/home');
    await tester.tap(find.byKey(const ValueKey('area-row:/assets')));
    await tester.pumpAndSettle();
    expect(loc(), '/assets');
  });
}
