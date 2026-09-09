import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/health/data_self_check.dart';
import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_r69_boundary_');
    FlutterSecureStorage.setMockInitialValues({});
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  test(
    'migration stops after a real write callback changes the scope',
    () async {
      await HiveService.writeSchemaVersion(1);
      for (final id in ['first', 'second']) {
        await HiveService.writeTracker(id, {
          'id': id,
          'title': 'A $id',
          'orderIndex': 1,
        });
      }
      ScopeService.setCurrentUserId('user-b');
      for (final id in ['first', 'second']) {
        await HiveService.writeTracker(id, {'id': id, 'title': 'B $id'});
      }
      ScopeService.setCurrentUserId('user-a');
      var changedScope = false;
      // Hive emits this event before the awaited write finishes, so the next
      // migration mutation sees the changed scope without a timer or fake write.
      final subscription = Hive.box<Map>('lifeos_categories').watch().listen((
        _,
      ) {
        if (changedScope) return;
        changedScope = true;
        ScopeService.setCurrentUserId('user-b');
      });
      addTearDown(subscription.cancel);

      await expectLater(
        BackupLifecycle.run(
          (operation) => MigrationRunner.ensureUpToDate(
            checkCurrent: operation.checkCurrent,
          ),
        ),
        throwsA(isA<BackupOperationCancelled>()),
      );

      expect(
        changedScope,
        isTrue,
        reason: 'the first real migration write must run',
      );
      expect(HiveService.readTrackers().map((row) => row['title']), [
        'B first',
        'B second',
      ]);
      expect(
        HiveService.readSchemaVersion(),
        1,
        reason: 'cancelled migration is not committed',
      );
    },
  );

  test(
    'self-check cannot write uncategorized metadata after its scope changes',
    () async {
      await HiveService.writeTrackerEntry('orphan', {
        'id': 'orphan',
        'trackerId': 'missing',
        'value': 1,
      });
      ScopeService.setCurrentUserId('user-b');
      await HiveService.writeTracker('b-kept', {
        'id': 'b-kept',
        'title': 'B kept',
      });
      await HiveService.updateScopedMeta({'marker': 'B metadata'});
      ScopeService.setCurrentUserId('user-a');
      var changedScope = false;
      final subscription = Hive.box<Map>('lifeos_categories').watch().listen((
        _,
      ) {
        if (changedScope) return;
        changedScope = true;
        ScopeService.setCurrentUserId('user-b');
      });
      addTearDown(subscription.cancel);

      await expectLater(
        BackupLifecycle.run(
          (operation) => runSelfCheck(checkCurrent: operation.checkCurrent),
        ),
        throwsA(isA<BackupOperationCancelled>()),
      );

      expect(
        changedScope,
        isTrue,
        reason: 'the synthesized category was actually written',
      );
      expect(HiveService.readScopedMeta(), {'marker': 'B metadata'});
      expect(HiveService.readTrackers().map((row) => row['id']), ['b-kept']);
      expect(HiveService.readTrackerEntries(), isEmpty);
    },
  );

  test(
    'queued wipes keep backup entry blocked until both physical actions finish',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final events = <String>[];
      final first = BackupLifecycle.wipe(() async {
        events.add('first');
        entered.complete();
        await release.future;
        throw StateError('retryable fixture failure');
      });
      final firstFailure = expectLater(first, throwsStateError);
      await entered.future;
      final second = BackupLifecycle.wipe(() async {
        expect(BackupLifecycle.isWiping, isTrue);
        events.add('second');
      });
      try {
        expect(BackupLifecycle.begin, throwsA(isA<BackupOperationCancelled>()));
        expect(events, ['first']);
      } finally {
        release.complete();
        await firstFailure;
        await second;
      }
      expect(events, ['first', 'second']);
      final next = BackupLifecycle.begin();
      expect(next.isCurrent, isTrue);
      next.close();
    },
  );

  test(
    'managed cleanup never follows a root symlink into external files',
    () async {
      final documents = await Directory('${fixture.path}/documents').create();
      final external = await Directory('${fixture.path}/external').create();
      final keep = File('${external.path}/private-user-export.json');
      await keep.writeAsString('keep external bytes');
      final link = Link('${documents.path}/lifeos_backups');
      await link.create(external.path);
      await BackupLifecycle.deleteManagedFiles(documentsDir: documents);
      expect(await link.exists(), isFalse);
      expect(await keep.readAsString(), 'keep external bytes');
    },
  );

  test(
    'unexpected managed-root file blocks cleanup without deleting that file',
    () async {
      final documents = await Directory('${fixture.path}/documents').create();
      final blocker = File('${documents.path}/lifeos_backups');
      await blocker.writeAsString('unowned obstacle');
      await expectLater(
        BackupLifecycle.deleteManagedFiles(documentsDir: documents),
        throwsA(isA<FileSystemException>()),
      );
      expect(await blocker.readAsString(), 'unowned obstacle');
    },
  );
}
