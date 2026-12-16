// LIFE-099c2c1 — permanent erasure content deletes go through the single write
// gate: journal row (delete/applied), record lock, account check, idempotency,
// and the unchanged behaviour of TrackerErasureService.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_erasure_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  final erased = <String>[];

  Future<List<JournalEntry>> applied() =>
      exec.journalByStatus(JournalStatus.applied);

  Future<void> seed(String type, String id, {String scope = 'user-a'}) {
    switch (type) {
      case 'tracker':
        final t = Tracker(
          id: id,
          title: 'T $id',
          icon: 'category',
          colorHex: '#5B8DEF',
          sortOrder: 0,
          isArchived: true,
          valueType: TrackerValueType.numeric,
          unit: 'count',
          createdAtEpochMs: 100,
          updatedAtEpochMs: 200,
        );
        return HiveService.putTrackerRecordInScope(
          'trackers',
          scope,
          id,
          t.toMap(),
        );
      case 'entry':
        return HiveService.putTrackerRecordInScope(
          'tracker_entries',
          scope,
          id,
          {'id': id, 'trackerId': 'tr-1', 'value': 1},
        );
      default:
        return HiveService.putTrackerRecordInScope('tracker_plans', scope, id, {
          'id': id,
          'trackerId': 'tr-1',
          'title': 'P',
        });
    }
  }

  const boxes = {
    'tracker': 'trackers',
    'entry': 'tracker_entries',
    'plan': 'tracker_plans',
  };
  const kinds = {
    'tracker': 'tracker',
    'entry': 'tracker_entry',
    'plan': 'tracker_plan',
  };
  Map<String, dynamic>? read(
    String type,
    String id, [
    String scope = 'user-a',
  ]) => HiveService.readTrackerRecordInScope(boxes[type]!, scope, id);

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_erasure_gate_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 11 + 1) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    erased.clear();
    RecordErasureHook.handler = (id) async => erased.add(id);
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    RecordErasureHook.handler = null;
    RecordWriteLock.locker = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  for (final type in boxes.keys) {
    group(type, () {
      test('gate bound: delete is journaled as delete/applied and the row '
          'is removed', () async {
        TrackerEntryGateWriter.executor = exec;
        await seed(type, 'r-1');
        await TrackerErasureGateWriter.delete(type, 'r-1', scope: 'user-a');
        expect(read(type, 'r-1'), isNull);
        final del = (await applied()).where((r) => r.op == WriteOp.delete);
        expect(del.map((r) => (r.recordId, r.kind)), [('r-1', kinds[type])]);
      });

      test('gate bound: the record lock is taken (delete waits for a holder '
          'of erase:<id>)', () async {
        TrackerEntryGateWriter.executor = exec;
        await seed(type, 'r-2');
        final release = Completer<void>();
        final holder = writeGateLock.synchronized({
          recordEraseLockKey('r-2'),
        }, () => release.future);
        var done = false;
        final f = TrackerErasureGateWriter.delete(
          type,
          'r-2',
          scope: 'user-a',
        ).then((_) => done = true);
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(done, isFalse);
        expect(read(type, 'r-2'), isNotNull);
        release.complete();
        await holder;
        await f;
        expect(read(type, 'r-2'), isNull);
      });

      test('gate bound: other account current -> refused, no row of either '
          'account is touched, no journal row', () async {
        TrackerEntryGateWriter.executor = exec;
        await seed(type, 'r-3');
        await seed(type, 'r-3', scope: 'user-b');
        ScopeService.setCurrentUserId('user-b');
        await expectLater(
          TrackerErasureGateWriter.delete(type, 'r-3', scope: 'user-a'),
          throwsA(isA<BackupOperationCancelled>()),
        );
        expect(read(type, 'r-3'), isNotNull);
        expect(read(type, 'r-3', 'user-b'), isNotNull);
        expect(await applied(), isEmpty);
      });

      test(
        'repeated delete is idempotent (no error, row stays gone)',
        () async {
          TrackerEntryGateWriter.executor = exec;
          await seed(type, 'r-4');
          await TrackerErasureGateWriter.delete(type, 'r-4', scope: 'user-a');
          await TrackerErasureGateWriter.delete(type, 'r-4', scope: 'user-a');
          expect(read(type, 'r-4'), isNull);
          final del = (await applied()).where((r) => r.op == WriteOp.delete);
          expect(del.every((r) => r.recordId == 'r-4'), isTrue);
        },
      );

      test('no gate: legacy direct path under the record lock, scope checked '
          'inside the lock', () async {
        await seed(type, 'r-5');
        final locked = <String>[];
        RecordWriteLock.locker =
            <T>(Iterable<String> ids, Future<T> Function() body) {
              locked.addAll(ids);
              return body();
            };
        await TrackerErasureGateWriter.delete(type, 'r-5', scope: 'user-a');
        expect(locked, ['r-5']);
        expect(read(type, 'r-5'), isNull);

        await seed(type, 'r-6');
        RecordWriteLock.locker =
            <T>(Iterable<String> ids, Future<T> Function() body) {
              ScopeService.setCurrentUserId('user-b'); // switch while waiting
              return body();
            };
        await expectLater(
          TrackerErasureGateWriter.delete(type, 'r-6', scope: 'user-a'),
          throwsA(isA<BackupOperationCancelled>()),
        );
        expect(read(type, 'r-6'), isNotNull);
      });
    });
  }

  group('TrackerErasureService through the gate', () {
    test('archived tracker + children: all three deletes are journaled, rows '
        'gone, inverse hook called, result unchanged', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await seed('entry', 'e-1');
      await seed('plan', 'p-1');
      final r = await TrackerErasureService.deleteArchived(['tr-1']);
      expect(r.deletedCount, 1);
      expect(HiveService.readTrackers(), isEmpty);
      expect(HiveService.readTrackerEntries(), isEmpty);
      expect(HiveService.readTrackerPlans(), isEmpty);
      final del = (await applied()).where((x) => x.op == WriteOp.delete);
      expect(del.map((x) => (x.recordId, x.kind)).toSet(), {
        ('e-1', 'tracker_entry'),
        ('p-1', 'tracker_plan'),
        ('tr-1', 'tracker'),
      });
      expect(erased.toSet(), {'e-1', 'p-1', 'tr-1'});
      expect(HiveService.isPermanentlyErased('tr-1'), isTrue);
    });

    test('repeating the erasure is safe and idempotent', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await TrackerErasureService.deleteArchived(['tr-1']);
      final again = await TrackerErasureService.deleteArchived(['tr-1']);
      expect(again.deletedCount, 0);
      expect(HiveService.readTrackers(), isEmpty);
    });

    test('account switch before the delete: the new account row survives, '
        'nothing is journaled, no row of either account is deleted', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await seed('tracker', 'tr-1', scope: 'user-b');
      // Switch right after the erasure marker is written, before the delete.
      final sub = Hive.box<Map>(
        'lifeos_tombstones',
      ).watch().listen((_) => ScopeService.setCurrentUserId('user-b'));
      addTearDown(sub.cancel);
      await expectLater(
        TrackerErasureService.deleteArchived(['tr-1']),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(read('tracker', 'tr-1', 'user-b'), isNotNull);
      expect(read('tracker', 'tr-1'), isNotNull);
      expect(await applied(), isEmpty);
    });
  });
}
