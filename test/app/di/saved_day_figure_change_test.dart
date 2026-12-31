// L2-080 — the food numbers the AI journal saved are listed on the nutrition
// screen, corrected, deleted and brought back; a night or water of the same
// journal keeps no second copy behind when its entry is changed. Over the
// REAL start of the write gate and the production journal writer.
// Invented values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';
import 'package:lifeos/features/brain/story_day_cells.dart'
    show kAiChatEntrySource;
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/journal_food_provider.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_day_figure_change.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/ai_answer_confirmed.dart';
import '../../helpers/health_value_gate_fake.dart';
import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final key = today.toIso8601String().substring(0, 10);
  late ProviderContainer c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await h.setUp();
    RecordErasureHook.locker = recordEraseLocker;
    c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    await c.read(dailyEntryRepositoryProvider).ensureBoxOpen();
  });
  tearDown(() async {
    c.dispose();
    RecordErasureHook.locker = null;
    await h.tearDown();
  });

  Future<void> tell(Map<String, Object?> d, {String? on}) async {
    final date = on ?? key;
    final n = await c
        .read(aiEntryApplyServiceProvider)
        .applyConfirmed(
          AiParseResult(
            confidence: 1,
            actions: [
              AiAction(
                type: 'health_log',
                date: date,
                data: {'type': 'health_log', 'date': date, ...d},
              ),
            ],
          ),
        );
    expect(n, 1);
  }

  const meal = {
    'calories': 600,
    'protein_g': 30,
    'carbs_g': 50,
    'fats_g': 20,
    'water_ml': 500,
    'sleep_hours': 7.5,
  };

  Future<HealthDailyLogData> row([String? date]) => (h.db.selectOwn(
    h.db.healthDailyLogs,
  )..where((t) => t.date.equals(date ?? key))).getSingle();

  Future<List<DayFigure>> figures() async {
    // Held while it is read: nobody else listens here.
    final held = c.listen(journalFoodProvider, (_, _) {});
    c.invalidate(journalFoodProvider);
    try {
      return await c.read(journalFoodProvider.future);
    } finally {
      held.close();
    }
  }

  Future<List<(String, num)>> shown() async => [
    for (final f in await figures()) (f.figure.name, f.value),
  ];

  Future<DayFigure> of(HealthDayFigure f) async =>
      (await figures()).firstWhere((x) => x.figure == f);

  SavedDayFigureChange change() => c.read(savedDayFigureChangeProvider);

  DailyEntry entry(String type) => c
      .read(dailyEntryRepositoryProvider)
      .listEntriesByDate(today)
      .singleWhere((e) => e.trackerType == type);

  Future<Map<DateTime, double>> nights() async {
    final held = c.listen(aiSleepMinutesProvider, (_, _) {});
    c.invalidate(aiSleepMinutesProvider);
    try {
      return await c.read(aiSleepMinutesProvider.future);
    } finally {
      held.close();
    }
  }

  for (final user in [null, 'user-a']) {
    group(user == null ? 'guest' : 'account', () {
      setUp(() => ScopeService.setCurrentUserId(user));

      test('every number is listed; one is corrected, the rest of the day '
          'stays, and it is taken back', () async {
        await tell(meal);
        expect(await shown(), [
          ('calories', 600),
          ('protein', 30),
          ('carbs', 50),
          ('fat', 20),
        ]);
        final before = await row();
        for (final (figure, value) in [
          (HealthDayFigure.calories, 450),
          (HealthDayFigure.protein, 25),
          (HealthDayFigure.carbs, 45),
          (HealthDayFigure.fat, 15),
        ]) {
          final r = await change().correct(await of(figure), value.toDouble());
          expect(r.change, RecordChange.done);
          expect(figure.of(await row()), value);
          expect(await r.undo!(), RecordChange.done);
          expect(await row(), before);
        }
      });

      test('one is deleted: it alone goes, and comes back', () async {
        await tell(meal);
        final before = await row();
        final r = await change().delete(await of(HealthDayFigure.protein));
        expect(r.change, RecordChange.done);
        expect(await shown(), [('calories', 600), ('carbs', 50), ('fat', 20)]);
        final now = await row();
        expect(
          (now.waterMl, now.sleepHours, now.caloriesConsumed),
          (500, 7.5, 600),
        );
        expect(await r.undo!(), RecordChange.done);
        expect(await row(), before);
      });

      test('a night deleted from its list leaves no copy that fills the '
          'sleep screen; the undo brings both back', () async {
        await tell(meal);
        expect(await nights(), {today: 450});
        final e = entry(TrackerTypes.sleepTstMin);
        final r = await c.read(savedDayEntryChangeProvider).delete(e);
        expect(r.change, RecordChange.done);
        expect(await nights(), isEmpty);
        expect((await row()).caloriesConsumed, 600);
        expect(await r.undo!(), RecordChange.done);
        expect(entry(TrackerTypes.sleepTstMin).value, 450);
        expect((await row()).sleepHours, 7.5);
      });

      test('night and water corrected: the copy follows, and comes back '
          'with the undo', () async {
        await tell(meal);
        final sleep = await c
            .read(savedDayEntryChangeProvider)
            .correct(entry(TrackerTypes.sleepTstMin), 360);
        final water = await c
            .read(savedDayEntryChangeProvider)
            .correct(entry(TrackerTypes.hydrationMl), 300);
        expect(
          (sleep.change, water.change),
          (RecordChange.done, RecordChange.done),
        );
        expect((await row()).sleepHours, 6);
        expect((await row()).waterMl, 300);
        expect(await water.undo!(), RecordChange.done);
        expect((await row()).waterMl, 500);
      });
    });
  }

  test('water told twice: only the copy of the deleted entry goes', () async {
    await tell({'water_ml': 500});
    await tell({'water_ml': 200});
    // The row holds the last sentence, the list both.
    expect((await row()).waterMl, 200);
    final first = c
        .read(dailyEntryRepositoryProvider)
        .listEntriesByDate(today)
        .singleWhere((e) => e.value == 500);
    expect(
      (await c.read(savedDayEntryChangeProvider).delete(first)).change,
      RecordChange.done,
    );
    expect((await row()).waterMl, 200);
  });

  test('the newest water deleted: the day keeps the one that stays, and the '
      'undo brings the copy back', () async {
    await tell({'water_ml': 500});
    await tell({'water_ml': 200});
    final r = await c
        .read(savedDayEntryChangeProvider)
        .delete(
          c
              .read(dailyEntryRepositoryProvider)
              .listEntriesByDate(today)
              .singleWhere((e) => e.value == 200),
        );
    expect(r.change, RecordChange.done);
    expect((await row()).waterMl, 500);
    expect(await r.undo!(), RecordChange.done);
    expect((await row()).waterMl, 200);
  });

  for (final byHand in [800.0, 500.0, 300.0]) {
    test('water of the journal deleted beside $byHand ml entered by hand: the '
        'week loses what was deleted and gains nothing', () async {
      Future<num> week() async => WeeklySummaryCalculator.computeMetrics(
        healthLogs: await h.db.selectOwn(h.db.healthDailyLogs).get(),
        studyLogs: const [],
        routineLogs: const [],
        dailyEntries: const [],
      )['health_water_sum']!;
      await tell({'water_ml': 500});
      await c
          .read(healthEntriesProvider(today).notifier)
          .addEntry(
            DailyEntry(
              date: today,
              trackerType: TrackerTypes.hydrationMl,
              value: byHand,
              unit: 'ml',
            ),
          );
      expect(await week(), 500);
      final told = c
          .read(dailyEntryRepositoryProvider)
          .listEntriesByDate(today)
          .singleWhere((e) => e.source == kAiChatEntrySource);
      final r = await c.read(savedDayEntryChangeProvider).delete(told);
      expect(r.change, RecordChange.done);
      expect(await week(), 0);
      expect(await r.undo!(), RecordChange.done);
      expect(await week(), 500);
    });
  }

  test('the first water of a new person is in the row too: it stands again '
      'when a later one of the journal goes, and an entry by hand of the same '
      'number never moves it', () async {
    await c.read(onboardingV2SeederProvider).logFirstWater(cups: 2);
    final first = entry(TrackerTypes.hydrationMl);
    expect(first.source, 'onboarding_v2');
    final change = c.read(savedDayEntryChangeProvider);
    List<DailyEntry> all() =>
        c.read(dailyEntryRepositoryProvider).listEntriesByDate(today);
    await tell({'water_ml': 200});
    expect((await row()).waterMl, 200);
    await change.delete(all().singleWhere((e) => e.value == 200));
    expect((await row()).waterMl, 500);

    await c
        .read(healthEntriesProvider(today).notifier)
        .addEntry(
          DailyEntry(
            date: today,
            trackerType: TrackerTypes.hydrationMl,
            value: 500,
            unit: 'ml',
          ),
        );
    final byHand = all().singleWhere((e) => e.id != first.id);
    final r = await change.correct(byHand, 300);
    expect(r.change, RecordChange.done);
    expect((await row()).waterMl, 500);
    expect(await r.undo!(), RecordChange.done);
    await change.delete(byHand);
    expect((await row()).waterMl, 500);
    await change.delete(first);
    expect((await row()).waterMl, 0);
  });

  test('an entry by hand of the number the row holds from a sentence that is '
      'gone does not move the row', () async {
    await c
        .read(healthEntriesProvider(today).notifier)
        .addEntry(
          DailyEntry(
            date: today,
            trackerType: TrackerTypes.hydrationMl,
            value: 500,
            unit: 'ml',
          ),
        );
    final byHand = entry(TrackerTypes.hydrationMl);
    await tell({'calories': 600});
    await (h.db.update(
      h.db.healthDailyLogs,
    )).write(const HealthDailyLogsCompanion(waterMl: Value(500)));
    await c.read(savedDayEntryChangeProvider).correct(byHand, 300);
    expect((await row()).waterMl, 500);
  });

  test('two entries of one number: the copy stays for the other', () async {
    await tell({'water_ml': 500});
    await tell({'water_ml': 500});
    final all = c.read(dailyEntryRepositoryProvider).listEntriesByDate(today);
    expect(all, hasLength(2));
    await c.read(savedDayEntryChangeProvider).delete(all.first);
    expect((await row()).waterMl, 500);
    await c.read(savedDayEntryChangeProvider).delete(all.last);
    expect((await row()).waterMl, 0);
  });

  test('undo of a night after a meal was told: the night comes back in the '
      'row too, the meal stays; not over a night told since', () async {
    await tell({'sleep_hours': 7.5});
    final change = c.read(savedDayEntryChangeProvider);
    var r = await change.correct(entry(TrackerTypes.sleepTstMin), 360);
    await tell({'calories': 600});
    expect(await r.undo!(), RecordChange.done);
    expect((await row()).sleepHours, 7.5);
    expect((await row()).caloriesConsumed, 600);

    r = await change.delete(entry(TrackerTypes.sleepTstMin));
    await tell({'sleep_hours': 5});
    expect(await r.undo!(), RecordChange.done);
    expect((await row()).sleepHours, 5);
  });

  test('L2-173: without the consent an entry goes with its copy, both come '
      'back, and a correction goes back', () async {
    await tell({'water_ml': 500});
    await tell({'water_ml': 200});
    await tell({'sleep_hours': 7.5});
    final figure = change;
    final entries = c.read(savedDayEntryChangeProvider);
    final r = await entries.correct(entry(TrackerTypes.sleepTstMin), 360);
    await tell({'calories': 600});

    final gate = bindFakeHealthGate();
    expect(await r.undo!(), RecordChange.done);
    expect((await row()).sleepHours, 7.5);
    final gone = await entries.delete(
      c
          .read(dailyEntryRepositoryProvider)
          .listEntriesByDate(today)
          .singleWhere((e) => e.value == 200),
    );
    expect(gone.change, RecordChange.done);
    expect((await row()).waterMl, 500);
    expect(await gone.undo!(), RecordChange.done);
    expect((await row()).waterMl, 200);

    final meal = await figure().delete(await of(HealthDayFigure.calories));
    expect((await row()).caloriesConsumed, 0);
    expect(await meal.undo!(), RecordChange.done);
    expect((await row()).caloriesConsumed, 600);
    expect(gate.asked, isEmpty);
    final no = await figure().correct(await of(HealthDayFigure.calories), 700);
    expect((no.change, no.told), (RecordChange.notDone, true));
    expect((await row()).caloriesConsumed, 600);
  });

  test('a day whose night was deleted does not lower the average', () async {
    await tell({'sleep_hours': 8, 'calories': 600});
    await tell({'sleep_hours': 8}, on: '2026-01-05');
    await c
        .read(savedDayEntryChangeProvider)
        .delete(entry(TrackerTypes.sleepTstMin));
    final metrics = WeeklySummaryCalculator.computeMetrics(
      healthLogs: await h.db.selectOwn(h.db.healthDailyLogs).get(),
      studyLogs: const [],
      routineLogs: const [],
      dailyEntries: const [],
    );
    expect(metrics['health_log_count'], 2);
    expect(metrics['health_sleep_avg'], 8);
  });

  test('a night corrected before keeps no other copy when it goes', () async {
    await tell({'sleep_hours': 7.5});
    // The row says another number than the list.
    await (h.db.update(
      h.db.healthDailyLogs,
    )).write(const HealthDailyLogsCompanion(sleepHours: Value(8)));
    await c
        .read(savedDayEntryChangeProvider)
        .delete(entry(TrackerTypes.sleepTstMin));
    expect(await nights(), isEmpty);
  });

  test('told again since: a list older than the row changes nothing, an '
      'undo takes nothing back', () async {
    await tell({'calories': 600});
    final old = await of(HealthDayFigure.calories);
    final r = await change().correct(old, 450);
    await tell({'calories': 900});
    expect(await r.undo!(), RecordChange.changedSince);
    expect((await change().correct(old, 300)).change, RecordChange.notDone);
    expect((await change().delete(old)).change, RecordChange.notDone);
    expect(await shown(), [('calories', 900)]);
  });

  test(
    'no whole number, none, or an impossible one: nothing written',
    () async {
      await tell({'calories': 600});
      final f = await of(HealthDayFigure.calories);
      for (final v in [
        0.0,
        -1.0,
        450.5,
        20001.0,
        double.nan,
        double.infinity,
      ]) {
        expect(
          (await change().correct(f, v)).change,
          RecordChange.notDone,
          reason: '$v',
        );
      }
      expect(await shown(), [('calories', 600)]);
    },
  );

  test('another account sees none of it, and neither the tap nor the undo '
      'of the first reaches it', () async {
    await tell({'calories': 600});
    final f = await of(HealthDayFigure.calories);
    final r = await change().correct(f, 450);
    ScopeService.setCurrentUserId('user-b');
    expect(await shown(), isEmpty);
    await tell({'calories': 450});
    final mine = await row();
    expect(await r.undo!(), RecordChange.notDone);
    expect(
      (await change().delete(
        DayFigure(f.ownerRef, f.date, f.figure, 450),
      )).change,
      RecordChange.notDone,
    );
    expect(await row(), mine);
    ScopeService.setCurrentUserId('user-a');
    expect(await shown(), [('calories', 450)]);
  });

  test('without a gate nothing is written', () async {
    await tell({'calories': 600});
    final f = await of(HealthDayFigure.calories);
    WriteGateRuntime.resetForTest();
    expect((await change().delete(f)).change, RecordChange.notDone);
    expect(await shown(), [('calories', 600)]);
  });

  testWidgets('on the nutrition screen: tap, correct, delete', (t) async {
    t.view.physicalSize = const Size(1170, 3200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> tap(Finder f) async {
      await t.runAsync(() => t.tap(f));
      await settle();
    }

    await t.runAsync(() => tell({'calories': 600, 'protein_g': 30}));
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DietDetailScreen(),
        ),
      ),
    );
    await settle();
    final kcal = find.byKey(Key('journal_food_${key}_calories'));
    expect(find.text('600 kcal'), findsOneWidget);
    expect(find.text('30 g'), findsOneWidget);
    await tap(kcal);
    await tap(find.byKey(const Key('saved_record_correct')));
    await t.enterText(find.byKey(const Key('saved_record_value')), '450');
    await tap(find.byKey(const Key('saved_record_save')));
    expect(find.text('450 kcal'), findsOneWidget);
    await tap(kcal);
    await tap(find.byKey(const Key('saved_record_delete')));
    await tap(find.byKey(const Key('saved_record_delete_yes')));
    expect(kcal, findsNothing);
    expect(find.text('30 g'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await settle();
  });
}
