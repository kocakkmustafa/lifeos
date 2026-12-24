// L2-055 — the strip with the confirm switch off: a listed item is saved
// without a tap, once, marked in the journal as not confirmed, with its
// undo; everything else waits for the person.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/no_confirm.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';

import '../../application/story/no_confirm_test.dart' show readyList;
import 'confirm_strip_view_test.dart' show app;

final now = DateTime(2026, 3, 10, 21);

/// Journal in memory that keeps the origin of every row.
class Gate implements JournaledWriter {
  final rows = <String, TxWrite>{};
  final undone = <String>{};
  int applies = 0;
  Completer<void>? hold;

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) async {
    final h = hold;
    if (h != null) await h.future;
    final id = 'j-${w.idempotencyKey}';
    if (rows.containsKey(id)) {
      return WriteResult(
        status: WriteStatus.applied,
        journalId: id,
        duplicate: true,
      );
    }
    await apply();
    applies++;
    rows[id] = w;
    return WriteResult(status: WriteStatus.applied, journalId: id);
  }

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) async {
    final w = rows[journalId];
    if (w == null) return const UndoResult(UndoStatus.unknown);
    if (w.ownerRef != ownerRef) {
      return const UndoResult(UndoStatus.foreignOwner);
    }
    if (!undone.add(journalId)) return const UndoResult(UndoStatus.duplicate);
    return UndoResult(UndoStatus.undone, journalId: 'j-undo-$journalId');
  }
}

/// The measure port as the app's would be: the context's origin goes into
/// the journal row.
class Port implements MeasureEntryPort {
  @override
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required MeasureType type,
    required Quantity value,
    required String day,
  }) => c.gate.run(
    TxWrite(
      kind: 'health_entry',
      op: c.op,
      recordId: c.recordId,
      ownerRef: c.ownerRef,
      source: c.source,
      origin: c.origin,
      occurredAt: c.occurredAt.millisecondsSinceEpoch,
      idempotencyKey: c.key,
    ),
    () async {},
  );

  @override
  Future<Map<String, num>> total(String o, String d, MeasureType t) async =>
      const {};
}

StoryInput story(String text, {String id = 'in1', String owner = 'acct:a'}) =>
    StoryInput(
      inputId: id,
      text: text,
      ownerRef: owner,
      writtenAt: now,
      appLanguage: 'tr',
      profileCurrency: 'TRY',
    );

void main() {
  late Gate gate;
  late StoryKinds kinds;
  late String active;
  late DateTime clockNow;
  Future<bool> Function(String)? askFirst;

  ConfirmStrip newStrip({bool ready = true, StripMerge? merge}) => ConfirmStrip(
    commit: StoryCommit(
      kinds: kinds,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    ),
    kinds: kinds,
    clock: () => clockNow,
    askFirst: askFirst,
    autoSaveKinds: ready ? readyList : null,
    merge: merge,
  );

  setUp(() {
    gate = Gate();
    active = 'acct:a';
    clockNow = now;
    kinds = StoryKinds.forTest([ExpenseKind(), MeasureKind(port: Port())]);
    askFirst = (_) async => false;
  });

  List<StripItem> items(String text, {String id = 'in1'}) =>
      proposeStory(story(text, id: id), kinds.all, now: now);

  const water = 'dün 2 litre su içtim';

  test('switch off: a listed item is saved once, marked, with its undo; the '
      'journal row is not confirmed, and the gate undoes it', () async {
    final strip = newStrip();
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    final it = strip.items.single;
    expect(it.state, StripItemState.saved);
    expect(gate.applies, 1);
    expect(strip.savedWithoutAsking(it.itemId), isTrue);
    expect(canUndo(it), isTrue);
    final row = gate.rows[it.journalId]!;
    expect(row.origin, WriteOrigin.unconfirmed);
    expect(row.source, WriteSource.chat);
    // A tap after it finds the same write: no second record.
    await strip.choose(it.itemId, ownerRefNow: 'acct:a');
    expect(gate.applies, 1);
    // From the history (the strip let go of it): the gate's undo by the
    // journal id of the row takes it back.
    strip.clearSettled();
    final r = await gate.undo(it.journalId!, ownerRef: 'acct:a');
    expect(r.status, UndoStatus.undone);
  });

  test('switch off: the strip undo takes it back and the mark goes', () async {
    final strip = newStrip();
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    final id = strip.items.single.itemId;
    await strip.undo(id, ownerRefNow: 'acct:a');
    expect(strip.item(id)!.state, StripItemState.undone);
    expect(strip.savedWithoutAsking(id), isFalse);
    // Opened again and the same input sent again: its id is known, so it
    // is not new (attempt 2 alone stops too: no_confirm_test). A tap saves
    // it as a confirmed write, not marked.
    strip.reopen(id);
    await strip.add(
      items(water, id: 'in1'),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(strip.item(id)!.state, StripItemState.open);
    await strip.choose(id, ownerRefNow: 'acct:a');
    final saved = strip.item(id)!;
    expect(saved.state, StripItemState.saved);
    expect(strip.savedWithoutAsking(id), isFalse);
    expect(gate.rows[saved.journalId]!.origin, WriteOrigin.confirmed);
    expect(gate.applies, 2);
  });

  test(
    'switch on, no switch, or a switch that fails: nothing is written',
    () async {
      for (final ask in <Future<bool> Function(String)?>[
        (_) async => true,
        null,
        (_) async => throw StateError('store'),
      ]) {
        askFirst = ask;
        final strip = newStrip();
        await strip.add(
          items(water),
          ownerRef: 'acct:a',
          reading: StoryReading.words,
        );
        expect(strip.items.single.state, StripItemState.open);
      }
      expect(gate.applies, 0);
    },
  );

  test('the switch is read for the owner of the input', () async {
    final asked = <String>[];
    askFirst = (o) async {
      asked.add(o);
      return o != 'acct:a';
    };
    final strip = newStrip();
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(asked, ['acct:a']);
    expect(gate.applies, 1);
  });

  test('switch off but not read from the words alone: asks', () async {
    final strip = newStrip();
    await strip.add(items(water), ownerRef: 'acct:a');
    await strip.add(
      items(water, id: 'in2'),
      ownerRef: 'acct:a',
      reading: StoryReading.model,
    );
    expect(gate.applies, 0);
  });

  test(
    'switch off: an item that does not pass the rule waits for a tap',
    () async {
      final strip = newStrip();
      // The amount of coffee is not said.
      await strip.add(
        items('dün kahve aldım'),
        ownerRef: 'acct:a',
        reading: StoryReading.words,
      );
      expect(strip.items.single.state, StripItemState.open);
      expect(gate.applies, 0);
    },
  );

  test('switch off: the same input sent again after a restart writes '
      'nothing new', () async {
    final strip = newStrip();
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 1);
    // A new strip after a restart, the same input: the same key, so the
    // gate answers duplicate, never a second record.
    final again = newStrip();
    await again.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 1);
    expect(again.items.single.state, StripItemState.saved);
    expect(again.savedWithoutAsking(again.items.single.itemId), isFalse);
  });

  test(
    'switch off: another account signed in meanwhile gets nothing',
    () async {
      final strip = newStrip();
      active = 'acct:b';
      await strip.add(
        items(water),
        ownerRef: 'acct:a',
        reading: StoryReading.words,
      );
      expect(gate.applies, 0);
      expect(strip.items.single.state, StripItemState.open);
    },
  );

  test('switch off: an item the person taps while it is read is written '
      'once', () async {
    final hold = Completer<bool>();
    askFirst = (_) => hold.future;
    final strip = newStrip();
    final adding = strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    await Future<void>.delayed(Duration.zero);
    final id = strip.items.single.itemId;
    await strip.choose(id, ownerRefNow: 'acct:a');
    hold.complete(false);
    await adding;
    expect(gate.applies, 1);
    expect(strip.savedWithoutAsking(id), isFalse);
    expect(gate.rows.values.single.origin, WriteOrigin.confirmed);
  });

  test('switch off: a bulk input asks for every item', () async {
    final strip = newStrip();
    final many = [
      for (final (n, t) in [
        'dün 1 litre su içtim',
        'dün 2 litre su içtim',
        'dün 3 litre su içtim',
        'dün 4 litre su içtim',
      ].indexed)
        ...items(t).map((i) => i.copyWith(itemId: 'in1:$n')),
    ];
    await strip.add(many, ownerRef: 'acct:a', reading: StoryReading.words);
    expect(strip.items, hasLength(4));
    expect(gate.applies, 0);
  });

  test('with the list of today nothing is saved without asking', () async {
    final strip = newStrip(ready: false);
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(strip.items.single.state, StripItemState.open);
    expect(gate.applies, 0);
  });

  test('while another write runs, a new item asks', () async {
    final strip = newStrip();
    await strip.add(items(water), ownerRef: 'acct:a');
    final first = strip.items.single.itemId;
    gate.hold = Completer<void>();
    final tap = strip.choose(first, ownerRefNow: 'acct:a');
    await strip.add(
      items('dün 7 saat uyudum', id: 'in2'),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    gate.hold!.complete();
    gate.hold = null;
    await tap;
    expect(gate.applies, 1);
    expect(
      strip.items.where((i) => i.state == StripItemState.open),
      hasLength(1),
    );
  });

  test('a note processed again later is never saved without asking', () async {
    final strip = newStrip();
    await strip.withoutAutoSave(
      () => strip.add(
        items(water),
        ownerRef: 'acct:a',
        reading: StoryReading.words,
      ),
    );
    expect(strip.items.single.state, StripItemState.open);
    // The hold ends with the call.
    await strip.add(
      items('dün 7 saat uyudum', id: 'in2'),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 1);
  });

  test('items kept apart after three changed merges are not saved without '
      'asking (no twin check ran on them)', () async {
    late ConfirmStrip strip;
    var n = 0;
    strip = newStrip(
      merge:
          (
            open,
            incoming, {
            required kinds,
            required ownerRef,
            required now,
          }) async {
            if (strip.items.isEmpty) return [...open, ...incoming];
            // The strip changes during every merge.
            final x = strip.items.first.itemId;
            strip.fix(x, 'value', Quantity(1000.0 + n++, 'ml'));
            return [...open, ...incoming];
          },
    );
    await strip.add(
      items('dün 3 litre su içtim', id: 'in0'),
      ownerRef: 'acct:a',
    );
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(n, greaterThanOrEqualTo(3));
    expect(strip.items, hasLength(2));
    expect(gate.applies, 0);
  });

  test('a tap that ends while the switch is read: the same words of a new '
      'input ask (their twin check ran before that record)', () async {
    final askHold = Completer<bool>();
    askFirst = (_) => askHold.future;
    final strip = newStrip();
    await strip.add(items(water), ownerRef: 'acct:a');
    final a = strip.items.single.itemId;
    gate.hold = Completer<void>();
    final tap = strip.choose(a, ownerRefNow: 'acct:a');
    final adding = strip.add(
      items(water, id: 'in2'),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    await Future<void>.delayed(Duration.zero);
    gate.hold!.complete();
    gate.hold = null;
    await tap;
    askHold.complete(false);
    await adding;
    expect(gate.applies, 1);
    expect(strip.items.last.state, StripItemState.open);
  });

  test('the same values twice in one input: the first is saved, the second '
      'asks', () async {
    final strip = newStrip();
    final one = items(water).single;
    await strip.add(
      [one, one.copyWith(itemId: '${one.itemId}:b')],
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 1);
    expect(strip.items.last.state, StripItemState.open);
    // Two different values of one input are both saved.
    final other = newStrip();
    await other.add(
      [
        ...items('dün 3 litre su içtim', id: 'in3'),
        ...items(
          'dün 7 saat uyudum',
          id: 'in3',
        ).map((i) => i.copyWith(itemId: 'in3:sleep')),
      ],
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 3);
  });

  test('processed on another day than written: asks', () async {
    clockNow = now.add(const Duration(hours: 4));
    final strip = newStrip();
    await strip.add(
      items(water),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 0);
  });

  testWidgets('the strip says the item was saved without asking and keeps '
      'its undo; a tapped item says saved', (tester) async {
    final strip = newStrip();
    await tester.runAsync(
      () => strip.add(
        items(water),
        ownerRef: 'acct:a',
        reading: StoryReading.words,
      ),
    );
    await tester.pumpWidget(
      app(ConfirmStripView(strip: strip, ownerRefNow: () => 'acct:a')),
    );
    expect(find.text('Saved without asking'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    final id = strip.items.single.itemId;
    await tester.runAsync(() => strip.undo(id, ownerRefNow: 'acct:a'));
    await tester.pump();
    expect(find.text('Saved without asking'), findsNothing);
  });
}
