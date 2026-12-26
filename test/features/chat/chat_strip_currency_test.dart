// Device desk 19, point A, on the real chat screen (see the harness): a fresh
// guest with no finance profile, AI off, writes money with a NAMED currency
// and can save it; a bare "$" without a chosen profile is asked, never
// guessed; Fix > Amount with a visible currency and Done takes it.
//
// Why the older tests did not see it: they gave the chat
// `currencyCodeProvider.overrideWith(...)`, a value at once; on the phone the
// provider is auto-dispose, nothing listened to it, and the chat read it once
// while it was still loading (null).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';

import 'chat_strip_desk_harness.dart';

void main() {
  final en = AppLocalizationsEn();
  final d = ChatDesk();
  setUp(d.setUp);
  tearDown(d.tearDown);

  Future<int> movements() async =>
      (await d.db.select(d.db.financeTransactions).get()).length;

  for (final text in [
    'I paid 12 USD for coffee',
    'I paid 400 dollars for rent',
  ]) {
    testWidgets('"$text": the named currency needs no profile; Save writes '
        'one movement', (t) async {
      await d.openChat(t);
      await d.send(t, text);
      expect(ChatDesk.save(), findsOneWidget);
      expect(find.text(en.stripCurrencyUnclear), findsNothing);
      expect(ChatDesk.saveEnabled(t), isTrue);
      await t.tap(ChatDesk.save());
      await ChatDesk.settleUntil(t, find.text(en.stripSaved));
      expect(find.text(en.stripSaved), findsWidgets);
      expect(await t.runAsync(movements), 1);
      expect(d.network, isFalse);
      await d.closeChat(t);
    });
  }

  testWidgets('a bare "\$12" without a chosen profile is asked, never '
      'guessed; Fix > Amount with USD and Done takes it', (t) async {
    await d.openChat(t);
    await d.send(t, 'I paid \$12 for coffee');
    expect(ChatDesk.save(), findsOneWidget);
    expect(ChatDesk.saveEnabled(t), isFalse, reason: 'asked, not guessed');
    expect(await t.runAsync(movements), 0);
    await t.tap(ChatDesk.fix());
    await ChatDesk.settle(t, rounds: 3);
    // The cursor goes to the asked currency, not to the amount.
    TextField field(String k) => t.widget<TextField>(find.byKey(ValueKey(k)));
    expect(field('strip-field-currency').autofocus, isTrue);
    expect(field('strip-field-text').autofocus, isFalse);
    // The amount field: the number and a visible currency.
    await t.enterText(find.byKey(const ValueKey('strip-field-text')), '12');
    await t.enterText(
      find.byKey(const ValueKey('strip-field-currency')),
      'USD',
    );
    await t.tap(find.byKey(const ValueKey('strip-field-done')));
    await ChatDesk.settle(t);
    expect(find.text(en.stripCurrencyUnclear), findsNothing);
    expect(ChatDesk.saveEnabled(t), isTrue);
    await t.tap(ChatDesk.save());
    await ChatDesk.settleUntil(t, find.text(en.stripSaved));
    expect(find.text(en.stripSaved), findsWidgets);
    // Written in the chosen currency (the store refuses any other one).
    expect(find.text('\$12.00'), findsOneWidget);
    expect(await t.runAsync(movements), 1);
    await d.closeChat(t);
  });

  testWidgets('Fix > Amount on a named amount: Done with the currency shown '
      'keeps it saveable', (t) async {
    await d.openChat(t);
    await d.send(t, 'I paid 12 USD for coffee');
    await t.tap(ChatDesk.fix());
    await ChatDesk.settle(t, rounds: 3);
    final cur = t.widget<TextField>(
      find.byKey(const ValueKey('strip-field-currency')),
    );
    expect(cur.controller!.text, 'USD');
    await t.tap(find.byKey(const ValueKey('strip-field-done')));
    await ChatDesk.settle(t);
    expect(find.text(en.stripCurrencyUnclear), findsNothing);
    expect(ChatDesk.saveEnabled(t), isTrue);
    await d.closeChat(t);
  });
}
