// L2-220a: the counting of the first month hears of a new record only when a
// person confirmed it and the gate applied it once.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

WritePlan _plan(
  String key, {
  WriteOp op = WriteOp.create,
  WriteSource source = WriteSource.ui,
  WriteOrigin origin = WriteOrigin.confirmed,
  String id = 'd1',
}) => WriteGate.planHive(
  HiveWriteRequest(
    target: 'streak_days/a/$id',
    op: op,
    recordId: id,
    payload: const {'status': 'done'},
    kind: 'streak_day',
    source: source,
    origin: origin,
    occurredAt: kNow - 10,
    idempotencyKey: key,
  ),
  kCtx,
).plan!;

void main() {
  var heard = 0;
  setUp(() {
    heard = 0;
    ConfirmedEntryHook.onCreated = () => heard++;
  });
  tearDown(() => ConfirmedEntryHook.onCreated = null);

  test('a confirmed new record of a person is heard once', () async {
    final ex = FakeExecutor();
    final r = await WriteGate.commit(_plan('k1'), ex);
    expect(r.ok, isTrue);
    expect(heard, 1);
    // The same key again: duplicate, nothing new.
    await WriteGate.commit(_plan('k1'), ex);
    expect(heard, 1);
  });

  test('a change, a removal or a refused write is no new entry', () async {
    final ex = FakeExecutor()..data['hive/streak_days/a/d1'] = {'status': 'x'};
    expect((await WriteGate.commit(_plan('k2'), ex)).ok, isFalse);
    await WriteGate.commit(_plan('k3', op: WriteOp.update), ex);
    await WriteGate.commit(_plan('k4', op: WriteOp.delete), ex);
    expect(heard, 0);
  });

  test(
    'an import, an automatic step or a sync is no entry of a person',
    () async {
      final ex = FakeExecutor();
      var n = 0;
      for (final s in [
        WriteSource.import,
        WriteSource.automatic,
        WriteSource.sync,
      ]) {
        await WriteGate.commit(_plan('s$n', source: s, id: 'x${n++}'), ex);
      }
      expect(heard, 0);
      for (final s in [
        WriteSource.chat,
        WriteSource.ai,
        WriteSource.siri,
        WriteSource.widget,
      ]) {
        await WriteGate.commit(_plan('p$n', source: s, id: 'x${n++}'), ex);
      }
      expect(heard, 4);
    },
  );

  test('a listener that throws does not change the write', () async {
    ConfirmedEntryHook.onCreated = () => throw StateError('x');
    final r = await WriteGate.commit(_plan('k5'), FakeExecutor());
    expect(r.ok, isTrue);
  });

  test('nobody bound: nothing happens', () async {
    ConfirmedEntryHook.onCreated = null;
    expect((await WriteGate.commit(_plan('k6'), FakeExecutor())).ok, isTrue);
  });
}
