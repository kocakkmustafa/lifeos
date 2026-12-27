// L2-080 — a medicine, a habit and its mark of today, a goal, a gratitude
// line and a lab value open from their own list: corrected, deleted after a
// yes, taken back, by taps on the real screens over the real stores (in
// memory). Invented values only.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/features/health/presentation/screens/meds_management_screen.dart';
import 'package:lifeos/features/health/presentation/screens/pss10_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/features/life/presentation/screens/quarterly_plan_screen.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = AppLocalizationsEn();
  final now = DateTime.now();
  final day = now.toIso8601String().substring(0, 10);
  final marker = kBloodMarkers.first;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'gratitude_${day}_l1': 'sun'});
    ScopeService.setCurrentUserId(null);
    for (final name in [
      OwnedRecordStores.habitsBox,
      OwnedRecordStores.habitLogsBox,
      OwnedRecordStores.quarterlyPlansBox,
      HealthRecordsStore.boxName,
      BloodworkEntryStore.boxName,
    ]) {
      await Hive.openBox<Map>(name, bytes: Uint8List(0));
    }
    final scope = ScopeService.currentScope();
    final habit = Habit(id: 'h1', name: 'Read', createdAt: now);
    final mark = HabitLog(habitId: 'h1', date: now);
    await OwnedRecordStores.habits.view(scope).put('h1', habit.toJson());
    await OwnedRecordStores.habitLogs
        .view(scope)
        .put(mark.storageKey, mark.toJson());
    await OwnedRecordStores.quarterlyPlans
        .view(scope)
        .put(
          'p1',
          QuarterlyPlan(
            id: 'p1',
            title: 'Quarter',
            startDate: now.subtract(const Duration(days: 10)),
            endDate: now.add(const Duration(days: 70)),
            goals: [
              QuarterlyGoal(
                id: 'g1',
                title: 'Pages',
                module: 'life',
                targetValue: 12,
              ),
            ],
          ).toJson(),
        );
    await HealthRecordsStore.store.put(scope, 'health_meds_management', {
      'list': [
        {
          'id': 'm1',
          'name': 'Vitamin D',
          'type': 'supplement',
          'dose': '500 mg',
          'createdAt': now.toIso8601String(),
          'updatedAt': now.toIso8601String(),
        },
      ],
    });
    await HealthRecordsStore.store.put(scope, 'pss10_list', {
      'list': [
        for (final (id, on, each) in [('p1', 3, 1), ('p2', 9, 2)])
          {
            'id': id,
            'date': DateTime(2026, 11, on).toIso8601String(),
            'responses': List.filled(10, each),
            'totalScore': each * 10,
          },
      ],
    });
    await BloodworkEntryStore.store.put(scope, 'l1', {
      'id': 'l1',
      'markerId': marker.id,
      'value': 90,
      'date': '${day}T00:00:00.000',
      'savedAt': now.toIso8601String(),
    });
  });
  tearDown(Hive.close);

  Future<void> open(
    WidgetTester t,
    Widget screen, {
    double width = 390,
    double scale = 1,
  }) async {
    t.view.physicalSize = Size(width, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(brightness: Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Finder key(String k) => find.byKey(Key(k));

  Future<void> undo(WidgetTester t) async {
    await t.tap(find.text(en.stripUndo));
    await t.pumpAndSettle();
    expect(find.text(en.stripUndone), findsOneWidget);
  }

  final screens = <String, (Widget, Finder Function(), Finder, String, Finder)>{
    'medicine': (
      const MedsManagementScreen(),
      () => find.text('Vitamin D'),
      find.text('500 mg'),
      '250 mg',
      find.text('250 mg'),
    ),
    'habit': (
      const HabitsScreen(),
      () => find.text('Read'),
      find.text('Read'),
      'Walk',
      find.text('Walk'),
    ),
    'goal': (
      const QuarterlyPlanScreen(),
      () => find.text('Pages'),
      find.text('0/12'),
      '10',
      find.text('0/10'),
    ),
    'gratitude line': (
      const GratitudeJournalScreen(),
      () => find.text('sun'),
      find.text('sun'),
      'rain',
      find.text('rain'),
    ),
    'lab value': (
      MarkerDetailScreen(markerId: marker.id),
      () => key('lab-value-l1'),
      find.textContaining('90'),
      '95',
      find.textContaining('95'),
    ),
  };

  for (final MapEntry(key: name, value: (screen, row, old, typed, fresh))
      in screens.entries) {
    testWidgets('$name: corrected from its list and taken back', (t) async {
      await open(t, screen);
      final shown = old.evaluate().length;
      expect(shown, greaterThan(0));
      await press(t, row());
      await press(t, key('saved_record_correct'));
      await t.enterText(key('saved_record_value'), typed);
      await press(t, key('saved_record_save'));
      expect(fresh, findsWidgets);
      expect(old.evaluate().length, lessThan(shown));
      await undo(t);
      expect(old, findsNWidgets(shown));
    });

    testWidgets('$name: deleted after a yes and brought back', (t) async {
      await open(t, screen);
      await press(t, row());
      await press(t, key('saved_record_delete'));
      await press(t, find.text(en.cancel));
      expect(row(), findsOneWidget);
      await press(t, row());
      await press(t, key('saved_record_delete'));
      await press(t, key('saved_record_delete_yes'));
      expect(row(), findsNothing);
      await undo(t);
      expect(row(), findsOneWidget);
    });

    testWidgets('$name: small phone, large letters, nothing overflows', (
      t,
    ) async {
      await open(t, screen, width: 320, scale: 2);
      await press(t, row());
      await press(t, key('saved_record_correct'));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('the mark of today goes and comes back, the habit stays', (
    t,
  ) async {
    await open(t, const HabitsScreen());
    final mark = find.byKey(const ValueKey('habit-day-h1'));
    await press(t, mark);
    // A mark has no number and no words.
    expect(key('saved_record_correct'), findsNothing);
    await press(t, key('saved_record_delete'));
    await press(t, key('saved_record_delete_yes'));
    expect(mark, findsNothing);
    expect(find.text('Read'), findsOneWidget);
    await undo(t);
    expect(mark, findsOneWidget);
  });

  testWidgets('stress results: the newest and an older one go and come back', (
    t,
  ) async {
    await open(t, const PSS10Screen());
    final newest = find.text(en.healthStressPss10LatestScore(20));
    final older = find.text(en.healthStressPss10Completed('3/11/2026'));
    for (final row in [older, newest]) {
      await press(t, row);
      // The sum of ten answers is no number to correct.
      expect(key('saved_record_correct'), findsNothing);
      await press(t, key('saved_record_delete'));
      await press(t, key('saved_record_delete_yes'));
      expect(row, findsNothing);
      expect(
        find.text(en.healthStressPss10LatestScore(row == newest ? 10 : 20)),
        findsOneWidget,
      );
      await undo(t);
      expect(newest, findsOneWidget);
      expect(older, findsOneWidget);
    }
  });

  testWidgets('stress results: small phone, large letters', (t) async {
    await open(t, const PSS10Screen(), width: 320, scale: 2);
    await press(t, find.text(en.healthStressPss10LatestScore(20)));
    expect(t.takeException(), isNull);
  });

  testWidgets('words left empty are not saved', (t) async {
    await open(t, const GratitudeJournalScreen());
    await press(t, find.text('sun'));
    await press(t, key('saved_record_correct'));
    await t.enterText(key('saved_record_value'), '  ');
    await press(t, key('saved_record_save'));
    expect(find.text(en.storyHistoryNotDone), findsOneWidget);
    await press(t, find.text(en.cancel));
    expect(find.text('sun'), findsOneWidget);
  });
}
