// LIFE-099c2b4 — TrackerEntryWriter.addEntry/updateEntry tek yazma kapısından:
// kapı bağlıyken günlük satırı `applied` olur ve değer eski yolla aynı
// bayraklarla yazılır; kapı yokken eski doğrudan yol (günlük satırı yok).
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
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

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_trk_writer_');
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

  test('kapı bağlı: addEntryWithId günlükte create/applied; değer ve '
      'yerel-yaratım bayrakları eski yolla aynı', () async {
    TrackerEntryGateWriter.executor = exec;
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 3,
    );
    final rows = await applied();
    expect(rows.map((r) => (r.recordId, r.op, r.kind)), [
      (id, WriteOp.create, TrackerEntryGateWriter.kind),
    ]);
    expect(
      rows.single.occurredAt,
      DateTime(2026, 12, 15, 9).millisecondsSinceEpoch,
    );
    final raw = HiveService.readEntry(id)!;
    expect(raw['valueNum'], 3);
    expect(raw['localSyncPending'], true);
    expect(raw['localSyncCreated'], true);
    expect(raw.containsKey('localSyncCreateAttempted'), false);
  });

  test('kapı bağlı: updateEntry günlükte update/applied; mevcut '
      'localSyncCreated/CreateAttempted korunur', () async {
    TrackerEntryGateWriter.executor = exec;
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 3,
    );
    final scope = HiveService.currentScope();
    final cur = HiveService.readTrackerRecordInScope(
      'tracker_entries',
      scope,
      id,
    )!;
    await HiveService.putTrackerRecordInScope('tracker_entries', scope, id, {
      ...cur,
      'localSyncCreateAttempted': true,
    });
    await TrackerEntryWriter.updateEntry(
      id: id,
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 10),
      valueNum: 4,
    );
    final rows = await applied();
    expect(rows.where((r) => r.op == WriteOp.update).single.recordId, id);
    final raw = HiveService.readEntry(id)!;
    expect(raw['valueNum'], 4);
    expect(raw['localSyncPending'], true);
    expect(raw['localSyncCreated'], true);
    expect(raw['localSyncCreateAttempted'], true);
  });

  test('kapı bağlı: eski (yerel yaratılmamış) kayıtta update '
      'localSyncCreated eklemez', () async {
    TrackerEntryGateWriter.executor = exec;
    await HiveService.writeTrackerEntry('legacy', {
      'id': 'legacy',
      'trackerId': 'tr-1',
      'valueNum': 1,
    });
    await TrackerEntryWriter.updateEntry(
      id: 'legacy',
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 10),
      valueNum: 2,
    );
    final raw = HiveService.readEntry('legacy')!;
    expect(raw['valueNum'], 2);
    expect(raw['localSyncPending'], true);
    expect(raw.containsKey('localSyncCreated'), false);
    expect((await applied()).single.recordId, 'legacy');
  });

  test('kapı bağlı: kalıcı silinmiş izciye addEntry StateError, günlük '
      'satırı yok, kayıt yazılmaz', () async {
    TrackerEntryGateWriter.executor = exec;
    await HiveService.writePermanentErasures({'tr-gone': 'tracker'});
    await expectLater(
      TrackerEntryWriter.addEntryWithId(
        trackerId: 'tr-gone',
        occurredAt: DateTime(2026, 12, 15, 9),
        valueNum: 1,
      ),
      throwsStateError,
    );
    expect(await applied(), isEmpty);
    expect(HiveService.readTrackerEntries(), isEmpty);
  });

  test(
    'kapı yok (executor null): eski doğrudan yol, günlük satırı yok',
    () async {
      final id = await TrackerEntryWriter.addEntryWithId(
        trackerId: 'tr-1',
        occurredAt: DateTime(2026, 12, 15, 9),
        valueNum: 5,
      );
      final raw = HiveService.readEntry(id)!;
      expect(raw['valueNum'], 5);
      expect(raw['localSyncCreated'], true);
      expect(await applied(), isEmpty);
    },
  );

  test('kapı bağlı, GERÇEK kapalı Drift (db.close): addEntry kaydı doğrudan '
      'yolla yazar', () async {
    // Bellek içi Drift kapanınca yeniden açılıp tabloları kurar; kapalı
    // davranışı için dosya tabanlı DB kullanılır.
    final fileDb = AppDatabase.forTesting(
      NativeDatabase(File('${fixture.path}/closed.db')),
    );
    final fileExec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(fileDb),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    await fileExec.journalByStatus(JournalStatus.applied); // açık, çalışıyor
    TrackerEntryGateWriter.executor = fileExec;
    await fileDb.close();
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 13,
    );
    final raw = HiveService.readEntry(id)!;
    expect(raw['valueNum'], 13);
    expect(raw['localSyncCreated'], true);
    expect(HiveService.readTrackerEntries(), hasLength(1));
  });

  test('kapı bağlı: getJournal HER ZAMAN FormatException atar, putJournal '
      'hiç çağrılmaz → kayıt tam bir kez yazılır', () async {
    final ex = _AlwaysUnreadable(exec);
    TrackerEntryGateWriter.executor = ex;
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 14,
    );
    expect(HiveService.readEntry(id)!['valueNum'], 14);
    expect(HiveService.readTrackerEntries(), hasLength(1));
    expect(ex.puts, 0);
    expect(await applied(), isEmpty);
  });

  test('kapı bağlı, ters bilgi anahtarı yok (rejected): kapı hiçbir şey '
      'yazmaz, doğrudan yol yazar', () async {
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(() async => Uint8List(0)),
    );
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 8,
    );
    expect(HiveService.readEntry(id)!['valueNum'], 8);
    expect(await applied(), isEmpty);
  });

  test('kapı bağlı: adımdan SONRA Error (günlükte intent) → doğrudan yola '
      'düşmez, StateError görünür', () async {
    TrackerEntryGateWriter.executor = _ErrorAfterStep(exec);
    await expectLater(
      TrackerEntryWriter.addEntryWithId(
        trackerId: 'tr-1',
        occurredAt: DateTime(2026, 12, 15, 9),
        valueNum: 9,
      ),
      throwsStateError,
    );
    expect(await exec.journalByStatus(JournalStatus.intent), hasLength(1));
  });

  test('kapı bağlı: JSON\'a çevrilemeyen meta kaydı düşürmez', () async {
    TrackerEntryGateWriter.executor = exec;
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: double.nan,
    );
    expect(HiveService.readEntry(id), isNotNull);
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
      TrackerEntryWriter.addEntryWithId(
        trackerId: 'tr-1',
        occurredAt: DateTime(2026, 12, 15, 9),
        valueNum: 7,
      ),
      throwsStateError,
    );
    expect(HiveService.readTrackerEntries(), isEmpty);
  });

  test('kapı bağlı: ön koşul okuması fırlatır (failed, günlükte satır yok) → '
      'doğrudan yol yazar', () async {
    TrackerEntryGateWriter.executor = _ReadBoom(exec);
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 11,
    );
    expect(HiveService.readEntry(id)!['valueNum'], 11);
    expect(await exec.journalByStatus(JournalStatus.failed), isEmpty);
  });

  test('kapı bağlı: günlük okunamıyor (kapalı DB değil) → satırın varlığı '
      'bilinmez, doğrudan yol İKİNCİ kez yazmaz, StateError', () async {
    TrackerEntryGateWriter.executor = _UnreadableJournal(exec);
    await expectLater(
      TrackerEntryWriter.addEntryWithId(
        trackerId: 'tr-1',
        occurredAt: DateTime(2026, 12, 15, 9),
        valueNum: 12,
      ),
      throwsStateError,
    );
  });

  test('kapı bağlı: commit sırasında hesap değişse doğrudan yol PLANDAKİ '
      'kapsama yazar', () async {
    final scopeA = HiveService.currentScope();
    TrackerEntryGateWriter.executor = _ReadBoom(
      exec,
      before: () => ScopeService.setCurrentUserId('user-b'),
    );
    const id = 'e-scope';
    await TrackerEntryGateWriter.write(id, {
      'id': id,
      'trackerId': 'tr-1',
      'occurredAtEpochMs': 1,
      'valueNum': 3,
    }, op: WriteOp.create);
    expect(
      HiveService.readTrackerRecordInScope('tracker_entries', scopeA, id),
      isNotNull,
    );
    expect(HiveService.readEntry(id), isNull); // user-b kapsamı boş
  });

  // P2 (LIFE-099c2b4 karşıt inceleme): bayraklar commit'ten ÖNCE okunursa,
  // commit içindeki await'ler sırasında değişen localSync* bayat geri yazılırdı.
  Future<String> seedEntry() async {
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 3,
    );
    expect(HiveService.readEntry(id)!['localSyncCreated'], true);
    return id;
  }

  Future<void> updateTo(String id) => TrackerEntryWriter.updateEntry(
    id: id,
    trackerId: 'tr-1',
    occurredAt: DateTime(2026, 12, 15, 10),
    valueNum: 4,
  );

  test('commit penceresinde localSyncCreated kalkarsa (ack) yazım onu '
      'diriltmez', () async {
    final id = await seedEntry();
    final scope = HiveService.currentScope();
    TrackerEntryGateWriter.executor = _HookedJournal(exec, () async {
      final cur = HiveService.readTrackerRecordInScope(
        'tracker_entries',
        scope,
        id,
      )!;
      cur.remove('localSyncCreated');
      await HiveService.putTrackerRecordInScope(
        'tracker_entries',
        scope,
        id,
        cur,
      );
    });
    await updateTo(id);
    final raw = HiveService.readEntry(id)!;
    expect(raw['valueNum'], 4);
    expect(raw['localSyncPending'], true);
    expect(raw.containsKey('localSyncCreated'), false);
  });

  test(
    'commit penceresinde eklenen localSyncCreateAttempted kaybolmaz',
    () async {
      final id = await seedEntry();
      final scope = HiveService.currentScope();
      TrackerEntryGateWriter.executor = _HookedJournal(exec, () async {
        final cur = HiveService.readTrackerRecordInScope(
          'tracker_entries',
          scope,
          id,
        )!;
        await HiveService.putTrackerRecordInScope(
          'tracker_entries',
          scope,
          id,
          {...cur, 'localSyncCreateAttempted': true},
        );
      });
      await updateTo(id);
      final raw = HiveService.readEntry(id)!;
      expect(raw['valueNum'], 4);
      expect(raw['localSyncCreated'], true);
      expect(raw['localSyncCreateAttempted'], true);
    },
  );

  test('commit içi geri alma prior değeri yazar (yeniden kurulan yük '
      'yalnız ileri adımda)', () async {
    final id = await seedEntry();
    TrackerEntryGateWriter.executor = _MarkStepBoom(exec);
    await expectLater(updateTo(id), throwsStateError);
    final raw = HiveService.readEntry(id)!;
    expect(raw['valueNum'], 3, reason: 'geri alma eski değeri yazdı');
  });

  // LIFE-099c2b7 — yumuşak silme ve geri getirme de kapıdan.
  test('kapı bağlı: deleteEntry günlükte update/applied; isDeleted ve '
      'yerel-yaratım bayrakları korunur', () async {
    TrackerEntryGateWriter.executor = exec;
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: 'tr-1',
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 3,
    );
    await TrackerEntryWriter.deleteEntry(id);
    final rows = await applied();
    expect(rows.map((r) => (r.recordId, r.op)), [
      (id, WriteOp.create),
      (id, WriteOp.update),
    ]);
    final raw = HiveService.readEntry(id)!;
    expect(raw['isDeleted'], true);
    expect(raw['valueNum'], 3);
    expect(raw['localSyncPending'], true);
    expect(raw['localSyncCreated'], true);
  });

  test('kapı bağlı: deleteEntry adımı düşerse kayıt silinmiş görünmez '
      '(eski doğrudan yol çalışmaz)', () async {
    final id = await seedEntry();
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: exec.journal,
      data: _BoomData(),
      inverseCipher: exec.inverseCipher!,
    );
    await expectLater(TrackerEntryWriter.deleteEntry(id), throwsStateError);
    expect(HiveService.readEntry(id)!['isDeleted'], isNot(true));
    final rolled = await exec.journalByStatus(JournalStatus.rolledBack);
    expect(rolled.map((r) => (r.recordId, r.op)), [(id, WriteOp.update)]);
  });

  test('kapı bağlı: deleteEntry commit penceresinde kalıcı silme araya '
      'girerse kayıt dirilmez', () async {
    final id = await seedEntry();
    TrackerEntryGateWriter.executor = _HookedJournal(exec, () async {
      await HiveService.writePermanentErasures({id: 'entry'});
      await HiveService.deleteTrackerEntry(id);
    });
    await expectLater(TrackerEntryWriter.deleteEntry(id), throwsA(anything));
    expect(HiveService.readEntry(id), isNull);
    expect(await applied(), isEmpty);
  });

  test(
    'kapı yokken deleteEntry eski doğrudan yol (günlük satırı yok)',
    () async {
      final id = await seedEntry();
      await TrackerEntryWriter.deleteEntry(id);
      expect(HiveService.readEntry(id)!['isDeleted'], true);
      expect(await applied(), isEmpty);
    },
  );

  test('kapı bağlı: restoreEntry yeni kimliği günlükte create/applied; '
      'ikinci çağrı aynı kopyayı döner, yeni satır yazmaz', () async {
    final trackerId = await TrackerWriter.createTracker(
      title: 'Synthetic gate tracker',
    );
    TrackerEntryGateWriter.executor = exec;
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: trackerId,
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 5,
    );
    await TrackerEntryWriter.deleteEntry(id);
    final restoredId = await TrackerEntryWriter.restoreEntry(
      id: id,
      trackerId: trackerId,
    );
    expect(restoredId, isNot(id));
    final rows = await applied();
    expect(rows.map((r) => (r.recordId, r.op)), [
      (id, WriteOp.create),
      (id, WriteOp.update),
      (restoredId, WriteOp.create),
    ]);
    final raw = HiveService.readEntry(restoredId)!;
    expect(raw['isDeleted'], false);
    expect(raw['valueNum'], 5);
    expect(raw['meta'][trackerEntryRestoreSourceKey], id);
    expect(raw['localSyncPending'], true);
    expect(raw['localSyncCreated'], true);
    expect(HiveService.readEntry(id)!['isDeleted'], true, reason: 'kaynak');

    final again = await TrackerEntryWriter.restoreEntry(
      id: id,
      trackerId: trackerId,
    );
    expect(again, restoredId);
    expect((await applied()).length, 3);
  });

  test('kapı bağlı: restoreEntry adımı düşerse kopya yazılmaz', () async {
    final trackerId = await TrackerWriter.createTracker(
      title: 'Synthetic gate tracker',
    );
    final id = await TrackerEntryWriter.addEntryWithId(
      trackerId: trackerId,
      occurredAt: DateTime(2026, 12, 15, 9),
      valueNum: 5,
    );
    await TrackerEntryWriter.deleteEntry(id);
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: exec.journal,
      data: _BoomData(),
      inverseCipher: exec.inverseCipher!,
    );
    await expectLater(
      TrackerEntryWriter.restoreEntry(id: id, trackerId: trackerId),
      throwsStateError,
    );
    final copies = HiveService.readTrackerEntries().where((m) => m['id'] != id);
    expect(copies, isEmpty);
    // Hata kaynaktan değil kapıdan: kaynak hâlâ silinmiş durumda ve kopyanın
    // create satırı geri alınmış.
    expect(HiveService.readEntry(id)!['isDeleted'], true);
    final rolled = await exec.journalByStatus(JournalStatus.rolledBack);
    expect(rolled.map((r) => r.op), [WriteOp.create]);
    expect(rolled.single.recordId, isNot(id));
  });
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

/// İlk günlük yazımından (intent) ÖNCE [hook] çalışır: commit penceresinde
/// başka bir yolun kaydı değiştirmesini benzetir.
class _HookedJournal extends DriftJournalExecutor {
  _HookedJournal(DriftJournalExecutor e, this.hook)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final Future<void> Function() hook;
  bool _done = false;

  @override
  Future<void> putJournal(JournalEntry entry) async {
    if (!_done) {
      _done = true;
      await hook();
    }
    return super.putJournal(entry);
  }
}

/// Ön koşul okuması Exception atar → commit `failed`, günlükte satır yok.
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

/// Adım sonrası commit hatası + günlük okuması StateError DEĞİL (bozuk satır).
class _UnreadableJournal extends DriftJournalExecutor {
  _UnreadableJournal(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  bool _put = false;

  @override
  Future<void> putJournal(JournalEntry entry) {
    _put = true;
    return super.putJournal(entry);
  }

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw StateError('boom');
  @override
  Future<JournalEntry?> getJournal(String journalId) => _put
      ? throw const FormatException('bozuk satır')
      : super.getJournal(journalId);
}

/// getJournal her zaman FormatException; putJournal çağrıları sayılır.
class _AlwaysUnreadable extends DriftJournalExecutor {
  _AlwaysUnreadable(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  int puts = 0;

  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      throw const FormatException('bozuk satır');
  @override
  Future<void> putJournal(JournalEntry entry) {
    puts++;
    return super.putJournal(entry);
  }
}

/// Adım yazıldıktan SONRA Error (intent satırı günlükte).
class _ErrorAfterStep extends DriftJournalExecutor {
  _ErrorAfterStep(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw StateError('database closed');
}

/// İzci adımının yazımı Exception atar; kapı telafi eder (rolledBack).
class _BoomData extends TrackerHiveExecutor {
  _BoomData() : super(others: FakeExecutor());

  @override
  Future<void> write(StoreKind store, String target, Map<String, Object?> p) =>
      throw Exception('boom');
}
