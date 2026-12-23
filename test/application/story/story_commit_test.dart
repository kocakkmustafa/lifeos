// L2-062 — choose, undo, restore and merge with the measure kind over a fake
// gate (the Hive gate with journal ids, W1, is not in yet).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final now = DateTime(2026, 3, 10, 21);

/// Journal in memory: one row per key, undo with the owner key.
class FakeGate implements JournaledWriter {
  final rows = <String, String>{}; // journalId -> owner
  final undone = <String>{};

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) async {
    final id = 'j-${w.idempotencyKey}';
    if (rows.containsKey(id)) {
      return WriteResult(
        status: WriteStatus.applied,
        journalId: id,
        duplicate: true,
      );
    }
    await apply();
    rows[id] = w.ownerRef;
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

/// A gate whose first write of a key is rolled back; the key stays spent.
class RollbackOnceGate extends FakeGate {
  final spent = <String>{};

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) async {
    final id = 'j-${w.idempotencyKey}';
    if (spent.contains(id)) {
      return WriteResult(
        status: WriteStatus.rolledBack,
        journalId: id,
        duplicate: true,
      );
    }
    if (rows.isEmpty && spent.isEmpty) {
      spent.add(id);
      return WriteResult(status: WriteStatus.rolledBack, journalId: id);
    }
    return super.run(w, apply);
  }
}

/// A gate that never checks the owner key on undo.
class OpenGate extends FakeGate {
  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) async {
    if (!rows.containsKey(journalId)) {
      return const UndoResult(UndoStatus.unknown);
    }
    if (!undone.add(journalId)) return const UndoResult(UndoStatus.duplicate);
    return UndoResult(UndoStatus.undone, journalId: 'j-undo-$journalId');
  }
}

/// Day entries over the fake gate; totals as the Today tiles would sum them.
class FakeMeasurePort implements MeasureEntryPort {
  FakeMeasurePort(this.gate);
  final FakeGate gate;
  final entries = <String, (String, MeasureType, double, String)>{};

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
    () async => entries['j-${c.key}'] = (c.ownerRef, type, value.value, day),
  );

  @override
  Future<Map<String, num>> total(
    String ownerRef,
    String day,
    MeasureType t,
  ) async {
    var sum = 0.0;
    entries.forEach((jid, e) {
      if (!gate.undone.contains(jid) &&
          e.$1 == ownerRef &&
          e.$2 == t &&
          e.$4 == day) {
        sum += e.$3;
      }
    });
    return sum == 0 ? const {} : {t.unit: sum};
  }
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
  late FakeGate gate;
  late FakeMeasurePort port;
  late MeasureKind measure;
  late StoryKinds kinds;
  late StoryCommit commit;
  late String active;

  setUp(() {
    active = 'acct:a';
    gate = FakeGate();
    port = FakeMeasurePort(gate);
    measure = MeasureKind(port: port);
    kinds = StoryKinds.forTest([ExpenseKind(), measure]);
    commit = StoryCommit(
      kinds: kinds,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    );
  });

  Future<Map<String, Map<String, num>>> totals() => readTotals(
    measure.totals,
    const TotalQuery(ownerRef: 'acct:a', day: '2026-03-09'),
  );

  test('water and sleep: choose, totals, undo, totals back', () async {
    final items = proposeStory(
      story('dün 2 litre su içtim, dün gece 7 saat uyudum'),
      kinds.all,
      now: now,
    );
    expect(items, hasLength(2));
    final t0 = await totals();
    final a = await commit.choose(items[0], ownerRefNow: 'acct:a', now: now);
    expect(a.state, StripItemState.saved);
    expect((await totals())['water.day'], {'ml': 2000});
    expect(gate.rows, hasLength(1));
    final again = await commit.choose(items[0], ownerRefNow: 'acct:a');
    expect(again.note, StripNote.duplicate);
    expect(gate.rows, hasLength(1));
    final foreign = await commit.undo(a, ownerRefNow: 'acct:b');
    expect(foreign.note, StripNote.foreignOwner);
    expect((await totals())['water.day'], {'ml': 2000});
    final u = await commit.undo(a, ownerRefNow: 'acct:a');
    expect(u.state, StripItemState.undone);
    expect(await totals(), t0);
    expect(
      (await commit.undo(u, ownerRefNow: 'acct:a')).note,
      StripNote.duplicate,
    );
  });

  test('another account signed in before the write: nothing written, also '
      'when the port and gate never check the owner', () async {
    final items = proposeStory(
      story('dün 2 litre su içtim, dün 250 TL harcadım'),
      kinds.all,
      now: now,
    );
    expect(items, hasLength(2));
    active = 'acct:b';
    for (final it in items) {
      final r = await commit.choose(it, ownerRefNow: 'acct:a', now: now);
      expect(r.note, StripNote.foreignOwner, reason: it.proposal.kindId);
      expect(r.state, StripItemState.open);
    }
    expect(gate.rows, isEmpty);
  });

  test('another account signed in before the undo: nothing undone, also '
      'when the gate never checks the owner', () async {
    final open = OpenGate();
    final c = StoryCommit(
      kinds: kinds,
      activeOwner: () => active,
      isUndone: (j) async => open.undone.contains(j),
      gate: () => open,
    );
    final item = proposeStory(
      story('dün 2 litre su içtim'),
      kinds.all,
      now: now,
    ).single;
    final saved = await c.choose(item, ownerRefNow: 'acct:a', now: now);
    expect(saved.state, StripItemState.saved);
    active = 'acct:b';
    final r = await c.undo(saved, ownerRefNow: 'acct:a');
    expect(r.note, StripNote.foreignOwner);
    expect(open.undone, isEmpty);
  });

  test('a repeated key whose journal row was undone is answered undone, '
      'never saved', () async {
    final item = proposeStory(
      story('dün 2 litre su içtim'),
      kinds.all,
      now: now,
    ).single;
    final saved = await commit.choose(item, ownerRefNow: 'acct:a', now: now);
    await commit.undo(saved, ownerRefNow: 'acct:a');
    final again = await commit.choose(item, ownerRefNow: 'acct:a', now: now);
    expect(again.state, StripItemState.undone);
    expect(again.note, StripNote.duplicate);
    expect((await totals())["water.day"], isEmpty);
  });

  test('a rolled-back key is spent: the retry takes a new key and writes '
      'once, never "saved" with nothing written', () async {
    final rb = RollbackOnceGate();
    final c = StoryCommit(
      kinds: kinds,
      activeOwner: () => active,
      isUndone: (j) async => rb.undone.contains(j),
      gate: () => rb,
    );
    final item = proposeStory(
      story('dün 2 litre su içtim'),
      kinds.all,
      now: now,
    ).single;
    final first = await c.choose(item, ownerRefNow: 'acct:a', now: now);
    expect(first.note, StripNote.failed);
    expect(first.state, StripItemState.open);
    expect(first.attempt, 2);
    // The same key again would be answered rolledBack + duplicate.
    final same = await c.choose(item, ownerRefNow: 'acct:a', now: now);
    expect(same.state, isNot(StripItemState.saved));
    final retry = await c.choose(first, ownerRefNow: 'acct:a', now: now);
    expect(retry.state, StripItemState.saved);
    expect(rb.rows, hasLength(1));
    // Restore finds attempt 2 past the failed attempt 1.
    final back = await c.restore(
      [item],
      isApplied: (j) async => rb.rows.containsKey(j),
      isUndone: (j) async => rb.undone.contains(j),
    );
    expect(back.single.state, StripItemState.saved);
    expect(back.single.attempt, 2);
  });

  test('choose on a saved item says duplicate and writes nothing', () async {
    final item = proposeStory(
      story('dün 2 litre su içtim'),
      kinds.all,
      now: now,
    ).single;
    final saved = await commit.choose(item, ownerRefNow: 'acct:a', now: now);
    final again = await commit.choose(saved, ownerRefNow: 'acct:a', now: now);
    expect(again.note, StripNote.duplicate);
    expect(gate.rows, hasLength(1));
  });

  test(
    'prepare runs the async step of a kind after propose and after a fix',
    () async {
      final prep = _Preparing();
      final c = StoryCommit(
        kinds: StoryKinds.forTest([prep, measure]),
        activeOwner: () => active,
        isUndone: (_) async => false,
        gate: () => gate,
      );
      final item = proposeStory(story('dün 250 TL harcadım'), [
        prep,
        measure,
      ], now: now).single;
      final ready = await c.prepare(item, now);
      expect(prep.owners, ['acct:a']);
      expect(ready.proposal.field('note')?.value, 'prepared 1');
      expect(ready.itemId, item.itemId);
      final fixed = c.fix(ready, 'note', 'market', now);
      final again = await c.prepare(fixed, now);
      expect(again.proposal.field('note')?.value, 'prepared 2');
      // Another account signed in: nothing of theirs is read.
      active = 'acct:b';
      final foreign = await c.prepare(item, now);
      expect(foreign.note, StripNote.foreignOwner);
      expect(prep.owners, hasLength(2));
      // A kind without the step is shown as proposed.
      final water = proposeStory(story('dün 2 litre su içtim'), [
        measure,
      ], now: now).single;
      active = 'acct:a';
      expect(await c.prepare(water, now), same(water));
    },
  );

  test('restore finds saved and undone items by their keys', () async {
    final items = proposeStory(
      story('dün 2 litre su içtim'),
      kinds.all,
      now: now,
    );
    final saved = await commit.choose(items.single, ownerRefNow: 'acct:a');
    Future<bool> applied(String j) async => gate.rows.containsKey(j);
    Future<bool> isUndone(String j) async => gate.undone.contains(j);
    var r = await commit.restore(items, isApplied: applied, isUndone: isUndone);
    expect(r.single.state, StripItemState.saved);
    expect(r.single.journalId, saved.journalId);
    await commit.undo(saved, ownerRefNow: 'acct:a');
    r = await commit.restore(items, isApplied: applied, isUndone: isUndone);
    expect(r.single.state, StripItemState.undone);
    final second = await commit.choose(
      commit.reopen(r.single),
      ownerRefNow: 'acct:a',
    );
    expect(second.attempt, 2);
    r = await commit.restore(items, isApplied: applied, isUndone: isUndone);
    expect(r.single.state, StripItemState.saved);
    expect(r.single.attempt, 2);
  });

  test(
    'switch of alternative keeps the id; fix of a saved item does nothing',
    () async {
      final i = story('dün 2 litre su içtim');
      final one = proposeStory(i, kinds.all, now: now).single;
      final two = one.copyWith(
        alternatives: [...one.alternatives, ...one.alternatives],
      );
      final s = commit.switchAlternative(two, 1, now);
      expect(s.shown, 1);
      expect(s.itemId, one.itemId);
      expect(commit.switchAlternative(two, 5, now).shown, 0);
      final saved = await commit.choose(one, ownerRefNow: 'acct:a');
      expect(
        commit.fix(saved, 'value', const Quantity(1, 'ml'), now),
        same(saved),
      );
      expect(commit.drop(saved), same(saved));
    },
  );

  test('an invalid value gives a problem, never a silent correction', () {
    final one = proposeStory(
      story('dün 2 litre su içtim'),
      kinds.all,
      now: now,
    ).single;
    final bad = commit.fix(one, 'value', const Quantity(-1, 'ml'), now);
    expect(bad.problems, contains(const FieldProblem('value', 'notPositive')));
    expect(bad.canChoose, isFalse);
    final unit = commit.fix(one, 'value', const Quantity(2, 'h'), now);
    expect(unit.problems, contains(const FieldProblem('value', 'unit')));
    final future = commit.fix(one, 'day', '2026-03-11', now);
    expect(future.problems, contains(const FieldProblem('day', 'future')));
  });

  test(
    'merge: the same expense from a second input becomes an alternative; '
    'a saved twin becomes a conflict that writes nothing by default',
    () async {
      final port = _TwinPort();
      final expense = ExpenseKind(port: port);
      final k = StoryKinds.forTest([expense, measure]);
      final first = proposeStory(story('dün 250 TL harcadım'), k.all, now: now);
      final second = proposeStory(
        story('dün markette 250 TL harcadım', id: 'in2'),
        k.all,
        now: now,
      );
      final merged = await mergeIncoming(
        first,
        second,
        kinds: k,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(merged, hasLength(1));
      expect(merged.single.alternatives, hasLength(2));
      expect(merged.single.alternatives[1].input.inputId, 'in2');

      port.saved = [
        ExistingRecord(
          recordId: 'r1',
          kindId: 'expense',
          summary: movementSummary(
            false,
            const Money(25000, 'TRY'),
            '2026-03-09',
          ),
        ),
      ];
      final conflict = await mergeIncoming(
        const [],
        second,
        kinds: k,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(conflict.single.duplicate, DuplicateVerdict.likely);
      expect(conflict.single.canChoose, isFalse);
      final both = conflict.single.copyWith(conflict: ConflictChoice.keepBoth);
      expect(both.canChoose, isTrue);
      // Another owner's items are never merged or compared.
      final other = await mergeIncoming(
        first,
        second,
        kinds: k,
        ownerRef: 'acct:b',
        now: now,
      );
      expect(other, hasLength(2));
      expect(other[1].duplicate, DuplicateVerdict.none);
    },
  );

  test('merge: two equal amounts in ONE story stay two items, both '
      'written', () async {
    final p = _GatePort();
    final k = StoryKinds.forTest([ExpenseKind(port: p), measure]);
    final c = StoryCommit(
      kinds: k,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    );
    final items = proposeStory(
      story('dün kahveye 50 TL harcadım, dün simite 50 TL harcadım'),
      k.all,
      now: now,
    );
    expect(items, hasLength(2));
    final merged = await mergeIncoming(
      const [],
      items,
      kinds: k,
      ownerRef: 'acct:a',
      now: now,
    );
    expect(merged, hasLength(2));
    for (final it in merged) {
      expect(it.canChoose, isTrue);
      expect(
        (await c.choose(it, ownerRefNow: 'acct:a', now: now)).state,
        StripItemState.saved,
      );
    }
    expect(p.written, 2);
  });

  test('split: a merged item of two inputs is taken apart; both are '
      'written, each once, under their own keys', () async {
    final p = _GatePort();
    final k = StoryKinds.forTest([ExpenseKind(port: p), measure]);
    final c = StoryCommit(
      kinds: k,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    );
    final first = proposeStory(
      story('dün kahveye 50 TL harcadım'),
      k.all,
      now: now,
    );
    final second = proposeStory(
      story('dün öğle yemeğine 50 TL harcadım', id: 'in2'),
      k.all,
      now: now,
    );
    final merged = await mergeIncoming(
      first,
      second,
      kinds: k,
      ownerRef: 'acct:a',
      now: now,
    );
    expect(merged, hasLength(1));
    final shownSecond = c.switchAlternative(merged.single, 1, now);
    expect(c.split(merged.single, 2, now), isNull);
    expect(
      c.split(
        merged.single.copyWith(
          alternatives: [merged.single.alternatives.first],
        ),
        0,
        now,
      ),
      isNull,
    );
    final (rest, taken) = c.split(shownSecond, 1, now)!;
    expect(rest.alternatives.single.input.inputId, 'in1');
    expect(rest.shown, 0);
    expect(taken.alternatives.single.input.inputId, 'in2');
    expect(taken.itemId, isNot(rest.itemId));
    final a = await c.choose(rest, ownerRefNow: 'acct:a', now: now);
    final b = await c.choose(taken, ownerRefNow: 'acct:a', now: now);
    expect(a.state, StripItemState.saved);
    expect(b.state, StripItemState.saved);
    expect(a.journalId, isNot(b.journalId));
    expect(p.written, 2);
    // Chosen again: no third record.
    await c.choose(b, ownerRefNow: 'acct:a', now: now);
    expect(p.written, 2);
  });

  test('a failed expense write (rolled back whole, no row) keeps its key: '
      'after four failures and a restart the saved record is found, a new '
      'choose writes nothing more', () async {
    final p = _GatePort(failFirst: 4);
    final k = StoryKinds.forTest([ExpenseKind(port: p), measure]);
    final c = StoryCommit(
      kinds: k,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    );
    final item = proposeStory(
      story('dün kahveye 50 TL harcadım'),
      k.all,
      now: now,
    ).single;
    var it = item;
    for (var i = 0; i < 4; i++) {
      it = await c.choose(it, ownerRefNow: 'acct:a', now: now);
      expect(it.note, StripNote.failed);
      expect(it.attempt, 1);
    }
    it = await c.choose(it, ownerRefNow: 'acct:a', now: now);
    expect(it.state, StripItemState.saved);
    expect(p.written, 1);
    // The draft kept the item from before the failures.
    final back = await c.restore(
      [item],
      isApplied: (j) async => gate.rows.containsKey(j),
      isUndone: (j) async => gate.undone.contains(j),
    );
    expect(back.single.state, StripItemState.saved);
    await c.choose(back.single, ownerRefNow: 'acct:a', now: now);
    await c.choose(item, ownerRefNow: 'acct:a', now: now);
    expect(p.written, 1);
  });

  test('restart after a split: the merged item comes back as two, the '
      'written one saved, the other open; nothing is written twice', () async {
    final p = _GatePort();
    final k = StoryKinds.forTest([ExpenseKind(port: p), measure]);
    final c = StoryCommit(
      kinds: k,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    );
    Future<List<StripItem>> rebuilt() => mergeIncoming(
      proposeStory(story('dün kahveye 50 TL harcadım'), k.all, now: now),
      proposeStory(
        story('dün öğle yemeğine 50 TL harcadım', id: 'in2'),
        k.all,
        now: now,
      ),
      kinds: k,
      ownerRef: 'acct:a',
      now: now,
    );
    final merged = (await rebuilt()).single;
    final (_, taken) = c.split(merged, 1, now)!;
    await c.choose(taken, ownerRefNow: 'acct:a', now: now);
    expect(p.written, 1);
    final back = await c.restore(
      await rebuilt(),
      isApplied: (j) async => gate.rows.containsKey(j),
      isUndone: (j) async => gate.undone.contains(j),
    );
    expect(back, hasLength(2));
    expect(back[0].state, StripItemState.open);
    expect(back[0].alternatives.single.input.inputId, 'in1');
    expect(back[1].state, StripItemState.saved);
    expect(back[1].alternatives.single.input.inputId, 'in2');
    await c.choose(back[1], ownerRefNow: 'acct:a', now: now);
    expect(p.written, 1);
    await c.choose(back[0], ownerRefNow: 'acct:a', now: now);
    expect(p.written, 2);
  });

  test('an example story never becomes an alternative, and an example '
      'alternative shown or split off is never written', () async {
    final p = _GatePort();
    final k = StoryKinds.forTest([ExpenseKind(port: p), measure]);
    final c = StoryCommit(
      kinds: k,
      activeOwner: () => active,
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    );
    final typed = proposeStory(story('dün 250 TL harcadım'), k.all, now: now);
    final example = proposeStory(
      StoryInput(
        inputId: 'ex1',
        text: 'dün 250 TL harcadım',
        ownerRef: 'acct:a',
        writtenAt: now,
        origin: StoryOrigin.example,
        appLanguage: 'tr',
        profileCurrency: 'TRY',
      ),
      k.all,
      now: now,
    );
    final merged = await mergeIncoming(
      typed,
      example,
      kinds: k,
      ownerRef: 'acct:a',
      now: now,
    );
    expect(merged, hasLength(2));
    // Built by hand as a merged item: the example alternative is refused.
    final both = typed.single.copyWith(
      alternatives: [
        ...typed.single.alternatives,
        ...example.single.alternatives,
      ],
    );
    final shown = c.switchAlternative(both, 1, now);
    expect(shown.canChoose, isFalse);
    expect(
      (await c.choose(shown, ownerRefNow: 'acct:a', now: now)).note,
      StripNote.rejected,
    );
    final (_, taken) = c.split(both, 1, now)!;
    expect(taken.canChoose, isFalse);
    expect(
      (await c.choose(taken, ownerRefNow: 'acct:a', now: now)).note,
      StripNote.rejected,
    );
    expect(p.written, 0);
  });
}

/// Movements over the shared fake gate; the first [failFirst] writes fail as
/// the main database gate fails: rolled back whole, no row kept.
class _GatePort implements ExpenseMovementPort {
  _GatePort({this.failFirst = 0});
  int failFirst;
  var written = 0;
  @override
  Future<List<ExistingRecord>> movementsOn(String o, String d) async =>
      const [];
  @override
  Future<void> settle(String o, String d) async {}
  @override
  Future<Map<String, num>> spend(String o, String d, TotalPeriod p) async =>
      const {};
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async {
    if (failFirst > 0) {
      failFirst--;
      return WriteResult(status: WriteStatus.failed, journalId: 'j-${c.key}');
    }
    return c.gate.run(
      TxWrite(
        kind: 'finance_movement',
        op: c.op,
        recordId: c.recordId,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: c.key,
      ),
      () async => written++,
    );
  }
}

class _TwinPort implements ExpenseMovementPort {
  List<ExistingRecord> saved = const [];
  @override
  Future<List<ExistingRecord>> movementsOn(String o, String d) async => saved;
  @override
  Future<void> settle(String o, String d) async {}
  @override
  Future<Map<String, num>> spend(String o, String d, TotalPeriod p) async =>
      const {};
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async => const WriteResult(status: WriteStatus.failed);
}

class _Preparing extends ExpenseKind implements KindPrepare {
  final owners = <String>[];

  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    owners.add(ownerRef);
    return p.withField('note', 'prepared ${owners.length}');
  }
}
