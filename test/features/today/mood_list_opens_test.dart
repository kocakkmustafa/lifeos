// L2-080 — from the mood screen to every saved mood: corrected to another of
// the five, deleted after a yes, and the change taken back, by taps on the
// real screens; the form of today follows and a draft in it is never lost.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_mood_change.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/design/app_theme.dart';

/// Changes the memory store as the real writer does its own.
class _Change implements SavedMoodChange {
  _Change(this._ref);
  final Ref _ref;
  final asked = <String>[];

  Future<RecordChangeAnswer> _to(ShownMood mood, String what, Cell? to) async {
    final repo = _ref.read(brainRepositoryProvider);
    Future<void> put(Cell? c) async {
      await (c == null ? repo.removeCell(mood.cell.id) : repo.upsertCell(c));
      _ref.invalidate(moodTodayProvider);
      _ref.invalidate(moodHistoryProvider);
    }

    asked.add(what);
    await put(to);
    return RecordChangeAnswer(
      RecordChange.done,
      undo: () async {
        asked.add('undo');
        await put(mood.cell);
        return RecordChange.done;
      },
    );
  }

  @override
  bool covers(Cell c) => true;
  @override
  Future<ShownMood?> on(String day) async => null;
  @override
  Future<String?> wordsOf(ShownMood mood) async => 'my mood is 4';
  @override
  Future<RecordChangeAnswer> correct(ShownMood mood, double value) => _to(
    mood,
    'correct ${mood.cell.id} $value',
    mood.cell.copyWith(data: {...mood.cell.data, 'value': value.toInt()}),
  );
  @override
  Future<RecordChangeAnswer> delete(ShownMood mood) =>
      _to(mood, 'delete ${mood.cell.id}', null);
}

void main() {
  final en = AppLocalizationsEn();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  late ProviderContainer c;
  _Change change() => c.read(savedMoodChangeProvider) as _Change;

  String idOf(DateTime d) =>
      'mood:${d.year}-${'${d.month}'.padLeft(2, '0')}-'
      '${'${d.day}'.padLeft(2, '0')}';

  Future<void> open(
    WidgetTester t, {
    double width = 390,
    double scale = 1,
  }) async {
    t.view.physicalSize = Size(width, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    c = ProviderContainer(
      overrides: [savedMoodChangeProvider.overrideWith(_Change.new)],
    );
    addTearDown(c.dispose);
    final screen = c.read(moodBrainControllerProvider);
    await screen.submit(
      MoodEntry(mood: 4, energy: 3, date: today, note: 'a long walk'),
    );
    // Further back than the thirty days the week and the notes read.
    for (var i = 40; i < 75; i++) {
      await screen.submitMoodOnly(
        2,
        DateTime(today.year, today.month, today.day - i),
      );
    }
    await screen.importMood(
      5,
      DateTime(today.year, today.month, today.day - 1),
      note: 'from the file',
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildAppTheme(brightness: Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const MoodTrackerScreen(),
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

  Finder row(DateTime d) => find.byKey(ValueKey(idOf(d)));
  Future<void> list(WidgetTester t) =>
      press(t, find.byKey(const ValueKey('mood-list-open')));
  Future<void> back(WidgetTester t) =>
      press(t, find.byIcon(Icons.chevron_left));
  String journal(WidgetTester t) => t
      .widget<TextField>(find.byKey(const ValueKey('mood-form-journal')))
      .controller!
      .text;

  testWidgets('another of the five corrects it, undo beside it', (t) async {
    await open(t);
    await list(t);
    await press(t, row(today));
    expect(find.textContaining('my mood is 4'), findsOneWidget);
    await press(t, find.byKey(const Key('saved_record_correct')));
    expect(find.byKey(const Key('saved_record_value')), findsNothing);
    await press(t, find.byKey(const ValueKey('saved_record_choice_2')));
    expect(change().asked, ['correct ${idOf(today)} 2.0']);
    Finder shows(String name) =>
        find.descendant(of: row(today), matching: find.text(name));
    expect(shows(en.todayMoodLabelBad), findsOneWidget);
    await press(t, find.text(en.stripUndo));
    expect(change().asked.last, 'undo');
    expect(shows(en.todayMoodLabelGood), findsOneWidget);
  });

  testWidgets('deleted only after a yes; the form of today follows', (t) async {
    await open(t);
    expect(journal(t), 'a long walk');
    await list(t);
    await press(t, row(today));
    // The words written in the mood go with it: they are shown.
    expect(find.textContaining('a long walk'), findsNWidgets(2));
    await press(t, find.byKey(const Key('saved_record_delete')));
    await press(t, find.text(en.cancel));
    expect(change().asked, isEmpty);
    await press(t, row(today));
    await press(t, find.byKey(const Key('saved_record_delete')));
    await press(t, find.byKey(const Key('saved_record_delete_yes')));
    expect(change().asked, ['delete ${idOf(today)}']);
    expect(row(today), findsNothing);
    await back(t);
    expect(journal(t), isEmpty);
    await press(t, find.text(en.stripUndo));
    expect(journal(t), 'a long walk');
  });

  testWidgets('a draft in the form is not replaced', (t) async {
    await open(t);
    await t.enterText(
      find.byKey(const ValueKey('mood-form-journal')),
      'a draft',
    );
    await list(t);
    await press(t, row(today));
    await press(t, find.byKey(const Key('saved_record_delete')));
    await press(t, find.byKey(const Key('saved_record_delete_yes')));
    await back(t);
    expect(journal(t), 'a draft');
  });

  testWidgets('a saved form whose mood is gone can be saved again', (t) async {
    await open(t);
    final save = find.byKey(const ValueKey('mood-form-save'));
    bool enabled() => t.widget<ElevatedButton>(save).onPressed != null;
    await press(t, save);
    expect(enabled(), isFalse);
    await list(t);
    await press(t, row(today));
    await press(t, find.byKey(const Key('saved_record_delete')));
    await press(t, find.byKey(const Key('saved_record_delete_yes')));
    await back(t);
    expect(enabled(), isTrue);
  });

  testWidgets('an old mood opens, one of a file is only deleted', (t) async {
    await open(t);
    await list(t);
    final file = row(DateTime(today.year, today.month, today.day - 1));
    await press(t, file);
    expect(find.byKey(const Key('saved_record_correct')), findsNothing);
    await press(t, find.byKey(const Key('saved_record_delete')));
    await press(t, find.byKey(const Key('saved_record_delete_yes')));
    expect(file, findsNothing);
    await press(t, find.text(en.stripUndo));
    expect(file, findsOneWidget);
    final old = row(DateTime(today.year, today.month, today.day - 74));
    await t.scrollUntilVisible(old, 300);
    await press(t, old);
    expect(find.byKey(const Key('saved_record_delete')), findsOneWidget);
  });

  testWidgets('small phone, large letters: nothing overflows', (t) async {
    final handle = t.ensureSemantics();
    await open(t, width: 320, scale: 2);
    await list(t);
    expect(t.takeException(), isNull);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await press(t, row(today));
    await press(t, find.byKey(const Key('saved_record_correct')));
    expect(t.takeException(), isNull);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
