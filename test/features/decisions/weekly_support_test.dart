// L2-224d through the real binding: the weekly screen's support card keeps
// the goals the person chose in the owner's personal meta (the real
// encrypted box, through the app's store provider), and shows for each the
// last two full weeks side by side from the app's search index, its owner
// and its areas as bound at start. Every number is computed from the
// records it names; no target, no advice; another owner's choice and
// records never show.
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
import 'package:lifeos/core/decisions/weekly_support.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/decisions/weekly_goal_store.dart';
import 'package:lifeos/features/decisions/decision_clock.dart';
import 'package:lifeos/features/decisions/decision_switches.dart';
import 'package:lifeos/features/decisions/weekly_support_card.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/weekly/weekly_providers.dart';
import 'package:lifeos/features/weekly/weekly_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A Thursday: last week is Dec 14 to 20, the week before Dec 7 to 13.
final _now = DateTime(2026, 12, 24, 12);
final _key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);

late Directory dir;
late AppDatabase db;

Future<void> put(
  String id,
  Map<String, Object?> payload, {
  String kind = 'measurement',
  String owner = 'acct:a',
  required String day,
}) => db
    .into(db.records)
    .insertOnConflictUpdate(
      RecordsCompanion.insert(
        id: id,
        ownerRef: Value(owner),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: 2,
        occurredAt: 0,
        recordedAt: 1,
        localDay: day,
        utcOffsetMinutes: 180,
        source: 'test',
        payload: jsonEncode(payload),
      ),
    );

Map<String, Object?> sleep(num hours) => {
  'metric': 'sleep',
  'unit': 'hours',
  'value': hours,
};

Map<String, Object?> spent(int minor) => {
  'amountMinor': minor,
  'currency': 'TRY',
  'direction': 'out',
  'category': 'Gizli kafe adı',
};

void prefs({bool health = true}) => SharedPreferences.setMockInitialValues({
  for (final c in MemoryCategoryPreferences.categories)
    MemoryCategoryPreferences.key(c): c != 'health' || health,
});

Future<void> pump(WidgetTester tester, {bool support = true}) async {
  tester.view.physicalSize = const Size(1000, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Only the database file, the day and the old insight list are the
        // test's; the index, its owner, its areas and the goal store are the
        // app's own bindings.
        appDatabaseProvider.overrideWithValue(db),
        decisionClockProvider.overrideWithValue(() => _now),
        weeklyInsightsSourceProvider.overrideWith((ref) async => const []),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WeeklyScreen(weeklySupport: support),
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

Future<void> choose(WidgetTester tester, List<String> goals) async {
  // The tap that opens the dialog runs in the real zone: the save after the
  // dialog then writes the encrypted box there too. Started in the fake
  // zone, that write's file work never finishes and Hive.close in tearDown
  // waits for ever.
  await tester.runAsync(
    () => tester.tap(find.byKey(const ValueKey('weekly-support-choose'))),
  );
  await settle(tester, 10);
  for (final g in goals) {
    await tester.tap(find.byKey(ValueKey('weekly-pick-$g')));
    await tester.pump();
  }
  await tester.tap(find.byKey(const ValueKey('weekly-pick-save')));
  await settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    dir = await Directory.systemTemp.createTemp('l2_224d');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(_key);
    ScopeService.setCurrentUserId('a');
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(_key));
    await Hive.openBox<Map>('ai_memory_facts');
    // As at start: the personal meta and habit boxes are open before any
    // screen, so no box is first opened in the fake zone of a widget test
    // (the weekly summary reads the habit logs).
    await PersonalMetaBox.store.open();
    await HabitRepository().ensureBoxOpen();
    prefs();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await put('s1', sleep(6), day: '2026-12-08');
    await put('s2', sleep(8), day: '2026-12-10');
    await put('s3', sleep(5), day: '2026-12-15');
    await put('s4', sleep(9), day: '2026-12-22'); // this week: never shown
    await put('m1', spent(20000), kind: 'movement', day: '2026-12-16');
    await put('m2', spent(5000), kind: 'movement', day: '2026-12-18');
    await put('b1', sleep(11), owner: 'acct:b', day: '2026-12-16');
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

  test('the switch is off and the store is the personal meta one', () {
    expect(kWeeklySupport, isFalse);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(weeklyGoalStoreProvider), isA<WeeklyGoalStore>());
  });

  test('the two full weeks before now, oldest first', () {
    expect(weeklyWindows(_now), [
      (DateTime(2026, 12, 7), DateTime(2026, 12, 13)),
      (DateTime(2026, 12, 14), DateTime(2026, 12, 20)),
    ]);
  });

  test('only names of the closed list are kept, per owner', () async {
    const store = WeeklyGoalStore();
    await store.choose(['sleep', 'my own words', kMoneyOutGoal], scope: 'a');
    expect(store.chosen(scope: 'a'), ['sleep', kMoneyOutGoal]);
    expect(store.chosen(scope: 'b'), isEmpty);
    expect(PersonalMetaBox.read(scope: 'a')[weeklyGoalsKey], [
      'sleep',
      kMoneyOutGoal,
    ]);
  });

  testWidgets('switched off, the weekly screen is as before', (tester) async {
    await tester.runAsync(() => pump(tester, support: false));
    await settle(tester, 3);
    expect(find.byType(WeeklySupportCard), findsNothing);
  });

  testWidgets('chosen goals, two weeks side by side, proved, with sources', (
    tester,
  ) async {
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.byKey(const ValueKey('weekly-support-none')), findsOneWidget);

    await choose(tester, ['sleep', kMoneyOutGoal]);
    // Kept in the owner's personal meta.
    expect(const WeeklyGoalStore().chosen(scope: 'a'), [
      'sleep',
      kMoneyOutGoal,
    ]);

    // Sleep: Dec 7-13 averages 6 and 8, Dec 14-20 holds one night of 5.
    expect(find.text('Sleep: 7 on average'), findsOneWidget);
    expect(find.text('Sleep: 5 on average'), findsOneWidget);
    // Money out: nothing the week before, two expenses last week.
    expect(find.text('Expense: ₺250.00 in total'), findsOneWidget);
    expect(find.text('No records to show in this week.'), findsOneWidget);
    // This week and the other account are never in it; neither are words.
    expect(find.textContaining('9 on average'), findsNothing);
    expect(find.textContaining('11'), findsNothing);
    expect(find.textContaining('Gizli'), findsNothing);
    // No verdict words.
    for (final w in ['better', 'worse', 'should', 'goal reached']) {
      expect(find.textContaining(w), findsNothing, reason: w);
    }

    await tester.tap(find.text('Sleep: 7 on average'));
    await settle(tester, 10);
    expect(find.text('Sources: 2 records'), findsWidgets);
    expect(find.text('Dec 8 · 6'), findsOneWidget);
    expect(find.text('Dec 10 · 8'), findsOneWidget);
  });

  testWidgets('another owner sees neither the choice nor the records', (
    tester,
  ) async {
    await tester.runAsync(
      () => const WeeklyGoalStore().choose(['sleep'], scope: 'a'),
    );
    ScopeService.setCurrentUserId('b');
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.byKey(const ValueKey('weekly-support-none')), findsOneWidget);
    await choose(tester, ['sleep']);
    expect(find.text('Sleep: 11 on average'), findsOneWidget);
    expect(find.textContaining('7 on average'), findsNothing);
    expect(const WeeklyGoalStore().chosen(scope: 'a'), ['sleep']);
  });

  testWidgets('the health area off: no sleep figure is shown', (tester) async {
    prefs(health: false);
    await tester.runAsync(
      () => const WeeklyGoalStore().choose(['sleep'], scope: 'a'),
    );
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.textContaining('on average'), findsNothing);
    expect(
      find.text(
        'Not shown here: these records are switched off or cannot be read whole.',
      ),
      findsNWidgets(2),
    );
    expect(find.text('No records to show in this week.'), findsNothing);
  });

  testWidgets('every chosen goal is said, however many metrics the week has', (
    tester,
  ) async {
    // Seven other metrics fill a menu of 24 for a model; the screen computes
    // itself and keeps every figure.
    for (final (i, m) in [
      'water',
      'steps',
      'mood',
      'weight',
      'energy',
      'reading',
      'meditation',
    ].indexed) {
      await put('x$i', {
        'metric': m,
        'unit': 'n',
        'value': 1,
      }, day: '2026-12-15');
    }
    await put('c1', {
      'metric': 'caffeine',
      'unit': 'cups',
      'value': 3,
    }, day: '2026-12-14');
    await tester.runAsync(
      () => const WeeklyGoalStore().choose(['caffeine'], scope: 'a'),
    );
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.text('Caffeine: 3 on average'), findsOneWidget);
  });

  testWidgets('a week with a record left out of its figure says nothing', (
    tester,
  ) async {
    // One night in minutes beside nights in hours: no average of a part.
    await put('s6', {
      'metric': 'sleep',
      'unit': 'minutes',
      'value': 420,
    }, day: '2026-12-09');
    await tester.runAsync(
      () => const WeeklyGoalStore().choose(['sleep'], scope: 'a'),
    );
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(
      find.text(
        'Not shown here: these records are switched off or cannot be read whole.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sleep: 7 on average'), findsNothing);
    // The other week is whole and still said.
    expect(find.text('Sleep: 5 on average'), findsOneWidget);
  });
}
