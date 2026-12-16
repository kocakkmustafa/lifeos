// LIFE-099c2b6 — TrackerPlanWriter.upsertPlan tek yazma kapısından: kapı
// bağlıyken günlük satırı `applied` olur ve plan doğru kapsamda kutuya yazılır;
// kapı yokken eski doğrudan yol; rejected → doğrudan; rolledBack → StateError.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;

  Future<List<JournalEntry>> applied() =>
      exec.journalByStatus(JournalStatus.applied);

  Future<void> upsert({String? id, String title = 'Plan'}) =>
      TrackerPlanWriter.upsertPlan(
        id: id,
        trackerId: 'tr-1',
        cadence: PlanCadence.values.first,
        title: title,
      );

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_plan_writer_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('kapı bağlı: plan oluşturma günlükte create/applied, kutuya doğru '
      'kapsamda yazılır; güncelleme update/applied', () async {
    TrackerEntryGateWriter.executor = exec;
    await upsert();
    final created = HiveService.readTrackerPlans().single;
    final id = created['id'] as String;
    var rows = await applied();
    expect(rows.map((r) => (r.recordId, r.op, r.kind)), [
      (id, WriteOp.create, TrackerPlanGateWriter.kind),
    ]);
    final scope = HiveService.currentScope();
    expect(
      HiveService.readTrackerRecordInScope(
        'tracker_plans',
        scope,
        id,
      )!['title'],
      'Plan',
    );
    expect(
      HiveService.readTrackerRecordInScope('tracker_plans', 'user-b', id),
      isNull,
    );

    await upsert(id: id, title: 'Yeni');
    rows = await applied();
    expect(rows.where((r) => r.op == WriteOp.update).single.recordId, id);
    final raw = HiveService.readTrackerPlan(id)!;
    expect(raw['title'], 'Yeni');
    expect(raw['createdAtEpochMs'], created['createdAtEpochMs']);
  });

  test(
    'kapı yok (executor null): eski doğrudan yol, günlük satırı yok',
    () async {
      await upsert();
      expect(HiveService.readTrackerPlans().single['title'], 'Plan');
      expect(await applied(), isEmpty);
    },
  );

  test('kapı bağlı, ters bilgi anahtarı yok (rejected): doğrudan yol '
      'yazar', () async {
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(() async => Uint8List(0)),
    );
    await upsert();
    expect(HiveService.readTrackerPlans().single['title'], 'Plan');
    expect(await applied(), isEmpty);
  });

  test('kapı bağlı: adım yazımı başarısız (rolledBack) → StateError, plan '
      'yazılmaz', () async {
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: _BoomData(),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    await expectLater(upsert(), throwsStateError);
    expect(HiveService.readTrackerPlans(), isEmpty);
  });

  test('kapı bağlı: kalıcı silinmiş izciye plan StateError, günlük satırı '
      'yok, plan yazılmaz', () async {
    TrackerEntryGateWriter.executor = exec;
    await HiveService.writePermanentErasures({'tr-1': 'tracker'});
    await expectLater(upsert(), throwsStateError);
    expect(HiveService.readTrackerPlans(), isEmpty);
    for (final s in JournalStatus.values) {
      expect(await exec.journalByStatus(s), isEmpty, reason: s.name);
    }
  });

  // #566 düzeltmesi ortak commitRecord'da: commit içi geri alma (compensate)
  // aynı sarmalayıcıdan geçer ve ESKİ değeri yazmalıdır (yeni değeri değil).
  test('plan: commit içi geri alma prior değeri yazar', () async {
    TrackerEntryGateWriter.executor = exec;
    await upsert();
    final id = HiveService.readTrackerPlans().single['id'] as String;
    TrackerEntryGateWriter.executor = _MarkStepBoom(exec);
    await expectLater(upsert(id: id, title: 'Yeni'), throwsStateError);
    expect(
      HiveService.readTrackerPlan(id)!['title'],
      'Plan',
      reason: 'geri alma eski değeri yazdı',
    );
  });

  // #566 düzeltmesi: günlüğe hiç yazılmadan `failed` (ön koşul okuması
  // fırlattı) → doğrudan yol, ve PLANDAKİ kapsama (arada hesap değişse de).
  test(
    'plan: günlüksüz failed → doğrudan yol plandaki kapsama yazar',
    () async {
      final scopeA = HiveService.currentScope();
      TrackerEntryGateWriter.executor = _ReadBoom(
        exec,
        before: () => ScopeService.setCurrentUserId('user-b'),
      );
      await upsert();
      expect(await applied(), isEmpty);
      expect(HiveService.readTrackerPlans(), isEmpty); // user-b kapsamı boş
      ScopeService.setCurrentUserId('user-a');
      expect(HiveService.currentScope(), scopeA);
      expect(HiveService.readTrackerPlans().single['title'], 'Plan');
    },
  );
}

/// Adım yazıldıktan sonra `markStepDone` Exception atar → commit içi geri
/// alma (`compensate` → hedefe `prior` yazımı) aynı sarmalayıcıdan geçer.
class _MarkStepBoom extends DriftJournalExecutor {
  _MarkStepBoom(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw Exception('adım işareti');
}

/// Ön koşul okuması fırlatır (günlüğe yazılmadan `failed`); [before] önce.
class _ReadBoom extends DriftJournalExecutor {
  _ReadBoom(DriftJournalExecutor e, {this.before})
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final void Function()? before;

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) {
    before?.call();
    throw Exception('okuma');
  }
}

/// İzci adımının yazımı Exception atar; kapı telafi eder (rolledBack).
class _BoomData extends TrackerHiveExecutor {
  _BoomData() : super(others: FakeExecutor());

  @override
  Future<void> write(StoreKind store, String target, Map<String, Object?> p) =>
      throw Exception('boom');
}
