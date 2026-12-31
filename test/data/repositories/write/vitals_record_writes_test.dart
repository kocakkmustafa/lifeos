// L2-078 — pulse and blood pressure behind the write gate, in the health
// records the screens read (requests/L2-038.md section 6): a pulse is one
// journaled step, a pressure ONE journaled write of two steps (upper and
// lower, one id, one time), written, changed, undone and cut together;
// a pair the wrong way round or out of range writes nothing; two accounts, no
// gate, other elements untouched. All numbers are invented.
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
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/data/write_families/families_077.dart';
import 'package:lifeos/data/write_families/families_078.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';
import '../../../helpers/health_value_gate_fake.dart';

/// Cuts once before the [cutAt]-th vitals step of a write, or after the
/// steps before applied; runs [onStep] right before the first step.
class _Cut implements StoreExecutor, InverseCipherHolder {
  _Cut(this.inner);
  final DriftJournalExecutor inner;

  @override
  InverseCipher? get inverseCipher => inner.inverseCipher;
  int? cutAt;
  int _seen = 0;
  bool beforeApplied = false;
  void Function()? onStep;

  bool _vitals(String t) => t.startsWith('health_v2_cache/');

  void _step() {
    onStep?.call();
    onStep = null;
    final at = cutAt;
    if (at == null) return;
    if (_seen++ == at) {
      cutAt = null;
      _seen = 0;
      throw SimulatedCrash();
    }
  }

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    if (_vitals(t)) _step();
    return inner.write(s, t, p);
  }

  @override
  Future<void> delete(StoreKind s, String t) {
    if (_vitals(t)) _step();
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
  late VitalsRecordWrites writes;
  final at = DateTime(2026, 12, 24, 8, 30);

  Box<Map> box() => Hive.box<Map>(HealthRecordsStore.boxName);

  Map<String, Object?> snapshot() => {
    for (final k in box().keys) '$k': plainBodyMap(box().get(k)!),
  };

  List<Map<String, Object?>> list(String key, {String scope = 'user-a'}) =>
      bodyListOf(box().get('$scope::$key'), key);

  VitalsRecordWrite w(
    String key, {
    String id = 'v1',
    String metric = kVitalsPressure,
    WriteOp op = WriteOp.create,
    List<double> values = const [120, 80],
    String? day = '2026-12-24',
    String owner = 'acct:user-a',
  }) => VitalsRecordWrite(
    ownerRef: owner,
    idempotencyKey: key,
    op: op,
    recordId: id,
    source: WriteSource.ui,
    occurredAt: at,
    metric: metric,
    values: op == WriteOp.delete ? const [] : values,
    day: op == WriteOp.delete ? null : day,
  );

  Future<List<JournalEntry>> journalRows() async => [
    for (final s in JournalStatus.values) ...await exec.journalByStatus(s),
  ];

  Future<List<BiometricReading>> readings(String key) =>
      HealthRepositoryV2Impl().getBiometrics(
        key,
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 24),
      );

  Map<String, Object?> imported(String id, String key, double v, DateTime t) =>
      {
        'id': id,
        'timestamp': t.toIso8601String(),
        'metricKey': key,
        'value': v,
        'unit': 'MILLIMETER_OF_MERCURY',
        'source': 2,
        'device': 'cuff',
      };

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_vitals_gate_');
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
    writes = VitalsRecordWrites(executor: () => cut);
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
        w(
          'k-$op',
          id: op == WriteOp.create ? 'v2' : 'v1',
          op: op,
          values: [130, 85],
        ),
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

  test('a pressure is two readings of the lists the health screens read, one '
      'id and one time, in ONE applied journal row of two steps; no number '
      'in a plain column', () async {
    final r = await writes.write(w('k-c', values: [128, 83]));
    expect((r.status, r.error), (WriteStatus.applied, null));
    final up = await readings('systolic_bp');
    final low = await readings('diastolic_bp');
    expect(up.map((b) => (b.id, b.value, b.unit, b.source)), [
      ('v1', 128, 'mmHg', MetricDataSource.manual),
    ]);
    expect(low.map((b) => (b.id, b.value, b.unit)), [('v1', 83, 'mmHg')]);
    expect(up.single.timestamp, at);
    expect(low.single.timestamp, at);
    final rows = await journalRows();
    expect(rows.map((e) => (e.kind, e.op, e.status, e.ownerRef, e.stepCount)), [
      (
        Kinds078.vitalsRecord,
        WriteOp.create,
        JournalStatus.applied,
        'acct:user-a',
        2,
      ),
    ]);
    for (final row
        in (await db
            .customSelect(
              'SELECT journal_id, kind, op, record_id, owner_ref, source, '
              'origin FROM write_journals',
            )
            .get())) {
      final text = row.data.values.join('|');
      expect(text.contains('128'), isFalse);
      expect(text.contains('systolic'), isFalse);
    }
  });

  test('a pulse is one reading of its list; a resting one of the resting '
      'list; the health screen shows the pulse', () async {
    await writes.write(w('k-p', id: 'p1', metric: kVitalsPulse, values: [72]));
    await writes.write(
      w('k-r', id: 'r1', metric: kVitalsRestingPulse, values: [58]),
    );
    expect((await readings('heart_rate')).single.value, 72);
    expect((await readings('heart_rate')).single.unit, 'bpm');
    expect((await readings('resting_hr')).single.value, 58);
    expect(list(kVitalsSystolicList), isEmpty);
    expect(kVitalMetricKeys, containsAll(['heart_rate', 'resting_hr']));
  });

  test('undo of a pressure removes both numbers; a replace changes both and '
      'its undo puts both back exactly', () async {
    final c = await writes.write(w('k-c'));
    final afterCreate = snapshot();
    final u = await writes.write(
      w('k-u', op: WriteOp.update, values: [131, 86]),
    );
    expect(list(kVitalsSystolicList).single['value'], 131);
    expect(list(kVitalsDiastolicList).single['value'], 86);
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-b')).status,
      UndoStatus.foreignOwner,
    );
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(snapshot(), afterCreate);
    expect(
      (await gate.undo(c.journalId!, ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(list(kVitalsSystolicList), isEmpty);
    expect(list(kVitalsDiastolicList), isEmpty);
  });

  test('a replace of a pair brought in with two ids (paired by its time) '
      'keeps their other fields and time; undo restores both', () async {
    final t = DateTime(2026, 12, 24, 7);
    await HealthRecordsStore.store.put('user-a', kVitalsSystolicList, {
      'list': [imported('hs', 'systolic_bp', 141, t)],
    });
    await HealthRecordsStore.store.put('user-a', kVitalsDiastolicList, {
      'list': [imported('hd', 'diastolic_bp', 92, t)],
    });
    final before = snapshot();
    final u = await writes.write(
      w('k-u', id: 'hs', op: WriteOp.update, values: [140, 90]),
    );
    expect(u.status, WriteStatus.applied);
    expect(list(kVitalsSystolicList).single, {
      ...imported('hs', 'systolic_bp', 140, t),
      'unit': 'mmHg',
      'source': 0,
    });
    expect(list(kVitalsDiastolicList).single, {
      ...imported('hd', 'diastolic_bp', 90, t),
      'unit': 'mmHg',
      'source': 0,
    });
    // Named by its lower half, the same pair.
    final u2 = await writes.write(
      w('k-u2', id: 'hd', op: WriteOp.update, values: [139, 89]),
    );
    expect(list(kVitalsSystolicList).single['value'], 139);
    await gate.undo(u2.journalId!, ownerRef: 'acct:user-a');
    await gate.undo(u.journalId!, ownerRef: 'acct:user-a');
    expect(snapshot(), before);
  });

  test('a replace of a lone half writes the missing one with its id and '
      'time; the undo removes it again', () async {
    final t = DateTime(2026, 12, 24, 6);
    await HealthRecordsStore.store.put('user-a', kVitalsDiastolicList, {
      'list': [imported('hd', 'diastolic_bp', 88, t)],
    });
    final before = snapshot();
    final u = await writes.write(
      w('k-u', id: 'hd', op: WriteOp.update, values: [135, 87]),
    );
    expect(u.status, WriteStatus.applied);
    final up = list(kVitalsSystolicList).single;
    expect(
      (up['id'], up['value'], up['timestamp'], up['metricKey']),
      ('hd', 135.0, t.toIso8601String(), 'systolic_bp'),
    );
    expect(list(kVitalsDiastolicList).single['value'], 87);
    await gate.undo(u.journalId!, ownerRef: 'acct:user-a');
    // The created half is gone again (its list stays, empty), the lone half
    // is back exactly.
    expect(list(kVitalsSystolicList), isEmpty);
    expect(
      snapshot()['user-a::$kVitalsDiastolicList'],
      before['user-a::$kVitalsDiastolicList'],
    );
  });

  test('a delete of a pressure removes both numbers', () async {
    await writes.write(w('k-c'));
    final d = await writes.write(w('k-d', op: WriteOp.delete));
    expect(d.status, WriteStatus.applied);
    expect(list(kVitalsSystolicList), isEmpty);
    expect(list(kVitalsDiastolicList), isEmpty);
  });

  for (final where in ['before the upper step', 'between the two steps']) {
    test('a cut $where leaves both lists as before after Recovery: never '
        'one number without the other', () async {
      await writes.write(w('k-c'));
      final before = snapshot();
      cut.cutAt = where.startsWith('before') ? 0 : 1;
      await expectLater(
        writes.write(w('k-u', op: WriteOp.update, values: [150, 95])),
        throwsA(isA<SimulatedCrash>()),
      );
      await Recovery.run(exec, (_) async => null);
      expect(snapshot(), before);
      final applied = await exec.journalByStatus(JournalStatus.applied);
      expect(applied.map((r) => r.journalId), ['j-k-c']);
    });
  }

  test(
    'a cut create of a pressure is gone after Recovery, both halves',
    () async {
      cut.cutAt = 1;
      await expectLater(writes.write(w('k-c')), throwsA(isA<SimulatedCrash>()));
      expect(list(kVitalsSystolicList), hasLength(1));
      expect(list(kVitalsDiastolicList), isEmpty);
      await Recovery.run(exec, (_) async => null);
      expect(list(kVitalsSystolicList), isEmpty);
      expect(list(kVitalsDiastolicList), isEmpty);
      cut.beforeApplied = true;
      await expectLater(
        writes.write(w('k-c2')),
        throwsA(isA<SimulatedCrash>()),
      );
      await Recovery.run(exec, (_) async => null);
      expect(list(kVitalsSystolicList), isEmpty);
      expect(list(kVitalsDiastolicList), isEmpty);
    },
  );

  test('a pair the wrong way round, out of range, with one number, a pulse '
      'out of range, a bad day, an unknown measure or an update of nothing: '
      'nothing is written, never swapped', () async {
    for (final (k, x, error) in [
      ('k1', w('k1', values: [80, 120]), 'value'),
      ('k2', w('k2', values: [120, 120]), 'value'),
      ('k3', w('k3', values: [12, 8]), 'value'),
      ('k4', w('k4', values: [120]), 'value'),
      ('k5', w('k5', values: [120, 80, 70]), 'value'),
      ('k6', w('k6', values: [270, 80]), 'value'),
      ('k7', w('k7', values: [120, double.nan]), 'value'),
      ('k8', w('k8', metric: kVitalsPulse, values: [300]), 'value'),
      ('k9', w('k9', metric: kVitalsPulse, values: [72, 80]), 'value'),
      ('k10', w('k10', day: '2026-02-30'), 'day'),
      ('k11', w('k11', metric: 'spo2'), 'metric'),
      ('k12', w('k12', id: 'none', op: WriteOp.update), 'not_found'),
      ('k13', w('k13', id: 'none', op: WriteOp.delete), 'not_found'),
      (
        'k14',
        w(
          'k14',
          id: 'none',
          metric: kVitalsPulse,
          op: WriteOp.update,
          values: [70],
        ),
        'not_found',
      ),
      ('k15', w('k15', id: ''), 'metric'),
    ]) {
      expect((await writes.write(x)).error, error, reason: k);
    }
    expect(box().keys, isEmpty);
    expect(await journalRows(), isEmpty);
    expect(vitalsValuesPossible(kVitalsPressure, const [120, 80]), isTrue);
    expect(vitalsValuesPossible('other', const [120, 80]), isFalse);
  });

  test('two accounts: a write for A while B is active writes nothing; no gate '
      'writes nothing', () async {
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
    expect(list(kVitalsDiastolicList), hasLength(1));
    expect(list(kVitalsDiastolicList, scope: 'user-b'), isEmpty);
    ScopeService.setCurrentUserId('user-a');
    JournaledWriters.current = null;
    expect((await writes.write(w('k'))).error, kBodyRecordNoGate);
    JournaledWriters.current = gate;
    expect(
      (await VitalsRecordWrites(executor: () => null).write(w('k'))).error,
      kBodyRecordNoGate,
    );
  });

  test('writes at the same time lose nothing; other elements stay as they '
      'were', () async {
    final odd = {'id': 'x', 'timestamp': 'not a date'};
    await HealthRecordsStore.store.put('user-a', kVitalsSystolicList, {
      'list': [odd, 'junk'],
    });
    await Future.wait([
      writes.write(w('k-1', id: 'a')),
      writes.write(w('k-2', id: 'b', values: [121, 81])),
      writes.write(w('k-3', id: 'c', metric: kVitalsPulse, values: [70])),
    ]);
    expect(box().get('user-a::$kVitalsSystolicList')!['list'], [
      odd,
      'junk',
      isA<Map>().having((m) => m['id'], 'id', 'a'),
      isA<Map>().having((m) => m['id'], 'id', 'b'),
    ]);
    expect(list(kVitalsDiastolicList).map((e) => e['id']), ['a', 'b']);
    expect(list(kVitalsPulseList).single['value'], 70);
  });

  test('the same key twice writes once', () async {
    final a = await writes.write(w('tap'));
    final b = await writes.write(w('tap', values: [130, 85]));
    expect(b.duplicate, isTrue);
    expect(b.journalId, a.journalId);
    expect(list(kVitalsSystolicList).single['value'], 120);
  });

  test('pairs: by one id first, then by one time, each element once', () {
    final t1 = DateTime(2026, 1, 1, 7).toIso8601String();
    final t2 = DateTime(2026, 1, 1, 8).toIso8601String();
    final pairs = pressurePairs(
      [
        {'id': 's1', 'timestamp': t1},
        {'id': 'x', 'timestamp': t2},
        {'id': 's3', 'timestamp': t1},
        {'timestamp': t1},
      ],
      [
        {'id': 'd1', 'timestamp': t1},
        {'id': 'x', 'timestamp': t1},
        {'id': 'd9', 'timestamp': 'other'},
      ],
    );
    expect(pairs.map((p) => (p.systolic?['id'], p.diastolic?['id'])), [
      ('s1', 'd1'),
      ('x', 'x'),
      ('s3', null),
      (null, 'd9'),
    ]);
  });

  test(
    'the production chain routes a vitals target to the health records',
    () async {
      final rt = WriteGateRuntime.forDatabase(db);
      const t = 'health_v2_cache/user-a/$kVitalsSystolicList:z';
      await rt.executor.write(StoreKind.hive, t, {'value': 1});
      expect(list(kVitalsSystolicList), [
        {'value': 1, 'id': 'z'},
      ]);
    },
  );
}
