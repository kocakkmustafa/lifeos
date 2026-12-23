// L2-029: çekilen plan, izci, girdi ve silmeler ortak yazma kapısından geçer;
// karar ve hesap denetimi yazım anında yinelenir.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;

  /// Günlük niyeti yazıldıktan sonra, kayıt yazılmadan önce bir kez çalışır.
  Future<void> Function()? beforeWrite;

  /// Kayıt yazılıp günlük `applied` olduktan sonra bir kez çalışır.
  Future<void> Function()? afterApplied;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_pull_gate_');
    ScopeService.setCurrentUserId('user-a');
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    beforeWrite = null;
    afterApplied = null;
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: _HookedJournal(db, (status) async {
        final Future<void> Function()? hook;
        if (status == JournalStatus.intent) {
          hook = beforeWrite;
          beforeWrite = null;
        } else if (status == JournalStatus.applied) {
          hook = afterApplied;
          afterApplied = null;
        } else {
          hook = null;
        }
        await hook?.call();
      }),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    RecordWriteLock.locker = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  Map<String, dynamic> plan(int at, {String title = 'Uzak'}) => {
    'id': 'p1',
    'trackerId': 't1',
    'cadence': 'daily',
    'title': title,
    'body': null,
    'deviceId': 'device-b',
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': at,
  };

  DecryptedSyncRecord record(
    String type,
    int at,
    Map<String, dynamic> payload, {
    bool deleted = false,
  }) {
    final time = DateTime.fromMillisecondsSinceEpoch(at, isUtc: true);
    return DecryptedSyncRecord(
      meta: EncryptedSyncRecordMeta(
        id: 'p1',
        userId: 'user-a',
        recordType: type,
        schemaVersion: 1,
        keyVersion: 1,
        deviceId: 'device-b',
        updatedAt: time,
        deletedAt: deleted ? time : null,
      ),
      payload: payload,
    );
  }

  Future<void> pullPlan(int at) =>
      SyncService.applyRemoteEncryptedPlanForTesting(
        record('plan', at, plan(at)),
      );
  Future<void> pullDelete(int at) =>
      SyncService.applyRemoteEncryptedTombstoneForTesting(
        record('tombstone', at, {
          'id': 'p1',
          'entityType': 'tracker_plan',
          'deletedAtEpochMs': at,
          'deviceId': 'device-b',
        }, deleted: true),
      );

  Future<List<JournalEntry>> applied() =>
      TrackerEntryGateWriter.executor!.journalByStatus(JournalStatus.applied);

  Map<String, dynamic>? inB(String box) =>
      HiveService.readTrackerRecordInScope(box, 'user-b', 'p1');

  /// Çekiş ya sessizce ya da "iptal" ile durur; ikisi de kabul.
  Future<void> stopped(Future<void> pull) async {
    try {
      await pull;
    } on BackupOperationCancelled {
      // beklenen
    }
  }

  test('plan ve silme çekişi günlüğe eşitleme kaynağıyla girer', () async {
    await pullPlan(100);
    expect(HiveService.readTrackerPlan('p1')!['title'], 'Uzak');
    await pullDelete(200);
    expect(HiveService.readTrackerPlan('p1'), isNull);
    expect(HiveService.readTombstone('p1')!['deletedAtEpochMs'], 200);
    expect((await applied()).map((r) => (r.op, r.source)).toSet(), {
      (WriteOp.update, WriteSource.sync),
      (WriteOp.delete, WriteSource.sync),
    });
  });

  test('plan yazılmadan hesap değişir: iki hesaba da yazılmaz', () async {
    var reached = false;
    beforeWrite = () async {
      reached = true;
      ScopeService.setCurrentUserId('user-b');
    };
    await stopped(pullPlan(100));
    expect(reached, isTrue);
    expect(inB('tracker_plans'), isNull);
    ScopeService.setCurrentUserId('user-a');
    expect(HiveService.readTrackerPlan('p1'), isNull);
  });

  test('silme uygulanmadan hesap değişir: kayıt ve iz yerinde kalır', () async {
    await HiveService.writeTrackerPlan('p1', plan(100));
    await HiveService.putTrackerRecordInScope(
      'tracker_plans',
      'user-b',
      'p1',
      plan(50, title: 'B'),
    );
    var reached = false;
    beforeWrite = () async {
      reached = true;
      ScopeService.setCurrentUserId('user-b');
    };
    await stopped(pullDelete(200));
    expect(reached, isTrue);
    expect(inB('tracker_plans')!['title'], 'B');
    expect(HiveService.readTombstone('p1'), isNull);
    ScopeService.setCurrentUserId('user-a');
    expect(HiveService.readTrackerPlan('p1')!['updatedAtEpochMs'], 100);
    expect(HiveService.readTombstone('p1'), isNull);
  });

  test('yazım anında daha yeni yerel düzenleme: çekiş onu ezmez', () async {
    await HiveService.writeTrackerPlan('p1', plan(50, title: 'Eski'));
    var reached = false;
    beforeWrite = () async {
      reached = true;
      await HiveService.writeTrackerPlan('p1', plan(300, title: 'Yerel'));
    };
    await pullPlan(100);
    expect(reached, isTrue);
    expect(HiveService.readTrackerPlan('p1')!['title'], 'Yerel');
  });

  test('silme anında daha yeni yerel düzenleme: kayıt kalır, iz '
      'yazılmaz', () async {
    await HiveService.writeTrackerPlan('p1', plan(50, title: 'Eski'));
    beforeWrite = () =>
        HiveService.writeTrackerPlan('p1', plan(300, title: 'Yerel'));
    await pullDelete(100);
    expect(HiveService.readTrackerPlan('p1')!['title'], 'Yerel');
    expect(HiveService.readTombstone('p1'), isNull);
  });

  test(
    'yazım anında daha yeni silme izi: plan geri gelmez, iz kalır',
    () async {
      beforeWrite = () => HiveService.writeTombstoneRaw({
        'id': 'p1',
        'entityType': 'tracker_plan',
        'deletedAtEpochMs': 300,
        'deviceId': 'device-c',
      });
      await pullPlan(100);
      expect(HiveService.readTrackerPlan('p1'), isNull);
      expect(HiveService.readTombstone('p1')!['deletedAtEpochMs'], 300);
    },
  );

  final laterMark = {
    'id': 'p1',
    'entityType': 'tracker_plan',
    'deletedAtEpochMs': 300,
    'deviceId': 'device-c',
  };

  test('silme sürerken daha yeni silme izi gelirse o kalır', () async {
    await HiveService.writeTrackerPlan('p1', plan(50, title: 'Eski'));
    afterApplied = () => HiveService.writeTombstoneRaw(laterMark);
    await pullDelete(100);
    expect(afterApplied, isNull, reason: 'kanca çalıştı');
    expect(HiveService.readTrackerPlan('p1'), isNull);
    expect(HiveService.readTombstone('p1')!['deletedAtEpochMs'], 300);
    expect(HiveService.readTombstone('p1')!['deviceId'], 'device-c');
  });

  test('yenilen silme izi plan yazılınca kalkar', () async {
    await HiveService.writeTombstoneRaw({...laterMark, 'deletedAtEpochMs': 50});
    await pullPlan(100);
    expect(HiveService.readTrackerPlan('p1')!['title'], 'Uzak');
    expect(HiveService.readTombstone('p1'), isNull);
  });

  test('plan zaten aynıysa yalnız yenilen silme izi kalkar', () async {
    await HiveService.writeTrackerPlan('p1', plan(100));
    await HiveService.writeTombstoneRaw({...laterMark, 'deletedAtEpochMs': 50});
    await pullPlan(100);
    expect(HiveService.readTombstone('p1'), isNull);
    expect(HiveService.readTrackerPlan('p1')!['title'], 'Uzak');
    expect(await applied(), isEmpty, reason: 'plan yeniden yazılmaz');

    await HiveService.writeTombstoneRaw(laterMark);
    await pullPlan(100);
    expect(HiveService.readTombstone('p1')!['deletedAtEpochMs'], 300);
  });

  test('plan yazıldıktan sonra gelen daha yeni silme izi kalkmaz', () async {
    await HiveService.writeTombstoneRaw({...laterMark, 'deletedAtEpochMs': 50});
    afterApplied = () => HiveService.writeTombstoneRaw(laterMark);
    await pullPlan(100);
    expect(afterApplied, isNull, reason: 'kanca çalıştı');
    expect(HiveService.readTombstone('p1')!['deletedAtEpochMs'], 300);
    expect(HiveService.readTombstone('p1')!['deviceId'], 'device-c');
  });

  for (final box in [
    TrackerSyncGateWriter.trackers,
    TrackerSyncGateWriter.entries,
    TrackerSyncGateWriter.plans,
  ]) {
    for (final gate in [true, false]) {
      group('$box kapı=$gate', () {
        setUp(() {
          if (!gate) TrackerEntryGateWriter.executor = null;
        });

        /// Kilit alınırken (kapısız yol) ya da niyet yazılınca (kapı) çalışır.
        void interrupt(Future<void> Function() body) {
          if (gate) {
            beforeWrite = body;
            return;
          }
          RecordWriteLock.locker = <T>(ids, run) async {
            RecordWriteLock.locker = null;
            await body();
            return run();
          };
        }

        Map<String, dynamic>? row() => HiveService.readTrackerRecordInScope(
          box,
          HiveService.currentScope(),
          'p1',
        );
        Future<void> seed(int at) => HiveService.putTrackerRecordInScope(
          box,
          HiveService.currentScope(),
          'p1',
          plan(at),
        );
        Map<String, dynamic>? newer(Map<String, dynamic>? local) =>
            local == null || (local['updatedAtEpochMs'] as int) < 100
            ? plan(100)
            : null;

        test('yazar ve sonraki adımı çalıştırır', () async {
          var then = 0;
          expect(
            await TrackerSyncGateWriter.apply(
              box,
              'p1',
              verify: () {},
              decide: newer,
              then: () async => then++,
            ),
            isTrue,
          );
          expect(row()!['updatedAtEpochMs'], 100);
          expect(then, 1);
        });

        if (box != TrackerSyncGateWriter.plans) {
          test('araya yerel silme girerse satır geri gelmez', () async {
            await seed(50);
            var then = 0;
            interrupt(
              () => HiveService.deleteTrackerRecordInScope(
                box,
                HiveService.currentScope(),
                'p1',
              ),
            );
            expect(
              await TrackerSyncGateWriter.apply(
                box,
                'p1',
                verify: () {},
                decide: newer,
                then: () async => then++,
              ),
              isFalse,
            );
            expect(row(), isNull);
            expect(then, 0);
          });
        }

        test('satır zaten aynıysa yazılmaz, sonraki adım çalışır', () async {
          Map<String, dynamic> same() => {
            ...plan(100),
            'meta': {
              'tags': ['a'],
            },
          };
          await HiveService.putTrackerRecordInScope(
            box,
            HiveService.currentScope(),
            'p1',
            same(),
          );
          var writes = 0;
          final name = switch (box) {
            TrackerSyncGateWriter.trackers => 'lifeos_categories',
            TrackerSyncGateWriter.entries => 'lifeos_category_entries',
            _ => 'lifeos_category_plans',
          };
          final watcher = Hive.box<Map>(name).watch().listen((_) => writes++);
          var then = 0;
          expect(
            await TrackerSyncGateWriter.apply(
              box,
              'p1',
              verify: () {},
              decide: (_) => {...same(), 'lastSyncedAtEpochMs': 7},
              then: () async => then++,
            ),
            isTrue,
          );
          await pumpEventQueue();
          await watcher.cancel();
          expect(writes, 0);
          expect(then, 1);
          if (gate) expect(await applied(), isEmpty);
        });

        test('araya yerel düzenleme girerse o kalır', () async {
          await seed(10);
          var then = 0;
          interrupt(() => seed(500));
          expect(
            await TrackerSyncGateWriter.apply(
              box,
              'p1',
              verify: () {},
              decide: newer,
              then: () async => then++,
            ),
            isFalse,
          );
          expect(row()!['updatedAtEpochMs'], 500);
          expect(then, 0);
        });

        test('hesap değişince yazma da silme de iptal olur', () async {
          await seed(10);
          var then = 0;
          interrupt(() async => ScopeService.setCurrentUserId('user-b'));
          await expectLater(
            TrackerSyncGateWriter.apply(
              box,
              'p1',
              verify: () {},
              decide: newer,
              then: () async => then++,
            ),
            throwsA(isA<BackupOperationCancelled>()),
          );
          expect(row(), isNull);
          ScopeService.setCurrentUserId('user-a');
          expect(row()!['updatedAtEpochMs'], 10);

          interrupt(() async => ScopeService.setCurrentUserId('user-b'));
          await expectLater(
            TrackerSyncGateWriter.delete(
              box,
              'p1',
              verify: () {},
              decide: (_) => true,
              then: () async => then++,
            ),
            throwsA(isA<BackupOperationCancelled>()),
          );
          ScopeService.setCurrentUserId('user-a');
          expect(row()!['updatedAtEpochMs'], 10);
          expect(then, 0);
        });

        test('kalıcı silinmiş kimlik yazılmaz', () async {
          await HiveService.writePermanentErasures({'p1': 'tracker'});
          expect(
            await TrackerSyncGateWriter.apply(
              box,
              'p1',
              verify: () {},
              decide: newer,
            ),
            isFalse,
          );
          expect(row(), isNull);
        });
      });
    }
  }
}

class _HookedJournal extends DriftWriteJournalStore {
  _HookedJournal(super.db, this._after);
  final Future<void> Function(JournalStatus status) _after;

  @override
  Future<void> putJournal(JournalEntry e) async {
    await super.putJournal(e);
    await _after(e.status);
  }
}
