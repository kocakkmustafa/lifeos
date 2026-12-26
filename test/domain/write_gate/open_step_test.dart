// L2-039 (wish of L2-041, requests/L2-038.md 18:40): a commit on a record
// with an open journal row (a cut write Recovery has not reached) resolves
// that row first or refuses, so that a repeated equal value is not set back
// by the later rollback (A-B-A).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

const _t = 'streak_days/a/d1';
const _k = 'hive/$_t';

WritePlan _plan(
  String key,
  Map<String, Object?> payload, {
  String target = _t,
}) => WriteGate.planHive(
  HiveWriteRequest(
    target: target,
    op: WriteOp.update,
    recordId: 'd1',
    payload: payload,
    kind: 'streak_day',
    source: WriteSource.ui,
    origin: WriteOrigin.confirmed,
    occurredAt: kNow - 10,
    idempotencyKey: key,
  ),
  kCtx,
).plan!;

/// One write of the records [ids] together.
WritePlan _planOf(List<String> ids, String key, String status) =>
    WriteGate.planSteps(
      StepsWriteRequest(
        kind: 'person_card',
        op: WriteOp.update,
        recordId: journalRecordIdOf(ids),
        ownerRef: 'acct:a',
        source: WriteSource.ui,
        occurredAt: kNow - 10,
        idempotencyKey: key,
        steps: [
          WriteStep(
            stepNo: 0,
            store: StoreKind.hive,
            op: WriteOp.update,
            target: _t,
            payload: {'status': status},
          ),
        ],
      ),
      kCtx,
    ).plan!;

/// A write of `done` over `none`, cut after its step: the row stays `intent`.
Future<FakeExecutor> _cutWrite() async {
  final ex = FakeExecutor()..data[_k] = {'status': 'none'};
  // Mutations: intent row (0), the step (1), applied row (2): cut before 2.
  ex.crashAtMutation = 2;
  await expectLater(
    WriteGate.commit(_plan('w1', {'status': 'done'}), ex),
    throwsA(isA<SimulatedCrash>()),
  );
  ex.crashAtMutation = null;
  expect(ex.journals['j-w1']!.status, JournalStatus.intent);
  expect(ex.data[_k], {'status': 'done'});
  return ex;
}

Future<void> _recover(FakeExecutor ex) => Recovery.run(ex, (_) async => null);

void main() {
  test(
    'the same value written again after a cut stays after Recovery',
    () async {
      final ex = await _cutWrite();
      final r = await WriteGate.commit(_plan('w2', {'status': 'done'}), ex);
      expect(r.status, WriteStatus.applied);
      expect(ex.journals['j-w1']!.status, JournalStatus.rolledBack);
      await _recover(ex);
      expect(ex.data[_k], {'status': 'done'});
      expect(ex.journals['j-w2']!.status, JournalStatus.applied);
    },
  );

  test('an open row whose target moved since is failed, nothing of it is '
      'written back, and the new write goes on', () async {
    final ex = await _cutWrite();
    ex.data[_k] = {'status': 'skipped'}; // written outside the gate
    final r = await WriteGate.commit(_plan('w2', {'status': 'done'}), ex);
    expect(r.status, WriteStatus.applied);
    expect(ex.journals['j-w1']!.status, JournalStatus.failed);
    await _recover(ex);
    expect(ex.data[_k], {'status': 'done'});
  });

  test('an open row that cannot be resolved now refuses the write and '
      'leaves everything as it is', () async {
    final ex = await _cutWrite();
    ex.breakReads = true;
    final before = ex.snapshot();
    final r = await WriteGate.commit(_plan('w2', {'status': 'done'}), ex);
    expect(r.status, WriteStatus.rejected);
    expect(r.error, kOpenStepOfRecord);
    expect(ex.snapshot(), before);
    // Still open for Recovery (compensate marks it before it reads).
    expect(ex.journals['j-w1']!.status, JournalStatus.compensating);
    expect(ex.journals.containsKey('j-w2'), isFalse);
  });

  test('an open row that also names a record this write does not lock is '
      'left to Recovery and refuses the write', () async {
    final ex = FakeExecutor()..data[_k] = {'status': 'none'};
    ex.crashAtMutation = 2;
    await expectLater(
      WriteGate.commit(_planOf(const ['d1', 'd2'], 'w1', 'done'), ex),
      throwsA(isA<SimulatedCrash>()),
    );
    ex.crashAtMutation = null;
    expect(ex.journals['j-w1']!.status, JournalStatus.intent);
    final before = ex.snapshot();
    for (final id in const ['d1', 'd2']) {
      final r = await WriteGate.commit(_planOf([id], 'w-$id', 'stale'), ex);
      expect(r.status, WriteStatus.rejected, reason: id);
      expect(r.error, kOpenStepOfRecord, reason: id);
      expect(ex.snapshot(), before, reason: id);
    }
    await _recover(ex);
    expect(ex.journals['j-w1']!.status, JournalStatus.rolledBack);
    expect(ex.data[_k], {'status': 'none'});
    final again = await WriteGate.commit(_plan('w3', {'status': 'done'}), ex);
    expect(again.status, WriteStatus.applied);
  });

  test('a write that names every record of the open row resolves it', () async {
    final ex = FakeExecutor()..data[_k] = {'status': 'none'};
    ex.crashAtMutation = 2;
    await expectLater(
      WriteGate.commit(_planOf(const ['d1', 'd2'], 'w1', 'done'), ex),
      throwsA(isA<SimulatedCrash>()),
    );
    ex.crashAtMutation = null;
    final r = await WriteGate.commit(
      _planOf(const ['d1', 'd2'], 'w2', 'done'),
      ex,
    );
    expect(r.status, WriteStatus.applied);
    expect(ex.journals['j-w1']!.status, JournalStatus.rolledBack);
    expect(ex.data[_k], {'status': 'done'});
  });

  test('an open row of another owner with the same id is left to Recovery '
      'and never blocks the write', () async {
    final ex = await _cutWrite(); // open row of acct:a, record d1
    const tb = 'streak_days/b/d1';
    final r = await WriteGate.commit(
      _plan('w2', {'status': 'done'}, target: tb),
      ex,
    );
    expect(r.status, WriteStatus.applied);
    expect(ex.journals['j-w1']!.status, JournalStatus.intent);
    expect(ex.data[_k], {'status': 'done'});
    expect(ex.data['hive/$tb'], {'status': 'done'});
  });

  test('a finished row of an erased record is no duplicate; a key of another '
      'owner never touches its open row', () async {
    final ex = FakeExecutor()..data[_k] = {'status': 'none'};
    expect(
      (await WriteGate.commit(_plan('w0', {'status': 'x'}), ex)).ok,
      isTrue,
    );
    final j = ex.journals['j-w0']!;
    ex.journals['j-w0'] = JournalEntry(
      journalId: j.journalId,
      ts: j.ts,
      source: j.source,
      origin: j.origin,
      kind: j.kind,
      op: j.op,
      recordId: '',
      occurredAt: 0,
      status: j.status,
      stepCount: j.stepCount,
      schemaVersion: j.schemaVersion,
      inverseEnc: JournalEntry.emptyInverse,
      ownerRef: j.ownerRef,
    );
    final again = await WriteGate.commit(_plan('w0', {'status': 'x'}), ex);
    expect(again.status, WriteStatus.rejected);
    expect(again.error, kKeyOfErasedTrace);

    final cut = await _cutWrite();
    final before = cut.snapshot();
    final other = await WriteGate.commit(
      _plan('w1', {'status': 'done'}, target: 'streak_days/b/d1'),
      cut,
    );
    expect(other.status, WriteStatus.rejected);
    expect(other.error, kKeyOfOtherOwner);
    expect(cut.journals['j-w1']!.status, JournalStatus.intent);
    expect(cut.snapshot(), before);
  });

  test('an undo resolves an open row of the record before it reads its '
      'targets', () async {
    final ex = FakeExecutor()..data[_k] = {'status': 'none'};
    expect(
      (await WriteGate.commit(_plan('w0', {'status': 'started'}), ex)).ok,
      isTrue,
    );
    ex.crashAtMutation = ex.mutations + 2;
    await expectLater(
      WriteGate.commit(_plan('w1', {'status': 'done'}), ex),
      throwsA(isA<SimulatedCrash>()),
    );
    ex.crashAtMutation = null;
    final u = await undoPlanned(ex, 'j-w0', ownerRef: 'acct:a', nowMs: kNow);
    expect(u.status, UndoStatus.undone);
    expect(ex.journals['j-w1']!.status, JournalStatus.rolledBack);
    expect(ex.data[_k], {'status': 'none'});
    await _recover(ex);
    expect(ex.data[_k], {'status': 'none'});
  });
}
