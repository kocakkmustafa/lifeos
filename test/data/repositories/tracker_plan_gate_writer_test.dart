// LIFE-099c2b6 — TrackerPlanWriter.upsertPlan tek yazma kapısından: kapı
// bağlıyken günlük satırı `applied` olur ve plan doğru kapsamda kutuya yazılır;
// kapı yokken eski doğrudan yol; rejected → doğrudan; rolledBack → StateError.
import 'dart:async';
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
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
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

  group('deletePlan (LIFE-099c2b9)', () {
    Future<String> seedPlan() async {
      await upsert();
      return HiveService.readTrackerPlans().single['id'] as String;
    }

    test('kapı bağlı: silme günlüğe tracker_plan/delete girer, kayıt '
        'silinir', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      await TrackerPlanWriter.deletePlan(id);
      expect(HiveService.readTrackerPlan(id), isNull);
      final del = (await applied()).where((r) => r.op == WriteOp.delete);
      expect(del.map((r) => (r.recordId, r.kind)), [
        (id, TrackerPlanGateWriter.kind),
      ]);
    });

    test('kapsam plandan, oturumdan değil: başka hesabın kaydına dokunulmaz '
        've silme PLANIN kapsamını hedefler', () async {
      final scopeA = HiveService.currentScope();
      final id = await seedPlan();
      await HiveService.putTrackerRecordInScope('tracker_plans', 'user-b', id, {
        'id': id,
        'trackerId': 'tr-1',
        'title': 'B',
      });
      // Günlüksüz failed → doğrudan yol; oturum o sırada user-b'ye geçer.
      TrackerEntryGateWriter.executor = _ReadBoom(
        exec,
        before: () => ScopeService.setCurrentUserId('user-b'),
      );
      await TrackerPlanGateWriter.delete(id);
      ScopeService.setCurrentUserId('user-a');
      expect(
        HiveService.readTrackerRecordInScope('tracker_plans', scopeA, id),
        isNull,
      );
      expect(
        HiveService.readTrackerRecordInScope('tracker_plans', 'user-b', id),
        isNotNull,
      );
    });

    test('kapı yok: eski doğrudan yol, günlük satırı yok', () async {
      final id = await seedPlan();
      await TrackerPlanWriter.deletePlan(id);
      expect(HiveService.readTrackerPlan(id), isNull);
      expect(await applied(), isEmpty);
    });

    test('kapı reddetti (ters bilgi anahtarı yok): doğrudan silme', () async {
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = DriftJournalExecutor(
        journal: DriftWriteJournalStore(db),
        data: TrackerHiveExecutor(others: FakeExecutor()),
        inverseCipher: AesGcmInverseCipher(() async => Uint8List(0)),
      );
      await TrackerPlanWriter.deletePlan(id);
      expect(HiveService.readTrackerPlan(id), isNull);
      expect(await applied(), isEmpty);
    });

    test('günlüksüz failed (ön koşul okuması çöker): doğrudan silme', () async {
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = _ReadBoom(exec);
      await TrackerPlanWriter.deletePlan(id);
      expect(HiveService.readTrackerPlan(id), isNull);
    });

    test('günlüğe yazılmış başarısızlık (silme adımı çöker) → StateError, '
        'plan geri gelir', () async {
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = DriftJournalExecutor(
        journal: DriftWriteJournalStore(db),
        data: _DeleteBoomData(),
        inverseCipher: AesGcmInverseCipher(
          () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
        ),
      );
      await expectLater(TrackerPlanWriter.deletePlan(id), throwsStateError);
      expect(HiveService.readTrackerPlan(id), isNotNull);
      expect(
        HiveService.readTombstone(id),
        isNull,
        reason: 'önceden mezar taşı yoktu: yazılan geri alınır',
      );
    });

    test('silme başarısız: önceden var olan mezar taşı eski değerine '
        'döner', () async {
      final id = await seedPlan();
      await HiveService.writeTombstoneRaw({
        'id': id,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': 111,
        'deviceId': 'old-device',
      });
      TrackerEntryGateWriter.executor = DriftJournalExecutor(
        journal: DriftWriteJournalStore(db),
        data: _DeleteBoomData(),
        inverseCipher: AesGcmInverseCipher(
          () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
        ),
      );
      await expectLater(TrackerPlanWriter.deletePlan(id), throwsStateError);
      final t = HiveService.readTombstone(id)!;
      expect(t['deletedAtEpochMs'], 111);
      expect(t['deviceId'], 'old-device');
    });

    test('silme uygulandı ama telafi de çöktü: mezar taşı KALIR', () async {
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = DriftJournalExecutor(
        journal: DriftWriteJournalStore(db),
        data: _DeleteAppliedRollbackBoom(),
        inverseCipher: AesGcmInverseCipher(
          () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
        ),
      );
      await expectLater(TrackerPlanWriter.deletePlan(id), throwsStateError);
      expect(HiveService.readTrackerPlan(id), isNull);
      expect(HiveService.readTombstone(id), isNotNull);
    });

    test(
      'mezar taşı arada başkasınca değişti: geri yazılmaz/silinmez',
      () async {
        final id = await seedPlan();
        TrackerEntryGateWriter.executor = DriftJournalExecutor(
          journal: DriftWriteJournalStore(db),
          data: _ChangeTombstoneThenBoom(id),
          inverseCipher: AesGcmInverseCipher(
            () async =>
                Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
          ),
        );
        await expectLater(TrackerPlanWriter.deletePlan(id), throwsStateError);
        expect(HiveService.readTrackerPlan(id), isNotNull);
        final t = HiveService.readTombstone(id)!;
        expect(t['deletedAtEpochMs'], 999);
        expect(t['deviceId'], 'other-device');
      },
    );

    test('mezar taşı yazımından hemen sonra hesap değişir: silme özgün '
        'kapsama gider, user-b planı korunur', () async {
      final scopeA = HiveService.currentScope();
      final id = await seedPlan();
      await HiveService.putTrackerRecordInScope('tracker_plans', 'user-b', id, {
        'id': id,
        'trackerId': 'tr-1',
        'title': 'B',
      });
      TrackerEntryGateWriter.executor = exec;
      final sub = Hive.box<Map>(
        'lifeos_tombstones',
      ).watch().listen((_) => ScopeService.setCurrentUserId('user-b'));
      await TrackerPlanWriter.deletePlan(id);
      await sub.cancel();
      expect(
        ScopeService.currentUserId(),
        'user-b',
        reason: 'hesap değişmişti',
      );
      expect(
        HiveService.readTrackerRecordInScope('tracker_plans', scopeA, id),
        isNull,
      );
      expect(
        HiveService.readTrackerRecordInScope('tracker_plans', 'user-b', id),
        isNotNull,
      );
    });

    test('deviceId beklerken hesap değişir: StateError, hiçbir şey '
        'yazılmaz', () async {
      final scopeA = HiveService.currentScope();
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = exec;
      final f = TrackerPlanWriter.deletePlan(id);
      ScopeService.setCurrentUserId('user-b');
      await expectLater(f, throwsStateError);
      expect(HiveService.readTombstoneInScope(scopeA, id), isNull);
      expect(HiveService.readTombstoneInScope('user-b', id), isNull);
      expect(
        HiveService.readTrackerRecordInScope('tracker_plans', scopeA, id),
        isNotNull,
      );
      expect(await applied(), isEmpty); // seed kapısız yazıldı; silme yok
    });

    test('mezar taşı ile silme arasında hesap değişir: silme ÖZGÜN kapsama '
        'gider', () async {
      final scopeA = HiveService.currentScope();
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = _ReadHook(
        exec,
        () => ScopeService.setCurrentUserId('user-b'),
      );
      await TrackerPlanWriter.deletePlan(id);
      expect(
        HiveService.readTrackerRecordInScope('tracker_plans', scopeA, id),
        isNull,
      );
      expect(HiveService.readTombstoneInScope(scopeA, id), isNotNull);
      ScopeService.setCurrentUserId('user-a');
    });

    test('plan yazımı rollback adımı korumadan etkilenmez: ileri yazımdan '
        'sonra mezar taşı yazılıp adım çökerse prior geri yazılır', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      final wrapper = _TombstoneThenMarkBoom(exec, id);
      TrackerEntryGateWriter.executor = wrapper;
      await expectLater(upsert(id: id, title: 'Yeni'), throwsStateError);
      expect(HiveService.readTrackerPlan(id)!['title'], 'Plan');
      final rolled = await exec.journalByStatus(JournalStatus.rolledBack);
      expect(rolled, isNotEmpty);
    });

    test('doğrudan yol: günlüksüz çökmede mezar taşı varsa upsert StateError, '
        'plan yazılmaz', () async {
      TrackerEntryGateWriter.executor = _TombstoneThenReadBoom(exec);
      await expectLater(upsert(), throwsStateError);
      expect(HiveService.readTrackerPlans(), isEmpty);
    });

    test('giriş denetimi: mezar taşı varken günlük satırı açılmaz', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      await TrackerPlanWriter.deletePlan(id);
      final before = (await applied()).length;
      await expectLater(upsert(id: id), throwsStateError);
      for (final s in [JournalStatus.intent, JournalStatus.rolledBack]) {
        expect(await exec.journalByStatus(s), isEmpty, reason: s.name);
      }
      expect((await applied()).length, before);
    });

    test('mezar taşı silmeden ÖNCE yazılır ve silme sonrası korunur', () async {
      final id = await seedPlan();
      final spy = _DeleteSpy(exec, id);
      TrackerEntryGateWriter.executor = spy;
      await TrackerPlanWriter.deletePlan(id);
      expect(spy.tombstoneSeenAtDelete, isTrue);
      expect(HiveService.readTombstone(id), isNotNull);
      expect(HiveService.readTrackerPlan(id), isNull);
    });

    test('diriltme: mezar taşı varken kapı yolundan upsert planı yazmaz ve '
        'hata atar', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      await TrackerPlanWriter.deletePlan(id);
      await expectLater(upsert(id: id, title: 'Hayalet'), throwsStateError);
      expect(HiveService.readTrackerPlans(), isEmpty);
    });

    test('uçuştaki upsert: silme araya girerse ileri adım yazılmaz '
        '(kilit içi denetim)', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = _DeleteDuringRead(exec, id);
      await expectLater(upsert(id: id, title: 'Hayalet'), throwsStateError);
      expect(HiveService.readTrackerPlan(id), isNull);
    });

    test('kapı yok (eski yol): mezar taşı varken upsert davranışı değişmez '
        '(yazar)', () async {
      final id = await seedPlan();
      await TrackerPlanWriter.deletePlan(id);
      await upsert(id: id, title: 'Eski yol');
      expect(HiveService.readTrackerPlan(id)!['title'], 'Eski yol');
    });
  });

  group('canlı plan + mezar taşı yakınsar (LIFE-099c2b9 takip)', () {
    Future<String> seedPlan() async {
      await upsert();
      return HiveService.readTrackerPlans().single['id'] as String;
    }

    Future<void> expectEditable(String id) async {
      await upsert(id: id, title: 'Düzenlendi');
      expect(HiveService.readTrackerPlan(id)!['title'], 'Düzenlendi');
      expect(HiveService.readTombstone(id), isNull);
      expect(
        (await applied()).any(
          (r) =>
              r.recordId == id &&
              r.op == WriteOp.update &&
              r.kind == TrackerPlanGateWriter.kind,
        ),
        isTrue,
        reason: 'düzenleme kapıdan geçti (günlükte update/applied)',
      );
    }

    test('durum 1: silme hesap değişiminde düştü (canlı plan + mezar taşı) → '
        'düzenlenebilir', () async {
      final scopeA = HiveService.currentScope();
      final id = await seedPlan();
      TrackerEntryGateWriter.executor = _SwitchThenDeleteBoom(id);
      await expectLater(TrackerPlanWriter.deletePlan(id), throwsStateError);
      ScopeService.setCurrentUserId('user-a');
      expect(
        HiveService.readTombstoneInScope(scopeA, id),
        isNotNull,
        reason: 'önkoşul: durum üretildi (mezar taşı kaldı)',
      );
      expect(HiveService.readTrackerPlan(id), isNotNull);
      TrackerEntryGateWriter.executor = exec;
      await expectEditable(id);
    });

    test('durum 2: mezar taşı yazıldı, süreç öldü (silme hiç başlamadı) → '
        'düzenlenebilir', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      await _tombstone(id);
      expect(HiveService.readTrackerPlan(id), isNotNull);
      await expectEditable(id);
    });

    test('durum 3: yedekten geri yükleme planı VE mezar taşını yazdı → '
        'düzenlenebilir', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = 'restored-plan';
      await HiveService.putTrackerRecordInScope(
        'tracker_plans',
        HiveService.currentScope(),
        id,
        {
          'id': id,
          'trackerId': 'tr-1',
          'cadence': PlanCadence.values.first.name,
          'title': 'Yedek',
          'deviceId': 'fixture-device',
          'createdAtEpochMs': 1,
          'updatedAtEpochMs': 2,
        },
      );
      await HiveService.writeTombstoneRaw({
        'id': id,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': 3,
        'deviceId': 'fixture-device',
      });
      await expectEditable(id);
    });

    test('başka cihazın mezar taşı: eskisi gibi reddedilir, mezar taşı '
        'kalır', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      await HiveService.writeTombstoneRaw({
        'id': id,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': 5,
        'deviceId': 'other-device',
      });
      await expectLater(upsert(id: id, title: 'X'), throwsStateError);
      expect(HiveService.readTombstone(id)!['deviceId'], 'other-device');
      expect(HiveService.readTrackerPlan(id)!['title'], 'Plan');
    });

    test('kalıcı silinmiş kimlik: mezar taşı düşmez', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      await _tombstone(id);
      await Hive.box<Map>(
        'lifeos_tombstones',
      ).put('${HiveService.currentScope()}::$id', {
        'id': id,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': 1,
        'deviceId': 'fixture-device',
        'permanent': true,
      });
      await expectLater(upsert(id: id, title: 'X'), throwsStateError);
      expect(HiveService.readTombstone(id), isNotNull);
    });

    test('kilit alınırken hesap değişir: mezar taşı düşmez (hesap denetimi '
        'kilit içinde), yazım eskisi gibi reddedilir', () async {
      final scopeA = HiveService.currentScope();
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      await _tombstone(id);
      ScopeService.setCurrentUserId('user-b');
      await _tombstone(id); // user-b'nin aynı kimlikli kendi mezar taşı
      ScopeService.setCurrentUserId('user-a');
      RecordWriteLock.locker = <T>(ids, body) {
        ScopeService.setCurrentUserId('user-b');
        return body();
      };
      addTearDown(() => RecordWriteLock.locker = null);
      await expectLater(upsert(id: id, title: 'X'), throwsStateError);
      RecordWriteLock.locker = null;
      ScopeService.setCurrentUserId('user-a');
      expect(HiveService.readTombstoneInScope(scopeA, id), isNotNull);
      expect(HiveService.readTombstoneInScope('user-b', id), isNotNull);
      expect(HiveService.readTrackerPlan(id)!['title'], 'Plan');
    });

    test(
      'süren silme bayat sayılmaz: mezar taşı ile kapı silmesi arasında '
      'gelen güncelleme reddedilir, mezar taşı kalır, silme tamamlanır',
      () async {
        TrackerEntryGateWriter.executor = exec;
        final id = await seedPlan();
        final gate = _GateDelete(exec);
        TrackerEntryGateWriter.executor = gate;
        final del = TrackerPlanWriter.deletePlan(id);
        await gate.started.future; // mezar taşı yazıldı, satır hâlâ canlı
        expect(HiveService.readTombstone(id), isNotNull);
        expect(HiveService.readTrackerPlan(id), isNotNull);
        await expectLater(upsert(id: id, title: 'Yarış'), throwsStateError);
        expect(HiveService.readTombstone(id), isNotNull);
        gate.release.complete();
        await del;
        expect(HiveService.readTrackerPlan(id), isNull);
        expect(HiveService.readTombstone(id), isNotNull);
      },
    );

    test('düzenleme düşen mezar taşından sonra damgalanır: gelecek damgalı '
        'mezar taşı', () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await seedPlan();
      final future = DateTime.now().millisecondsSinceEpoch + 10 * 60 * 1000;
      await HiveService.writeTombstoneRaw({
        'id': id,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': future,
        'deviceId': 'fixture-device',
      });
      await upsert(id: id, title: 'Sonra');
      expect(HiveService.readTrackerPlan(id)!['updatedAtEpochMs'], future + 1);
    });

    test(
      'düzenleme normal saati korur: mezar taşı eskiyse damga bumpsız',
      () async {
        TrackerEntryGateWriter.executor = exec;
        final id = await seedPlan();
        await HiveService.writeTombstoneRaw({
          'id': id,
          'entityType': 'tracker_plan',
          'deletedAtEpochMs': 3,
          'deviceId': 'fixture-device',
        });
        final before = DateTime.now().millisecondsSinceEpoch;
        await upsert(id: id, title: 'Sonra');
        expect(
          HiveService.readTrackerPlan(id)!['updatedAtEpochMs'] as int,
          greaterThanOrEqualTo(before),
        );
      },
    );

    group('yeni kurulumda geri yükleme (L2-028)', () {
      Map<String, dynamic> plan(String id, {required String device}) => {
        'id': id,
        'trackerId': 'tr-1',
        'cadence': PlanCadence.values.first.name,
        'title': 'Yedek',
        'deviceId': device,
        'createdAtEpochMs': 1,
        'updatedAtEpochMs': 2,
      };

      Map<String, dynamic> mark(String id, {required String device}) => {
        'id': id,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': 3,
        'deviceId': device,
      };

      Future<void> put(String id, String device) =>
          HiveService.putTrackerRecordInScope(
            'tracker_plans',
            HiveService.currentScope(),
            id,
            plan(id, device: device),
          );

      setUp(() => TrackerEntryGateWriter.executor = exec);

      test('yedek dosyası: düzenlenen plan kalır, silinmiş plan silinmiş '
          'kalır', () async {
        await put('live', 'old-install');
        await HiveService.writeTombstoneRaw(
          mark('live', device: 'old-install'),
        );
        await HiveService.writeTombstoneRaw(
          mark('gone', device: 'old-install'),
        );
        final backup = await HiveService.exportBackupJson();
        await HiveService.restoreBackupFromJson(
          backup,
          mode: RestoreMode.replace,
        );

        await expectEditable('live');
        await expectLater(upsert(id: 'gone', title: 'X'), throwsStateError);
        expect(HiveService.readTrackerPlan('gone'), isNull);
        expect(HiveService.readTombstone('gone')!['deletedAtEpochMs'], 3);
      });

      test('taşınan kurulum: eski kurulumun kimliği kendi kimliğimizdir, planı '
          'başka cihaz yazmış olsa da', () async {
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'deviceId': 'old-install',
        });
        await put('p', 'third-device');
        await HiveService.writeTombstoneRaw(mark('p', device: 'old-install'));
        await expectEditable('p');
      });

      test('hiçbiri değilse eskisi gibi reddedilir', () async {
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'deviceId': 'old-install',
        });
        await put('p', 'third-device');
        await HiveService.writeTombstoneRaw(mark('p', device: 'fourth-device'));
        await expectLater(upsert(id: 'p', title: 'X'), throwsStateError);
        expect(HiveService.readTombstone('p')!['deviceId'], 'fourth-device');
        expect(HiveService.readTrackerPlan('p')!['title'], 'Yedek');
      });

      test('cihazı yazılmamış mezar taşı kimseye ait sayılmaz', () async {
        await HiveService.putTrackerRecordInScope(
          'tracker_plans',
          HiveService.currentScope(),
          'p',
          plan('p', device: 'x')..remove('deviceId'),
        );
        await HiveService.writeTombstoneRaw(
          mark('p', device: 'x')..remove('deviceId'),
        );
        await expectLater(upsert(id: 'p', title: 'X'), throwsStateError);
        expect(HiveService.readTombstone('p'), isNotNull);
      });
    });

    test('kapı yok (eski yol): mezar taşına dokunulmaz', () async {
      final id = await seedPlan();
      await _tombstone(id);
      await upsert(id: id, title: 'Eski yol');
      expect(HiveService.readTombstone(id), isNotNull);
    });
  });
}

/// Ön koşul okumasından önce [hook] çalışır, sonra normal okur.
class _ReadHook extends DriftJournalExecutor {
  _ReadHook(DriftJournalExecutor e, this.hook)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final void Function() hook;

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) {
    hook();
    return super.read(store, target);
  }
}

Future<void> _tombstone(String id) => HiveService.writeTombstoneRaw({
  'id': id,
  'entityType': 'tracker_plan',
  'deletedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
  'deviceId': 'fixture-device',
});

/// İleri yazımdan sonra (markStepDone öncesi) mezar taşı yazar ve çöker.
class _TombstoneThenMarkBoom extends DriftJournalExecutor {
  _TombstoneThenMarkBoom(DriftJournalExecutor e, this.id)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final String id;

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) async {
    await _tombstone(id);
    throw Exception('adım işareti');
  }
}

/// Ön koşul okumasında mezar taşı yazar ve çöker (günlüksüz failed).
class _TombstoneThenReadBoom extends DriftJournalExecutor {
  _TombstoneThenReadBoom(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) async {
    await _tombstone(target.split('/').last);
    throw Exception('okuma');
  }
}

/// Silme uygulanır, sonra hata; geri alma (prior) yazımı da çöker.
class _DeleteAppliedRollbackBoom extends TrackerHiveExecutor {
  _DeleteAppliedRollbackBoom() : super(others: FakeExecutor());

  @override
  Future<void> delete(StoreKind store, String target) async {
    await super.delete(store, target);
    throw Exception('boom');
  }

  @override
  Future<void> write(StoreKind store, String target, Map<String, Object?> p) =>
      throw Exception('rollback boom');
}

/// Silme çökmeden önce başka biri mezar taşını değiştirir (plan silinmez).
class _ChangeTombstoneThenBoom extends TrackerHiveExecutor {
  _ChangeTombstoneThenBoom(this.id) : super(others: FakeExecutor());
  final String id;

  @override
  Future<void> delete(StoreKind store, String target) async {
    await HiveService.writeTombstoneRaw({
      'id': id,
      'entityType': 'tracker_plan',
      'deletedAtEpochMs': 999,
      'deviceId': 'other-device',
    });
    throw Exception('boom');
  }
}

/// Silme adımı Exception atar; kapı telafi eder (rolledBack).
class _DeleteBoomData extends TrackerHiveExecutor {
  _DeleteBoomData() : super(others: FakeExecutor());

  @override
  Future<void> delete(StoreKind store, String target) async {
    await super.delete(store, target);
    throw Exception('boom');
  }
}

/// Silme adımında mezar taşının o an var olup olmadığını kaydeder.
class _DeleteSpy extends DriftJournalExecutor {
  _DeleteSpy(DriftJournalExecutor e, this.id)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final String id;
  bool tombstoneSeenAtDelete = false;

  @override
  Future<void> delete(StoreKind store, String target) {
    tombstoneSeenAtDelete = HiveService.readTombstone(id) != null;
    return super.delete(store, target);
  }
}

/// Ön koşul okuması sırasında (ileri adımdan ÖNCE) plan silinir: uçuştaki
/// upsert x deletePlan yarışı. Ham yazımlar (iç içe kapı kilidi olmasın).
class _DeleteDuringRead extends DriftJournalExecutor {
  _DeleteDuringRead(DriftJournalExecutor e, this.id)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final String id;
  bool done = false;

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) async {
    if (!done) {
      done = true;
      await HiveService.writeTombstoneRaw({
        'id': id,
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
        'deviceId': 'fixture-device',
      });
      await HiveService.deleteTrackerRecordInScope(
        'tracker_plans',
        HiveService.currentScope(),
        id,
      );
    }
    return super.read(store, target);
  }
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

/// Silme adımından önce hesap user-b'ye geçer, sonra silme çöker: kapı planı
/// özgün kapsamda geri yazar, mezar taşı geri alınmaz (hesap değişti).
class _SwitchThenDeleteBoom extends TrackerHiveExecutor {
  _SwitchThenDeleteBoom(this.id) : super(others: FakeExecutor());
  final String id;

  @override
  Future<void> delete(StoreKind store, String target) async {
    await super.delete(store, target);
    ScopeService.setCurrentUserId('user-b');
    throw Exception('boom');
  }
}

/// Kapı silmesi [release] tamamlanana dek bekler ([started] önce tamamlanır).
class _GateDelete extends DriftJournalExecutor {
  _GateDelete(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> delete(StoreKind store, String target) async {
    started.complete();
    await release.future;
    return super.delete(store, target);
  }
}
