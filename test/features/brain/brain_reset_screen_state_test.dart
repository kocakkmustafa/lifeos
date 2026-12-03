import 'package:lifeos/features/brain/brain_service.dart';
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/cycle_brain_controller.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_setup_screen.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/features/brain/presentation/mood_checkin.dart';
import 'package:lifeos/features/brain/presentation/z_report_screen.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Entitled extends PremiumService {
  const _Entitled();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

class _Embedder implements BrainEmbedder {
  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async => [1, 0];
}

class _Photo extends PhotoCaptureServiceStub {
  @override
  Future<String?> pickFromGallery() async => '/synthetic-private-photo.jpg';
}

Future<void> _flush(WidgetTester tester) async {
  // SQLite uses real IO; bounded turns, not a wait for an intentional spinner.
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  // Ekran mentör hafızası için tercih okur; kanal yoksa hata test
  // bittikten sonra raporlanıp testi düşürebiliyordu.
  setUp(() => SharedPreferences.setMockInitialValues({}));
  TestWidgetsFlutterBinding.ensureInitialized();
  late BrainDatabase db;
  late ProviderContainer container;
  late CycleProfile initial;
  late Completer<void> moodRelease;
  var holdMood = false;

  setUp(() async {
    db = BrainDatabase(NativeDatabase.memory());
    moodRelease = Completer<void>();
    holdMood = false;
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(db),
        moodTodayProvider.overrideWith((ref) async {
          final controller = ref.watch(moodBrainControllerProvider);
          if (holdMood) await moodRelease.future;
          return controller.entryFor(DateTime.now());
        }),
        moodHistoryProvider.overrideWith((ref) async {
          final controller = ref.watch(moodBrainControllerProvider);
          if (holdMood) await moodRelease.future;
          return controller.history();
        }),
        brainEmbedderProvider.overrideWithValue(_Embedder()),
        // Explicit fixture: this suite tests reset lifetimes with a fake embedder
        // and no gateway. Production uses the separately consented gateway; its
        // lifetimes are covered in ai_gateway_test, not routed through here.
        brainServiceProvider.overrideWith(
          (ref) => BrainService(
            repo: ref.watch(brainRepositoryProvider),
            index: ref.watch(semanticIndexProvider),
            embedder: ref.watch(brainEmbedderProvider),
            checkCurrent: ref.watch(brainSessionProvider).checkCurrent,
          ),
        ),
        premiumServiceProvider.overrideWithValue(const _Entitled()),
        // This file tests the AI journey itself, so the provider is live
        // (entry gating by availability is covered in ai_availability_test).
        aiAvailableProvider.overrideWith((ref) async => true),
        photoCaptureServiceProvider.overrideWithValue(_Photo()),
      ],
    );
    await container
        .read(moodBrainControllerProvider)
        .submit(
          MoodEntry(
            mood: 4,
            energy: 3,
            date: DateTime.now(),
            note: 'synthetic-private-diary',
            gratitude: 'synthetic-private-gratitude',
          ),
        );
    initial = CycleProfile(
      cycleLength: 35,
      lastPeriodStart: DateTime.now().subtract(const Duration(days: 17)),
      regularity: 'düzensiz',
      status: 'gebelik',
    );
    await container.read(cycleBrainControllerProvider).submit(initial);
    await container.read(moodTodayProvider.future);
    await container.read(moodHistoryProvider.future);
  });
  tearDown(() async {
    if (!moodRelease.isCompleted) moodRelease.complete();
    container.dispose();
    await db.close();
  });

  testWidgets(
    'slow post-reset mood refresh cannot rehydrate previous AsyncValue',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 5000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => container.read(moodTodayProvider.future));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            theme: buildAppTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 0.7,
              child: child!,
            ),
            home: const MoodTrackerScreen(),
          ),
        ),
      );
      await _flush(tester);
      expect(find.text('synthetic-private-diary'), findsWidgets);
      holdMood = true;
      await tester.runAsync(
        () => container.read(brainSessionProvider.notifier).erase(),
      );
      await _flush(tester);
      expect(find.textContaining('synthetic-private'), findsNothing);
      moodRelease.complete();
      await _flush(tester);
      expect(find.textContaining('synthetic-private'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in ['en', 'tr']) {
    for (final target in [
      'mood',
      'checkin',
      'cycle',
      'cycle-sheet',
      'cycle-date',
      'z-report',
      'photo',
      'setup',
    ]) {
      testWidgets('$locale reset clears live $target state without reopening app', (
        tester,
      ) async {
        // Ahem-friendly state regression surface, not a native/a11y acceptance.
        tester.view.physicalSize = const Size(1000, 5000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        if (target == 'checkin') {
          await tester.runAsync(
            () => container.read(brainSessionProvider.notifier).erase(),
          );
        }
        final Widget screen = switch (target) {
          'mood' => const MoodTrackerScreen(),
          'checkin' => const Scaffold(body: MoodCheckInCard()),
          'cycle' => Scaffold(body: CycleSetupForm(initial: initial)),
          'cycle-date' => Scaffold(body: CycleSetupForm(initial: initial)),
          'cycle-sheet' => const Scaffold(body: CycleSection()),
          'setup' => const BrainSetupScreen(),
          _ => const ZReportScreen(),
        };
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: Locale(locale),
              theme: buildAppTheme(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery.withClampedTextScaling(
                maxScaleFactor: 0.7,
                child: child!,
              ),
              home: screen,
            ),
          ),
        );
        await _flush(tester);
        final l10n = AppLocalizations.of(
          tester.element(find.byWidget(screen)),
        )!;
        expect(l10n.localeName, locale);
        if (target == 'cycle-sheet') {
          await tester.tap(find.text(l10n.brainCycleEdit));
          await _flush(tester);
          expect(find.byType(CycleSetupForm), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(CycleSetupForm),
              matching: find.text(l10n.brainCycleStepperDays(35)),
            ),
            findsOneWidget,
          );
        } else if (target == 'cycle-date') {
          await tester.tap(find.text(l10n.brainCycleChange));
          await _flush(tester);
          expect(find.byType(DatePickerDialog), findsOneWidget);
        } else if (target == 'checkin') {
          for (final label in [
            '4 ${l10n.brainMoodScaleGood}',
            '4 ${l10n.brainEnergyScaleHigh}',
          ]) {
            await tester.tap(
              find.byWidgetPredicate(
                (w) => w is Semantics && w.properties.label == label,
              ),
            );
            await tester.pump();
          }
          expect(
            tester
                .widget<LifeButton>(
                  find.widgetWithText(LifeButton, l10n.brainMoodSave),
                )
                .onPressed,
            isNotNull,
          );
        } else if (target == 'mood') {
          expect(find.text('synthetic-private-diary'), findsWidgets);
          expect(find.text('synthetic-private-gratitude'), findsWidgets);
        } else if (target == 'cycle') {
          expect(find.text(l10n.brainCycleStepperDays(35)), findsOneWidget);
          expect(
            find.text(
              '${initial.lastPeriodStart.day.toString().padLeft(2, '0')}.${initial.lastPeriodStart.month.toString().padLeft(2, '0')}.${initial.lastPeriodStart.year}',
            ),
            findsOneWidget,
          );
        } else if (target == 'photo') {
          // LIFE-093: photos are never analysed (no on-device model); the
          // picked photo and the "not analysed" notice are live screen state.
          await tester.tap(
            find.widgetWithText(LifeButton, l10n.brainZReportPickGallery),
          );
          await _flush(tester);
          await tester.tap(
            find.widgetWithText(LifeButton, l10n.brainZReportTitle),
          );
          await _flush(tester);
          expect(find.text(l10n.brainZReportPhotosNotAnalyzed), findsOneWidget);
        } else {
          await tester.enterText(
            find.byType(TextField).first,
            'synthetic-private-draft',
          );
        }
        await tester.runAsync(
          () => container.read(brainSessionProvider.notifier).erase(),
        );
        await _flush(tester);
        expect(find.textContaining('synthetic-private'), findsNothing);
        if (target == 'cycle-sheet') {
          expect(find.byType(CycleSetupForm), findsNothing);
          expect(find.text(l10n.brainCycleStepperDays(35)), findsNothing);
        }
        if (target == 'cycle-date') {
          expect(find.byType(DatePickerDialog), findsNothing);
        }
        if (target == 'photo') {
          expect(find.text(l10n.brainZReportPhotosNotAnalyzed), findsNothing);
        }
        for (final field in tester.widgetList<TextField>(
          find.byType(TextField),
        )) {
          expect(
            field.controller?.text ?? '',
            isNot(contains('synthetic-private')),
          );
        }
        expect(
          await tester.runAsync(
            () => container.read(brainRepositoryProvider).cellCount(),
          ),
          0,
        );
        if (target == 'checkin') {
          expect(
            tester
                .widget<LifeButton>(
                  find.widgetWithText(LifeButton, l10n.brainMoodSave),
                )
                .onPressed,
            isNull,
          );
        }
        if (target == 'cycle') {
          expect(find.text(l10n.brainCycleStepperDays(28)), findsOneWidget);
          expect(find.text(l10n.brainCycleStepperDays(35)), findsNothing);
          // Still-open form is usable but cannot resave its erased profile.
          await tester.tap(
            find.widgetWithText(LifeButton, l10n.brainCycleSave),
          );
          await _flush(tester);
          final saved = await tester.runAsync(
            () => container.read(cycleBrainControllerProvider).profile(),
          );
          expect(saved?.cycleLength, 28);
          expect(saved?.status, isNull);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
