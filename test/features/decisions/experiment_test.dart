// L2-224a through the real binding: the insights screen's experiment card
// keeps the person's experiment, only after consent, in the owner's
// personal meta (the real encrypted box, through the app's store provider),
// and puts the outcome of the days with a record of the condition beside
// the days without, from the app's search index, its owner and its areas as
// bound at start. Every number is computed from the records it names; no
// cause is claimed; another owner's experiment and records never show.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/decision_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/decisions/experiment.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/decisions/experiment_store.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/decisions/decision_clock.dart';
import 'package:lifeos/features/decisions/decision_switches.dart';
import 'package:lifeos/features/decisions/experiment_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 24, 12);
final _key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
const _plan = ExperimentPlan(
  condition: 'workout',
  outcome: 'sleep',
  startDay: 20261207,
);

late Directory dir;
late AppDatabase db;

Future<void> put(
  String id,
  String metric,
  num value, {
  String owner = 'acct:a',
  String? unit,
  required String day,
}) => db
    .into(db.records)
    .insertOnConflictUpdate(
      RecordsCompanion.insert(
        id: id,
        ownerRef: Value(owner),
        sourceRef: 'new/$id',
        kind: 'measurement',
        kindVersion: 2,
        occurredAt: 0,
        recordedAt: 1,
        localDay: day,
        utcOffsetMinutes: 180,
        source: 'test',
        payload: jsonEncode({
          'metric': metric,
          'unit': unit ?? (metric == 'sleep' ? 'hours' : 'minutes'),
          'value': value,
        }),
      ),
    );

void prefs({bool health = true}) => SharedPreferences.setMockInitialValues({
  for (final c in MemoryCategoryPreferences.categories)
    MemoryCategoryPreferences.key(c): c != 'health' || health,
});

Future<void> pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Only the database file and the day are the test's; the index, its
        // owner, its areas and the experiment store are the app's bindings.
        appDatabaseProvider.overrideWithValue(db),
        decisionClockProvider.overrideWithValue(() => _now),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: ExperimentCard())),
      ),
    ),
  );
}

Future<void> settle(WidgetTester tester, [int rounds = 30]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

Future<void> pick(WidgetTester tester, String field, String metric) async {
  await tester.tap(find.byKey(ValueKey(field)));
  await settle(tester, 3);
  await tester.tap(find.byKey(ValueKey('$field-$metric')).last);
  await settle(tester, 3);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    dir = await Directory.systemTemp.createTemp('l2_224a');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(_key);
    ScopeService.setCurrentUserId('a');
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(_key));
    await Hive.openBox<Map>('ai_memory_facts');
    prefs();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    // Before the start: never in it.
    await put('w0', 'workout', 30, day: '2026-12-05');
    await put('s0', 'sleep', 2, day: '2026-12-05');
    // Days with a workout: Dec 8 and 10.
    await put('w1', 'workout', 30, day: '2026-12-08');
    await put('w2', 'workout', 45, day: '2026-12-10');
    await put('s1', 'sleep', 6, day: '2026-12-08');
    await put('s2', 'sleep', 8, day: '2026-12-10');
    // Days without: Dec 9 and 15.
    await put('s3', 'sleep', 5, day: '2026-12-09');
    await put('s4', 'sleep', 7, day: '2026-12-15');
    // Today is not a full day: never in it.
    await put('s5', 'sleep', 1, day: '2026-12-24');
    // Another account.
    await put('b1', 'sleep', 11, owner: 'acct:b', day: '2026-12-08');
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    try {
      await dir.delete(recursive: true);
    } on FileSystemException {
      // A lock file Hive is still letting go of; the folder is temporary.
    }
  });

  test('the switch is on and the store is the personal meta one', () {
    expect(kExperiment, isTrue);
    expect(const BrainInsightsScreen().experiment, isTrue);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(experimentStoreProvider), isA<ExperimentStore>());
  });

  test('a stored plan counts only with consent and closed names', () {
    final good = _plan.toStored();
    expect(ExperimentPlan.fromStored(good)?.outcome, 'sleep');
    for (final bad in [
      {...good, 'consent': false},
      {...good}..remove('consent'),
      {...good, 'outcome': 'workout'},
      {...good, 'outcome': 'my own words'},
      {...good, 'condition': 'money_out'},
      {...good, 'start': 20261332},
      {...good, 'start': '20261207'},
      const <String, Object>{},
      'sleep',
    ]) {
      expect(ExperimentPlan.fromStored(bad), isNull, reason: '$bad');
    }
  });

  test('kept per owner; stopping keeps nothing of it', () async {
    const store = ExperimentStore();
    await store.start(_plan, scope: 'a');
    expect(store.current(scope: 'a')?.condition, 'workout');
    expect(store.current(scope: 'b'), isNull);
    await store.stop(scope: 'a');
    expect(store.current(scope: 'a'), isNull);
    expect(PersonalMetaBox.read(scope: 'a')[experimentsKey], isEmpty);
  });

  testWidgets('nothing starts without consent; with it, from today', (
    tester,
  ) async {
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.byKey(const ValueKey('experiment-none')), findsOneWidget);

    // The dialog is opened in the real zone so its save writes there.
    await tester.runAsync(
      () => tester.tap(find.byKey(const ValueKey('experiment-start'))),
    );
    await settle(tester, 10);
    await pick(tester, 'experiment-condition', 'workout');
    await pick(tester, 'experiment-outcome', 'sleep');
    TextButton begin() => tester.widget<TextButton>(
      find.byKey(const ValueKey('experiment-begin')),
    );
    expect(begin().onPressed, isNull, reason: 'no consent yet');
    expect(find.textContaining('does not show a cause'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('experiment-agree')));
    await tester.pump();
    expect(begin().onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('experiment-begin')));
    await settle(tester);

    final kept = const ExperimentStore().current(scope: 'a');
    expect(kept?.condition, 'workout');
    expect(kept?.outcome, 'sleep');
    expect(kept?.startDay, 20261224);
    // Started today: no full day yet, so no figure, not even of old days.
    expect(find.byKey(const ValueKey('experiment-too-early')), findsOneWidget);
    expect(find.textContaining('on average'), findsNothing);
  });

  testWidgets('days with and without, proved, with sources, no cause', (
    tester,
  ) async {
    await tester.runAsync(
      () => const ExperimentStore().start(_plan, scope: 'a'),
    );
    await tester.runAsync(() => pump(tester));
    await settle(tester);

    expect(find.text('Days with Workout'), findsOneWidget);
    expect(find.text('Days without Workout'), findsOneWidget);
    // With: Dec 8 and 10 (6 and 8). Without: Dec 9 and 15 (5 and 7).
    expect(find.text('Sleep: 7 on average'), findsOneWidget);
    expect(find.text('Sleep: 6 on average'), findsOneWidget);
    expect(find.byKey(const ValueKey('experiment-no-cause')), findsOneWidget);
    // Before the start, today and the other account are never in it.
    for (final n in ['2 on', '1 on', '11', '4.5', '5.25']) {
      expect(find.textContaining(n), findsNothing, reason: n);
    }
    for (final w in ['because', 'better', 'worse', 'should', 'causes']) {
      expect(find.textContaining(w), findsNothing, reason: w);
    }
    await tester.tap(find.text('Sleep: 7 on average'));
    await settle(tester, 10);
    expect(find.text('Dec 8 · 6'), findsOneWidget);
    expect(find.text('Dec 10 · 8'), findsOneWidget);
    expect(find.text('Dec 9 · 5'), findsNothing);

    // Stop: nothing of it is kept, the card is as before.
    await tester.runAsync(
      () => tester.tap(find.byKey(const ValueKey('experiment-stop'))),
    );
    await settle(tester);
    expect(const ExperimentStore().current(scope: 'a'), isNull);
    expect(find.byKey(const ValueKey('experiment-none')), findsOneWidget);
    expect(find.textContaining('on average'), findsNothing);
  });

  testWidgets('another owner sees neither the experiment nor the records', (
    tester,
  ) async {
    await tester.runAsync(
      () => const ExperimentStore().start(_plan, scope: 'a'),
    );
    ScopeService.setCurrentUserId('b');
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.byKey(const ValueKey('experiment-none')), findsOneWidget);
    expect(find.textContaining('on average'), findsNothing);
  });

  testWidgets('the health area off: no figure is shown', (tester) async {
    prefs(health: false);
    await tester.runAsync(
      () => const ExperimentStore().start(_plan, scope: 'a'),
    );
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.textContaining('on average'), findsNothing);
    expect(find.byKey(const ValueKey('experiment-not-whole')), findsOneWidget);
    expect(find.text('No records to show for these days.'), findsNothing);
  });

  Future<void> shows(WidgetTester tester, ExperimentPlan plan) async {
    await tester.runAsync(
      () => const ExperimentStore().start(plan, scope: 'a'),
    );
    await tester.runAsync(() => pump(tester));
    await settle(tester);
  }

  testWidgets('the condition in two units: no day is put on a side', (
    tester,
  ) async {
    // Dec 9 holds a workout in another unit: counted in neither group, it
    // would stand on the side without.
    await put('w3', 'workout', 1, unit: 'sessions', day: '2026-12-09');
    await shows(tester, _plan);
    expect(find.byKey(const ValueKey('experiment-not-whole')), findsOneWidget);
    expect(find.textContaining('on average'), findsNothing);
  });

  testWidgets('one outcome in another unit: no average of a part', (
    tester,
  ) async {
    await put('s6', 'sleep', 420, unit: 'minutes', day: '2026-12-11');
    await shows(tester, _plan);
    expect(find.byKey(const ValueKey('experiment-not-whole')), findsOneWidget);
    expect(find.textContaining('on average'), findsNothing);
  });

  for (final (outcome, entry, unit) in const [
    ('water', 'water_ml', 'ml'),
    ('caffeine', 'caffeine_count', 'count'),
  ]) {
    testWidgets('$outcome by the name of a day entry: days of their totals', (
      tester,
    ) async {
      // With: Dec 8 (3 and 5) and Dec 10 (4). Without: Dec 9 (2).
      await put('e1', entry, 3, unit: unit, day: '2026-12-08');
      await put('e2', entry, 5, unit: unit, day: '2026-12-08');
      await put('e3', entry, 4, unit: unit, day: '2026-12-10');
      await put('e4', entry, 2, unit: unit, day: '2026-12-09');
      await shows(
        tester,
        ExperimentPlan(
          condition: 'workout',
          outcome: outcome,
          startDay: 20261207,
        ),
      );
      expect(find.textContaining(': 6 on average'), findsOneWidget);
      expect(find.textContaining(': 2 on average'), findsOneWidget);
    });
  }

  testWidgets('a workout entry puts its day on the side with', (tester) async {
    await put('w4', 'workout_minutes', 20, day: '2026-12-09');
    await shows(tester, _plan);
    // With: Dec 8, 9, 10 (6, 5, 8). Without: Dec 15 (7).
    expect(find.text('Sleep: 6.33 on average'), findsOneWidget);
    expect(find.text('Sleep: 7 on average'), findsOneWidget);
  });

  testWidgets('an old start: only the last $kExperimentMaxDays full days', (
    tester,
  ) async {
    // Yesterday is Dec 23, so the first day looked at is Oct 29: Oct 28
    // stays out, Dec 5 is in. With: Dec 5, 8, 10 (2, 6, 8); without: Dec 9,
    // 15 (5, 7). Were Oct 28 in, the side with would hold four records.
    await put('w9', 'workout', 30, day: '2026-10-28');
    await put('s9', 'sleep', 2, day: '2026-10-28');
    await shows(
      tester,
      const ExperimentPlan(
        condition: 'workout',
        outcome: 'sleep',
        startDay: 20261001,
      ),
    );
    expect(find.text('Sources: 3 records'), findsOneWidget);
    expect(find.text('Sources: 2 records'), findsOneWidget);
    expect(find.text('Sources: 4 records'), findsNothing);
    expect(find.text('Sleep: 6 on average'), findsOneWidget);
  });
}
