// LIFE-P1-05k-D: yeniden eşitleme yedeğine kullanıcı erişimi. Sentetik hesap,
// geçici şifreli Hive; ağ yok (syncAfter: false).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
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
