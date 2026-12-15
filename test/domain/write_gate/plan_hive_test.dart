// LIFE-099c2b3 — saf planHive: determinizm, tek hive adımı + undo, ret durumları.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'write_gate_test_support.dart';

const _t = 'tracker_entries/scope-a/e-1';

HiveWriteRequest _r({
  String target = _t,
  WriteOp op = WriteOp.update,
  String recordId = 'e-1',
  Map<String, Object?> payload = const {'value': 2, 'localSyncPending': true},
  WriteSource source = WriteSource.ui,
  WriteOrigin origin = WriteOrigin.confirmed,
  String key = 'k1',
}) => HiveWriteRequest(
  target: target,
  op: op,
  recordId: recordId,
  payload: payload,
  kind: 'tracker_entry',
  source: source,
  origin: origin,
  occurredAt: kNow - 5000,
  idempotencyKey: key,
);

void main() {
  test('aynı girdi aynı plan (toJson eşit)', () {
    final a = WriteGate.planHive(_r(), kCtx).plan!;
    final b = WriteGate.planHive(_r(), kCtx).plan!;
    expect(jsonEncode(a.toJson()), jsonEncode(b.toJson()));
    expect(a.expectedRevision, isNull);
  });

  test('tek hive adımı + tek hedefli undo + günlük biçimi', () {
    final p = WriteGate.planHive(_r(), kCtx).plan!;
    expect(p.steps, hasLength(1));
    final s = p.steps.single;
    expect(s.stepNo, 0);
    expect(s.store, StoreKind.hive);
    expect(s.op, WriteOp.update);
    expect(s.target, _t);
    expect(s.payload, {'value': 2, 'localSyncPending': true});
    expect(p.undo.targets, hasLength(1));
    expect(p.undo.targets.single.store, StoreKind.hive);
    expect(p.undo.targets.single.target, _t);
    final j = p.journal;
    expect(j.journalId, WriteGate.journalIdFor('k1'));
    expect(j.stepCount, 1);
    expect(j.schemaVersion, kJournalSchemaVersion);
    expect(j.status, JournalStatus.intent);
    expect(j.inverseEnc, JournalEntry.emptyInverse);
    expect(j.kind, 'tracker_entry');
    expect(p.idempotencyKey, 'k1');
  });

  test('delete: yüksüz tek adım, boş yük kabul', () {
    final p = WriteGate.planHive(
      _r(op: WriteOp.delete, payload: const {}),
      kCtx,
    ).plan!;
    expect(p.steps.single.op, WriteOp.delete);
    expect(p.steps.single.payload, isEmpty);
  });

  test('ret durumları', () {
    List<WriteViolation> v(HiveWriteRequest r) {
      final res = WriteGate.planHive(r, kCtx);
      expect(res.ok, isFalse);
      return res.violations;
    }

    expect(v(_r(key: ' ')), [WriteViolation.emptyIdempotencyKey]);
    expect(v(_r(recordId: '')), [WriteViolation.emptyRecordId]);
    expect(v(_r(source: WriteSource.ai, origin: WriteOrigin.unconfirmed)), [
      WriteViolation.unconfirmedAiOrigin,
    ]);
    expect(v(_r(payload: const {})), [WriteViolation.invalidRecord]);
    expect(v(_r(op: WriteOp.create, payload: const {})), [
      WriteViolation.invalidRecord,
    ]);
    for (final bad in ['x', '/a', 'a/', 'Kutu/a', 'ku tu/a', '']) {
      expect(v(_r(target: bad)), [WriteViolation.invalidRecord], reason: bad);
    }
    // AI + onaylı kabul edilir.
    expect(
      WriteGate.planHive(
        _r(source: WriteSource.ai, origin: WriteOrigin.confirmed),
        kCtx,
      ).ok,
      isTrue,
    );
  });
}
