import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/today/widgets/today_domain_panel.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

void main() {
  testWidgets('all five names, context add, return and tab selection persist', (
    tester,
  ) async {
    var journalFocused = false;
    final router = GoRouter(
      initialLocation: '/today',
      routes: [
        GoRoute(
          path: '/today',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: TodayDomainHeader(
                onJournalFocus: () => journalFocused = true,
              ),
            ),
            bottomNavigationBar: const LifeMainTabs(activeId: 'today'),
          ),
        ),
        for (final path in [
          '/today/health/hydration',
          '/finance/quick-entry',
          '/assets/new',
          '/education/pomodoro',
        ])
          GoRoute(
            path: path,
            builder: (context, _) => Scaffold(
              key: ValueKey(path),
              body: TextButton(
                onPressed: () => context.pop(),
                child: const Text('Back'),
              ),
            ),
          ),
        for (final (path, id) in [
          ('/home', 'home'),
          ('/insights/cross-domain', 'insights'),
          ('/settings', 'me'),
        ])
          GoRoute(
            path: path,
            builder: (_, _) => Scaffold(
              body: Text(path),
              bottomNavigationBar: LifeMainTabs(activeId: id),
            ),
          ),
      ],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildAppTheme(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(selectedTodayDomainProvider), LifeDomain.health);
    for (final (label, path) in [
      ('Sağlık', '/today/health/hydration'),
      ('Finans', '/finance/quick-entry'),
      ('Varlıklar', '/assets/new'),
      ('Eğitim', '/education/pomodoro'),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      final selected = container.read(selectedTodayDomainProvider);
      await tester.tap(find.byTooltip('$label kaydı ekle'));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(path)), findsOneWidget);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(container.read(selectedTodayDomainProvider), selected);
    }
    await tester.tap(find.text('Yaşam'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Yaşam kaydı ekle'));
    await tester.pump();
    expect(journalFocused, isTrue);
    for (final (label, path) in [
      ('Alanlar', '/home'),
      ('İçgörü', '/insights/cross-domain'),
      ('Ben', '/settings'),
      ('Bugün', '/today'),
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, path);
    }
    expect(container.read(selectedTodayDomainProvider), LifeDomain.life);
    expect(find.text('Tümü'), findsNothing);
  });

  for (final locale in ['tr', 'en']) {
    testWidgets('full domain labels at 320px / 2x: $locale', (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2),
                disableAnimations: true,
              ),
              child: AuroraSettings(reduceGlass: true, child: child!),
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TodayDomainHeader(onJournalFocus: () {}),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label
          in locale == 'tr'
              ? ['Sağlık', 'Finans', 'Varlıklar', 'Eğitim', 'Yaşam']
              : ['Health', 'Finance', 'Assets', 'Education', 'Life']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('finance panel distinguishes loading, error and no records', (
    tester,
  ) async {
    Future<void> render(Future<List<Never>> Function() read) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            selectedTodayDomainProvider.overrideWith(
              (ref) => LifeDomain.finance,
            ),
            todayTransactionsProvider.overrideWith((ref) => read()),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TodayDomainPanel(
                date: DateTime(2026, 9, 7),
                onJournalFocus: () {},
              ),
            ),
          ),
        ),
      );
    }

    final loading = Completer<List<Never>>();
    await render(() => loading.future);
    await tester.pump();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(TodayDomainPanel)),
    )!;
    expect(find.text(l10n.loading), findsOneWidget);
    expect(find.text('Kayıtlar yüklenemedi'), findsNothing);
    loading.complete([]);
    await tester.pumpAndSettle();
    await render(() async => []);
    await tester.pumpAndSettle();
    expect(find.textContaining('işlem'), findsWidgets);
    await render(() async => throw StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Kayıtlar yüklenemedi'), findsOneWidget);
    expect(find.textContaining('₺'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
