// L2-054 — the state of the confirm strip over the real StoryCommit, the
// measure kind and a journal in memory: one write per choose, whatever the
// person taps or sends again.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart' as merge_lib;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';

final now = DateTime(2026, 3, 10, 21);

/// Journal in memory. [hold] keeps the next write waiting until completed;
/// [throwNext] makes the next write throw after it was applied (the app was
/// cut between the write and its answer).
class Gate implements JournaledWriter {
  final rows = <String, String>{};
  final undone = <String>{};
  int applies = 0;
  Completer<void>? hold;
  bool throwNext = false;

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
    rows[id] = w.ownerRef;
    if (throwNext) {
      throwNext = false;
      throw StateError('cut after write');
    }
    return WriteResult(status: WriteStatus.applied, journalId: id);
  }

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) async {
    final owner = rows[journalId];
    if (owner == null) return const UndoResult(UndoStatus.unknown);
    if (owner != ownerRef) return const UndoResult(UndoStatus.foreignOwner);
    if (!undone.add(journalId)) return const UndoResult(UndoStatus.duplicate);
    return UndoResult(UndoStatus.undone, journalId: 'j-undo-$journalId');
  }
}

class Port implements MeasureEntryPort {
  Port(this.gate);
  final Gate gate;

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
  late ConfirmStrip strip;

  setUp(() {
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

  List<StripItem> water({String id = 'in1', String owner = 'acct:a'}) =>
      proposeStory(
        story('dün 2 litre su içtim', id: id, owner: owner),
        kinds.all,
        now: now,
      );

  test('a double tap writes once; the buttons are off while it runs', () async {
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    gate.hold = Completer<void>();
    final first = strip.choose(id, ownerRefNow: 'acct:a');
    expect(strip.isBusy(id), isTrue);
    final second = strip.choose(id, ownerRefNow: 'acct:a');
    gate.hold!.complete();
    await Future.wait([first, second]);
    expect(gate.applies, 1);
    expect(strip.item(id)!.state, StripItemState.saved);
    expect(strip.isBusy(id), isFalse);
  });

  test('an error keeps the item open with the same key: a retry writes '
      'nothing new', () async {
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    gate.throwNext = true;
    await strip.choose(id, ownerRefNow: 'acct:a');
    final failed = strip.item(id)!;
    expect(failed.state, StripItemState.open);
    expect(failed.note, StripNote.failed);
    expect(failed.attempt, 1);
    await strip.choose(id, ownerRefNow: 'acct:a');
    expect(gate.applies, 1);
    expect(strip.item(id)!.state, StripItemState.saved);
    expect(strip.item(id)!.note, StripNote.duplicate);
  });

  test(
    'the same input sent again is not added again, also after a save',
    () async {
      await strip.add(water(), ownerRef: 'acct:a');
      final id = strip.items.single.itemId;
      await strip.choose(id, ownerRefNow: 'acct:a');
      await strip.add(water(), ownerRef: 'acct:a');
      expect(strip.items, hasLength(1));
      expect(strip.item(id)!.state, StripItemState.saved);
      expect(gate.applies, 1);
    },
  );

  test(
    'the same thing from a second input is merged into one open item',
    () async {
      List<StripItem> coffee(String id) => proposeStory(
        story('dün kahveye 250 lira verdim', id: id),
        kinds.all,
        now: now,
      );
      await strip.add(coffee('in1'), ownerRef: 'acct:a');
      await strip.add(coffee('in2'), ownerRef: 'acct:a');
      final open = strip.itemsOf('acct:a');
      expect(open, hasLength(1));
      expect(open.single.alternatives, hasLength(2));
    },
  );

  test('split: a merged reading of another input becomes its own item; '
      'both can be saved, each once', () async {
    List<StripItem> coffee(String id) => proposeStory(
      story('dün kahveye 250 lira verdim', id: id),
      kinds.all,
      now: now,
    );
    await strip.add(coffee('in1'), ownerRef: 'acct:a');
    await strip.add(coffee('in2'), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    strip.split(id, 1);
    expect(strip.items, hasLength(2));
    expect(strip.items.first.itemId, id);
    expect(strip.items.first.alternatives, hasLength(1));
    expect(strip.items.last.input.inputId, 'in2');
    expect(gate.applies, 0);
    strip.split(id, 1); // nothing left to split
    expect(strip.items, hasLength(2));
  });

  test('an item being saved is not merged into; its answer stays', () async {
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    gate.hold = Completer<void>();
    final saving = strip.choose(id, ownerRefNow: 'acct:a');
    await strip.add(water(id: 'in2'), ownerRef: 'acct:a');
    expect(strip.isBusy(id), isTrue, reason: 'the save still runs');
    gate.hold!.complete();
    await saving;
    expect(strip.item(id)!.state, StripItemState.saved);
    expect(strip.item(id)!.alternatives, hasLength(1));
    expect(strip.items.where((i) => i.input.inputId == 'in2'), hasLength(1));
    expect(gate.applies, 1);
  });

  group('the strip changes while a merge runs', () {
    late ConfirmStrip held;
    late Completer<void> release;
    var calls = 0;
    setUp(() {
      calls = 0;
      release = Completer<void>();
      held = ConfirmStrip(
        commit: StoryCommit(
          kinds: kinds,
          activeOwner: () => 'acct:a',
          isUndone: (j) async => gate.undone.contains(j),
          gate: () => gate,
        ),
        kinds: kinds,
        clock: () => now,
        merge:
            (
              open,
              incoming, {
              required kinds,
              required ownerRef,
              required now,
            }) async {
              // The second merge waits: the person acts meanwhile.
              if (++calls == 2) await release.future;
              return merge_lib.mergeIncoming(
                open,
                incoming,
                kinds: kinds,
                ownerRef: ownerRef,
                now: now,
              );
            },
      );
    });
    List<StripItem> coffee(String id) => proposeStory(
      story('dün kahveye 250 lira verdim', id: id),
      kinds.all,
      now: now,
    );
    Object? amountOf(StripItem i) =>
        i.proposal.fields.firstWhere((f) => f.key == 'amount').value;

    test('saved meanwhile: the new input is not lost', () async {
      await held.add(water(), ownerRef: 'acct:a');
      final id = held.items.single.itemId;
      final adding = held.add(water(id: 'in2'), ownerRef: 'acct:a');
      await held.choose(id, ownerRefNow: 'acct:a');
      release.complete();
      await adding;
      expect(held.item(id)!.state, StripItemState.saved);
      expect(
        held.items.where((i) => i.input.inputId == 'in2'),
        hasLength(1),
        reason: 'the second input stays on the strip',
      );
      expect(gate.applies, 1);
    });

    test(
      'fixed meanwhile: the fix stays, the old value never comes back',
      () async {
        await held.add(coffee('in1'), ownerRef: 'acct:a');
        final id = held.items.single.itemId;
        final adding = held.add(coffee('in2'), ownerRef: 'acct:a');
        const fixed = Money(30000, 'TRY');
        held.fix(id, 'amount', fixed);
        expect(amountOf(held.item(id)!), fixed);
        release.complete();
        await adding;
        expect(amountOf(held.item(id)!), fixed);
        // Nothing of the second input is lost either.
        expect(
          held.items.any(
            (i) =>
                i.input.inputId == 'in2' ||
                i.alternatives.any((a) => a.input.inputId == 'in2'),
          ),
          isTrue,
        );
      },
    );
  });

  test('no notice after dispose', () async {
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    gate.hold = Completer<void>();
    final saving = strip.choose(id, ownerRefNow: 'acct:a');
    strip.dispose();
    gate.hold!.complete();
    await saving; // no error
  });

  test('items of another owner are neither added, shown nor written', () async {
    await strip.add(water(owner: 'acct:b'), ownerRef: 'acct:a');
    expect(strip.items, isEmpty);
    await strip.add(water(), ownerRef: 'acct:a');
    expect(strip.itemsOf('acct:b'), isEmpty);
    final id = strip.items.single.itemId;
    await strip.choose(id, ownerRefNow: 'acct:b');
    expect(strip.item(id)!.note, StripNote.foreignOwner);
    expect(strip.item(id)!.state, StripItemState.open);
    expect(gate.applies, 0);
  });

  test(
    'undo only for a saved item with a journal row; reopen gives a new key',
    () async {
      await strip.add(water(), ownerRef: 'acct:a');
      final id = strip.items.single.itemId;
      expect(canUndo(strip.item(id)!), isFalse);
      await strip.undo(id, ownerRefNow: 'acct:a');
      expect(gate.undone, isEmpty);
      await strip.choose(id, ownerRefNow: 'acct:a');
      final saved = strip.item(id)!;
      expect(canUndo(saved), isTrue);
      await strip.undo(id, ownerRefNow: 'acct:b');
      expect(strip.item(id)!.note, StripNote.foreignOwner);
      expect(strip.item(id)!.state, StripItemState.saved);
      await strip.undo(id, ownerRefNow: 'acct:a');
      expect(strip.item(id)!.state, StripItemState.undone);
      expect(gate.undone, {saved.journalId});
      expect(canUndo(strip.item(id)!), isFalse);
      strip.reopen(id);
      final again = strip.item(id)!;
      expect(again.state, StripItemState.open);
      expect(again.attempt, 2);
      await strip.choose(id, ownerRefNow: 'acct:a');
      expect(gate.applies, 2);
      expect(gate.rows.keys.toSet(), hasLength(2));
    },
  );

  test(
    'drop writes nothing; a dropped item is neither fixed nor chosen',
    () async {
      await strip.add(water(), ownerRef: 'acct:a');
      final id = strip.items.single.itemId;
      strip.drop(id);
      expect(strip.item(id)!.state, StripItemState.dropped);
      strip.fix(id, 'value', const Quantity(3, 'l'));
      await strip.choose(id, ownerRefNow: 'acct:a');
      expect(gate.applies, 0);
      expect(strip.item(id)!.state, StripItemState.dropped);
    },
  );

  test(
    'restore after a restart finds saved and undone items by their keys',
    () async {
      await strip.add(water(), ownerRef: 'acct:a');
      final id = strip.items.single.itemId;
      await strip.choose(id, ownerRefNow: 'acct:a');
      // A new strip after the app was closed: the same input comes again.
      final fresh = ConfirmStrip(
        commit: StoryCommit(
          kinds: kinds,
          activeOwner: () => 'acct:a',
          isUndone: (j) async => gate.undone.contains(j),
          gate: () => gate,
        ),
        kinds: kinds,
        clock: () => now,
      );
      await fresh.add(water(), ownerRef: 'acct:a');
      await fresh.restore(
        isApplied: (j) async => gate.rows.containsKey(j),
        isUndone: (j) async => gate.undone.contains(j),
      );
      expect(fresh.item(id)!.state, StripItemState.saved);
      expect(canUndo(fresh.item(id)!), isTrue);
      await fresh.choose(id, ownerRefNow: 'acct:a');
      expect(gate.applies, 1);
    },
  );

  test('clearSettled keeps open items only', () async {
    await strip.add(water(), ownerRef: 'acct:a');
    await strip.add(
      proposeStory(story('3 litre su içtim', id: 'in3'), kinds.all, now: now),
      ownerRef: 'acct:a',
    );
    expect(strip.items, hasLength(2));
    await strip.choose(strip.items.first.itemId, ownerRefNow: 'acct:a');
    strip.clearSettled();
    expect(strip.items, hasLength(1));
    expect(strip.items.single.state, StripItemState.open);
  });

  test('conflict choice only on an open item', () async {
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    strip.setConflict(id, ConflictChoice.replace);
    expect(strip.item(id)!.conflict, ConflictChoice.replace);
    strip.drop(id);
    strip.setConflict(id, ConflictChoice.keepExisting);
    expect(strip.item(id)!.conflict, ConflictChoice.replace);
  });

  group('minorOf', () {
    test('plain, decimal and grouped amounts', () {
      expect(minorOf('250', 'TRY'), 25000);
      expect(minorOf('250,50', 'TRY'), 25050);
      expect(minorOf('250.5', 'TRY'), 25050);
      expect(minorOf('1.250,50', 'TRY'), 125050);
      expect(minorOf('1,250.50', 'USD'), 125050);
      expect(minorOf('1.250', 'TRY'), 125000);
      expect(minorOf('12,500,000', 'USD'), 1250000000);
      expect(minorOf(' 40 ', 'USD'), 4000);
      expect(minorOf('500', 'JPY'), 500);
    });

    test('asked, never rounded', () {
      expect(minorOf('', 'TRY'), isNull);
      expect(minorOf('abc', 'TRY'), isNull);
      expect(minorOf('-5', 'TRY'), isNull);
      expect(minorOf('0', 'TRY'), isNull);
      expect(minorOf('1,234', 'TRY'), 123400);
      expect(minorOf('2.555', 'TRY'), 255500);
      expect(minorOf('2,5555', 'TRY'), isNull);
      expect(minorOf('500,5', 'JPY'), isNull);
      expect(minorOf('1.2.3', 'TRY'), isNull);
      expect(minorOf('1,25.50', 'USD'), isNull);
      expect(minorOf('1.250.50,5', 'TRY'), isNull);
      expect(minorOf('12.500', 'KWD'), isNull); // 12.5 or 12500: asked
      expect(minorOf('12.5', 'KWD'), 12500);
      expect(minorOf('1234567890123', 'TRY'), isNull);
      // A first thousands group never starts with 0: half a unit or a typo.
      expect(minorOf('0.500', 'USD'), isNull);
      expect(minorOf('0,250', 'TRY'), isNull);
      expect(minorOf('0.500,00', 'TRY'), isNull);
      expect(minorOf('0.50', 'USD'), 50);
    });
  });

  test('numberOf', () {
    expect(numberOf('2'), 2);
    expect(numberOf('2,5'), 2.5);
    expect(numberOf('0.75'), 0.75);
    expect(numberOf('0'), isNull);
    expect(numberOf('x'), isNull);
    expect(numberOf('1.2.3'), isNull);
  });

  test('day and time keys, money words', () {
    expect(dayKeyOf(DateTime(2026, 3, 9, 23)), '2026-03-09');
    expect(timeKeyOf(7, 5), '07:05');
    expect(formatMoney(const Money(25050, 'TRY'), 'tr'), contains('250,50'));
    expect(formatMoney(const Money(500, 'JPY'), 'en'), contains('500'));
    expect(formatMoney(const Money(500, 'JPY'), 'en'), isNot(contains('.')));
    expect(currencyDigits('JPY'), 0);
    expect(currencyDigits('TRY'), 2);
  });
}
