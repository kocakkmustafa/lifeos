// LIFE-UI-04 — Sağlık ana ekranı ve ayrıntıları: kahraman + alan satırları,
// elle girdi yok, sohbet satırı /chat'e gider, tıbbi tavsiye notu, yazı >= 12.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/health/health_screen.dart';
import 'package:lifeos/features/health/presentation/screens/pss10_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/chronic_care_screen.dart';
import 'package:lifeos/features/health/screens/medication_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

const _routes = [
  '/health/workout',
  '/health/nutrition',
  '/today/health/hydration',
  '/today/health/sleep',
  '/health/medications',
  '/health/biology',
  '/health/bloodwork',
  '/health/body-measurements',
  '/health/stress-analytics',
  '/health/chronic',
  '/health/timeline',
  '/health/analytics',
];

Future<GoRouter> _pump(
  WidgetTester t,
  Widget screen, {
  Brightness b = Brightness.light,
  double scale = 1,
}) async {
  t.view.physicalSize = const Size(402, 874);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(body: Text('sohbet sayfası')),
      ),
      for (final r in _routes)
        GoRoute(
          path: r,
          builder: (_, _) => Scaffold(body: Text('rota $r')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        uhiV2Provider.overrideWith((ref) => Future.error('veri yok')),
      ],
      child: MaterialApp.router(
        theme: buildAppTheme(brightness: b),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        routerConfig: router,
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
  return router;
}

void main() {
  group('Sağlık ana', () {
    testWidgets('kahraman ve on iki alan satırı, hepsi >= 56 dp', (t) async {
      await _pump(t, const HealthScreen(analysis: true));
      expect(find.text('HAZIRLIK SKORU · BUGÜN'), findsOneWidget);
      for (final r in _routes) {
        final row = find.byKey(ValueKey('health-row:$r'));
        await t.ensureVisible(row);
        expect(row, findsOneWidget, reason: r);
        expect(t.getSize(row).height, greaterThanOrEqualTo(56), reason: r);
      }
    });

    testWidgets('elle girdi yok: pill, form, ölçüm ve stres girdisi kalktı', (
      t,
    ) async {
      await _pump(t, const HealthScreen());
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(Slider), findsNothing);
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.text('Rutin / kayıt ekle'), findsNothing);
    });

    // LIFE-148: iki öksüz rota (R14) Sağlık ekranından açılır.
    for (final r in const ['/today/health/hydration', '/health/analytics']) {
      testWidgets('$r satırı kendi rotasına gider', (t) async {
        final router = await _pump(t, const HealthScreen(analysis: true));
        final row = find.byKey(ValueKey('health-row:$r'));
        await t.ensureVisible(row);
        await t.pumpAndSettle();
        await t.tap(row);
        await t.pumpAndSettle();
        expect(
          router.routerDelegate.currentConfiguration.last.matchedLocation,
          r,
        );
      });
    }

    testWidgets('alan satırı rotaya gider', (t) async {
      final router = await _pump(t, const HealthScreen());
      final row = find.byKey(const ValueKey('health-row:/health/biology'));
      await t.ensureVisible(row);
      await t.tap(row);
      await t.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/health/biology',
      );
    });

    testWidgets('sohbet satırı /chat\'e gider, tıbbi tavsiye notu var', (
      t,
    ) async {
      final router = await _pump(t, const HealthScreen());
      final link = find.byKey(const ValueKey('life-chat-link'));
      await t.scrollUntilVisible(link, 200);
      expect(link, findsOneWidget);
      expect(t.getSize(link).height, greaterThanOrEqualTo(48));
      await t.scrollUntilVisible(
        find.text('Bu bir tıbbi tavsiye değildir.'),
        100,
      );
      await t.ensureVisible(link);
      await t.pumpAndSettle();
      await t.tap(link);
      await t.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/chat',
      );
    });

    testWidgets('koyu temada 2x metinde taşma yok, yazı >= 12', (t) async {
      await _pump(t, const HealthScreen(), b: Brightness.dark, scale: 2);
      expect(t.takeException(), isNull);
      for (final w in t.widgetList<Text>(find.byType(Text))) {
        final size = w.style?.fontSize;
        if (size != null) expect(size, greaterThanOrEqualTo(12));
      }
    });
  });

  group('Ayrıntı ekranları', () {
    testWidgets('Kronik takip: sohbet satırı var, form yok', (t) async {
      await _pump(t, const ChronicCareScreen());
      expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Bu bir tıbbi tavsiye değildir.'), findsOneWidget);
    });

    testWidgets('İlaç: işaret kutusu yok, sohbet satırı var', (t) async {
      await _pump(t, const MedicationDetailScreen());
      expect(find.byType(Checkbox), findsNothing);
      expect(find.text('Sohbette sor'), findsOneWidget);
    });

    testWidgets('PSS-10: anket yok, sohbette yanıtla ve güvenlik notu var', (
      t,
    ) async {
      await _pump(t, const PSS10Screen());
      expect(find.byType(Radio), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      await t.scrollUntilVisible(find.text('Sohbette sor'), 300);
      expect(find.text('Sohbette sor'), findsOneWidget);
      expect(find.textContaining('güvende değil'), findsOneWidget);
    });
  });
}
