// LIFE-UI-03 — Bugün / Keşfet / İçgörü ortak sözleşmeleri: elle girdi yok,
// logolu sohbet satırı /chat'e gider, kit bileşenleri.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';

const _vm = TodayViewModel(
  cards: [],
  overallProgress: 0.0,
  dayCompleted: false,
  dateKey: '2026-11-18',
  requiredCount: 0,
  completedCount: 0,
  routineCards: [],
  hasAnyHealth: true,
  hasEducation: false,
  hasFinance: false,
  hasLife: false,
);

void main() {
  setUpAll(() {
    Hive.init(Directory.systemTemp.createTempSync('ui03_').path);
  });

  group('biçimler', () {
    test('yüzde Türkçe, para binlik noktalı, işaretli', () {
      expect(lifePercent(62), '%62');
      expect(lifeMoney(12430), '12.430 ₺');
      expect(lifeMoney(-640, signed: true), '−640 ₺');
      expect(lifeMoney(640, signed: true), '+640 ₺');
      expect(lifeGrouped(1500), '1.500');
    });
  });

  group('Bugün', () {
    Future<GoRouter> pump(
      WidgetTester t, {
      Brightness b = Brightness.light,
    }) async {
      t.view.physicalSize = const Size(402, 874);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const TodayScreen()),
          GoRoute(
            path: '/chat',
            builder: (_, _) => const Scaffold(body: Text('sohbet sayfası')),
          ),
          GoRoute(path: '/search', builder: (_, _) => const Scaffold()),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            authUserProvider.overrideWith((ref) => Stream.value(null)),
            healthPlatformServiceProvider.overrideWithValue(
              HealthPlatformServiceStub(),
            ),
            todayViewModelProvider.overrideWith((ref) => _vm),
          ],
          child: MaterialApp.router(
            theme: buildAppTheme(brightness: b),
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
      return router;
    }

    testWidgets('elle girdi yok: su +250/+500, yazı alanı, hızlı çip kalktı', (
      t,
    ) async {
      await pump(t);
      expect(find.textContaining('+250'), findsNothing);
      expect(find.textContaining('+500'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const ValueKey('today-capture')), findsNothing);
      expect(find.text('GÜNÜN HEDEFLERİ'), findsOneWidget);
      expect(find.byKey(const ValueKey('today-hero-value')), findsOneWidget);
    });

    testWidgets('sohbete bağlantı satırı görünür ve /chat\'e gider', (t) async {
      final router = await pump(t);
      final link = find.byKey(const ValueKey('life-chat-link'));
      await t.ensureVisible(link);
      expect(link, findsOneWidget);
      expect(t.getSize(link).height, greaterThanOrEqualTo(48));
      await t.tap(link);
      await t.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/chat',
      );
    });

    testWidgets('koyu temada da çizilir', (t) async {
      await pump(t, b: Brightness.dark);
      expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });

  group('kit', () {
    testWidgets('sütun grafik: bugünle biter, açıklama ve etiketler', (
      t,
    ) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(
            body: LifeColumnChart(
              values: [6, 7, 5, 8, 7, 9, 7.5],
              labels: ['Per', 'Cum', 'Cmt', 'Paz', 'Pzt', 'Sal', 'Bugün'],
              target: 7,
              semanticLabel: 'Son 7 gün uyku, hedef 7 saat',
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Bugün'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Son 7 gün uyku, hedef 7 saat'),
        findsOneWidget,
      );
      h.dispose();
    });
  });
}
