// L2-028: geri yüklenen kaydın damgası bu cihazın saatinden ileride olabilir;
// sonraki düzenleme yine de ondan yenidir ve çekiş onu ezmez.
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
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  late int ahead;

  /// Günlük niyeti yazıldıktan sonra, kayıt yazılmadan önce bir kez çalışır.
  Future<void> Function()? beforeWrite;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_edit_restore_');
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
    beforeWrite = null;
    exec = DriftJournalExecutor(
      journal: _HookedJournal(db, () async {
        final hook = beforeWrite;
        beforeWrite = null;
        await hook?.call();
      }),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    ahead = DateTime.now().millisecondsSinceEpoch + 3600000;
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  final tracker = {
    'id': 't1',
    'title': 'Su',
    'valueType': 'number',
    'sortOrder': 0,
    'isArchived': false,
    'deviceId': 'device-b',
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': 5,
  };
  final plan = {
    'id': 'p1',
    'trackerId': 't1',
    'cadence': 'daily',
    'title': 'Plan',
    'deviceId': 'device-b',
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': 5,
  };
  final day = DateTime(2026, 12, 1);
  final entry = TrackerEntry(
    id: 'e1',
    trackerId: 't1',
    occurredAt: day,
    entryDate: day,
    valueNum: 1,
    createdAtEpochMs: 1,
    updatedAtEpochMs: 5,
    deviceId: 'device-b',
    isDeleted: false,
  ).toMap();

  Future<void> restoreAll() async {
    for (final (id, type) in [
      ('t1', 'tracker'),
      ('p1', 'tracker_plan'),
      ('e1', 'entry'),
    ]) {
      await HiveService.writeTombstoneRaw({
        'id': id,
        'entityType': type,
        'deletedAtEpochMs': ahead,
        'deviceId': 'device-b',
      });
    }
    final result = await restoreResyncBackup(
      parseResyncBackups({
        'r': {
          'at': 1000,
          'records': {
            't1': {'kind': 'tracker', 'record': tracker},
            'p1': {'kind': 'plan', 'record': plan},
            'e1': {'kind': 'entry', 'record': entry},
          },
        },
      }).single,
      syncAfter: false,
    );
    expect(result.restored, 3);
  }

  Future<void> editEntry() => TrackerEntryWriter.updateEntry(
    id: 'e1',
    trackerId: 't1',
    occurredAt: day,
    valueNum: 2,
  );

  final cases =
      <
        String,
        (
          Map<String, dynamic>? Function() read,
          Future<void> Function() edit,
          bool Function(Map<String, dynamic> row) edited,
        )
      >{
        'izci': (
          () => HiveService.readTracker('t1'),
          () => TrackerWriter.updateTracker(id: 't1', title: 'Yeni'),
          (r) => r['title'] == 'Yeni',
        ),
        'izci arşivi': (
          () => HiveService.readTracker('t1'),
          () => TrackerWriter.setTrackerArchived('t1', true),
          (r) => r['isArchived'] == true,
        ),
        'girdi': (
          () => HiveService.readEntry('e1'),
          editEntry,
          (r) => r['valueNum'] == 2,
        ),
        'girdi silmesi': (
          () => HiveService.readEntry('e1'),
          () => TrackerEntryWriter.deleteEntry('e1'),
          (r) => r['isDeleted'] == true,
        ),
        'plan': (
          () => HiveService.readTrackerPlan('p1'),
          () => TrackerPlanWriter.upsertPlan(
            id: 'p1',
            trackerId: 't1',
            cadence: PlanCadence.daily,
            title: 'Yeni',
          ),
          (r) => r['title'] == 'Yeni',
        ),
      };

  for (final gate in [true, false]) {
    for (final MapEntry(key: name, value: (read, edit, edited))
        in cases.entries) {
      test('$name kapı=$gate: düzenleme geri yüklenen sürümden yenidir ve '
          'çekişte kalır', () async {
        if (gate) TrackerEntryGateWriter.executor = exec;
        await restoreAll();
        final server = read()!;
        expect(server['updatedAtEpochMs'], ahead + 1);

        await edit();
        final local = read()!;
        expect(edited(local), isTrue);
        expect(local['updatedAtEpochMs'], ahead + 2);
        expect(
          SyncService.isRemoteNewerForTesting(
            server['updatedAtEpochMs'] as int,
            local['updatedAtEpochMs'] as int,
            server['deviceId'] as String,
            local['deviceId'] as String,
            localContent: local,
            remoteContent: server,
          ),
          isFalse,
        );
      });
    }
  }

  test(
    'plan: sunucudaki geri yüklenen sürüm çekilince düzenleme kalır',
    () async {
      TrackerEntryGateWriter.executor = exec;
      await restoreAll();
      final server = HiveService.readTrackerPlan('p1')!;
      await cases['plan']!.$2();
      await SyncService.applyRemoteEncryptedPlanForTesting(
        DecryptedSyncRecord(
          meta: EncryptedSyncRecordMeta(
            id: 'p1',
            userId: 'user-a',
            recordType: 'plan',
            schemaVersion: 1,
            keyVersion: 1,
            deviceId: 'device-b',
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              server['updatedAtEpochMs'] as int,
              isUtc: true,
            ),
            deletedAt: null,
          ),
          payload: server,
        ),
      );
      expect(HiveService.readTrackerPlan('p1')!['title'], 'Yeni');
    },
  );

  for (final (name, box, id) in [
    ('izci', 'trackers', 't1'),
    ('girdi', 'tracker_entries', 'e1'),
    ('plan', 'tracker_plans', 'p1'),
  ]) {
    test('$name: düzenleme yazılırken gelen ileri damgalı sürümden de '
        'yenidir', () async {
      TrackerEntryGateWriter.executor = exec;
      final scope = HiveService.currentScope();
      for (final (b, r) in [
        ('trackers', tracker),
        ('tracker_entries', entry),
        ('tracker_plans', plan),
      ]) {
        await HiveService.putTrackerRecordInScope(
          b,
          scope,
          r['id'] as String,
          r,
        );
      }
      final (read, edit, edited) = cases[name]!;
      beforeWrite = () => HiveService.putTrackerRecordInScope(box, scope, id, {
        ...read()!,
        'updatedAtEpochMs': ahead,
      });
      await edit();
      expect(beforeWrite, isNull);
      expect(edited(read()!), isTrue);
      expect(read()!['updatedAtEpochMs'], ahead + 1);
    });
  }

  test('saati geride olmayan düzenleme kendi zamanını taşır', () async {
    TrackerEntryGateWriter.executor = exec;
    await HiveService.writeTracker('t1', tracker);
    final before = DateTime.now().millisecondsSinceEpoch;
    await TrackerWriter.updateTracker(id: 't1', title: 'Yeni');
    expect(
      HiveService.readTracker('t1')!['updatedAtEpochMs'],
      inInclusiveRange(before, DateTime.now().millisecondsSinceEpoch),
    );
  });
}

class _HookedJournal extends DriftWriteJournalStore {
  _HookedJournal(super.db, this._after);
  final Future<void> Function() _after;

  @override
  Future<void> putJournal(JournalEntry e) async {
    await super.putJournal(e);
    if (e.status == JournalStatus.intent) await _after();
  }
}
