// L2-077 — weight, body fat and circumferences behind the write gate, in the
// health records the screens read (requests/L2-038.md section 6): one
// journaled step per measure on one element of its list, cut, undo by owner
// exactly, two accounts, no gate, other elements untouched, and the chain of
// the production runtime.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/data/write_families/families_077.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';
import '../../../helpers/health_value_gate_fake.dart';

/// Cuts once before the body step or after it before applied, or runs
/// [onStep] right before the step (an account switch in a write).
class _Cut implements StoreExecutor, InverseCipherHolder {
  _Cut(this.inner);
  final DriftJournalExecutor inner;

  @override
  InverseCipher? get inverseCipher => inner.inverseCipher;
  bool beforeStep = false;
  bool beforeApplied = false;
  void Function()? onStep;

  bool _body(String t) => t.startsWith('health_v2_cache/');

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    if (_body(t)) {
      onStep?.call();
      onStep = null;
      if (beforeStep) {
        beforeStep = false;
        throw SimulatedCrash();
      }
    }
    return inner.write(s, t, p);
  }

  @override
  Future<void> delete(StoreKind s, String t) {
    if (_body(t) && beforeStep) {
      beforeStep = false;
      throw SimulatedCrash();
    }
    return inner.delete(s, t);
  }

  @override
  Future<Map<String, Object?>?> read(StoreKind s, String t) => inner.read(s, t);

  @override
  Future<void> putJournal(JournalEntry e) {
    if (beforeApplied && e.status == JournalStatus.applied) {
      beforeApplied = false;
      throw SimulatedCrash();
    }
    return inner.putJournal(e);
  }

  @override
  Future<JournalEntry?> getJournal(String id) => inner.getJournal(id);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) =>
      inner.journalByStatus(s);
  @override
  Future<bool> isStepDone(String k, int n) => inner.isStepDone(k, n);
  @override
  Future<void> markStepDone(String k, int n) => inner.markStepDone(k, n);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  late _Cut cut;
  late DriftJournaledWriter gate;
  late BodyRecordWrites writes;
  final at = DateTime(2026, 12, 24, 8, 30);

  Box<Map> box() => Hive.box<Map>(HealthRecordsStore.boxName);

  Map<String, Object?> snapshot() => {
    for (final k in box().keys) '$k': plainBodyMap(box().get(k)!),
  };

  List<Map<String, Object?>> list(String key, {String scope = 'user-a'}) =>
      bodyListOf(box().get('$scope::$key'), key);

  BodyRecordWrite w(
    String key, {
    String id = 'b1',
    String metric = 'weight',
    WriteOp op = WriteOp.create,
    double? value = 72,
    String? unit,
    String? day = '2026-12-24',
    String owner = 'acct:user-a',
  }) => BodyRecordWrite(
    ownerRef: owner,
    idempotencyKey: key,
    op: op,
    recordId: id,
    source: WriteSource.ui,
    occurredAt: at,
    metric: metric,
    value: op == WriteOp.delete ? null : value,
    unit: op == WriteOp.delete ? null : (unit ?? bodyPlaceOf(metric)?.$3),
    day: op == WriteOp.delete ? null : day,
  );

  Future<List<JournalEntry>> journalRows() async => [
    for (final s in JournalStatus.values) ...await exec.journalByStatus(s),
  ];

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_body_gate_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    await HealthRecordsStore.store.open();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor077(
        wrapExecutor044(TrackerHiveExecutor(others: FakeExecutor())),
      ),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    cut = _Cut(exec);
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    writes = BodyRecordWrites(executor: () => cut);
  });

  tearDown(() async {
    JournaledWriters.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('L2-173: without the consent a value is neither written nor changed; '
      'deleting stays open', () async {
    await writes.write(w('k-c'));
    final before = snapshot();
    final asked = bindFakeHealthGate();
    for (final op in [WriteOp.create, WriteOp.update]) {
      final r = await writes.write(
        w('k-$op', id: op == WriteOp.create ? 'b2' : 'b1', op: op, value: 80),
      );
      expect(
        (r.status, r.error),
        (WriteStatus.rejected, kHealthValueNotAllowed),
      );
    }
    expect(snapshot(), before);
    expect(asked.asked, ['user-a', 'user-a']);
    expect(
      (await writes.write(w('k-d', op: WriteOp.delete))).status,
      WriteStatus.applied,
    );
    expect(asked.asked, hasLength(2));
  });

  test('a weight is a reading of the list the health screens read; one '
      'applied row of the owner, no value in a plain column', () async {
    final r = await writes.write(w('k-c', value: 72.4));
    expect((r.status, r.error), (WriteStatus.applied, null));
    expect(r.journalId, 'j-k-c');
    final readings = await HealthRepositoryV2Impl().getBiometrics(
      'weight',
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 24),
    );
    expect(readings.map((b) => (b.id, b.value, b.unit, b.source)), [
      ('b1', 72.4, 'kg', MetricDataSource.manual),
    ]);
    expect(readings.single.timestamp, DateTime(2026, 12, 24, 8, 30));
    final rows = await journalRows();
    expect(rows.map((e) => (e.kind, e.op, e.status, e.ownerRef)), [
      (kBodyRecordKind, WriteOp.create, JournalStatus.applied, 'acct:user-a'),
    ]);
    for (final row
        in (await db
            .customSelect(
              'SELECT journal_id, kind, op, record_id, owner_ref, source, '
              'origin FROM write_journals',
            )
            .get())) {
      final text = row.data.values.join('|');
      expect(text.contains('72'), isFalse);
      expect(text.contains('weight'), isFalse);
    }
  });

  test('a body fat goes to its own list; a circumference is a record of the '
      'measurement list with only its field', () async {
    await writes.write(w('k-f', id: 'f1', metric: 'body_fat', value: 21.5));
    await writes.write(w('k-w', id: 'm1', metric: 'waist', value: 84));
    expect(list(kBodyFatList).single['value'], 21.5);
    expect(list(kBodyWeightList), isEmpty);
    final m = await HealthRepositoryV2Impl().getBodyMeasurements(
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 24),
    );
    expect(m.single.id, 'm1');
    expect(m.single.waistCm, 84);
    expect(m.single.hipsCm, isNull);
  });

  test('a replace of a circumference changes only its field of a record the '
      'screen wrote; the undo puts the record back exactly', () async {
    await HealthRepositoryV2Impl().saveBodyMeasurement(
      BodyMeasurementRecord(
        id: 'm1',
        date: DateTime(2026, 12, 24, 7),
        waistCm: 86,
        hipsCm: 98,
      ),
    );
    final before = snapshot();
    final u = await writes.write(
      w('k-u', id: 'm1', metric: 'waist', op: WriteOp.update, value: 84),
    );
    expect(u.status, WriteStatus.applied);
    final saved = list(kBodyMeasureList).single;
    expect(
      (saved['waistCm'], saved['hipsCm'], saved['date']),
      (84, 98, DateTime(2026, 12, 24, 7).toIso8601String()),
    );
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(snapshot(), before);
    // Deleting one measure never deletes a record holding another one.
    final d = await writes.write(
      w('k-d', id: 'm1', metric: 'waist', op: WriteOp.delete),
    );
    expect((d.status, d.error), (WriteStatus.rejected, 'shared'));
    expect(snapshot(), before);
  });

  test('every other element of the list stays as it was, also one the '
      'reader cannot parse; a list key that is not a list is never written '
      'over', () async {
    final odd = {'id': 'x', 'timestamp': 'not a date'};
    await HealthRecordsStore.store.put('user-a', kBodyWeightList, {
      'list': [odd, 'junk'],
    });
    await writes.write(w('k-c'));
    expect(box().get('user-a::$kBodyWeightList')!['list'], [
      odd,
      'junk',
      isA<Map>().having((m) => m['id'], 'id', 'b1'),
    ]);
    await writes.write(w('k-d', op: WriteOp.delete));
    expect(box().get('user-a::$kBodyWeightList')!['list'], [odd, 'junk']);

    await HealthRecordsStore.store.put('user-a', kBodyFatList, {
      'list': 'broken',
    });
    await expectLater(
      writes.write(w('k-f', id: 'f1', metric: 'body_fat', value: 20)),
      throwsA(anything),
    );
    expect(box().get('user-a::$kBodyFatList'), {'list': 'broken'});
    expect(
      (await exec.journalByStatus(
        JournalStatus.applied,
      )).map((e) => e.journalId),
      isNot(contains('j-k-f')),
    );
  });

  test('writes at the same time on one list lose nothing: two new readings, '
      'two fields of one record (review round 2)', () async {
    await Future.wait([
      writes.write(w('k-1', id: 'b1', value: 72)),
      writes.write(w('k-2', id: 'b2', value: 73)),
    ]);
    expect(list(kBodyWeightList).map((e) => e['id']).toSet(), {'b1', 'b2'});
    await HealthRepositoryV2Impl().saveBodyMeasurement(
      BodyMeasurementRecord(
        id: 'm1',
        date: DateTime(2026, 12, 24, 7),
        waistCm: 86,
        hipsCm: 98,
      ),
    );
    await Future.wait([
      writes.write(
        w('k-3', id: 'm1', metric: 'waist', op: WriteOp.update, value: 84),
      ),
      writes.write(
        w('k-4', id: 'm1', metric: 'hips', op: WriteOp.update, value: 96),
      ),
    ]);
    final m = list(kBodyMeasureList).single;
    expect((m['waistCm'], m['hipsCm']), (84, 96));
  });

  test('a replace of a reading keeps its other fields and its time; the value '
      "is the person's (review round 2)", () async {
    await HealthRecordsStore.store.put('user-a', kBodyWeightList, {
      'list': [
        {
          'id': 'hk',
          'timestamp': DateTime(2026, 12, 24, 6).toIso8601String(),
          'metricKey': 'weight',
          'value': 72.1,
          'unit': 'kg',
          'source': 2,
          'device': 'scale',
        },
      ],
    });
    await writes.write(w('k-u', id: 'hk', op: WriteOp.update, value: 72));
    expect(list(kBodyWeightList).single, {
      'id': 'hk',
      'timestamp': DateTime(2026, 12, 24, 6).toIso8601String(),
      'metricKey': 'weight',
      'value': 72.0,
      'unit': 'kg',
      'source': 0,
      'device': 'scale',
    });
  });

  test(
    'the same key twice writes once and answers the same journal id',
    () async {
      final a = await writes.write(w('tap'));
      final b = await writes.write(w('tap', value: 99));
      expect(b.duplicate, isTrue);
      expect(b.journalId, a.journalId);
      expect(list(kBodyWeightList).single['value'], 72);
      expect((await journalRows()).length, 1);
    },
  );

  for (final where in ['before the step', 'after the step, before applied']) {
    test('a cut $where leaves the store as before after Recovery', () async {
      await writes.write(w('k-c'));
      final before = snapshot();
      if (where.startsWith('before')) {
        cut.beforeStep = true;
      } else {
        cut.beforeApplied = true;
      }
      await expectLater(
        writes.write(w('k-u', op: WriteOp.update, value: 74)),
        throwsA(isA<SimulatedCrash>()),
      );
      await Recovery.run(exec, (_) async => null);
      expect(snapshot(), before);
      final applied = await exec.journalByStatus(JournalStatus.applied);
      expect(applied.map((r) => r.journalId), ['j-k-c']);
    });
  }

  test('a cut create is gone after Recovery', () async {
    cut.beforeApplied = true;
    await expectLater(writes.write(w('k-c')), throwsA(isA<SimulatedCrash>()));
    expect(list(kBodyWeightList), hasLength(1));
    await Recovery.run(exec, (_) async => null);
    expect(list(kBodyWeightList), isEmpty);
  });

  test('undo by the owner restores exactly; another owner is refused; undo '
      'of the create removes the reading', () async {
    await writes.write(w('k-c'));
    final before = snapshot();
    final u = await writes.write(w('k-u', op: WriteOp.update, value: 74));
    expect(list(kBodyWeightList).single['value'], 74);
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-b')).status,
      UndoStatus.foreignOwner,
    );
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(snapshot(), before);
    expect(
      (await gate.undo('j-k-c', ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(list(kBodyWeightList), isEmpty);
  });

  test('two accounts: a write for A while B is active writes nothing; a '
      'switch in the middle keeps the reading in A', () async {
    ScopeService.setCurrentUserId('user-b');
    final refused = await writes.write(w('k-a'));
    expect(
      (refused.status, refused.error),
      (WriteStatus.rejected, kBodyRecordForeignOwner),
    );
    expect(box().keys, isEmpty);

    ScopeService.setCurrentUserId('user-a');
    cut.onStep = () => ScopeService.setCurrentUserId('user-b');
    expect((await writes.write(w('k-a2'))).status, WriteStatus.applied);
    expect(list(kBodyWeightList), hasLength(1));
    expect(list(kBodyWeightList, scope: 'user-b'), isEmpty);
    expect((await exec.getJournal('j-k-a2'))!.ownerRef, 'acct:user-a');
  });

  test('no gate, a foreign unit, a bad day, an unknown measure or an update '
      'of nothing: nothing is written', () async {
    JournaledWriters.current = null;
    expect((await writes.write(w('k'))).error, kBodyRecordNoGate);
    expect(
      (await BodyRecordWrites(executor: () => null).write(w('k'))).error,
      kBodyRecordNoGate,
    );
    JournaledWriters.current = gate;
    expect((await writes.write(w('k1', unit: 'lb'))).error, 'value');
    expect((await writes.write(w('k2', value: double.nan))).error, 'value');
    expect((await writes.write(w('k3', day: '2026-02-30'))).error, 'day');
    expect((await writes.write(w('k4', day: 'yesterday'))).error, 'day');
    expect((await writes.write(w('k5', metric: 'height'))).error, 'metric');
    expect(
      (await writes.write(w('k6', id: 'none', op: WriteOp.update))).error,
      'not_found',
    );
    expect(box().keys, isEmpty);
    expect(await journalRows(), isEmpty);
  });

  test('the body executor keeps other targets for the next executor and '
      'refuses a malformed body target', () async {
    final next = FakeExecutor();
    final ex = wrapExecutor077(next);
    await ex.write(StoreKind.hive, 'tracker_entries/a/x', {'v': 1});
    expect(next.data['hive/tracker_entries/a/x'], {'v': 1});
    for (final t in [
      'health_v2_cache/a/$kBodyWeightList',
      'health_v2_cache/a/$kBodyWeightList:',
      'health_v2_cache/a/mood_list:x',
      'health_v2_cache/a/$kBodyWeightList/x',
      'health_v2_cache/a::b/$kBodyWeightList:x',
    ]) {
      await expectLater(
        ex.write(StoreKind.hive, t, {'v': 1}),
        throwsFormatException,
      );
    }
    expect(box().keys, isEmpty);
  });

  test('the production chain routes a body target to the health records '
      '(also for Recovery and undo, which use the same executor)', () async {
    final rt = WriteGateRuntime.forDatabase(db);
    const t = 'health_v2_cache/user-a/$kBodyWeightList:z';
    await rt.executor.write(StoreKind.hive, t, {'value': 1});
    expect(list(kBodyWeightList), [
      {'value': 1, 'id': 'z'},
    ]);
    expect(await rt.executor.read(StoreKind.hive, t), {'value': 1, 'id': 'z'});
  });
}
