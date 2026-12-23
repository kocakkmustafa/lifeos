// L2-039: undo of Hive and brain journal rows through a journaled plan
// (contract requests/L2-038.md section 2): the owner key, a second undo, a
// write in between, an erased prior value, and a cut at every step of the
// undo itself (all or nothing after Recovery).
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

const _steps = [
  WriteStep(
    stepNo: 0,
    store: StoreKind.brain,
    op: WriteOp.update,
    target: 'cell/n1',
    payload: {'text': 'new'},
  ),
  WriteStep(
    stepNo: 1,
    store: StoreKind.brain,
    op: WriteOp.create,
    target: 'edge/n1-n2',
    payload: {'from': 'n1', 'to': 'n2'},
  ),
  WriteStep(
    stepNo: 2,
    store: StoreKind.brain,
    op: WriteOp.delete,
    target: 'edge/n1-n0',
  ),
];

/// A brain write of `acct:a` committed; returns the store and its states.
Future<(FakeExecutor, Map<String, String>, Map<String, String>)>
_written() async {
  final ex = FakeExecutor();
  ex.data['brain/cell/n1'] = {'text': 'old'};
  ex.data['brain/edge/n1-n0'] = {'from': 'n1', 'to': 'n0'};
  final before = ex.snapshot();
  final plan = WriteGate.planSteps(
    const StepsWriteRequest(
      kind: 'brain_note',
      op: WriteOp.update,
      recordId: 'n1',
      ownerRef: 'acct:a',
      source: WriteSource.ui,
      occurredAt: kNow - 10,
      idempotencyKey: 'w1',
      steps: _steps,
    ),
    kCtx,
  ).plan!;
  expect((await WriteGate.commit(plan, ex)).ok, isTrue);
  return (ex, before, ex.snapshot());
}

Future<UndoResult> _undo(FakeExecutor ex, String owner) =>
    undoPlanned(ex, 'j-w1', ownerRef: owner, nowMs: kNow);

void main() {
  test('undo by the owner puts every prior value back, once', () async {
    final (ex, before, _) = await _written();
    final r = await _undo(ex, 'acct:a');
    expect(r.status, UndoStatus.undone);
    expect(r.journalId, 'j-undo-j-w1');
    expect(ex.snapshot(), before);
    final row = ex.journals['j-undo-j-w1']!;
    expect(row.status, JournalStatus.applied);
    expect(row.undoOf, 'j-w1');
    expect(row.ownerRef, 'acct:a');
    expect(row.toFlatJson().toString(), isNot(contains('old')));
    final again = await _undo(ex, 'acct:a');
    expect(again.status, UndoStatus.duplicate);
    expect(ex.snapshot(), before);
  });

  test('another owner, or a row without an owner, changes nothing', () async {
    final (ex, _, after) = await _written();
    expect((await _undo(ex, 'acct:b')).status, UndoStatus.foreignOwner);
    expect((await _undo(ex, 'guest')).status, UndoStatus.foreignOwner);
    expect(ex.snapshot(), after);
    final old = ex.journals['j-w1']!;
    ex.journals['j-w1'] = JournalEntry(
      journalId: old.journalId,
      ts: old.ts,
      source: old.source,
      origin: old.origin,
      kind: old.kind,
      op: old.op,
      recordId: old.recordId,
      occurredAt: old.occurredAt,
      status: old.status,
      stepCount: old.stepCount,
      schemaVersion: old.schemaVersion,
      inverseEnc: old.inverseEnc,
    );
    expect((await _undo(ex, '')).status, UndoStatus.foreignOwner);
    expect(ex.snapshot(), after);
    expect(ex.journals.containsKey('j-undo-j-w1'), isFalse);
  });

  test('a write in between is never overwritten', () async {
    final (ex, _, _) = await _written();
    ex.data['brain/edge/n1-n2'] = {'from': 'n1', 'to': 'n9'};
    final between = ex.snapshot();
    expect((await _undo(ex, 'acct:a')).status, UndoStatus.interfered);
    expect(ex.snapshot(), between);
    expect(ex.journals.containsKey('j-undo-j-w1'), isFalse);
  });

  test('an erased prior value is not brought back', () async {
    final (ex, _, after) = await _written();
    ex.journals['j-w1'] = ex.journals['j-w1']!.copyWith(
      inverseEnc: Uint8List(0),
    );
    expect((await _undo(ex, 'acct:a')).status, UndoStatus.expired);
    expect(ex.snapshot(), after);
  });

  test('unknown row, unfinished row, a step of the main database', () async {
    final (ex, _, after) = await _written();
    expect(
      (await undoPlanned(ex, 'j-none', ownerRef: 'acct:a', nowMs: kNow)).status,
      UndoStatus.unknown,
    );
    ex.journals['j-w1'] = ex.journals['j-w1']!.copyWith(
      status: JournalStatus.rolledBack,
    );
    expect((await _undo(ex, 'acct:a')).status, UndoStatus.unknown);
    ex.journals['j-w1'] = ex.journals['j-w1']!.copyWith(
      status: JournalStatus.applied,
      inverseEnc: encodeInverse([
        {
          'stepNo': 1,
          'store': 'drift',
          'target': 'n1',
          'prior': null,
          'written': {'x': 1},
        },
      ]),
    );
    expect((await _undo(ex, 'acct:a')).status, UndoStatus.unknown);
    expect(ex.snapshot(), after);
  });

  test('a Hive write of the guest undoes by the guest only', () async {
    final ex = FakeExecutor();
    final plan = WriteGate.planHive(
      const HiveWriteRequest(
        target: 'tracker_entries/guest/e1',
        op: WriteOp.create,
        recordId: 'e1',
        payload: {'v': 1},
        kind: 'tracker_entry',
        source: WriteSource.ui,
        origin: WriteOrigin.confirmed,
        occurredAt: kNow - 10,
        idempotencyKey: 'w1',
      ),
      kCtx,
    ).plan!;
    expect((await WriteGate.commit(plan, ex)).ok, isTrue);
    expect(ex.journals['j-w1']!.ownerRef, 'guest');
    expect((await _undo(ex, 'acct:a')).status, UndoStatus.foreignOwner);
    expect(ex.data, isNotEmpty);
    expect((await _undo(ex, 'guest')).status, UndoStatus.undone);
    expect(ex.data, isEmpty);
  });

  test(
    'a cut at every step of the undo: after Recovery all or nothing',
    () async {
      final (probe, before, after) = await _written();
      final base = probe.mutations;
      await _undo(probe, 'acct:a');
      final total = probe.mutations - base;
      expect(total, greaterThan(3));
      var rolledBack = 0;
      for (var n = 0; n <= total; n++) {
        final (ex, _, _) = await _written();
        ex.crashAtMutation = ex.mutations + n;
        try {
          await _undo(ex, 'acct:a');
        } on SimulatedCrash {
          // the process died here
        }
        ex.crashAtMutation = null;
        await Recovery.run(ex, (id) async => null);
        final j = ex.journals['j-undo-j-w1'];
        if (j == null) {
          expect(ex.snapshot(), after, reason: 'n=$n no undo row');
        } else if (j.status == JournalStatus.applied) {
          expect(ex.snapshot(), before, reason: 'n=$n undone');
        } else {
          rolledBack++;
          expect(j.status, JournalStatus.rolledBack, reason: 'n=$n');
          expect(ex.snapshot(), after, reason: 'n=$n rolled back');
        }
      }
      expect(rolledBack, greaterThan(0));
    },
  );
}
