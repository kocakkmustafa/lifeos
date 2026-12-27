// L2-080 — an entry in the Hydration list opens: corrected, deleted after a
// yes, and the change taken back, by taps on the real screen. Water of an
// earlier day and a night in Sleep open the same way.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/day_entry_words.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_day_entry_change.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/presentation/screens/hydration_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../ui04/ui04_harness.dart';

class _Change implements SavedDayEntryChange {
  final asked = <String>[];
  RecordChange undoAnswer = RecordChange.done;
  bool refuse = false;

  RecordChangeAnswer _answer(String what) {
    asked.add(what);
    return refuse
        ? const RecordChangeAnswer.notDone()
        : RecordChangeAnswer(
            RecordChange.done,
            undo: () async {
              asked.add('undo');
              return undoAnswer;
            },
          );
  }

  @override
  Future<RecordChangeAnswer> correct(DailyEntry e, double value) async =>
      _answer('correct ${e.id} $value');
  @override
  Future<RecordChangeAnswer> delete(DailyEntry e) async =>
      _answer('delete ${e.id}');
}

void main() {
  final en = AppLocalizationsEn();
  late _Change change;

  DailyEntry entry(String id, String type, int day, double value) => DailyEntry(
    id: id,
    date: DateTime(2026, 11, day),
    trackerType: type,
    value: value,
    unit: type == TrackerTypes.hydrationMl ? 'ml' : 'min',
    createdAt: DateTime(2026, 11, day, 1, 49),
  );

  Future<void> open(
    WidgetTester t, {
    Widget screen = const HydrationFrontScreen(),
    List<DailyEntry>? records,
    Map<DateTime, double> dayLog = const {},
    String tap = '01:49',
    double scale = 1,
    double width = 390,
    String language = 'en',
    Map<String, String> words = const {},
  }) async {
    change = _Change();
    t.view.physicalSize = Size(width, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final repo = MemoryEntries()
      ..records.addAll(
        records ?? [entry('w1', TrackerTypes.hydrationMl, 18, 300)],
      );
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dailyEntryRepositoryProvider.overrideWithValue(repo),
          todayDateProvider.overrideWith((ref) => ui04Today),
          hydrationGoalMlProvider.overrideWith((ref) => 2500),
          aiSleepMinutesProvider.overrideWith((ref) async => dayLog),
          savedDayEntryChangeProvider.overrideWithValue(change),
          dayEntryWordsProvider.overrideWith((ref) async => words),
        ],
        child: MaterialApp(
          locale: Locale(language),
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
    await t.scrollUntilVisible(
      find.text(tap),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.ensureVisible(find.text(tap));
    await t.pumpAndSettle();
    await t.tap(find.text(tap));
    await t.pumpAndSettle();
  }

  Future<void> correctTo(WidgetTester t, String number) async {
    await t.tap(find.byKey(const Key('saved_record_correct')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('saved_record_value')), number);
    await t.tap(find.byKey(const Key('saved_record_save')));
    await t.pumpAndSettle();
  }

  testWidgets('water of an earlier day stands under its date and opens', (
    t,
  ) async {
    await open(
      t,
      records: [
        entry('w1', TrackerTypes.hydrationMl, 18, 300),
        entry('w0', TrackerTypes.hydrationMl, 16, 250),
      ],
      tap: '250 ml',
    );
    await correctTo(t, '400');
    expect(change.asked, ['correct w0 400.0']);
    expect(find.text('Mon, Nov 16, 2026'), findsOneWidget);
  });

  testWidgets('last night opens, typed in hours and kept in minutes', (
    t,
  ) async {
    await open(
      t,
      screen: const SleepFrontScreen(),
      records: [entry('s1', TrackerTypes.sleepTstMin, 18, 450)],
      tap: en.saglikStringsSleepTotal,
    );
    await correctTo(t, '6.5');
    expect(change.asked, ['correct s1 390.0']);
  });

  testWidgets('an earlier night opens by its date', (t) async {
    await open(
      t,
      screen: const SleepFrontScreen(),
      records: [
        entry('s1', TrackerTypes.sleepTstMin, 18, 450),
        entry('s0', TrackerTypes.sleepTstMin, 16, 400),
      ],
      tap: 'Mon, Nov 16, 2026',
    );
    await t.tap(find.byKey(const Key('saved_record_delete')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saved_record_delete_yes')));
    await t.pumpAndSettle();
    expect(change.asked, ['delete s0']);
  });

  testWidgets('a night without an entry of its own does not open', (t) async {
    await open(
      t,
      screen: const SleepFrontScreen(),
      records: const [],
      dayLog: {DateTime(2026, 11, 17): 450.0},
      tap: en.saglikStringsSleepTotal,
    );
    expect(find.byKey(const Key('saved_record_delete')), findsNothing);
  });

  testWidgets('a tap opens the entry; a new number corrects it', (t) async {
    await open(t);
    await t.tap(find.byKey(const Key('saved_record_correct')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('saved_record_value')), '500');
    await t.tap(find.byKey(const Key('saved_record_save')));
    await t.pumpAndSettle();
    expect(change.asked, ['correct w1 500.0']);
    expect(find.text(en.storyHistoryDone), findsOneWidget);
    await t.tap(find.text(en.stripUndo));
    await t.pumpAndSettle();
    expect(change.asked.last, 'undo');
    expect(find.text(en.stripUndone), findsOneWidget);
  });

  const said = 'I drank 300 ml of water';

  testWidgets('water shows the sentence it was made from, in the list and '
      'opened; a correction leaves the sentence as it was said', (t) async {
    await open(
      t,
      records: [
        entry('w1', TrackerTypes.hydrationMl, 18, 500),
        entry('w0', TrackerTypes.hydrationMl, 16, 250),
      ],
      tap: said,
      words: {'w1': said},
    );
    // The row of w1 and the sheet; w0 has none and shows none.
    expect(find.text(said), findsNWidgets(2));
    expect(find.text('500 ml'), findsWidgets);
  });

  testWidgets('a night shows its sentence when it is opened', (t) async {
    await open(
      t,
      screen: const SleepFrontScreen(),
      records: [entry('s1', TrackerTypes.sleepTstMin, 18, 450)],
      tap: en.saglikStringsSleepTotal,
      words: {'s1': 'slept 7.5 hours'},
    );
    expect(find.text('slept 7.5 hours'), findsOneWidget);
  });

  testWidgets('the bar with the undo goes by itself', (t) async {
    await open(t);
    await correctTo(t, '500');
    expect(find.text(en.stripUndo), findsOneWidget);
    await t.pump(const Duration(seconds: 7));
    await t.pumpAndSettle();
    expect(find.text(en.stripUndo), findsNothing);
  });

  testWidgets('deleted only after a yes', (t) async {
    await open(t);
    await t.tap(find.byKey(const Key('saved_record_delete')));
    await t.pumpAndSettle();
    await t.tap(find.text(en.cancel));
    await t.pumpAndSettle();
    expect(change.asked, isEmpty);
    await t.tap(find.text('01:49'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saved_record_delete')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saved_record_delete_yes')));
    await t.pumpAndSettle();
    expect(change.asked, ['delete w1']);
  });

  testWidgets('a refused undo and a refused change say so', (t) async {
    await open(t);
    change.undoAnswer = RecordChange.changedSince;
    await t.tap(find.byKey(const Key('saved_record_delete')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saved_record_delete_yes')));
    await t.pumpAndSettle();
    await t.tap(find.text(en.stripUndo));
    await t.pumpAndSettle();
    expect(find.text(en.storyHistoryUndoLate), findsOneWidget);

    change.refuse = true;
    await t.tap(find.text('01:49'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saved_record_delete')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saved_record_delete_yes')));
    await t.pumpAndSettle();
    expect(find.text(en.storyHistoryNotDone), findsOneWidget);
    expect(find.text(en.stripUndo), findsNothing);
  });

  testWidgets('a number that is none, and an untouched one, change nothing', (
    t,
  ) async {
    await open(t);
    await t.tap(find.byKey(const Key('saved_record_correct')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('saved_record_value')), '0');
    await t.tap(find.byKey(const Key('saved_record_save')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('saved_record_value')), findsOneWidget);
    await t.enterText(find.byKey(const Key('saved_record_value')), '300');
    await t.tap(find.byKey(const Key('saved_record_save')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('saved_record_value')), findsNothing);
    expect(change.asked, isEmpty);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang, small phone, large letters: nothing overflows', (
      t,
    ) async {
      await open(t, width: 320, scale: 2, language: lang);
      expect(t.takeException(), isNull);
      await t.tap(find.byKey(const Key('saved_record_correct')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
