// LIFE-099c2d — yaşam tarzı kutusunun (etkinlik + günlük faktörü) yazımları tek
// yazma kapısından: kapı bağlıyken günlükte 'lifestyle' applied satırı ve
// plandaki kapsam; kapı yokken eski yol; rejected/günlüksüz hata → doğrudan yol
// plandaki kapsama; günlük yazıldıktan sonra hata → StateError; var olmayan
// kaydın silinmesi sessiz no-op.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart' show recordEraseLocker;
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart'
    as factors;
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

const _kind = 'lifestyle';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;

  Future<List<JournalEntry>> applied() =>
      exec.journalByStatus(JournalStatus.applied);

  Future<List<JournalEntry>> rows() async => [
    for (final r in await applied())
      if (r.kind == _kind) r,
  ];

  LifestyleActivity activity(String title) =>
      LifestyleActivity.create(category: ActivityCategory.read, title: title);

  LifestyleFactor factor(DateTime d, {int cups = 2}) =>
      LifestyleFactor(date: d, caffeineCups: cups);

  List<String> titles() => [
    for (final m in HiveService.readLifestyleActivities())
      if (m['title'] != null) m['title'] as String,
  ];

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_lifestyle_gate_');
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
    // Üretimdeki bağ (write_gate_runtime.dart): kalıcı silme ters bilgiyi boşaltır.
    RecordErasureHook.handler = (id) async {
      await DriftWriteJournalStore(db).eraseRecordTrace(id);
    };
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
    RecordErasureHook.handler = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('kapı bağlı: add/update/delete günlükte lifestyle applied satırı, '
      'kayıt plandaki kapsamda', () async {
    TrackerEntryGateWriter.executor = exec;
    final a = activity('Kitap');
    await LifestyleWriter.addActivity(a);
    final scope = HiveService.currentScope();
    expect(
      HiveService.readTrackerRecordInScope('lifestyle', scope, a.id)!['title'],
      'Kitap',
    );
    expect(
      HiveService.readTrackerRecordInScope('lifestyle', 'user-b', a.id),
      isNull,
    );
    await LifestyleWriter.updateActivity(
      LifestyleActivity.fromMap({...a.toMap(), 'title': 'Roman'}),
    );
    expect(titles(), ['Roman']);
    expect((await rows()).map((r) => (r.recordId, r.op)), [
      (a.id, WriteOp.create),
      (a.id, WriteOp.update),
    ]);
    await LifestyleWriter.deleteActivity(a.id);
    expect(titles(), isEmpty);
    // Silme kapıdan GEÇMEZ (sert silme: silinen değer ve kimlik günlükte
    // kalmasın).
    expect((await rows()).map((r) => (r.recordId, r.op)), [
      ('', WriteOp.create),
      ('', WriteOp.update),
    ]);
  });

  test('kapı bağlı: faktör save (create sonra update) ve delete günlükten '
      'geçer; anahtar lf_<tarih>', () async {
    TrackerEntryGateWriter.executor = exec;
    final repo = factors.LifestyleRepository();
    final d = DateTime(2026, 12, 15);
    await repo.save(factor(d));
    await repo.save(factor(d, cups: 5));
    expect(repo.getByDate(d)!.caffeineCups, 5);
    Future<List<WriteJournalRow>> mine() async => [
      for (final r in await db.select(db.writeJournals).get())
        if (r.recordId == 'lf_2026-12-15') r,
    ];
    expect((await mine()).every((r) => r.inverseEnc.isNotEmpty), isTrue);
    expect((await rows()).map((r) => (r.recordId, r.op)), [
      ('lf_2026-12-15', WriteOp.create),
      ('lf_2026-12-15', WriteOp.update),
    ]);
    await repo.delete(d);
    expect(repo.getByDate(d), isNull);
    expect((await rows()).map((r) => (r.recordId, r.op)), [
      ('', WriteOp.create),
      ('', WriteOp.update),
    ]);
    // Sert silme: faktör silinince o kaydın günlük ters bilgisi ve kimliği
    // (içinde tarih vardır) boşalır.
    final after = await db.select(db.writeJournals).get();
    expect(after, hasLength(2));
    expect(after.every((r) => r.occurredAt == 0), isTrue);
    expect(after.every((r) => r.inverseEnc.isEmpty), isTrue);
  });

  test('kapı bağlı: hiç kaydedilmemiş günün silinmesi sessiz no-op, '
      'komşu kayıt durur', () async {
    TrackerEntryGateWriter.executor = exec;
    final repo = factors.LifestyleRepository();
    await repo.save(factor(DateTime(2026, 12, 14)));
    await repo.delete(DateTime(2026, 12, 20));
    expect(repo.getByDate(DateTime(2026, 12, 14)), isNotNull);
    await LifestyleWriter.deleteActivity('yok-id');
    expect(HiveService.readLifestyleActivities(), hasLength(1));
  });

  test(
    'kapı yok (executor null): eski doğrudan yol, günlük satırı yok',
    () async {
      final a = activity('Dizi');
      await LifestyleWriter.addActivity(a);
      await LifestyleWriter.updateActivity(
        LifestyleActivity.fromMap({...a.toMap(), 'title': 'Film'}),
      );
      final repo = factors.LifestyleRepository();
      final d = DateTime(2026, 12, 15);
      await repo.save(factor(d));
      expect(titles(), ['Film']);
      expect(repo.getByDate(d), isNotNull);
      await repo.delete(d);
      await LifestyleWriter.deleteActivity(a.id);
      expect(HiveService.readLifestyleActivities(), isEmpty);
      expect(await applied(), isEmpty);
    },
  );

  test('kapı bağlı, ters bilgi anahtarı yok (rejected): doğrudan yol yazar, '
      'günlük yok', () async {
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(() async => Uint8List(0)),
    );
    final a = activity('Oyun');
    await LifestyleWriter.addActivity(a);
    final repo = factors.LifestyleRepository();
    await repo.save(factor(DateTime(2026, 12, 15)));
    expect(HiveService.readLifestyleActivities(), hasLength(2));
    await LifestyleWriter.deleteActivity(a.id);
    expect(HiveService.readLifestyleActivities(), hasLength(1));
    expect(await applied(), isEmpty);
  });

  test('kapı ham istisna (getJournal Error, günlüğe yazılmadan): doğrudan yol '
      'PLANDAKİ kapsama yazar, hesap değişse de', () async {
    final scopeA = HiveService.currentScope();
    TrackerEntryGateWriter.executor = _RawBoom(
      exec,
      before: () => ScopeService.setCurrentUserId('user-b'),
    );
    await LifestyleWriter.addActivity(activity('Ham'));
    expect(await applied(), isEmpty);
    expect(HiveService.readLifestyleActivities(), isEmpty); // user-b boş
    ScopeService.setCurrentUserId('user-a');
    expect(HiveService.currentScope(), scopeA);
    expect(titles(), ['Ham']);
  });

  test('prior geri alma (a): var olan etkinlik update, ileri adımdan sonra '
      'işaretleme hatası → eski değer geri gelir', () async {
    final a = activity('Eski');
    TrackerEntryGateWriter.executor = exec;
    await LifestyleWriter.addActivity(a);
    TrackerEntryGateWriter.executor = _MarkBoom(exec);
    await expectLater(
      LifestyleWriter.updateActivity(
        LifestyleActivity.fromMap({...a.toMap(), 'title': 'Yeni'}),
      ),
      throwsStateError,
    );
    expect(titles(), ['Eski']);
  });

  test('sert silme (a): create+update kapıdan, sonra silme → o kaydın hiçbir '
      'günlük satırında ters bilgi kalmaz', () async {
    TrackerEntryGateWriter.executor = exec;
    final a = activity('Gizli');
    await LifestyleWriter.addActivity(a);
    await LifestyleWriter.updateActivity(
      LifestyleActivity.fromMap({...a.toMap(), 'title': 'Gizli2'}),
    );
    Future<List<WriteJournalRow>> mine() async => [
      for (final r in await db.select(db.writeJournals).get())
        if (r.recordId == a.id) r,
    ];
    final before = await mine();
    expect(before, hasLength(2));
    expect(before.every((r) => r.inverseEnc.isNotEmpty), isTrue);
    await LifestyleWriter.deleteActivity(a.id);
    expect(titles(), isEmpty);
    expect(await mine(), isEmpty); // kimlik de gider
    final ids = before.map((r) => r.journalId).toSet();
    final after = [
      for (final r in await db.select(db.writeJournals).get())
        if (ids.contains(r.journalId)) r,
    ];
    expect(after, hasLength(2)); // satırın kendisi kalır
    expect(after.every((r) => r.inverseEnc.isEmpty), isTrue);
    expect(after.every((r) => r.recordId.isEmpty), isTrue);
  });

  test('sert silme (b): takılı GÜNCELLEME niyeti → silme → AYNI içerik yeniden '
      'yazılır → Recovery: kayıt yeni değerde KALIR, satır failed', () async {
    final a = activity('Önce');
    TrackerEntryGateWriter.executor = exec;
    await LifestyleWriter.addActivity(a);
    final scopeA = HiveService.currentScope();
    final plan = WriteGate.planHive(
      HiveWriteRequest(
        target: TrackerHiveExecutor.target('lifestyle', scopeA, a.id),
        op: WriteOp.update,
        recordId: a.id,
        payload: {...a.toMap(), 'title': 'Yarım'},
        kind: 'lifestyle',
        source: WriteSource.ui,
        origin: WriteOrigin.confirmed,
        occurredAt: 1,
        idempotencyKey: 'k-life-stuck',
      ),
      kCtx,
    ).plan!;
    await expectLater(
      WriteGate.commit(plan, _CrashAfterStep(exec)),
      throwsA(isA<SimulatedCrash>()),
    );
    final stuck = (await exec.journalByStatus(JournalStatus.intent)).single;
    expect(stuck.inverseEnc, isNotEmpty);
    await LifestyleWriter.deleteActivity(a.id);
    expect(titles(), isEmpty);
    // Niyetin `written` yüküyle AYNI içerik doğrudan yeniden yazılır:
    // current == written. Kanca ters bilgiyi boşaltmadıysa Recovery bunu
    // 'Önce'ye (prior) geri alırdı.
    final written = {...a.toMap(), 'title': 'Yarım'};
    await HiveService.putTrackerRecordInScope(
      'lifestyle',
      scopeA,
      a.id,
      written,
    );
    expect(await Recovery.run(exec, (_) async => null), 1);
    expect(
      HiveService.readTrackerRecordInScope('lifestyle', scopeA, a.id),
      written,
    );
    expect(titles(), ['Yarım']);
    expect(
      (await exec.getJournal(stuck.journalId))!.status,
      JournalStatus.failed,
    );
  });

  test(
    'silme guard\'ı ile eşzamanlı kapı yazımı serileşir (kilitlenme yok)',
    () async {
      RecordErasureHook.locker = recordEraseLocker;
      addTearDown(() => RecordErasureHook.locker = null);
      TrackerEntryGateWriter.executor = exec;
      final a = activity('Yarış');
      await LifestyleWriter.addActivity(a);
      await Future.wait([
        LifestyleWriter.deleteActivity(a.id),
        LifestyleWriter.updateActivity(
          LifestyleActivity.fromMap({...a.toMap(), 'title': 'Yarış2'}),
        ),
      ]).timeout(const Duration(seconds: 10));
      // Sıra kilitle belirlenir; ikisi de tamamlanır, kayıt tutarlı kalır.
      expect(titles().length, lessThanOrEqualTo(1));
    },
  );

  test('prior geri alma (c): kesilmiş intent + Recovery.run → satır kapanır, '
      'özgün kapsamdaki kayıt prior\'a döner (hesap değişse de)', () async {
    final a = activity('Önce');
    TrackerEntryGateWriter.executor = exec;
    await LifestyleWriter.addActivity(a);
    final scopeA = HiveService.currentScope();
    final prior = HiveService.readTrackerRecordInScope(
      'lifestyle',
      scopeA,
      a.id,
    );
    final target = TrackerHiveExecutor.target('lifestyle', scopeA, a.id);
    final plan = WriteGate.planHive(
      HiveWriteRequest(
        target: target,
        op: WriteOp.update,
        recordId: a.id,
        payload: {...a.toMap(), 'title': 'Yarım'},
        kind: 'lifestyle',
        source: WriteSource.ui,
        origin: WriteOrigin.confirmed,
        occurredAt: 1,
        idempotencyKey: 'k-life-crash',
      ),
      kCtx,
    ).plan!;
    await expectLater(
      WriteGate.commit(plan, _CrashAfterStep(exec)),
      throwsA(isA<SimulatedCrash>()),
    );
    expect(titles(), ['Yarım']);

    ScopeService.setCurrentUserId('user-b');
    final other = {'id': a.id, 'title': 'B-hesabı'};
    await HiveService.putTrackerRecordInScope(
      'lifestyle',
      HiveService.currentScope(),
      a.id,
      other,
    );
    expect(await Recovery.run(exec, (_) async => null), 1);
    expect(
      HiveService.readTrackerRecordInScope('lifestyle', scopeA, a.id),
      prior,
    );
    expect(titles(), ['B-hesabı']); // user-b dokunulmadı
    final j = await exec.getJournal(plan.journal.journalId);
    expect(j!.status, JournalStatus.rolledBack);
  });

  test('kapı okuma hatası (günlüksüz failed): doğrudan yol PLANDAKİ kapsama '
      'yazar, hesap değişse de', () async {
    final scopeA = HiveService.currentScope();
    TrackerEntryGateWriter.executor = _ReadBoom(
      exec,
      before: () => ScopeService.setCurrentUserId('user-b'),
    );
    final a = activity('Hobi');
    await LifestyleWriter.addActivity(a);
    expect(await applied(), isEmpty);
    expect(HiveService.readLifestyleActivities(), isEmpty); // user-b boş
    ScopeService.setCurrentUserId('user-a');
    expect(HiveService.currentScope(), scopeA);
    expect(titles(), ['Hobi']);
  });

  test('kapı bağlı: hedef kapsam oturumdan değil plandan; hesap değişimi '
      'sonrası geri okuma özgün hesapta', () async {
    TrackerEntryGateWriter.executor = exec;
    final a = activity('Kapsam');
    await LifestyleWriter.addActivity(a);
    ScopeService.setCurrentUserId('user-b');
    expect(HiveService.readLifestyleActivities(), isEmpty);
    ScopeService.setCurrentUserId('user-a');
    expect(titles(), ['Kapsam']);
    final row = (await rows()).single;
    expect(row.recordId, a.id);
  });

  test('kapı bağlı: adım yazımı başarısız (rolledBack) → StateError, kayıt '
      'yazılmaz', () async {
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: _BoomData(),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    await expectLater(
      LifestyleWriter.addActivity(activity('X')),
      throwsStateError,
    );
    await expectLater(
      factors.LifestyleRepository().save(factor(DateTime(2026, 12, 15))),
      throwsStateError,
    );
    expect(HiveService.readLifestyleActivities(), isEmpty);
  });

  test('kapı bağlı: adımdan SONRA Error (günlükte intent) → doğrudan yola '
      'düşmez, StateError görünür', () async {
    TrackerEntryGateWriter.executor = _ErrorAfterStep(exec);
    await expectLater(
      LifestyleWriter.addActivity(activity('Y')),
      throwsStateError,
    );
    expect(await exec.journalByStatus(JournalStatus.intent), hasLength(1));
  });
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

/// Günlüğe hiç yazılmadan commit başında ham Error (getJournal); [before] önce.
class _RawBoom extends DriftJournalExecutor {
  _RawBoom(DriftJournalExecutor e, {this.before})
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final void Function()? before;

  @override
  Future<JournalEntry?> getJournal(String journalId) {
    before?.call();
    throw StateError('ham');
  }
}

/// İleri adımdan sonra işaretleme Exception atar; kapı telafi eder.
class _MarkBoom extends DriftJournalExecutor {
  _MarkBoom(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw Exception('işaretleme');
}

/// İleri adımdan sonra süreç çöker (SimulatedCrash); satır intent'te kalır.
class _CrashAfterStep extends DriftJournalExecutor {
  _CrashAfterStep(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw SimulatedCrash();
}

/// Adım yazıldıktan SONRA Error (intent satırı günlükte).
class _ErrorAfterStep extends DriftJournalExecutor {
  _ErrorAfterStep(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw StateError('database closed');
}

/// Yaşam tarzı adımının yazımı Exception atar; kapı telafi eder (rolledBack).
class _BoomData extends TrackerHiveExecutor {
  _BoomData() : super(others: FakeExecutor());

  @override
  Future<void> write(StoreKind store, String target, Map<String, Object?> p) =>
      throw Exception('boom');
}
