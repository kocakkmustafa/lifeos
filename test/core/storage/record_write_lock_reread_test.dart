// LIFE-099c2f2: adlı muafiyetler (öz denetim onarımı ve kimliksiz satır silme,
// göç, yedekten geri yükleme) belirleyici okumayı kayıt kilidi İÇİNDE yeniden
// yapar. Her test GERÇEK kilidi (`recordEraseLocker`) kullanır: kilit tutulur,
// yol başlatılır (anlık görüntüsünü alıp kilitte bekler), kilit tutulurken
// kayıt değiştirilir (kapı commit'inin / Recovery'nin yazdığı yer), sonra kilit
// bırakılır. Beklenen: araya giren yazım kaybolmaz, bayat onarım/silme olmaz.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/health/data_self_check.dart';
import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/core/sync/sync_resync.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

typedef _Row = Map<String, dynamic>;

/// Bir kutunun (izci / girdi / plan) ham okuma-yazma-silme uçları.
final class _Kind {
  const _Kind(this.name, this.read, this.write, this.delete, this.records);
  final String name;
  final _Row? Function(String id) read;
  final Future<void> Function(String id, _Row data) write;
  final Future<void> Function(String id) delete;
  final List<({String storageKey, _Row value})> Function() records;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const account = 'c2f2-account';
  final queued = <String, Completer<void>>{};

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_c2f2_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(account);
    // GERÇEK kilit (`recordEraseLocker`); sarmal yalnız "yol bu kimlik için
    // kilide girdi" anını bildirir (zamanlamaya dayanmayan bekleme noktası).
    RecordWriteLock.locker =
        <T>(Iterable<String> ids, Future<T> Function() body) {
          for (final id in ids) {
            queued.remove(id)?.complete();
          }
          return recordEraseLocker<T>(ids, body);
        };
  });

  tearDown(() async {
    queued.clear();
    RecordWriteLock.locker = null;
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  /// Yol [lockId] için kilide girdiğinde tamamlanır: o anda anlık görüntüsünü
  /// almış ve (kilit tutuluyorsa) sırada beklemektedir. Yol başlamadan ÖNCE
  /// çağrılır; yol o kilide hiç gelmezse test süre aşımıyla düşer.
  Future<void> queuedOn(String lockId) => (queued[lockId] = Completer<void>())
      .future
      .timeout(const Duration(seconds: 10));

  /// [lockId] kilidini tutar; dönen işlev bırakır ve tutucunun bitmesini bekler.
  Future<void> Function() hold(String lockId) {
    final release = Completer<void>();
    final holder = writeGateLock.synchronized([
      recordEraseLockKey(lockId),
    ], () => release.future);
    return () {
      release.complete();
      return holder;
    };
  }

  /// [lockId] tutulurken [run] başlar ve kilitte bekler; [change] o sırada
  /// uygulanır (eski okuma noktası ile kilit arasına giren yazım).
  Future<T> race<T>(
    String lockId,
    Future<T> Function() run,
    Future<void> Function() change,
  ) async {
    final release = hold(lockId);
    final reached = queuedOn(lockId);
    final pending = run();
    await reached;
    await change();
    await release();
    return pending;
  }

  const kinds = <_Kind>[
    _Kind(
      'izci',
      HiveService.readTracker,
      HiveService.writeTracker,
      HiveService.deleteTracker,
      HiveService.readTrackerRecords,
    ),
    _Kind(
      'girdi',
      HiveService.readEntry,
      HiveService.writeTrackerEntry,
      HiveService.deleteTrackerEntry,
      HiveService.readEntryRecords,
    ),
    _Kind(
      'plan',
      HiveService.readTrackerPlan,
      HiveService.writeTrackerPlan,
      HiveService.deleteTrackerPlan,
      HiveService.readPlanRecords,
    ),
  ];

  // Onarım gerektiren (eksik alanlı) satır ve araya giren, farklı içerikli yazım.
  _Row broken(String id) => {'id': id, 'trackerId': 'parent'};
  _Row concurrent(String id) => {
    'id': id,
    'trackerId': 'parent',
    'title': 'Araya giren',
    'valueNum': 7.0,
  };

  Future<void> seedParent() =>
      HiveService.writeTracker('parent', {'id': 'parent', 'title': 'Su'});

  group('öz denetim onarımı: kilit içinde yeniden okur', () {
    for (final kind in kinds) {
      test('${kind.name}: araya giren yazımın üstüne bayat onarım '
          'yazılmaz', () async {
        await seedParent();
        await kind.write('r1', broken('r1'));
        await race('r1', runSelfCheck, () async {
          // Öz denetim kilitte bekliyor: onarım henüz yazılmadı.
          expect(kind.read('r1'), broken('r1'));
          await kind.write('r1', concurrent('r1'));
        });
        expect(kind.read('r1'), concurrent('r1'));
      });

      test('${kind.name}: beklerken silinen satır onarımla dirilmez', () async {
        await seedParent();
        await kind.write('r1', broken('r1'));
        await race('r1', runSelfCheck, () => kind.delete('r1'));
        expect(kind.read('r1'), isNull);
      });

      test('${kind.name}: kimliksiz satırın anahtarına beklerken yazılan '
          'geçerli kayıt silinmez', () async {
        await seedParent();
        await kind.write('bad', {'note': 'kimliksiz'});
        final badKey = kind
            .records()
            .singleWhere((r) => r.value['id'] == null)
            .storageKey;
        await race(badKey, runSelfCheck, () async {
          expect(kind.read('bad'), {'note': 'kimliksiz'});
          await kind.write('bad', concurrent('bad'));
        });
        expect(kind.read('bad'), concurrent('bad'));
      });
    }

    test('değişmeyen satır (iç içe liste/harita dahil) onarılır; yalnız iç '
        'içe değer değişse de bayat sayılır', () async {
      _Row nested(String id, String tag) => {
        'id': id,
        'title': '',
        'tags': [
          'a',
          {'k': tag},
        ],
      };
      await HiveService.writeTracker('same', nested('same', 'x'));
      await HiveService.writeTracker('deep', nested('deep', 'x'));
      // 'deep' anahtarı önce gelir: öz denetim önce onun kilidinde bekler.
      final report = await race(
        'deep',
        runSelfCheck,
        () => HiveService.writeTracker('deep', nested('deep', 'y')),
      );
      expect(HiveService.readTracker('deep'), nested('deep', 'y'));
      expect(HiveService.readTracker('same')!['title'], 'Untitled');
      expect(report.fixesApplied, ['category:same title defaulted']);
    });

    test('yetim girdi: ebeveyn izci beklerken oluştuysa girdi Uncategorized\'a '
        'taşınmaz', () async {
      final entry = {
        'id': 'e1',
        'trackerId': 'late',
        'occurredAtEpochMs': 1000,
        'entryDateEpochMs': 0,
        'isDeleted': false,
        'createdAtEpochMs': 1,
        'updatedAtEpochMs': 1,
        'deviceId': 'd',
      };
      await HiveService.writeTrackerEntry('e1', entry);
      final report = await race(
        'e1',
        runSelfCheck,
        () => HiveService.writeTracker('late', {'id': 'late', 'title': 'Geç'}),
      );
      expect(HiveService.readEntry('e1')!['trackerId'], 'late');
      expect(report.issues, isNot(contains('entry:e1 orphaned tracker fixed')));
    });

    test(
      'yetim girdi: ebeveyn hâlâ yoksa onarım yapılır ve raporlanır',
      () async {
        await HiveService.writeTrackerEntry('e1', {
          'id': 'e1',
          'trackerId': 'ghost',
        });
        final report = await runSelfCheck();
        final moved = HiveService.readEntry('e1')!['trackerId'];
        expect(moved, isNot('ghost'));
        expect(
          HiveService.readTracker(moved as String)!['title'],
          'Uncategorized',
        );
        expect(report.issues, contains('entry:e1 orphaned tracker fixed'));
      },
    );

    test('yetim girdi: hedef Uncategorized beklerken silindiyse girdi ona '
        'taşınmaz', () async {
      await HiveService.writeTracker('u0', {
        'id': 'u0',
        'title': 'Uncategorized',
      });
      const orphan = {'id': 'e1', 'trackerId': 'ghost'};
      await HiveService.writeTrackerEntry('e1', orphan);
      final report = await race(
        'e1',
        runSelfCheck,
        () => HiveService.deleteTracker('u0'),
      );
      expect(HiveService.readEntry('e1'), orphan);
      expect(report.issues, isNot(contains('entry:e1 orphaned tracker fixed')));
    });

    test('yetim girdi: hedef izcinin anahtarı gövde kimliğinden farklıysa '
        'eskisi gibi taşınır', () async {
      // Onarım gerektirmeyen tam satır: 'k-odd' anahtarında, gövde kimliği
      // 'u-odd' (kopyası yazılmaz, hedef yalnız taramayla bulunur).
      await HiveService.writeTracker('k-odd', {
        'id': 'u-odd',
        'title': 'Uncategorized',
        'colorHex': '#5B8DEF',
        'icon': 'category',
        'sortOrder': 0,
        'isArchived': false,
        'targetDirection': 'atLeast',
        'aggregation': 'sum',
        'valueType': 'numeric',
        'unit': '',
        'createdAtEpochMs': 1,
        'updatedAtEpochMs': 1,
        'deviceId': 'd',
      });
      await HiveService.writeTrackerEntry('e1', {
        'id': 'e1',
        'trackerId': 'ghost',
      });
      final report = await runSelfCheck();
      expect(HiveService.readTracker('u-odd'), isNull);
      expect(HiveService.readEntry('e1')!['trackerId'], 'u-odd');
      expect(report.issues, contains('entry:e1 orphaned tracker fixed'));
    });

    test('kayıtlı Uncategorized: beklerken oluşan izcinin üstüne varsayılan '
        'yazılmaz', () async {
      await HiveService.updateScopedMeta({'uncategorizedCategoryId': 'u1'});
      final mine = {'id': 'u1', 'title': 'Benim', 'colorHex': '#111111'};
      final report = await race('u1', runSelfCheck, () async {
        expect(HiveService.readTracker('u1'), isNull);
        await HiveService.writeTracker('u1', mine);
      });
      expect(HiveService.readTracker('u1'), mine);
      expect(report.fixesApplied, isNot(contains('uncategorized created')));
    });

    test('kayıtlı Uncategorized (yetim girdi yolu): beklerken oluşan izcinin '
        'üstüne varsayılan yazılmaz', () async {
      await seedParent();
      // e0 onarım ister (kilidinde beklenir); e1 yetimdir.
      await HiveService.writeTrackerEntry('e0', broken('e0'));
      await HiveService.writeTrackerEntry('e1', {
        'id': 'e1',
        'trackerId': 'ghost',
      });
      final releaseEntry = hold('e0');
      final releaseSaved = hold('u2');
      final reachedEntry = queuedOn('e0');
      final reachedSaved = queuedOn('u2');
      final pending = runSelfCheck();
      await reachedEntry;
      // Öz denetim kayıtlı kimliği "yok" okudu ve e0'da bekliyor; kimlik şimdi
      // kaydedilir, böylece yetim girdi yolu kayıtlı kimlik dalına girer.
      await HiveService.updateScopedMeta({'uncategorizedCategoryId': 'u2'});
      await releaseEntry();
      await reachedSaved;
      expect(HiveService.readTracker('u2'), isNull);
      final mine = {'id': 'u2', 'title': 'Benim', 'colorHex': '#111111'};
      await HiveService.writeTracker('u2', mine);
      await releaseSaved();
      await pending;
      expect(HiveService.readTracker('u2'), mine);
      expect(HiveService.readEntry('e1')!['trackerId'], 'u2');
    });
  });

  group('göç: kilit içinde yeniden okur ve o okumadan kurar', () {
    Future<void> migrate() => MigrationRunner.ensureUpToDate();

    test('v3: araya giren yazım korunur, alan onun üstüne eklenir', () async {
      await HiveService.writeTracker('m1', {
        'id': 'm1',
        'title': 'eski',
        'sortOrder': 0,
      });
      await HiveService.writeSchemaVersion(2);
      await race('m1', migrate, () async {
        expect(
          HiveService.readTracker('m1')!.containsKey('pinnedRank'),
          isFalse,
        );
        await HiveService.writeTracker('m1', {
          'id': 'm1',
          'title': 'yeni',
          'sortOrder': 5,
        });
      });
      final after = HiveService.readTracker('m1')!;
      expect(after['title'], 'yeni');
      expect(after['sortOrder'], 5);
      expect(after.containsKey('pinnedRank'), isTrue);
      expect(HiveService.readSchemaVersion(), 4);
    });

    test('v3: beklerken silinen izci dirilmez', () async {
      await HiveService.writeTracker('m1', {
        'id': 'm1',
        'title': 'eski',
        'sortOrder': 0,
      });
      await HiveService.writeSchemaVersion(2);
      await race('m1', migrate, () => HiveService.deleteTracker('m1'));
      expect(HiveService.readTracker('m1'), isNull);
    });

    test('v4: araya giren yazım korunur, eksik alanlar eklenir', () async {
      await HiveService.writeTracker('m1', {
        'id': 'm1',
        'title': 'eski',
        'sortOrder': 0,
        'pinnedRank': null,
      });
      await HiveService.writeSchemaVersion(3);
      await race('m1', migrate, () async {
        expect(
          HiveService.readTracker('m1')!.containsKey('aggregation'),
          isFalse,
        );
        await HiveService.writeTracker('m1', {
          'id': 'm1',
          'title': 'yeni',
          'sortOrder': 5,
          'pinnedRank': 2,
          'aggregation': 'avg',
        });
      });
      final after = HiveService.readTracker('m1')!;
      expect(after['title'], 'yeni');
      expect(after['pinnedRank'], 2);
      expect(after['aggregation'], 'avg');
      expect(after['targetDirection'], 'atLeast');
    });

    test(
      'v2 izci: araya giren eski biçim yazım, yeni içerikten göç eder',
      () async {
        await HiveService.writeTracker('m1', {
          'id': 'm1',
          'title': 'eski',
          'orderIndex': 1,
        });
        await HiveService.writeSchemaVersion(1);
        await race('m1', migrate, () async {
          expect(
            HiveService.readTracker('m1')!.containsKey('sortOrder'),
            isFalse,
          );
          await HiveService.writeTracker('m1', {
            'id': 'm1',
            'title': 'yeni',
            'orderIndex': 7,
          });
        });
        final after = HiveService.readTracker('m1')!;
        expect(after['title'], 'yeni');
        expect(after['sortOrder'], 7);
      },
    );

    Future<void> seedLegacyEntry() async {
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
    }

    test('v2 girdi: araya giren yeni biçim yazımın üstüne eski içerik '
        'yazılmaz', () async {
      await seedLegacyEntry();
      await race('e1', migrate, () async {
        expect(HiveService.readEntry('e1')!.containsKey('trackerId'), isFalse);
        await HiveService.writeTrackerEntry('e1', {
          'id': 'e1',
          'trackerId': 'm1',
          'occurredAtEpochMs': 5000,
          'valueNum': 9.0,
        });
      });
      final after = HiveService.readEntry('e1')!;
      expect(after['valueNum'], 9.0);
      expect(after['occurredAtEpochMs'], 5000);
    });

    test('v2 girdi: beklerken silinen girdi dirilmez', () async {
      await seedLegacyEntry();
      await race('e1', migrate, () => HiveService.deleteTrackerEntry('e1'));
      expect(HiveService.readEntry('e1'), isNull);
    });
  });

  // Geri yükleme de son değeri kilit içinde okur: kilit beklenirken satırı
  // değişen ya da silinen kayıt atlanır, yedek araya giren yazımı ezmez.
  for (final (i, kind) in kinds.indexed) {
    ResyncBackupRun backup() => ResyncBackupRun(
      runId: 'r',
      at: DateTime.fromMillisecondsSinceEpoch(1000),
      records: [
        ResyncBackupRecord(
          id: 'r1',
          kind: ResyncKind.values[i],
          label: 'Yedek',
          raw: {...concurrent('r1'), 'title': 'Yedek'},
        ),
      ],
    );
    Future<ResyncRestoreResult> restore() =>
        restoreResyncBackup(backup(), syncAfter: false);

    test('geri yükleme ${kind.name}: beklerken gelen yazım kalır', () async {
      await seedParent();
      await kind.write('r1', broken('r1'));
      final result = await race(
        'r1',
        restore,
        () => kind.write('r1', concurrent('r1')),
      );
      expect(kind.read('r1'), concurrent('r1'));
      expect((result.restored, result.skipped), (0, 1));
    });

    test('geri yükleme ${kind.name}: beklerken silinen satır dirilmez, '
        'silme izi kalır', () async {
      await seedParent();
      await kind.write('r1', broken('r1'));
      final result = await race('r1', restore, () async {
        await HiveService.writeTombstoneRaw({
          'id': 'r1',
          'entityType': const ['tracker', 'tracker_entry', 'tracker_plan'][i],
          'deletedAtEpochMs': 5,
          'deviceId': 'd',
        });
        await kind.delete('r1');
      });
      expect(kind.read('r1'), isNull);
      expect(HiveService.readTombstone('r1'), isNotNull);
      expect((result.restored, result.skipped), (0, 1));
    });

    test('geri yükleme ${kind.name}: değişmeyen satırın yerine yedek '
        'yazılır', () async {
      await seedParent();
      await kind.write('r1', broken('r1'));
      final result = await race('r1', restore, () async {});
      expect(kind.read('r1')!['title'], 'Yedek');
      expect((result.restored, result.skipped), (1, 0));
    });
  }

  test('adlı muafiyetler geri alma kopyası yazmaz: kapı bağlıyken günlükte '
      'satır oluşmaz', () async {
    final journal = FakeExecutor();
    TrackerEntryGateWriter.executor = journal;
    addTearDown(() => TrackerEntryGateWriter.executor = null);
    await HiveService.writeTracker('m1', {'id': 'm1', 'orderIndex': 1});
    await HiveService.writeTracker('bad', {'note': 'kimliksiz'});
    await HiveService.writeSchemaVersion(1);
    await MigrationRunner.ensureUpToDate();
    await runSelfCheck();
    final result = await restoreResyncBackup(
      ResyncBackupRun(
        runId: 'r',
        at: DateTime.fromMillisecondsSinceEpoch(1000),
        records: [
          ResyncBackupRecord(
            id: 'r1',
            kind: ResyncKind.tracker,
            label: 'Yedek',
            raw: concurrent('r1'),
          ),
        ],
      ),
      syncAfter: false,
    );
    expect(result.restored, 1);
    expect(HiveService.readTracker('m1')!['sortOrder'], 1);
    expect(HiveService.readTracker('bad'), isNull);
    expect(journal.journals, isEmpty);
    expect(journal.writes + journal.deletes, 0);
  });

  test('geri yükleme: ebeveyn izci kilit beklenirken silinirse yetim girdi '
      'yazılmaz', () async {
    await seedParent();
    final run = ResyncBackupRun(
      runId: 'r',
      at: DateTime.fromMillisecondsSinceEpoch(1000),
      records: const [
        ResyncBackupRecord(
          id: 'e1',
          kind: ResyncKind.entry,
          label: 'Su',
          raw: {
            'id': 'e1',
            'trackerId': 'parent',
            'occurredAtEpochMs': 1000,
            'entryDateEpochMs': 0,
            'valueNum': 2.0,
            'createdAtEpochMs': 1,
            'updatedAtEpochMs': 1,
            'isDeleted': false,
          },
        ),
      ],
    );
    final result = await race(
      'e1',
      () => restoreResyncBackup(run, syncAfter: false),
      () async {
        expect(HiveService.readEntry('e1'), isNull);
        await HiveService.deleteTracker('parent');
      },
    );
    expect(result.restored, 0);
    expect(result.skipped, 1);
    expect(HiveService.readEntry('e1'), isNull);
  });
}
