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
}
