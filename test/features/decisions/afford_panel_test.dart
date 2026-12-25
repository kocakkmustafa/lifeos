// L2-224b through the real binding: the freedom screen's "can I afford
// this?" card reads the person's own money records through the app's
// search index (searchIndexProvider, its owner and its areas as bound at
// start), sums each month on the phone from the records it names and
// shows them beside the typed price, with the sources one by one. No
// verdict, no advice; another owner's or a switched-off area's records
// never show.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/decisions/afford_check.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/decisions/afford_panel.dart';
import 'package:lifeos/features/decisions/decision_clock.dart';
import 'package:lifeos/features/decisions/decision_switches.dart';
import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/features/life/screens/freedom_simulator_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 24, 12);

late Directory dir;
late AppDatabase db;

Future<void> put(
  String id,
  Map<String, Object?> payload, {
  String kind = 'movement',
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

Map<String, Object?> money(
  int minor, {
  String direction = 'out',
  String currency = 'TRY',
}) => {
  'amountMinor': minor,
  'currency': currency,
  'direction': direction,
  'category': 'Gizli market adı',
};

void prefs({bool finance = true}) => SharedPreferences.setMockInitialValues({
  for (final c in MemoryCategoryPreferences.categories)
    MemoryCategoryPreferences.key(c): c != 'finance' || finance,
});

Future<void> pump(WidgetTester tester, {bool afford = true}) async {
  // Tall enough that every month and its sources are built.
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Only the database file and the day are the test's; the index,
        // its owner and its areas are the app's own bindings.
        appDatabaseProvider.overrideWithValue(db),
        decisionClockProvider.overrideWithValue(() => _now),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FreedomSimulatorScreen(
          freedomScore: LifeMetric(label: 'x', value: 0),
          currentRunway: 0,
          affordCheck: afford,
        ),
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

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    dir = await Directory.systemTemp.createTemp('l2_224b');
    Hive.init(dir.path);
    await Hive.openBox<Map>('ai_memory_facts');
    prefs();
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    // November: two expenses and one income; October: one expense; an
    // expense of this month and one of another account never count.
    await put('o1', money(45000), day: '2026-11-03');
    await put('o2', money(5050), day: '2026-11-20');
    await put('i1', money(3000000, direction: 'in'), day: '2026-11-01');
    await put('o3', money(12000), day: '2026-10-15');
    await put('o4', money(99900), day: '2026-12-02');
    await put('b1', money(777700), owner: 'acct:b', day: '2026-11-04');
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('the switch is off', () {
    expect(kAffordCheck, isFalse);
  });

  test('the full months before now, oldest first', () {
    expect(affordMonthsBefore(DateTime(2026, 1, 10)), [
      (2025, 10),
      (2025, 11),
      (2025, 12),
    ]);
  });

  test('a typed price becomes minor units of its currency', () {
    expect(affordPriceMinor('120', 'TRY'), 12000);
    expect(affordPriceMinor('120,5', 'TRY'), 12050);
    expect(affordPriceMinor(' 1 200.75 ', 'EUR'), 120075);
    expect(affordPriceMinor('1500', 'JPY'), 1500);
    expect(affordPriceMinor('15.5', 'JPY'), isNull);
    expect(affordPriceMinor('1.234', 'TRY'), isNull);
    expect(affordPriceMinor('0', 'TRY'), isNull);
    expect(affordPriceMinor('-5', 'TRY'), isNull);
    expect(affordPriceMinor('abc', 'TRY'), isNull);
    expect(affordPriceMinor('10', 'XXX'), isNull);
  });

  testWidgets('switched off, the freedom screen is as before', (tester) async {
    await tester.runAsync(() => pump(tester, afford: false));
    await settle(tester, 3);
    expect(find.byType(AffordPanel), findsNothing);
  });

  testWidgets('the months of this owner, proved, beside the typed price', (
    tester,
  ) async {
    await tester.runAsync(() => pump(tester));
    await settle(tester);

    expect(find.text('Can I afford this?'), findsOneWidget);
    // September has nothing; October one expense; November both sides.
    expect(find.text('Money in: no records'), findsNWidgets(2));
    expect(find.text('Money out: ₺120.00'), findsOneWidget);
    expect(find.text('Money out: ₺500.50'), findsOneWidget);
    expect(find.text('Money in: ₺30,000.00'), findsOneWidget);
    // This month and the other account are never summed in.
    expect(find.textContaining('999'), findsNothing);
    expect(find.textContaining('7,777'), findsNothing);
    // The record's own words are never shown.
    expect(find.textContaining('Gizli'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('afford-price')), '850');
    await tester.pump();
    expect(find.text('The price you typed: ₺850.00'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('afford-price')), '8x');
    await tester.pump();
    expect(find.text('Type an amount, like 120 or 120.50.'), findsOneWidget);

    // The sources of a sum, one by one, each with its own amount.
    await tester.tap(find.text('Money out: ₺500.50'));
    await tester.pumpAndSettle();
    expect(find.text('Sources: 2 records'), findsOneWidget);
    expect(find.text('Nov 3 · ₺450.00'), findsOneWidget);
    expect(find.text('Nov 20 · ₺50.50'), findsOneWidget);
  });

  testWidgets('another account sees only its own', (tester) async {
    ScopeService.setCurrentUserId('b');
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.text('Money out: ₺7,777.00'), findsOneWidget);
    expect(find.textContaining('500.50'), findsNothing);
    expect(find.textContaining('30,000'), findsNothing);
  });

  testWidgets('the finance area off: nothing is shown', (tester) async {
    prefs(finance: false);
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.byKey(const ValueKey('afford-nothing')), findsOneWidget);
    expect(find.textContaining('₺'), findsNothing);
  });

  testWidgets('a record left out of its sum: nothing of that month is said', (
    tester,
  ) async {
    // An expense whose type does not match its direction is in no sum: the
    // October sum would be a part, so October says nothing of TRY.
    await put('t1', {...money(1000), 'txType': 'income'}, day: '2026-10-20');
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(
      find.byKey(const ValueKey('afford-not-whole-2026-10')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Not shown here: these records are switched off or cannot be read whole.',
      ),
      findsOneWidget,
    );
    expect(find.text('Money out: ₺120.00'), findsNothing);
    // November is whole and still said.
    expect(find.text('Money out: ₺500.50'), findsOneWidget);
  });

  testWidgets('savings are neither money in nor out: the month is said', (
    tester,
  ) async {
    await put('v1', {...money(7000), 'txType': 'savings'}, day: '2026-11-10');
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    expect(find.text('Money out: ₺500.50'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('afford-not-whole-2026-11')),
      findsNothing,
    );
  });

  testWidgets('two currencies: one at a time, never added together', (
    tester,
  ) async {
    await put('e1', money(2500, currency: 'EUR'), day: '2026-11-05');
    await tester.runAsync(() => pump(tester));
    await settle(tester);
    // EUR comes first in the list.
    expect(find.text('Money out: €25.00'), findsOneWidget);
    expect(find.textContaining('₺'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('afford-currency')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TRY').last);
    await tester.pumpAndSettle();
    expect(find.text('Money out: ₺500.50'), findsOneWidget);
    expect(find.textContaining('€'), findsNothing);
  });
}
