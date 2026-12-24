// L2-039: several steps of one owner under one journal row (brain writers,
// contract requests/L2-038.md section 5); a cut at every step is all or
// nothing after Recovery; Hive journal rows carry the owner of their target.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

StepsWriteRequest _req({
  String key = 's1',
  String owner = 'acct:a',
  List<WriteStep>? steps,
}) => StepsWriteRequest(
  kind: 'brain_note',
  op: WriteOp.update,
  recordId: 'n1',
  ownerRef: owner,
  source: WriteSource.ui,
  occurredAt: kNow - 10,
  idempotencyKey: key,
  steps:
      steps ??
      const [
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
      ],
);

Future<FakeExecutor> _seeded() async {
  final ex = FakeExecutor();
  ex.data['brain/cell/n1'] = {'text': 'old'};
  ex.data['brain/edge/n1-n0'] = {'from': 'n1', 'to': 'n0'};
  return ex;
}

void main() {
  test('one journal row with the owner; all steps applied', () async {
    final ex = await _seeded();
    final plan = WriteGate.planSteps(_req(), kCtx).plan!;
    final r = await WriteGate.commit(plan, ex);
    expect(r.ok, isTrue);
    expect(ex.journals.keys, ['j-s1']);
    final j = ex.journals['j-s1']!;
    expect(j.status, JournalStatus.applied);
    expect(j.ownerRef, 'acct:a');
    expect(j.stepCount, 3);
    expect(ex.data['brain/cell/n1'], {'text': 'new'});
    expect(ex.data['brain/edge/n1-n2'], isNotNull);
    expect(ex.data.containsKey('brain/edge/n1-n0'), isFalse);
  });

  test('a cut at every step: after Recovery all of it or none of it', () async {
    final plan = WriteGate.planSteps(_req(key: 'c'), kCtx).plan!;
    final clean = await _seeded();
    final initial = clean.snapshot();
    final base = clean.mutations;
    await WriteGate.commit(plan, clean);
    final applied = clean.snapshot();
    final total = clean.mutations - base;
    expect(total, greaterThan(3));
    var rolledBack = 0;
    for (var n = 0; n <= total; n++) {
      final ex = await _seeded();
      ex.crashAtMutation = ex.mutations + n;
      try {
        await WriteGate.commit(plan, ex);
      } on SimulatedCrash {
        // the process died here
      }
      ex.crashAtMutation = null;
      await Recovery.run(ex, (id) async => null);
      final j = ex.journals['j-c'];
      final snap = ex.snapshot();
      if (j == null) {
        expect(snap, initial, reason: 'n=$n no journal');
      } else if (j.status == JournalStatus.applied) {
        expect(snap, applied, reason: 'n=$n applied');
      } else {
        rolledBack++;
        expect(j.status, JournalStatus.rolledBack, reason: 'n=$n');
        expect(snap, initial, reason: 'n=$n rolled back');
      }
    }
    expect(rolledBack, greaterThan(0));
  });

  test('refused: no owner, the main database, two stores, wrong numbers, a '
      'Hive key of another owner', () {
    PlanResult plan(StepsWriteRequest r) => WriteGate.planSteps(r, kCtx);
    expect(plan(_req(owner: '')).plan, isNull);
    WriteStep step(int no, StoreKind s, String t) => WriteStep(
      stepNo: no,
      store: s,
      op: WriteOp.create,
      target: t,
      payload: const {'x': 1},
    );
    expect(plan(_req(steps: [step(0, StoreKind.drift, 'n1')])).plan, isNull);
    expect(
      plan(
        _req(
          steps: [
            step(0, StoreKind.brain, 'cell/n1'),
            step(1, StoreKind.hive, 'box_a/a/n1'),
          ],
        ),
      ).plan,
      isNull,
    );
    expect(
      plan(_req(steps: [step(1, StoreKind.brain, 'cell/n1')])).plan,
      isNull,
    );
    expect(plan(_req(steps: const [])).plan, isNull);
    expect(
      plan(_req(steps: [step(0, StoreKind.hive, 'box_a/b/n1')])).plan,
      isNull,
    );
    expect(
      plan(_req(steps: [step(0, StoreKind.hive, 'box_a/a/n1')])).plan,
      isNotNull,
    );
  });

  test('a Hive write carries the owner of the scope in its target', () {
    HiveWriteRequest req(String scope) => HiveWriteRequest(
      target: 'tracker_entries/$scope/r1',
      op: WriteOp.create,
      recordId: 'r1',
      payload: const {'v': 1},
      kind: 'tracker_entry',
      source: WriteSource.ui,
      origin: WriteOrigin.confirmed,
      occurredAt: kNow,
      idempotencyKey: 'h-$scope',
    );
    expect(
      WriteGate.planHive(req('guest'), kCtx).plan!.journal.ownerRef,
      'guest',
    );
    expect(
      WriteGate.planHive(req('u-1'), kCtx).plan!.journal.ownerRef,
      'acct:u-1',
    );
    expect(planOf(makeReq()).journal.ownerRef, 'guest');
  });
}
