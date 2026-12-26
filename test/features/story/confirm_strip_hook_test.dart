// L2-054 — the surface hook: taken parts go to the strip as open items (no
// write), the rest goes back to today's path; the host sets and clears the
// hook.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/story_surface.dart';

import 'confirm_strip_test.dart' show Gate, Port, now;
import 'confirm_strip_view_test.dart' show app;

void main() {
  late Gate gate;
  late ConfirmStrip strip;
  var owner = 'acct:a';

  ConfirmStrip make(StoryKinds kinds) => ConfirmStrip(
    commit: StoryCommit(
      kinds: kinds,
      activeOwner: () => 'acct:a',
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    ),
    kinds: kinds,
    clock: () => now,
  );

  setUp(() {
    owner = 'acct:a';
    gate = Gate();
    strip = make(
      StoryKinds.forTest([ExpenseKind(), MeasureKind(port: Port(gate))]),
    );
  });

  StoryRoutedHook hook() => confirmStripHook(
    strip: strip,
    ownerRefNow: () => owner,
    inputOf: (t, o) => typedStoryInput(
      t,
      o,
      appLanguage: 'tr',
      profileCurrency: 'TRY',
      now: now,
    ),
    clock: () => now,
  );

  Future<String?> send(String text) async =>
      (await hook()(routeMessage(text, appLanguage: 'tr'), text))?.rest;

  test('every part taken: "" and open items, nothing written', () async {
    expect(await send('dün 2 litre su içtim'), '');
    expect(strip.items, hasLength(1));
    expect(strip.items.single.state, StripItemState.open);
    expect(strip.items.single.input.ownerRef, 'acct:a');
    expect(gate.applies, 0);
  });

  test(
    'part taken: the other record part goes back to today\'s path',
    () async {
      final rest = await send(
        'dün 2 litre su içtim, bugün 40 sayfa kitap okudum',
      );
      expect(rest, isNotNull);
      expect(rest, contains('kitap'));
      expect(rest, isNot(contains('su içtim')));
      expect(strip.items, hasLength(1));
    },
  );

  test('a clause a kind read behind the comma does not come back', () async {
    strip = make(StoryKinds.forTest([SubscriptionKind()]));
    expect(
      await send('Netflix aboneliğim aylık 229 TL, sonraki ödeme bugün'),
      '',
    );
    expect(strip.items, hasLength(1));
  });

  test('nothing a kind takes: null, the strip stays empty', () async {
    expect(await send('bugün kitap okudum'), isNull);
    expect(strip.items, isEmpty);
  });

  test('no kinds (slice off): null, nothing proposed', () async {
    strip = make(StoryKinds.forTest(const []));
    expect(await send('dün 2 litre su içtim'), isNull);
    expect(strip.items, isEmpty);
  });

  test('the owner of the send owns the items', () async {
    owner = 'acct:b';
    await send('dün 2 litre su içtim');
    expect(strip.itemsOf('acct:a'), isEmpty);
    expect(strip.itemsOf('acct:b'), hasLength(1));
  });

  test('typed input: trimmed, new id per send, dates like 03/04 asked', () {
    final a = typedStoryInput(' x ', 'guest', appLanguage: 'tr');
    final b = typedStoryInput(' x ', 'guest', appLanguage: 'tr');
    expect(a.text, 'x');
    expect(a.inputId, isNot(b.inputId));
    expect(a.dayFirst, isNull);
  });

  testWidgets('the host sets the hook while shown and clears only its own', (
    t,
  ) async {
    StorySurface.onRouted = null;
    addTearDown(() => StorySurface.onRouted = null);
    await t.pumpWidget(
      app(
        ConfirmStripHost(
          strip: strip,
          ownerRefNow: () => owner,
          inputOf: (x, o) => typedStoryInput(x, o, appLanguage: 'tr'),
        ),
      ),
    );
    final mine = StorySurface.onRouted;
    expect(mine, isNotNull);
    await t.pumpWidget(const SizedBox());
    expect(StorySurface.onRouted, isNull);

    await t.pumpWidget(
      app(
        ConfirmStripHost(
          strip: strip,
          ownerRefNow: () => owner,
          inputOf: (x, o) => typedStoryInput(x, o, appLanguage: 'tr'),
        ),
      ),
    );
    Future<StoryTaken?> other(RoutedMessage r, String s) async => null;
    StorySurface.onRouted = other;
    await t.pumpWidget(const SizedBox());
    expect(StorySurface.onRouted, same(other));
  });
}
