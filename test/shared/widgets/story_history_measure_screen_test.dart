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
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import '../../app/di/story_binding_harness.dart';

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
    (lang: 'ar', text: 'dün gece 7 saat uyudum', want: '7 ساعة'),
  ]) {
    testWidgets('${c.lang}: "${c.text}" shows ${c.want}', (t) async {
      await t.runAsync(() => save(c.text));
      await open(t, c.lang);
      final all = shown(t);
      noObjectText(all);
      expect(all, contains(c.want));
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
}
