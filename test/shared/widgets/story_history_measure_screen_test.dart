// L2-080 — the history card of a water or sleep record shows its value and
// unit in the words and number form of the app language, through the REAL
// start of the write gate (measure port, measure reader) and the REAL screen:
// never an object's text, never a rounded number. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import '../../app/di/story_binding_harness.dart';
import '../../helpers/health_value_gate_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(h.tearDown);

  String owner() => ownerRefForScope(ScopeService.currentScope());

  StoryHistory history() => StoryHistory(
    kinds: kinds,
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: owner,
  );

  Future<HistoryRecord> save(String text) async {
    final item = h.items(kinds, text).single;
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return (await history().list(a)).single;
  }

  Future<void> open(WidgetTester t, String lang) async {
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StoryHistoryScreen(
          history: history(),
          activeOwner: owner,
          clock: () => h.now,
        ),
      ),
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await t.pump();
  }

  /// Real reads and writes end between a few frames.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  /// A tap whose handler runs in real time.
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.runAsync(() async {
      await t.tap(f);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle(t);
  }

  /// Waits until [done]: how long a read or a write takes depends on the
  /// machine. When it never comes, the check after it says what is shown.
  Future<void> until(WidgetTester t, bool Function() done) async {
    for (var i = 0; i < 400 && !done(); i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  /// Every text on the screen, joined.
  String shown(WidgetTester t) => [
    for (final w in t.widgetList<Text>(find.byType(Text))) w.data ?? '',
  ].join('\n');

  void noObjectText(String all) {
    for (final bad in ['Quantity(', 'Money(', 'Instance of', 'EntityRef(']) {
      expect(all.contains(bad), isFalse, reason: 'shows "$bad": $all');
    }
  }

  for (final c in [
    (lang: 'tr', text: 'dün 2 litre su içtim', want: '2.000 ml su'),
    (lang: 'en', text: 'dün 2 litre su içtim', want: '2,000 ml water'),
    (lang: 'tr', text: 'dün gece 7 saat uyudum', want: '7 sa'),
    (lang: 'en', text: 'dün gece 7 saat uyudum', want: '7 h'),
    (lang: 'ar', text: 'dün gece 7 saat uyudum', want: '7 س'),
  ]) {
    testWidgets('${c.lang}: "${c.text}" shows ${c.want}', (t) async {
      await t.runAsync(() => save(c.text));
      await open(t, c.lang);
      await until(t, () => shown(t).contains(c.want));
      final all = shown(t);
      noObjectText(all);
      expect(all, contains(c.want));
      // The short sign, not the word, which would need a plural form.
      expect(all.contains('ساعة'), isFalse, reason: all);
    });
  }

  testWidgets('sleep kept in minutes reads as hours and minutes', (t) async {
    await t.runAsync(() async {
      final r = await save('dün gece 7 saat uyudum');
      final fix = await history().correct(
        r,
        {'value': const Quantity(400 / 60, 'h')},
        ownerRefNow: a,
        actionId: 'act-1',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.applied, reason: '$fix');
    });
    await open(t, 'tr');
    final all = shown(t);
    noObjectText(all);
    expect(all, contains('6 sa 40 dk'));
    expect(all.contains('6,66'), isFalse, reason: all);
  });

  testWidgets('a told value keeps all its digits (no rounding)', (t) async {
    await t.runAsync(() async {
      final r = await save('dün gece 7 saat uyudum');
      final fix = await history().correct(
        r,
        {'value': const Quantity(6.125, 'h')},
        ownerRefNow: a,
        actionId: 'act-1',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.applied, reason: '$fix');
    });
    await open(t, 'tr');
    final all = shown(t);
    noObjectText(all);
    expect(all, contains('6,125 sa'));
  });

  for (final c in [
    (
      lang: 'tr',
      text: 'dün 2 litre su içtim',
      typed: '1.500',
      want: '1.500 ml su',
    ),
    (
      lang: 'en',
      text: 'dün 2 litre su içtim',
      typed: '1,500',
      want: '1,500 ml water',
    ),
    (
      lang: 'tr',
      text: 'dün gece 7 saat uyudum',
      typed: '6,5',
      want: '6 sa 30 dk',
    ),
  ]) {
    testWidgets('${c.lang}: the form takes a number: ${c.typed}', (t) async {
      await t.runAsync(() => save(c.text));
      await open(t, c.lang);
      final id = (await t.runAsync(() => history().list(a)))!.single.recordId;
      final correct = find.byKey(Key('story_history_correct_$id'));
      await until(t, () => correct.evaluate().isNotEmpty);
      await tap(t, correct);
      final field = find.byKey(const Key('story_history_field_value'));
      await until(t, () => field.evaluate().isNotEmpty);
      expect(field, findsOneWidget);
      // Words are no number: the form stays open and nothing is written.
      await t.enterText(field, 'x');
      await tap(t, find.byKey(const Key('story_history_save')));
      expect(field, findsOneWidget);
      await t.enterText(field, c.typed);
      await tap(t, find.byKey(const Key('story_history_save')));
      await until(t, () => shown(t).contains(c.want));
      expect(shown(t), contains(c.want));
    });
  }

  testWidgets('L2-173: a corrected value the person did not agree to save: '
      'nothing changes, and no failure is said', (t) async {
    await t.runAsync(() => save('dün gece 7 saat uyudum'));
    final gate = bindFakeHealthGate();
    await open(t, 'en');
    final id = (await t.runAsync(() => history().list(a)))!.single.recordId;
    final correct = find.byKey(Key('story_history_correct_$id'));
    await until(t, () => correct.evaluate().isNotEmpty);
    await tap(t, correct);
    final field = find.byKey(const Key('story_history_field_value'));
    await until(t, () => field.evaluate().isNotEmpty);
    await t.enterText(field, '6.5');
    await tap(t, find.byKey(const Key('story_history_save')));
    await until(t, () => gate.asked.isNotEmpty);
    await settle(t);
    expect(gate.asked, hasLength(1));
    expect(find.byType(SnackBar), findsNothing);
    expect(shown(t), contains('7 h'));
  });

  test('a typed number is read as the language writes it', () {
    for (final (raw, locale, want) in <(String, String, double?)>[
      ('1.500', 'tr', 1500),
      ('1.500', 'en', 1.5),
      ('1,500', 'en', 1500),
      ('1,500', 'tr', 1.5),
      ('1.234,5', 'tr', 1234.5),
      ('1,234.5', 'en', 1234.5),
      ('1.000.000', 'en', 1000000),
      ('0.125', 'tr', 0.125),
      ('12,5', 'en', 12.5),
      ('12.5', 'tr', 12.5),
      ('٢٥٠', 'ar', 250),
      ('', 'tr', null),
      ('-3', 'tr', null),
      ('1e3', 'en', null),
      ('5 su', 'tr', null),
    ]) {
      expect(readFormNumber(raw, locale), want, reason: '$raw in $locale');
    }
    expect(readFormNumber(formNumber(2.125, 'tr'), 'tr'), 2.125);
    expect(readFormNumber(formNumber(2.125, 'en'), 'en'), 2.125);
    expect(readFormNumber(formNumber(2000, 'tr'), 'tr'), 2000);
  });
}
