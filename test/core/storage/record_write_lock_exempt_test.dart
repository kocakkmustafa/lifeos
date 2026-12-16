// LIFE-099c2f1: adlı muafiyetler (geri yükleme, göç, öz denetim) ortak kayıt
// kilidini alır ve hesap denetimini kilit İÇİNDE yapar. Geçici şifreli Hive.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/health/data_self_check.dart';
import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/core/sync/sync_resync.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const account = 'c2f1-account';

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_c2f1_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(account);
  });

  tearDown(() async {
    RecordWriteLock.locker = null;
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  ResyncBackupRun trackerRun() => ResyncBackupRun(
    runId: 'r',
    at: DateTime.fromMillisecondsSinceEpoch(1000),
    records: [
      const ResyncBackupRecord(
        id: 't1',
        kind: ResyncKind.tracker,
        label: 'Su',
        raw: {
          'id': 't1',
          'title': 'Su',
          'valueType': 'number',
          'createdAtEpochMs': 1,
          'updatedAtEpochMs': 1,
        },
      ),
    ],
  );

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  group('Recovery yarışı: aynı kayıt kilidi tutulurken yazım bekler', () {
    test('geri yükleme', () async {
      RecordWriteLock.locker = recordEraseLocker;
      final release = Completer<void>();
      final holder = writeGateLock.synchronized([
        recordEraseLockKey('t1'),
      ], () => release.future);
      final restore = restoreResyncBackup(trackerRun(), syncAfter: false);
      await settle();
      expect(HiveService.readTracker('t1'), isNull);
      release.complete();
      await holder;
      final result = await restore;
      expect(result.restored, 1);
      expect(HiveService.readTracker('t1'), isNotNull);
    });

    test('göç', () async {
      RecordWriteLock.locker = recordEraseLocker;
      await HiveService.writeTracker('m1', {
        'id': 'm1',
        'title': 'x',
        'sortOrder': 0,
      });
      await HiveService.writeSchemaVersion(2);
      final release = Completer<void>();
      final holder = writeGateLock.synchronized([
        recordEraseLockKey('m1'),
      ], () => release.future);
      final run = MigrationRunner.ensureUpToDate();
      await settle();
      expect(HiveService.readTracker('m1')!.containsKey('pinnedRank'), isFalse);
      release.complete();
      await holder;
      await run;
      expect(HiveService.readTracker('m1')!.containsKey('pinnedRank'), isTrue);
    });
  });

  group('Hesap değişimi kilit içinde denetlenir', () {
    // Kilit beklerken hesap değişir: yazım eski/yeni hesaba GİTMEMELİ.
    Future<T> switching<T>(Iterable<String> ids, Future<T> Function() body) {
      ScopeService.setCurrentUserId('other-account');
      return body();
    }

    test('geri yükleme', () async {
      RecordWriteLock.locker = switching;
      final result = await restoreResyncBackup(trackerRun(), syncAfter: false);
      expect(result.restored, 0);
      expect(HiveService.readTracker('t1'), isNull);
      ScopeService.setCurrentUserId(account);
      expect(HiveService.readTracker('t1'), isNull);
    });

    test('göç', () async {
      await HiveService.writeTracker('m1', {
        'id': 'm1',
        'title': 'x',
        'sortOrder': 0,
      });
      await HiveService.writeSchemaVersion(2);
      RecordWriteLock.locker = switching;
      void check() {
        if (ScopeService.currentUserId() != account) {
          throw const BackupOperationCancelled();
        }
      }

      await expectLater(
        MigrationRunner.ensureUpToDate(checkCurrent: check),
        throwsA(isA<BackupOperationCancelled>()),
      );
      // Öteki hesabın kapsamına hiçbir şey yazılmadı.
      expect(HiveService.readTracker('m1'), isNull);
      ScopeService.setCurrentUserId(account);
      expect(HiveService.readTracker('m1')!.containsKey('pinnedRank'), isFalse);
    });
  });

  test('öz denetim: kimliksiz bozuk satır silme kilit altında', () async {
    await HiveService.writeTracker('bad', {'title': 'kimliksiz'});
    final badKey = HiveService.readTrackerRecords()
        .singleWhere((r) => r.value['id'] == null)
        .storageKey;
    bool exists() =>
        HiveService.readTrackerRecords().any((r) => r.storageKey == badKey);
    final calls = <({bool before, bool after})>[];
    RecordWriteLock.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) async {
          if (ids.length == 1 && ids.single == badKey) {
            final before = exists();
            final result = await body();
            calls.add((before: before, after: exists()));
            return result;
          }
          return body();
        };
    expect(exists(), isTrue);
    await runSelfCheck();
    // Silme kilit GÖVDESİ içinde koştu: gövdeden önce var, sonra yok.
    expect(calls, [(before: true, after: false)]);
    expect(exists(), isFalse);
  });

  test('öz denetim: girdi/plan onarımı, kimliksiz girdi/plan silme ve '
      'kayıtlı Uncategorized yazımı kilit altında', () async {
    await HiveService.updateScopedMeta({'uncategorizedCategoryId': 'u-saved'});
    await HiveService.writeTrackerEntry('eBad', {'note': 'kimliksiz'});
    await HiveService.writeTrackerEntry('e1', {'id': 'e1'});
    await HiveService.writeTrackerPlan('pBad', {'title': 'kimliksiz'});
    await HiveService.writeTrackerPlan('p1', {'id': 'p1'});
    final eBadKey = HiveService.readEntryRecords()
        .singleWhere((r) => r.value['id'] == null)
        .storageKey;
    final pBadKey = HiveService.readPlanRecords()
        .singleWhere((r) => r.value['id'] == null)
        .storageKey;
    final probes = <String, bool Function()>{
      eBadKey: () =>
          HiveService.readEntryRecords().any((r) => r.storageKey == eBadKey),
      pBadKey: () =>
          HiveService.readPlanRecords().any((r) => r.storageKey == pBadKey),
      'e1': () => HiveService.readTrackerEntries()
          .singleWhere((e) => e['id'] == 'e1')
          .containsKey('occurredAtEpochMs'),
      'p1': () => HiveService.readTrackerPlan('p1')!['cadence'] != null,
    };
    final guarded = <String>[];
    final calls = <String, List<({bool before, bool after})>>{};
    RecordWriteLock.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) async {
          guarded.addAll(ids);
          final probe = ids.length == 1 ? probes[ids.single] : null;
          if (probe == null) return body();
          final before = probe();
          final result = await body();
          calls.putIfAbsent(ids.single, () => []).add((
            before: before,
            after: probe(),
          ));
          return result;
        };
    expect(probes['e1']!(), isFalse);
    expect(probes['p1']!(), isFalse);
    await runSelfCheck();
    expect(guarded, containsAll(<String>['u-saved', 'e1', 'p1']));
    expect(guarded.where((k) => k == eBadKey), hasLength(1));
    expect(guarded.where((k) => k == pBadKey), hasLength(1));
    // Silmeler gövde içinde: önce var, sonra yok.
    expect(calls[eBadKey], [(before: true, after: false)]);
    expect(calls[pBadKey], [(before: true, after: false)]);
    // Onarım yazımları gövde içinde: önce onarılmamış, sonra onarılmış.
    expect(calls['e1'], [(before: false, after: true)]);
    expect(calls['p1'], [(before: false, after: true)]);
    expect(HiveService.readTracker('u-saved'), isNotNull);
    expect(
      HiveService.readEntryRecords().where((r) => r.value['id'] == null),
      isEmpty,
    );
    expect(
      HiveService.readPlanRecords().where((r) => r.value['id'] == null),
      isEmpty,
    );
  });

  test(
    'öz denetim: plan onarımı aynı kayıt kilidi bırakılana kadar bekler',
    () async {
      await HiveService.writeTrackerPlan('p1', {'id': 'p1'});
      RecordWriteLock.locker = recordEraseLocker;
      final release = Completer<void>();
      final holder = writeGateLock.synchronized([
        recordEraseLockKey('p1'),
      ], () => release.future);
      final check = runSelfCheck();
      await settle();
      expect(HiveService.readTrackerPlan('p1')!['cadence'], isNull);
      release.complete();
      await holder;
      await check;
      expect(HiveService.readTrackerPlan('p1')!['cadence'], 'daily');
    },
  );

  test('göç: eski biçim girdi yazımı kilit altında', () async {
    await HiveService.writeTracker('m1', {
      'id': 'm1',
      'title': 'x',
      'orderIndex': 0,
    });
    await HiveService.writeTrackerEntry('e1', {
      'id': 'e1',
      'categoryId': 'm1',
      'dateEpochMs': 1000,
      'value': 1.0,
    });
    await HiveService.writeSchemaVersion(1);
    final guarded = <String>[];
    RecordWriteLock.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) {
          guarded.addAll(ids);
          return body();
        };
    await MigrationRunner.ensureUpToDate();
    expect(guarded, contains('e1'));
    expect(
      HiveService.readTrackerEntries().singleWhere(
        (e) => e['id'] == 'e1',
      )['trackerId'],
      'm1',
    );
  });
}
