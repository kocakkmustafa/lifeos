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
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

const _t = 'streak_days/a/d1';
const _k = 'hive/$_t';

WritePlan _plan(String key, Map<String, Object?> payload) => WriteGate.planHive(
  HiveWriteRequest(
    target: _t,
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
