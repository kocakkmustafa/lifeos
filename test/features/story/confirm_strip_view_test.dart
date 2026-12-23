// L2-054 — the strip on screen: three acts while open, a visible undo once
// saved, only the owner of now, the fix sheet, very large text.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'confirm_strip_test.dart' show Gate, Port, now, story;

Widget app(
  Widget child, {
  double scale = 1,
  Locale locale = const Locale('en'),
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  ),
);

void main() {
  late Gate gate;
  late StoryKinds kinds;
  late ConfirmStrip strip;
  var owner = 'acct:a';

  setUp(() {
    owner = 'acct:a';
    gate = Gate();
    kinds = StoryKinds.forTest([ExpenseKind(), MeasureKind(port: Port(gate))]);
    strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: () => 'acct:a',
        isUndone: (j) async => gate.undone.contains(j),
        gate: () => gate,
      ),
      kinds: kinds,
      clock: () => now,
    );
  });

  Future<String> addWater({String text = 'dün 2 litre su içtim'}) async {
    await strip.add(
      proposeStory(story(text), kinds.all, now: now),
      ownerRef: 'acct:a',
    );
    return strip.items.last.itemId;
  }

  Widget view() => ConfirmStripView(strip: strip, ownerRefNow: () => owner);

  testWidgets(
    'open: save, fix, drop; saved: undo visible; undone: save again',
    (t) async {
      final id = await addWater();
      await t.pumpWidget(app(view()));
      expect(find.byKey(ValueKey('strip-save-$id')), findsOneWidget);
      expect(find.byKey(ValueKey('strip-fix-$id')), findsOneWidget);
      expect(find.byKey(ValueKey('strip-drop-$id')), findsOneWidget);
      expect(find.byKey(ValueKey('strip-undo-$id')), findsNothing);

      await t.tap(find.byKey(ValueKey('strip-save-$id')));
      await t.pumpAndSettle();
      expect(gate.applies, 1);
      expect(find.byKey(ValueKey('strip-save-$id')), findsNothing);
      expect(find.byKey(ValueKey('strip-undo-$id')), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await t.tap(find.byKey(ValueKey('strip-undo-$id')));
      await t.pumpAndSettle();
      expect(gate.undone, hasLength(1));
      expect(find.byKey(ValueKey('strip-undo-$id')), findsNothing);
      expect(find.byKey(ValueKey('strip-again-$id')), findsOneWidget);

      await t.tap(find.byKey(ValueKey('strip-again-$id')));
      await t.pumpAndSettle();
      expect(find.byKey(ValueKey('strip-save-$id')), findsOneWidget);
    },
  );

  testWidgets('keep separately is offered on a merged item only', (t) async {
    final id = await addWater();
    await t.pumpWidget(app(view()));
    expect(find.byKey(ValueKey('strip-split-$id')), findsNothing);
    for (final inp in ['c1', 'c2']) {
      await strip.add(
        proposeStory(
          story('dün kahveye 250 lira verdim', id: inp),
          kinds.all,
          now: now,
        ),
        ownerRef: 'acct:a',
      );
    }
    await t.pump();
    final merged = strip.items.last.itemId;
    expect(strip.items, hasLength(2));
    await t.tap(find.byKey(ValueKey('strip-split-$merged')));
    await t.pumpAndSettle();
    expect(strip.items, hasLength(3));
    expect(find.byKey(ValueKey('strip-split-$merged')), findsNothing);
  });

  testWidgets('tap targets at least 48 dp', (t) async {
    final h = t.ensureSemantics();
    await addWater();
    await t.pumpWidget(app(view()));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    h.dispose();
  });

  testWidgets('while a save runs every act of the item is off', (t) async {
    final id = await addWater();
    await t.pumpWidget(app(view()));
    gate.hold = Completer<void>();
    await t.tap(find.byKey(ValueKey('strip-save-$id')));
    await t.pump();
    for (final k in ['save', 'fix', 'drop']) {
      final b = t.widget<ButtonStyleButton>(
        find.byKey(ValueKey('strip-$k-$id')),
      );
      expect(b.onPressed, isNull, reason: k);
    }
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gate.hold!.complete();
    await t.pumpAndSettle();
    expect(gate.applies, 1);
  });

  testWidgets('drop removes the acts and writes nothing', (t) async {
    final id = await addWater();
    await t.pumpWidget(app(view()));
    await t.tap(find.byKey(ValueKey('strip-drop-$id')));
    await t.pumpAndSettle();
    expect(find.byKey(ValueKey('strip-save-$id')), findsNothing);
    expect(find.byKey(ValueKey('strip-undo-$id')), findsNothing);
    expect(gate.applies, 0);
  });

  testWidgets('the owner changed: nothing of the old owner is shown', (
    t,
  ) async {
    final id = await addWater();
    await t.pumpWidget(app(view()));
    expect(find.byKey(ValueKey('strip-item-$id')), findsOneWidget);
    owner = 'acct:b';
    strip.header = const [];
    await t.pump();
    expect(find.byKey(ValueKey('strip-item-$id')), findsNothing);
  });

  testWidgets('a tap while the owner changed writes nothing', (t) async {
    final id = await addWater();
    await t.pumpWidget(app(view()));
    owner = 'acct:b';
    await t.tap(find.byKey(ValueKey('strip-save-$id')));
    await t.pumpAndSettle();
    expect(gate.applies, 0);
  });

  testWidgets('fix: a typed amount replaces the value, nothing is written', (
    t,
  ) async {
    final id = await addWater();
    await t.pumpWidget(app(view()));
    await t.tap(find.byKey(ValueKey('strip-fix-$id')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('strip-field-text')), '3');
    await t.tap(find.byKey(const ValueKey('strip-field-done')));
    await t.pumpAndSettle();
    final v = strip.item(id)!.proposal.field('value')?.value;
    expect(v, isA<Quantity>());
    expect((v! as Quantity).value, 3);
    expect(gate.applies, 0);
  });

  testWidgets(
    'very large text on a small screen: no overflow, acts reachable',
    (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final id = await addWater();
      await t.pumpWidget(app(view(), scale: 2));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.ensureVisible(find.byKey(ValueKey('strip-save-$id')));
      await t.tap(find.byKey(ValueKey('strip-save-$id')));
      await t.pumpAndSettle();
      expect(gate.applies, 1);
      expect(find.byKey(ValueKey('strip-undo-$id')), findsOneWidget);
    },
  );

  testWidgets('every one of the 14 languages builds the strip', (t) async {
    await addWater();
    for (final l in AppLocalizations.supportedLocales) {
      await t.pumpWidget(app(view(), locale: l));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: '$l');
      expect(find.byType(FilledButton), findsOneWidget, reason: '$l');
    }
  });
}
