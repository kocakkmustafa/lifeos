import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/tap_when_ready.dart';

// Only time is controlled: seeding and water SQL use the real implementation.
class _GatedSeeder extends OnboardingV2Seeder {
  _GatedSeeder(AppDatabase db, WaterSink sink)
    : super(RoutineRepository(db), db, waterSink: sink);
  Completer<void>? gate;
  var calls = 0;
  @override
  Future<void> logFirstWater({required int cups}) async {
    calls++;
    await gate?.future;
    await super.logFirstWater(cups: cups);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late ProviderContainer container;
  late GoRouter router;
  late _GatedSeeder seeder;
  final visible = <double>[];
  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_water_ui_');
    await Directory('${fixture.path}/hive').create();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await HiveService.initForTesting(
      '${fixture.path}/hive',
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 5 + 7) % 256)),
    );
    db = AppDatabase.forTesting(
      NativeDatabase(File('${fixture.path}/water.sqlite')),
    );
    visible.clear();
    seeder = _GatedSeeder(db, (ml, _) async => visible.add(ml));
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        onboardingV2SeederProvider.overrideWithValue(seeder),
        subscriptionProductsProvider.overrideWith((ref) async => const []),
      ],
    );
    router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingV2Screen(),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('fixture-home')),
        ),
      ],
    );
  });
  tearDown(() async {
    if (seeder.gate case final gate? when !gate.isCompleted) gate.complete();
    router.dispose();
    container.dispose();
    await db.close();
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  Future<void> settleIO(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tapWhenReady(tester, finder);
    await settleIO(tester);
  }

  Finder cup(AppLocalizations l10n, int cups) => find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.label == '${l10n.water}, ${cups * 250} ml',
  );
  Future<AppLocalizations> reachWater(
    WidgetTester tester,
    String locale,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final l10n = lookupAppLocalizations(Locale(locale));
    await tester.runAsync(
      () => tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    await settleIO(tester);
    await tap(tester, find.textContaining(l10n.onb2Disclaimer));
    await tap(tester, find.widgetWithText(FilledButton, l10n.onb2Start));
    await tap(tester, find.byKey(const ValueKey('onb2-intent-balance')));
    await tap(tester, find.byKey(const ValueKey('onb2-next')));
    await tap(tester, find.widgetWithText(FilledButton, l10n.onb2Ready));
    await tap(tester, cup(l10n, 2));
    return l10n;
  }

  for (final locale in ['en', 'tr']) {
    testWidgets(
      '$locale SQL failure stays on water; explicit retry saves once',
      (tester) async {
        final l10n = await reachWater(tester, locale);
        await tester.runAsync(
          () => db.customStatement('''
        CREATE TRIGGER deny_water BEFORE INSERT ON health_daily_logs
        BEGIN SELECT RAISE(ABORT, 'fixture'); END
      '''),
        );
        await tap(tester, find.byKey(const ValueKey('onb2-next')));
        expect(find.text(l10n.genericError), findsOneWidget);
        expect(cup(l10n, 2).hitTestable(), findsOneWidget);
        expect(find.text(l10n.onb2NotifTitle).hitTestable(), findsNothing);
        expect(visible, isEmpty);
        await tester.runAsync(
          () => db.customStatement('DROP TRIGGER deny_water'),
        );
        await tester.pump(const Duration(seconds: 5));
        await settleIO(tester);
        await tap(tester, find.byKey(const ValueKey('onb2-next')));
        expect(find.text(l10n.onb2NotifTitle).hitTestable(), findsOneWidget);
        final rows = await tester.runAsync(
          () => db.select(db.healthDailyLogs).get(),
        );
        expect(rows!.single.waterMl, 500);
        expect(visible, [500]);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$locale pending input locked; back after success cannot duplicate',
      (tester) async {
        final l10n = await reachWater(tester, locale);
        seeder.gate = Completer<void>();
        final next = find.byKey(const ValueKey('onb2-next')).hitTestable();
        // A callback already captured before rebuild must also be singleflight.
        final oldCallback = tester.widget<FilledButton>(next).onPressed!;
        await tester.runAsync(() async {
          oldCallback();
          oldCallback();
        });
        await settleIO(tester);
        expect(seeder.calls, 1);
        expect(tester.widget<FilledButton>(next).onPressed, isNull);
        expect(
          tester
              .widget<TextButton>(
                find.widgetWithText(TextButton, l10n.onb2DoLater).hitTestable(),
              )
              .onPressed,
          isNull,
        );
        final back = find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == l10n.onboardingBack,
        );
        expect(tester.widget<Semantics>(back).properties.enabled, isFalse);
        expect(
          tester.widget<Semantics>(cup(l10n, 3)).properties.enabled,
          isFalse,
        );
        await tester.runAsync(() async => seeder.gate!.complete());
        await settleIO(tester);
        expect(find.text(l10n.onb2NotifTitle).hitTestable(), findsOneWidget);
        await tap(tester, back);
        expect(find.textContaining(l10n.onb2WaterRecorded), findsOneWidget);
        expect(
          tester.widget<Semantics>(cup(l10n, 2)).properties.selected,
          isTrue,
        );
        expect(
          tester.widget<Semantics>(cup(l10n, 3)).properties.enabled,
          isFalse,
        );
        await tap(tester, find.byKey(const ValueKey('onb2-next')));
        expect(seeder.calls, 1);
        expect(visible, [500]);
        expect(tester.takeException(), isNull);
      },
    );

    for (final wipe in [false, true]) {
      testWidgets(
        '$locale pending ${wipe ? 'wipe' : 'dispose'} cannot advance old UI',
        (tester) async {
          final l10n = await reachWater(tester, locale);
          seeder.gate = Completer<void>();
          await tap(tester, find.byKey(const ValueKey('onb2-next')));
          if (wipe) {
            await tester.runAsync(() => BackupLifecycle.wipe(() async {}));
          } else {
            await tester.pumpWidget(const MaterialApp(home: Text('gone')));
          }
          await tester.runAsync(() async => seeder.gate!.complete());
          await settleIO(tester);
          expect(find.text(l10n.onb2NotifTitle).hitTestable(), findsNothing);
          if (wipe) {
            expect(visible, isEmpty);
            expect(find.text(l10n.genericError), findsNothing);
            final rows = await tester.runAsync(
              () => db.select(db.healthDailyLogs).get(),
            );
            expect(rows, isEmpty);
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
