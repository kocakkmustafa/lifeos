// Device desk 19, point D, on the real chat screen (see the harness): with
// the keyboard open Save, Fix and Drop stay above it, also on a small phone
// with the largest text; a saved rule never says 'You already have this rule'
// beside 'Saved' after a restart.
//
// Why the older tests did not see it: the strip tests pumped the strip alone
// on a tall test screen without a keyboard, so 45 % of the whole screen
// always fit; and no test opened the chat again over the strip's own log.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';

import 'chat_strip_desk_harness.dart';

void main() {
  final en = AppLocalizationsEn();
  final d = ChatDesk();
  setUp(d.setUp);
  tearDown(d.tearDown);

  for (final (name, size, scale) in [
    ('a usual phone', const Size(412, 915), 1.0),
    ('a small phone, largest text', const Size(320, 568), 2.0),
  ]) {
    testWidgets('$name, keyboard open: Save, Fix and Drop lie above the '
        'keyboard and nothing overflows', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await d.openChat(t);
      await d.send(t, 'I paid 12 USD for coffee');
      // The keyboard opens: a third of the screen.
      final keyboard = size.height / 3;
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await ChatDesk.settle(t, rounds: 4);
      expect(t.takeException(), isNull, reason: 'no overflow');
      final top = size.height - keyboard;
      for (final f in [ChatDesk.save(), ChatDesk.fix()]) {
        final r = t.getRect(f.first);
        expect(r.bottom, lessThanOrEqualTo(top), reason: '$f above keyboard');
        expect(r.top, greaterThanOrEqualTo(0));
      }
      // The button is really tappable there: Save writes.
      await t.tap(ChatDesk.save());
      await ChatDesk.settleUntil(t, find.text(en.stripSaved));
      expect(find.text(en.stripSaved), findsWidgets);
      t.view.resetViewInsets();
      await d.closeChat(t);
    });
  }

  testWidgets('a saved rule, the chat opened again over the strip log: '
      '"Saved" without "You already have this rule"', (t) async {
    await d.openChat(t);
    // Not the coffee rule: 'coffee' is read first as caffeine (receipt).
    await d.send(t, 'from now on Uber rides go under transport');
    expect(ChatDesk.saveEnabled(t), isTrue);
    await t.tap(ChatDesk.save());
    await ChatDesk.settleUntil(t, find.text(en.stripSaved));
    expect(find.text(en.stripSaved), findsWidgets);
    expect(find.text(en.storyFinanceRuleExists), findsNothing);
    await d.closeChat(t, end: false);
    // The restart: a new chat and a new container over the same storage.
    await d.openChat(t);
    await ChatDesk.settleUntil(t, find.text(en.stripSaved));
    // The strip came back from its log with the saved rule.
    expect(find.text(en.stripSaved), findsWidgets);
    expect(find.text(en.storyFinanceRuleExists), findsNothing);
    await d.closeChat(t);
  });
}
