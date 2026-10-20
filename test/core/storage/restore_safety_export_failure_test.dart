import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

// Only the platform directory lookup is adapted. The production restore,
// export, scope lifetime, cipher, Hive boxes and filesystem writes are real.
final class _FixturePaths extends PathProviderPlatform {
  _FixturePaths(this.documents);
  final Directory documents;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const owner = 'synthetic-restore-owner';
  const replacement = <String, Object?>{
    'meta': {'schemaVersion': 4},
    'data': {
      'categories': [
        {'id': 'imported-tracker', 'name': 'Synthetic imported tracker'},
      ],
      'entries': [
        {'id': 'imported-entry', 'trackerId': 'imported-tracker', 'value': 2},
      ],
      'plans': [],
      'journal': [],
      'tombstones': [],
    },
  };

  Future<Object?> snapshotData() async =>
      (await HiveService.exportBackupMap())['data'];

  Future<void> reopen() async {
    await Hive.close();
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(owner);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_restore_preflight_');
    documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FixturePaths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-device-fixed',
    });
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(owner);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = root.path;
    await HiveService.writeSchemaVersion(4);
    await HiveService.writeTracker('original-tracker', {
      'id': 'original-tracker',
      'name': 'Synthetic original tracker',
    });
    await HiveService.writeTrackerEntry('original-entry', {
      'id': 'original-entry',
      'trackerId': 'original-tracker',
      'value': 17,
    });
    await HiveService.writeBox('journal_entries', [
      {
        'id': 'original-journal',
        'date': '2026-10-20T00:00:00.000Z',
        'content': 'Synthetic original journal',
      },
    ]);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    DeviceIdService.debugResetCacheForTesting();
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await root.delete(recursive: true);
  });

  test(
    'real safety-export directory failure preserves data after reopen',
    () async {
      final before = await snapshotData();
      final obstacle = File('${documents.path}/lifeos_backups');
      await obstacle.writeAsString('synthetic obstacle bytes', flush: true);
      Object? error;
      try {
        await HiveService.restoreBackupFromJson(
          jsonEncode(replacement),
          mode: RestoreMode.replace,
        );
      } catch (caught) {
        error = caught;
      }
      // Inspect persistence even when the vulnerable implementation returned
      // success. This checks the original data after a fresh Hive reopen.
      await reopen();
      final after = await snapshotData();
      expect(await obstacle.readAsString(), 'synthetic obstacle bytes');
      expect(
        {
          'errorIsFileSystemException': error is FileSystemException,
          'data': after,
        },
        {'errorIsFileSystemException': true, 'data': before},
      );
    },
  );

  test(
    'no supported safety-export destination preserves data after reopen',
    () async {
      final before = await snapshotData();
      HiveService.debugBackupOperatingSystem = 'linux';
      Object? error;
      try {
        await HiveService.restoreBackupFromJson(
          jsonEncode(replacement),
          mode: RestoreMode.replace,
        );
      } catch (caught) {
        error = caught;
      }
      await reopen();
      final after = await snapshotData();
      expect(
        {'errorIsStateError': error is StateError, 'data': after},
        {'errorIsStateError': true, 'data': before},
      );
    },
  );

  test(
    'successful safety export permits replacement and keeps recovery data',
    () async {
      final before = await snapshotData();
      await HiveService.restoreBackupFromJson(
        jsonEncode(replacement),
        mode: RestoreMode.replace,
      );
      final exports = await Directory('${documents.path}/lifeos_backups')
          .list(recursive: true, followLinks: false)
          .where((entry) => entry is File && entry.path.endsWith('.json'))
          .cast<File>()
          .toList();
      expect(exports, hasLength(1));
      final recovery = jsonDecode(await exports.single.readAsString()) as Map;
      expect(recovery['data'], before);
      await reopen();
      expect(HiveService.readTrackers().map((row) => row['id']), [
        'imported-tracker',
      ]);
      expect(HiveService.readTrackerEntries().map((row) => row['id']), [
        'imported-entry',
      ]);
      expect(HiveService.readJournalEntriesRaw(), isEmpty);
    },
  );
}
