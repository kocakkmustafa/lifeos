// L2-055 — the confirm switch in the real chat: a clear sentence turns asking
// off, the next clear expense is saved and marked, an unclear one still asks,
// and a sentence turns asking on again. Invented data.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/story/confirm_switch.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'chat_strip_desk_harness.dart';

void main() {
  final desk = ChatDesk();
  final en = lookupAppLocalizations(const Locale('en'));
  setUp(desk.setUp);
  tearDown(desk.tearDown);

  /// Sends a command: an answer comes, no strip item.
  Future<void> ask(WidgetTester t, String text, String answer) async {
    await t.enterText(find.byKey(const ValueKey('chat-input')), text);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await ChatDesk.settleUntil(t, find.text(answer), rounds: 100);
    expect(find.text(answer), findsOne);
  }

  testWidgets('off by a sentence, a clear expense is saved, an unclear one '
      'asks, on again by a sentence', (t) async {
    // Tall: the list builds only what is seen.
    t.view.physicalSize = const Size(800, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await desk.openChat(t);
    await ask(t, "don't ask before saving", en.confirmSwitchSaidOff);
    expect(ChatDesk.save(), findsNothing);
    expect(await t.runAsync(() => ConfirmSwitch.askFirst('guest')), isFalse);

    await desk.send(t, 'spent 25 dollars on a taxi');
    await ChatDesk.settleUntil(t, find.text(en.stripSavedWithoutAsking));
    expect(find.text(en.stripSavedWithoutAsking), findsOne);
    expect(ChatDesk.undo(), findsOne);
    expect(ChatDesk.save(), findsNothing);
    expect(find.text(en.confirmSwitchCardOn), findsOne);

    await desk.send(t, 'spent about 60 dollars on shoes');
    await ChatDesk.settleUntil(t, ChatDesk.save());
    expect(find.text(en.stripSavedWithoutAsking), findsOne);

    for (final (n, said) in [
      "spent 25 dollars on a taxi, don't save this",
      'spent 25 dollars on a taxi. Ask me first',
      'every day I spent 25 dollars on a taxi',
      'spent 25.12.2026 dollars on a taxi',
    ].indexed) {
      await desk.send(t, said);
      await ChatDesk.settle(t);
      expect(
        find.text(en.stripSavedWithoutAsking),
        findsOne,
        reason: '$n: $said',
      );
    }

    await ask(t, 'ask before saving', en.confirmSwitchSaidOn);
    expect(await t.runAsync(() => ConfirmSwitch.askFirst('guest')), isTrue);
    await desk.closeChat(t);
  });

  testWidgets('while the strip is off the sentence is no command', (t) async {
    StoryStripSources.debugKinds = null;
    await desk.openChat(t);
    await t.enterText(
      find.byKey(const ValueKey('chat-input')),
      "don't ask before saving",
    );
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await ChatDesk.settle(t);
    expect(find.text(en.confirmSwitchSaidOff), findsNothing);
    expect(await t.runAsync(() => ConfirmSwitch.askFirst('guest')), isTrue);
    await desk.closeChat(t);
  });
}
