// L2-066 — the example bubble never becomes the person's record: the REAL
// first-story bubble shows its example in the strip with the example mark
// and a plain line, never in the composer (so no send, draft, AI reading or
// old path of the chat can make a record of it); choose writes nothing, also
// with saving without asking on; dropped, the line goes and the bubbles come
// back. The person's own words, typed and sent, are saved as before. Through
// the REAL start of the write gate and its bindings. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/features/story/suggestions/story_bubbles.dart';
import 'package:lifeos/features/story/suggestions/story_suggestions_view.dart';

import '../../app/di/story_binding_harness.dart';
import '../../application/story/no_confirm_test.dart' show readyList;
import 'confirm_strip_view_test.dart' show app;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  const a = storyBindingOwnerA;
  late ConfirmStrip strip;
  late List<String> filled;
  const firstBubble = ValueKey('story-bubble-$firstStoryBubbleId');

  setUp(() async {
    await h.setUp();
    // The real bubbles, with the clock passed in.
    installStorySuggestions(now: () => h.now);
    final kinds = StoryKinds.forTest([ExpenseKind(), MeasureKind()]);
    strip = ConfirmStrip(
      commit: h.commit(kinds),
      kinds: kinds,
      clock: () => h.now,
      // Saving without asking is ON and expense, water and sleep are ready
      // for it: the strictest case.
      askFirst: (_) async => false,
      autoSaveKinds: readyList,
    );
    filled = [];
  });
  tearDown(() async {
    StorySurface.suggestions = null;
    StorySurface.onRouted = null;
    strip.dispose();
    await h.tearDown();
  });

  Widget host() => app(
    ConfirmStripHost(
      strip: strip,
      ownerRefNow: () => a,
      onFill: filled.add,
      clock: () => h.now,
      inputOf: (t, o) => typedStoryInput(
        t,
        o,
        appLanguage: 'tr',
        profileCurrency: 'TRY',
        now: h.now,
      ),
    ),
    locale: const Locale('tr'),
  );

  Future<int> journals() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  /// Real time until the first bubble stands (its memory is read from a real
  /// store); one fixed wait was too short on a busy machine.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 100; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await t.pump();
      if (find.byKey(firstBubble).evaluate().isNotEmpty) return;
    }
  }

  Future<void> tapExample(WidgetTester t) async {
    await settle(t);
    expect(find.byKey(firstBubble), findsOneWidget);
    // The bubble's memory and the strip's add read real stores: real time.
    await t.runAsync(() async {
      await t.tap(find.byKey(firstBubble));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await t.pump();
  }

  testWidgets('the example is shown in the strip as an example: marked, '
      'not in the composer, never saved, refused on choose; dropped, the '
      'mark goes', (t) async {
    await t.pumpWidget(host());
    await tapExample(t);

    expect(filled, isEmpty, reason: 'never through the composer');
    final mine = strip.itemsOf(a);
    expect(mine.length, 2, reason: 'money and sleep of the first story');
    expect(mine.every((i) => i.input.origin == StoryOrigin.example), isTrue);
    expect(find.byKey(const ValueKey('strip-example-mark')), findsOneWidget);
    for (final i in mine) {
      expect(i.canChoose, isFalse);
      await t.runAsync(() => strip.choose(i.itemId, ownerRefNow: a));
    }
    expect(
      strip.itemsOf(a).any((i) => i.state == StripItemState.saved),
      isFalse,
    );
    expect(await t.runAsync(journals), 0);

    for (final i in strip.itemsOf(a)) {
      strip.drop(i.itemId);
    }
    await t.pump();
    expect(find.byKey(const ValueKey('strip-example-mark')), findsNothing);
    expect(await t.runAsync(journals), 0);
  });

  testWidgets('the person\'s own words are saved as before (the switch is '
      'on), once; undo for another owner does nothing, for the owner it '
      'takes it back', (t) async {
    await t.pumpWidget(host());
    await tapExample(t);
    for (final i in strip.itemsOf(a)) {
      strip.drop(i.itemId);
    }
    const own = 'dün 3 litre su içtim';
    await t.runAsync(
      () => StorySurface.onRouted!(routeMessage(own, appLanguage: 'tr'), own),
    );
    await t.pump();
    final mine = strip
        .itemsOf(a)
        .where((i) => i.input.origin == StoryOrigin.typed)
        .single;
    expect(mine.state, StripItemState.saved);
    await t.runAsync(() => strip.choose(mine.itemId, ownerRefNow: a));
    expect(await t.runAsync(journals), 1);
    await t.runAsync(() => strip.undo(mine.itemId, ownerRefNow: 'acct:x'));
    expect(strip.item(mine.itemId)!.state, StripItemState.saved);
    await t.runAsync(() => strip.undo(mine.itemId, ownerRefNow: a));
    expect(strip.item(mine.itemId)!.state, StripItemState.undone);
  });

  testWidgets('an example of another owner than the signed-in one is not '
      'shown', (t) async {
    StorySurface.suggestions =
        (context, {required ownerRef, required onExample, required onFill}) =>
            TextButton(
              key: firstBubble,
              onPressed: () => onExample(
                StoryInput(
                  inputId: 'example:other',
                  text: 'dün 2 litre su içtim',
                  ownerRef: 'acct:user-b',
                  writtenAt: h.now,
                  origin: StoryOrigin.example,
                ),
              ),
              child: const Text('example'),
            );
    await t.pumpWidget(host());
    await tapExample(t);
    expect(strip.items, isEmpty);
  });
}
