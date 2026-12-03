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
// scope lifetime, cipher, Hive boxes and filesystem are real.
//
// LIFE-142 PR3: restore no longer writes a plain-JSON "safety export" before
// it clears data. These tests lock the new truth: restore succeeds without
// creating any file, and a broken backup leaves the data untouched.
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
  late Directory exportDir;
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
    exportDir = await Directory('${root.path}/export-dir').create();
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

  // Every place the removed safety export could have written to.
  Future<List<String>> strayFiles() async {
    final found = <String>[];
    for (final dir in [documents, exportDir, Directory(root.path)]) {
      if (!await dir.exists()) continue;
      await for (final entity in dir.list(recursive: true)) {
        final path = entity.path;
        if (path.startsWith('${root.path}/hive')) continue;
        if (entity is File) found.add(path.substring(root.path.length));
      }
    }
    return (found.toSet().toList())..sort();
  }

  Future<void> expectReplaced() async {
    await reopen();
    expect(HiveService.readTrackers().map((row) => row['id']), [
      'imported-tracker',
    ]);
    expect(HiveService.readTrackerEntries().map((row) => row['id']), [
      'imported-entry',
    ]);
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
  }

  for (final os in ['ios', 'android', 'macos', 'linux', 'windows']) {
    test('$os: restore succeeds and writes no plain copy anywhere', () async {
      HiveService.debugBackupOperatingSystem = os;
      expect(await strayFiles(), isEmpty);
      await HiveService.restoreBackupFromJson(
        jsonEncode(replacement),
        mode: RestoreMode.replace,
      );
      expect(
        await strayFiles(),
        isEmpty,
        reason: 'no plain-JSON recovery copy may be written on restore',
      );
      expect(
        await Directory('${documents.path}/lifeos_backups').exists(),
        isFalse,
      );
      await expectReplaced();
    });
  }

  test('debug export directory receives nothing during restore', () async {
    HiveService.debugBackupExportDirectory = exportDir.path;
    await HiveService.restoreBackupFromJson(
      jsonEncode(replacement),
      mode: RestoreMode.replace,
    );
    expect(await exportDir.list().toList(), isEmpty);
    expect(await strayFiles(), isEmpty);
    await expectReplaced();
  });

  test(
    'a file blocking the managed folder no longer blocks restore and stays',
    () async {
      final obstacle = File('${documents.path}/lifeos_backups');
      await obstacle.writeAsString('synthetic obstacle bytes', flush: true);
      await HiveService.restoreBackupFromJson(
        jsonEncode(replacement),
        mode: RestoreMode.replace,
      );
      expect(await obstacle.readAsString(), 'synthetic obstacle bytes');
      await expectReplaced();
    },
  );

  test('restore with no supported export destination succeeds', () async {
    HiveService.debugBackupOperatingSystem = 'linux';
    HiveService.debugBackupHomeDirectory = '';
    await HiveService.restoreBackupFromJson(
      jsonEncode(replacement),
      mode: RestoreMode.replace,
    );
    expect(await strayFiles(), isEmpty);
    await expectReplaced();
  });

  for (final broken in [
    'not json at all',
    '[]',
    '"just a string"',
    '{"meta":{"schemaVersion":1}}', // data bölümü yok: veriyi silerdi
    '{"meta":{},"data":"x"}',
  ]) {
    test('broken backup "$broken" fails and leaves data unchanged', () async {
      final before = await snapshotData();
      Object? error;
      try {
        await HiveService.restoreBackupFromJson(
          broken,
          mode: RestoreMode.replace,
        );
      } catch (caught) {
        error = caught;
      }
      expect(error, isNotNull);
      await reopen();
      expect(await snapshotData(), before);
      expect(HiveService.readTrackers().map((row) => row['id']), [
        'original-tracker',
      ]);
      expect(await strayFiles(), isEmpty);
    });
  }
}
