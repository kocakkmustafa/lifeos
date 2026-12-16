// LIFE-099c2b3 — planHive + TrackerHiveExecutor + DriftJournalExecutor
// bütünleşik: commit yeni değeri yazar; adımdan sonra çöken commit'te Recovery
// önceki haritayı (localSync* dahil) ÖZGÜN kapsama geri yazar.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

const _entryId = 'e-1';

/// Adım yazıldıktan SONRA (markStepDone'da) çöker; kalan her şey devredilir.
class _CrashAfterStep implements StoreExecutor, InverseCipherHolder {
  _CrashAfterStep(this.inner);
  final DriftJournalExecutor inner;

  @override
  InverseCipher? get inverseCipher => inner.inverseCipher;

  @override
  Future<void> markStepDone(String k, int n) => throw SimulatedCrash();
  @override
  Future<Map<String, Object?>?> read(StoreKind s, String t) => inner.read(s, t);
  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) =>
      inner.write(s, t, p);
  @override
  Future<void> delete(StoreKind s, String t) => inner.delete(s, t);
  @override
  Future<void> putJournal(JournalEntry e) => inner.putJournal(e);
  @override
  Future<JournalEntry?> getJournal(String id) => inner.getJournal(id);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) =>
      inner.journalByStatus(s);
  @override
  Future<bool> isStepDone(String k, int n) => inner.isStepDone(k, n);
}

/// Adım yazılmadan ÖNCE (write'ta) çöker: günlük intent (ters bilgi dolu),
/// kayıt dokunulmamış.
class _CrashBeforeStep extends _CrashAfterStep {
  _CrashBeforeStep(super.inner);

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) =>
      throw SimulatedCrash();
  @override
  Future<void> markStepDone(String k, int n) => inner.markStepDone(k, n);
}

HiveWriteRequest _req(
  String target,
  Map<String, Object?> payload,
  String key, {
  WriteOp op = WriteOp.update,
}) => HiveWriteRequest(
  target: target,
  op: op,
  recordId: target.split('/').last, // planHive: kimlik hedefle tutarlı olmalı
  payload: payload,
  kind: 'tracker_entry',
  source: WriteSource.ui,
  origin: WriteOrigin.confirmed,
  occurredAt: kNow - 1000,
  idempotencyKey: key,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  late String scopeA;
  late String target;

  final before = <String, Object?>{
    'trackerId': 'tr-1',
    'value': 1,
    'localSyncPending': true,
    'localSyncCreated': true,
    'localSyncCreateAttempted': true,
  };
  final after = <String, Object?>{'trackerId': 'tr-1', 'value': 2};

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_trk_gate_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 1)),
      ),
    );
    scopeA = HiveService.currentScope();
    target = TrackerHiveExecutor.target('tracker_entries', scopeA, _entryId);
    await exec.write(StoreKind.hive, target, before);
  });
  tearDown(() async {
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('planHive(update) commit edilir: kayıt yeni değer', () async {
    final plan = WriteGate.planHive(_req(target, after, 'k-ok'), kCtx).plan!;
    final res = await WriteGate.commit(plan, exec);
    expect(res.status, WriteStatus.applied);
    expect(HiveService.readEntry(_entryId), after);
  });

  test('F2: var olan kayda create çakışır (rejected), kayıt değişmez; '
      'olmayana create yazılır', () async {
    final plan = WriteGate.planHive(
      _req(target, after, 'k-create-dup', op: WriteOp.create),
      kCtx,
    ).plan!;
    final res = await WriteGate.commit(plan, exec);
    expect(res.status, WriteStatus.rejected);
    expect(res.error, 'çakışma');
    expect(HiveService.readEntry(_entryId), before);

    final fresh = TrackerHiveExecutor.target('tracker_entries', scopeA, 'e-2');
    final plan2 = WriteGate.planHive(
      _req(fresh, after, 'k-create-new', op: WriteOp.create),
      kCtx,
    ).plan!;
    final res2 = await WriteGate.commit(plan2, exec);
    expect(res2.status, WriteStatus.applied);
    expect(HiveService.readEntry('e-2'), after);
  });

  test('F1: kalıcı silinmiş kimliğe commit fırlatmaz; rolledBack, günlük '
      'kapanır, kayıt değişmez', () async {
    await HiveService.writePermanentErasures({'tr-gone': 'tracker'});
    final bad = <String, Object?>{'trackerId': 'tr-gone', 'value': 3};
    final plan = WriteGate.planHive(_req(target, bad, 'k-erased'), kCtx).plan!;
    final res = await WriteGate.commit(plan, exec);
    expect(res.status, WriteStatus.rolledBack);
    final j = await exec.getJournal(WriteGate.journalIdFor('k-erased'));
    expect(j!.status, JournalStatus.rolledBack);
    expect(await exec.journalByStatus(JournalStatus.intent), isEmpty);
    expect(HiveService.readEntry(_entryId), before);
  });

  test(
    'F1: Recovery plan DÖNDÜRÜRKEN silinmiş kimlikte satır takılı kalmaz',
    () async {
      final bad = <String, Object?>{'trackerId': 'tr-gone', 'value': 3};
      final plan = WriteGate.planHive(_req(target, bad, 'k-rec'), kCtx).plan!;
      await expectLater(
        WriteGate.commit(plan, _CrashBeforeStep(exec)),
        throwsA(isA<SimulatedCrash>()),
      );
      expect(
        (await exec.getJournal(plan.journal.journalId))!.status,
        JournalStatus.intent,
      );
      await HiveService.writePermanentErasures({'tr-gone': 'tracker'});

      final report = await Recovery.runDetailed(exec, (_) async => plan);
      expect(report.skipped, 0);
      final j = await exec.getJournal(plan.journal.journalId);
      expect(j!.status, isNot(JournalStatus.intent));
      expect(j.status, isNot(JournalStatus.compensating));
      expect(HiveService.readEntry(_entryId), before);
    },
  );

  test('create sonrası adımdan çökme: Recovery YALNIZ kendi yazdığı kaydı '
      'siler', () async {
    final fresh = TrackerHiveExecutor.target('tracker_entries', scopeA, 'e-2');
    final plan = WriteGate.planHive(
      _req(fresh, after, 'k-cr-ok', op: WriteOp.create),
      kCtx,
    ).plan!;
    await expectLater(
      WriteGate.commit(plan, _CrashAfterStep(exec)),
      throwsA(isA<SimulatedCrash>()),
    );
    expect(HiveService.readEntry('e-2'), after);

    final n = await Recovery.run(exec, (_) async => null);
    expect(n, 1);
    expect(HiveService.readEntry('e-2'), isNull);
    expect(HiveService.readEntry(_entryId), before); // diğer kayıt sağlam
    final j = await exec.getJournal(plan.journal.journalId);
    expect(j!.status, JournalStatus.rolledBack);
  });

  test('create sonrası çökme + araya yazım (interfered): Recovery silmez, '
      'satır failed', () async {
    final fresh = TrackerHiveExecutor.target('tracker_entries', scopeA, 'e-2');
    final plan = WriteGate.planHive(
      _req(fresh, after, 'k-cr-int', op: WriteOp.create),
      kCtx,
    ).plan!;
    await expectLater(
      WriteGate.commit(plan, _CrashAfterStep(exec)),
      throwsA(isA<SimulatedCrash>()),
    );
    final other = <String, Object?>{'trackerId': 'tr-1', 'value': 77};
    await exec.write(StoreKind.hive, fresh, other); // araya giren yazım

    await Recovery.run(exec, (_) async => null);
    expect(HiveService.readEntry('e-2'), other); // silinmedi
    final j = await exec.getJournal(plan.journal.journalId);
    expect(j!.status, JournalStatus.failed);
  });

  test('delete kapıdan commit edilir; adımdan sonra çökmede Recovery silineni '
      'özgün kapsama prior ile döndürür (hesap değişse de)', () async {
    final plan = WriteGate.planHive(
      _req(target, const {}, 'k-del', op: WriteOp.delete),
      kCtx,
    ).plan!;
    await expectLater(
      WriteGate.commit(plan, _CrashAfterStep(exec)),
      throwsA(isA<SimulatedCrash>()),
    );
    expect(HiveService.readEntry(_entryId), isNull); // silindi (yarım)

    ScopeService.setCurrentUserId('user-b');
    final scopeB = HiveService.currentScope();
    final other = {'trackerId': 'tr-9', 'value': 500};
    await HiveService.putTrackerRecordInScope(
      'tracker_entries',
      scopeB,
      _entryId,
      other,
    );

    final n = await Recovery.run(exec, (_) async => null);
    expect(n, 1);
    expect(
      HiveService.readTrackerRecordInScope('tracker_entries', scopeA, _entryId),
      before, // localSync* dahil birebir
    );
    expect(HiveService.readEntry(_entryId), other); // user-b dokunulmadı
    final j = await exec.getJournal(plan.journal.journalId);
    expect(j!.status, JournalStatus.rolledBack);
  });

  test(
    'tracker_plans kutusu: trackerId ve categoryId ebeveyni kalıcı silinmişse '
    'kapı yazmaz (rolledBack); silinmemişse yazar',
    () async {
      final planTarget = TrackerHiveExecutor.target(
        'tracker_plans',
        scopeA,
        'p-1',
      );
      final ok = <String, Object?>{'trackerId': 'tr-1', 'note': 'a'};
      final res = await WriteGate.commit(
        WriteGate.planHive(
          _req(planTarget, ok, 'k-plan-ok', op: WriteOp.create),
          kCtx,
        ).plan!,
        exec,
      );
      expect(res.status, WriteStatus.applied);
      expect(HiveService.readTrackerPlan('p-1'), ok);

      await HiveService.writePermanentErasures({
        'tr-gone': 'tracker',
        'cat-gone': 'tracker',
      });
      for (final (id, parentKey) in [
        ('p-2', 'trackerId'),
        ('p-3', 'categoryId'),
      ]) {
        final t = TrackerHiveExecutor.target('tracker_plans', scopeA, id);
        final bad = <String, Object?>{
          parentKey: parentKey == 'trackerId' ? 'tr-gone' : 'cat-gone',
        };
        final r = await WriteGate.commit(
          WriteGate.planHive(
            _req(t, bad, 'k-$id', op: WriteOp.create),
            kCtx,
          ).plan!,
          exec,
        );
        expect(r.status, WriteStatus.rolledBack, reason: parentKey);
        expect(HiveService.readTrackerPlan(id), isNull, reason: parentKey);
      }
      expect(await exec.journalByStatus(JournalStatus.intent), isEmpty);
    },
  );

  test('adımdan sonra çökme: Recovery önceki haritayı özgün kapsama yazar, '
      'oturum kapsamı değişse de', () async {
    final plan = WriteGate.planHive(_req(target, after, 'k-crash'), kCtx).plan!;
    await expectLater(
      WriteGate.commit(plan, _CrashAfterStep(exec)),
      throwsA(isA<SimulatedCrash>()),
    );
    expect(HiveService.readEntry(_entryId), after); // yarım: yeni değer yazılı

    // Hesap değişir; yeni hesapta aynı kimlikli başka kayıt var.
    ScopeService.setCurrentUserId('user-b');
    final scopeB = HiveService.currentScope();
    expect(scopeB, isNot(scopeA));
    final other = {'trackerId': 'tr-9', 'value': 500};
    await HiveService.putTrackerRecordInScope(
      'tracker_entries',
      scopeB,
      _entryId,
      other,
    );

    final n = await Recovery.run(exec, (_) async => null);
    expect(n, 1);

    expect(
      HiveService.readTrackerRecordInScope('tracker_entries', scopeA, _entryId),
      before, // localSync* dahil birebir
    );
    expect(HiveService.readEntry(_entryId), other); // user-b dokunulmadı
    final j = await exec.getJournal(WriteGate.journalIdFor('k-crash'));
    expect(j!.status, JournalStatus.rolledBack);
  });
}
