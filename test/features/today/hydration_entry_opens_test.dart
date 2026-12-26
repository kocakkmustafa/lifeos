// L2-080 — an entry in the Hydration list opens: corrected, deleted after a
// yes, and the change taken back, by taps on the real screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_day_entry_change.dart';
import 'package:lifeos/features/today/presentation/screens/hydration_front_screen.dart';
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

  Future<void> open(
    WidgetTester t, {
    double scale = 1,
    double width = 390,
    String language = 'en',
  }) async {
    change = _Change();
    t.view.physicalSize = Size(width, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final repo = MemoryEntries()
      ..records.add(
        DailyEntry(
          id: 'w1',
          date: ui04Today,
          trackerType: TrackerTypes.hydrationMl,
          value: 300,
          unit: 'ml',
          createdAt: DateTime(2026, 11, 18, 1, 49),
        ),
      );
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dailyEntryRepositoryProvider.overrideWithValue(repo),
          todayDateProvider.overrideWith((ref) => ui04Today),
          hydrationGoalMlProvider.overrideWith((ref) => 2500),
          savedDayEntryChangeProvider.overrideWithValue(change),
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
          home: const HydrationFrontScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('01:49'));
    await t.tap(find.text('01:49'));
    await t.pumpAndSettle();
  }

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
