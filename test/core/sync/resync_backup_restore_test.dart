// LIFE-P1-05k-D: yeniden eşitleme yedeğine kullanıcı erişimi. Sentetik hesap,
// geçici şifreli Hive; ağ yok (syncAfter: false).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  Map<String, dynamic> tracker(String id, int at) => {
    'id': id,
    'title': 'Su içme',
    'valueType': 'number',
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': at,
  };

  Map<String, dynamic> entry(String id, String trackerId, int at) => {
    'id': id,
    'trackerId': trackerId,
    'occurredAtEpochMs': 1000,
    'entryDateEpochMs': 1000,
    'valueNum': 2.0,
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': at,
    'isDeleted': false,
  };

  Map<String, dynamic> meta(Map<String, Map<String, dynamic>> byRun) => {
    for (final e in byRun.entries) e.key: e.value,
  };

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_05kd_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('05kd-account');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  test(
    'parse: en yeni önde, bozuk girdi atlanır, entry etiketi ebeveynden',
    () {
      final runs = parseResyncBackups(
        meta({
          'run-1': {
            'at': 1000,
            'records': {
              't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
            },
          },
          'run-2': {
            'at': 2000,
            'records': {
              'e1': {'kind': 'entry', 'record': entry('e1', 't1', 5)},
              'x': {'kind': 'bilinmeyen', 'record': {}},
            },
          },
          'run-bozuk': {'at': 'x', 'records': 5},
        }),
        trackerTitle: (id) => id == 't1' ? 'Su içme' : null,
      );
      expect(runs.map((r) => r.runId), ['run-2', 'run-1']);
      expect(runs.first.records, hasLength(1));
      expect(runs.first.records.single.label, 'Su içme');
    },
  );

  test('parse: meta yoksa boş', () {
    expect(parseResyncBackups(null), isEmpty);
    expect(parseResyncBackups('x'), isEmpty);
  });

  test(
    'restore: tracker + entry yazılır, updatedAt=şimdi, entry bekleyen',
    () async {
      final run = parseResyncBackups(
        meta({
          'r': {
            'at': 1000,
            'records': {
              'e1': {'kind': 'entry', 'record': entry('e1', 't1', 5)},
              't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
            },
          },
        }),
      ).single;
      final result = await restoreResyncBackup(
        run,
        syncAfter: false,
        nowEpochMs: 777000,
      );
      expect(result.restored, 2);
      expect(result.skipped, 0);
      expect(HiveService.readTracker('t1')!['updatedAtEpochMs'], 777000);
      final e = HiveService.readEntry('e1')!;
      expect(e['updatedAtEpochMs'], 777000);
      expect(e['localSyncPending'], true);
    },
  );

  test('restore: ebeveyni olmayan entry atlanır (yetim yazılmaz)', () async {
    final run = parseResyncBackups(
      meta({
        'r': {
          'at': 1000,
          'records': {
            'e1': {'kind': 'entry', 'record': entry('e1', 'yok', 5)},
          },
        },
      }),
    ).single;
    final result = await restoreResyncBackup(run, syncAfter: false);
    expect(result.restored, 0);
    expect(result.skipped, 1);
    expect(HiveService.readEntry('e1'), isNull);
  });

  test(
    'parse: başlığı String olmayan kayıt ve bozuk run diğerlerini düşürmez',
    () {
      final runs = parseResyncBackups(
        meta({
          'bozuk': {
            'at': 1,
            'records': {
              't': {
                'kind': 'tracker',
                'record': {1: 'x'},
              },
            },
          },
          'iyi': {
            'at': 2,
            'records': {
              't2': {
                'kind': 'tracker',
                'record': {'id': 't2', 'title': 42},
              },
            },
          },
        }),
      );
      expect(runs.map((r) => r.runId), contains('iyi'));
      expect(runs.firstWhere((r) => r.runId == 'iyi').records.single.label, '');
    },
  );

  test('restore: plan, ebeveyn tracker geri yüklendiyse yazılır', () async {
    final run = parseResyncBackups(
      meta({
        'r': {
          'at': 1000,
          'records': {
            'p1': {
              'kind': 'plan',
              'record': {
                'id': 'p1',
                'trackerId': 't1',
                'title': 'Plan',
                'cadence': 'daily',
                'createdAtEpochMs': 1,
                'updatedAtEpochMs': 5,
              },
            },
            't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
          },
        },
      }),
    ).single;
    final result = await restoreResyncBackup(
      run,
      syncAfter: false,
      nowEpochMs: 900,
    );
    expect(result.restored, 2);
    expect(HiveService.readTrackerPlan('p1')!['updatedAtEpochMs'], 900);
  });

  group('restore: silme izi (L2-028)', () {
    Map<String, dynamic> plan(String id) => {
      'id': id,
      'trackerId': 't1',
      'title': 'Plan',
      'cadence': 'daily',
      'deviceId': 'this-device',
      'createdAtEpochMs': 1,
      'updatedAtEpochMs': 5,
    };

    Future<void> mark(String id, String type, int at) =>
        HiveService.writeTombstoneRaw({
          'id': id,
          'entityType': type,
          'deletedAtEpochMs': at,
          'deviceId': 'other-device',
        });

    ResyncBackupRun run(Map<String, Map<String, dynamic>> records) =>
        parseResyncBackups(
          meta({
            'r': {'at': 1000, 'records': records},
          }),
        ).single;

    test('geri gelen kaydın izi kalkar ve kayıt izden sonra damgalanır; '
        'geri gelmeyenin izi durur', () async {
      await mark('t1', 'tracker', 600);
      await mark('p1', 'tracker_plan', 9000);
      await mark('e1', 'entry', 700);
      await mark('gone', 'tracker_plan', 800);
      final result = await restoreResyncBackup(
        run({
          't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
          'p1': {'kind': 'plan', 'record': plan('p1')},
          'e1': {'kind': 'entry', 'record': entry('e1', 't1', 5)},
        }),
        syncAfter: false,
        nowEpochMs: 7000,
      );
      expect(result.restored, 3);
      for (final id in ['t1', 'p1', 'e1']) {
        expect(HiveService.readTombstone(id), isNull, reason: id);
      }
      expect(HiveService.readTracker('t1')!['updatedAtEpochMs'], 7000);
      expect(HiveService.readEntry('e1')!['updatedAtEpochMs'], 7000);
      expect(HiveService.readTrackerPlan('p1')!['updatedAtEpochMs'], 9001);
      expect(HiveService.readTombstone('gone')!['deletedAtEpochMs'], 800);
      expect(HiveService.readTrackerPlan('gone'), isNull);
    });

    test('L2-132: what is brought back is later than a stored version whose '
        'clock was ahead, and an edit of this device', () async {
      final device = await HiveService.getOrCreateDeviceId();
      await HiveService.writeTracker('t1', tracker('t1', 9000));
      await HiveService.writeTrackerPlan('p1', {
        ...plan('p1'),
        'updatedAtEpochMs': 9100,
      });
      await HiveService.writeTrackerEntry('e1', entry('e1', 't1', 9200));
      final result = await restoreResyncBackup(
        run({
          't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
          'p1': {'kind': 'plan', 'record': plan('p1')},
          'e1': {'kind': 'entry', 'record': entry('e1', 't1', 5)},
        }),
        syncAfter: false,
        nowEpochMs: 7000,
      );
      expect(result.restored, 3);
      for (final (row, at) in [
        (HiveService.readTracker('t1')!, 9001),
        (HiveService.readTrackerPlan('p1')!, 9101),
        (HiveService.readEntry('e1')!, 9201),
      ]) {
        expect(row['updatedAtEpochMs'], at);
        expect(row['deviceId'], device);
      }
    });

    test('yazılmayan kaydın izi durur (ebeveyn yok)', () async {
      await mark('p1', 'tracker_plan', 600);
      final result = await restoreResyncBackup(
        run({
          'p1': {'kind': 'plan', 'record': plan('p1')},
        }),
        syncAfter: false,
      );
      expect(result.restored, 0);
      expect(HiveService.readTombstone('p1'), isNotNull);
    });

    test('yazım sırasında hesap değişirse öteki hesabın izine '
        'dokunulmaz', () async {
      ScopeService.setCurrentUserId('baska-hesap');
      await mark('t1', 'tracker', 600);
      ScopeService.setCurrentUserId('05kd-account');
      await mark('t1', 'tracker', 600);
      RecordWriteLock.locker = <T>(ids, body) {
        final written = body(); // ilk beklemeye kadar yürür
        ScopeService.setCurrentUserId('baska-hesap');
        return written;
      };
      addTearDown(() => RecordWriteLock.locker = null);
      await restoreResyncBackup(
        run({
          't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
        }),
        syncAfter: false,
      );
      expect(HiveService.readTombstoneInScope('baska-hesap', 't1'), isNotNull);
    });
  });

  test('restore: kalıcı silinmiş kayıt atlanır', () async {
    await HiveService.writePermanentErasures({'t1': 'tracker'});
    final run = parseResyncBackups(
      meta({
        'r': {
          'at': 1000,
          'records': {
            't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
          },
        },
      }),
    ).single;
    final result = await restoreResyncBackup(run, syncAfter: false);
    expect(result.restored, 0);
    expect(result.skipped, 1);
    expect(HiveService.readTracker('t1'), isNull);
  });

  test('restore: hesap yarıda değişirse kalan kayıtlar yazılmaz', () async {
    final run = parseResyncBackups(
      meta({
        'r': {
          'at': 1000,
          'records': {
            't1': {'kind': 'tracker', 'record': tracker('t1', 5)},
            't2': {'kind': 'tracker', 'record': tracker('t2', 5)},
          },
        },
      }),
    ).single;
    final result = await restoreResyncBackup(
      run,
      syncAfter: false,
      debugBeforeRecord: (i) {
        if (i == 1) ScopeService.setCurrentUserId('baska-hesap');
      },
    );
    expect(result.restored, 1);
    expect(result.skipped, 1);
    // Yeni hesabın kutusuna hiçbir şey yazılmadı.
    expect(HiveService.readTracker('t2'), isNull);
    ScopeService.setCurrentUserId('05kd-account');
    expect(HiveService.readTracker('t1'), isNotNull);
    expect(HiveService.readTracker('t2'), isNull);
  });
}
