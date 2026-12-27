// L2-067 — a cost saved with a link that could not be kept: the card stops
// showing the link and says "None of these", also after a cut of the app.
// Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';

import '../../support/story/fake_origin_store.dart';
import 'confirm_strip_test.dart' show Gate, now, story;
import 'confirm_strip_view_test.dart' show app;

class _Port implements ExpenseMovementPort {
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) => c.gate.run(
    TxWrite(
      kind: 'finance_tx',
      op: c.op,
      recordId: c.recordId,
      ownerRef: c.ownerRef,
      source: c.source,
      occurredAt: c.occurredAt.millisecondsSinceEpoch,
      idempotencyKey: c.key,
    ),
    () async {},
  );

  @override
  Future<void> settle(String ownerRef, String day) async {}

  @override
  Future<Map<String, num>> spend(String o, String d, TotalPeriod p) async =>
      const {};

  @override
  Future<List<ExistingRecord>> movementsOn(String o, String d) async =>
      const [];
}

void main() {
  late Gate gate;
  late FakeOriginStore origins;
  late StoryKinds kinds;

  ConfirmStrip newStrip() {
    final strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: () => 'acct:a',
        isUndone: (j) async => gate.undone.contains(j),
        gate: () => gate,
        origins: () => origins,
      ),
      kinds: kinds,
      clock: () => now,
    );
    addTearDown(strip.dispose);
    return strip;
  }

  setUp(() {
    gate = Gate();
    origins = FakeOriginStore();
    kinds = StoryKinds.forTest([
      ExpenseKind(
        port: _Port(),
        entities: FakeEntityDirectory({
          'acct:a': const [
            EntityRef(kind: EntityKind.thing, id: 't1', label: 'buzdolabı'),
          ],
        }),
      ),
    ]);
  });

  Future<ConfirmStrip> told() async {
    final strip = newStrip();
    await strip.add(
      proposeStory(
        story('dün buzdolabı servisine 40 TL verdim'),
        kinds.all,
        now: now,
      ),
      ownerRef: 'acct:a',
    );
    return strip;
  }

  Widget view(ConfirmStrip strip) =>
      app(ConfirmStripView(strip: strip, ownerRefNow: () => 'acct:a'));

  for (final broken in [false, true]) {
    testWidgets(broken ? 'not kept: said, also after a cut' : 'kept: shown', (
      t,
    ) async {
      final strip = await told();
      await t.pumpWidget(view(strip));
      expect(find.text('buzdolabı'), findsOneWidget);
      origins.broken = broken;
      await t.tap(find.byType(FilledButton));
      await t.pumpAndSettle();

      void check() {
        expect(find.text('Saved'), findsOneWidget);
        expect(find.text('Linked to:'), findsOneWidget);
        expect(find.text('buzdolabı'), broken ? findsNothing : findsOneWidget);
        expect(
          find.text('None of these'),
          broken ? findsOneWidget : findsNothing,
        );
      }

      check();
      expect(gate.applies, 1);
      final again = newStrip();
      await again.revive(strip.logOf('acct:a'));
      expect(again.items.single.linkLost, broken);
      await t.pumpWidget(view(again));
      await t.pumpAndSettle();
      check();
    });
  }

  test('an undone item no longer says it', () async {
    final strip = await told();
    origins.broken = true;
    final id = strip.items.single.itemId;
    await strip.choose(id, ownerRefNow: 'acct:a');
    await strip.undo(id, ownerRefNow: 'acct:a');
    expect(strip.item(id)!.linkLost, isFalse);
    final again = newStrip();
    await again.revive(strip.logOf('acct:a'));
    expect(again.item(id)!.state, StripItemState.undone);
    expect(again.item(id)!.linkLost, isFalse);
  });
}
