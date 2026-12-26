// L2-071 — a sign that means more than one currency ("$") is asked, and the
// answer is one tap away: the currency the store keeps, when the sign can
// mean it. Nothing is answered without the tap. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';

import 'confirm_strip_test.dart' show Gate, now;
import 'confirm_strip_view_test.dart' show app;

void main() {
  late ConfirmStrip strip;

  setUp(() {
    final gate = Gate();
    final kinds = StoryKinds.forTest([ExpenseKind(), BudgetKind()]);
    strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: () => 'guest',
        isUndone: (j) async => gate.undone.contains(j),
        gate: () => gate,
      ),
      kinds: kinds,
      clock: () => now,
    );
  });

  Future<String> tell(
    String text, {
    String kept = 'USD',
    bool chosen = false,
  }) async {
    await strip.add(
      proposeStory(
        StoryInput(
          inputId: 'in-1',
          text: text,
          ownerRef: 'guest',
          writtenAt: now,
          appLanguage: 'en',
          profileCurrency: kept,
          currencyChosen: chosen,
        ),
        strip.kinds.all,
        now: now,
      ),
      ownerRef: 'guest',
    );
    return strip.items.single.itemId;
  }

  Widget view() => ConfirmStripView(strip: strip, ownerRefNow: () => 'guest');
  Finder chip(String id) => find.byKey(ValueKey('strip-currency-$id'));
  Money? amount() =>
      strip.items.single.proposal.field('amount')?.value as Money?;

  for (final text in [
    r'set a monthly fuel budget of $400',
    r'set a monthly fuel budget of 400$',
    r'I paid $400 for the car service',
  ]) {
    testWidgets('one tap answers the currency: $text', (t) async {
      final id = await tell(text);
      await t.pumpWidget(app(view()));
      expect(find.text('Currency: not said'), findsOneWidget);
      expect(amount(), const Money(40000, currencyAsked));
      expect(strip.items.single.canChoose, isFalse, reason: 'asked first');

      await t.tap(chip(id));
      await t.pumpAndSettle();
      expect(amount(), const Money(40000, 'USD'));
      expect(find.text('Currency: not said'), findsNothing);
      expect(chip(id), findsNothing);
      expect(strip.items.single.canChoose, isTrue);
    });
  }

  testWidgets('the same card in Turkish', (t) async {
    final id = await tell(r'set a monthly fuel budget of $400');
    await t.pumpWidget(app(view(), locale: const Locale('tr')));
    expect(find.text('Para birimi: söylenmedi'), findsOneWidget);
    expect(chip(id), findsOneWidget);
  });

  testWidgets('a store the sign cannot mean is never offered', (t) async {
    final id = await tell(r'set a monthly fuel budget of $400', kept: 'EUR');
    await t.pumpWidget(app(view()));
    expect(chip(id), findsNothing);
    expect(strip.items.single.canChoose, isFalse);
  });

  testWidgets('a chosen currency the sign can mean is not asked', (t) async {
    final id = await tell(r'set a monthly fuel budget of $400', chosen: true);
    await t.pumpWidget(app(view()));
    expect(amount(), const Money(40000, 'USD'));
    expect(chip(id), findsNothing);
    expect(strip.items.single.canChoose, isTrue);
  });

  for (final (sign, code) in [
    ('€', 'EUR'),
    ('£', 'GBP'),
    ('₺', 'TRY'),
    (r'R$', 'BRL'),
    (r'US$', 'USD'),
  ]) {
    for (final money in ['${sign}400', '400 $sign', '400$sign']) {
      testWidgets('a sign with one meaning is taken: $money', (t) async {
        await tell('set a monthly fuel budget of $money', kept: code);
        await t.pumpWidget(app(view()));
        expect(amount(), Money(40000, code));
        expect(find.text('Currency: not said'), findsNothing);
        expect(strip.items.single.canChoose, isTrue);
      });

      testWidgets('and in an expense: $money', (t) async {
        await tell('I paid $money for the car service', kept: code);
        await t.pumpWidget(app(view()));
        expect(amount(), Money(40000, code));
        expect(strip.items.single.canChoose, isTrue);
      });
    }
  }

  testWidgets('the chip is a full tap target that names what it sets', (
    t,
  ) async {
    final h = t.ensureSemantics();
    await tell(r'set a monthly fuel budget of $400');
    await t.pumpWidget(app(view()));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    expect(find.bySemanticsLabel('Currency: USD'), findsOneWidget);
    h.dispose();
  });
}
