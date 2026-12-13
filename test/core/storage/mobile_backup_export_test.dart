import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _BackupPaths extends PathProviderPlatform {
  _BackupPaths(this.documents);

  String? documents;
  int documentCalls = 0;
  Object? failure;

  @override
  Future<String?> getApplicationDocumentsPath() async {
    documentCalls++;
    if (failure != null) throw failure!;
    return documents;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  late _BackupPaths paths;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_r49_export_');
    documents = await Directory('${fixture.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    paths = _BackupPaths(documents.path);
    PathProviderPlatform.instance = paths;
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('r49-fixture');
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = '${fixture.path}/fake-home';
    await Directory(HiveService.debugBackupHomeDirectory!).create();
    await HiveService.writeTracker('r49-t', {
      'id': 'r49-t',
      'name': 'Şeker 🌙',
      'unit': 'puan',
    });
    await HiveService.writeTrackerEntry('r49-e', {
      'id': 'r49-e',
      'trackerId': 'r49-t',
      'value': 51,
    });
    await HiveService.writeTrackerPlan('r49-p', {
      'id': 'r49-p',
      'trackerId': 'r49-t',
      'target': 120,
    });
    await HiveService.writeBox('journal_entries', [
      {'id': 'r49-j', 'date': '2026-09-08', 'content': 'Günlük 🌙'},
    ]);
    await HiveService.writeTombstoneRaw({
      'id': 'r49-deleted',
      'entityType': 'entry',
      'deletedAtEpochMs': 1788825600000,
      'deviceId': 'fixture-device',
    });
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    PathProviderPlatform.instance = previousPaths;
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  // LIFE-142 PR3: the plain-JSON file writer (mobile documents folder, macOS
  // folder selection, unsupported-platform errors, concurrent writes, blocked
  // destination, device-backup exclusion flag on iOS) was removed from
  // production; those tests were removed with it. What remains testable is the
  // in-memory export and the managed-layout path rules used to find old files.

  for (final os in ['ios', 'android']) {
    test(
      '$os in-memory export carries every section and writes no file',
      () async {
        HiveService.debugBackupOperatingSystem = os;
        final before = (await HiveService.exportBackupMap())['data'];
        final decoded = jsonDecode(await HiveService.exportBackupJson()) as Map;
        final data = decoded['data'] as Map;
        expect(data.keys.toSet(), {
          'categories',
          'entries',
          'plans',
          'journal',
          'tombstones',
        });
        expect(data, before);
        expect((data['categories'] as List).single['name'], 'Şeker 🌙');
        expect((data['entries'] as List).single['value'], 51);
        expect((data['plans'] as List).single['target'], 120);
        expect((data['journal'] as List).single['content'], 'Günlük 🌙');
        expect(
          (data['tombstones'] as List).single['deletedAtEpochMs'],
          1788825600000,
        );
        expect(
          (await HiveService.exportBackupMap())['data'],
          before,
          reason: 'export must not change the source records',
        );
        expect(paths.documentCalls, 0, reason: 'no destination is resolved');
        expect(await documents.list().toList(), isEmpty);
        expect(
          await Directory(
            HiveService.debugBackupHomeDirectory!,
          ).list().toList(),
          isEmpty,
        );
      },
    );

    test('$os concurrent in-memory exports agree and write nothing', () async {
      HiveService.debugBackupOperatingSystem = os;
      final exported = await Future.wait([
        HiveService.exportBackupJson(),
        HiveService.exportBackupJson(),
      ]);
      for (final json in exported) {
        final data = (jsonDecode(json) as Map)['data'] as Map;
        expect(data['entries'], hasLength(1));
      }
      expect(
        (jsonDecode(exported[0]) as Map)['data'],
        (jsonDecode(exported[1]) as Map)['data'],
      );
      expect(await documents.list().toList(), isEmpty);
    });

    test('$os recognizes only the exact managed layout as relocatable', () {
      HiveService.debugBackupOperatingSystem = os;
      const managed =
          '/old/Documents/lifeos_backups/export_abc-1/lifeos_backup_20260908_101112.json';
      expect(HiveService.canResolveBackupHistoryPath(managed), isTrue);
      for (final other in [
        '/old/Documents/lifeos_backup_20260908_101112.json',
        '/old/Documents/lifeos_backups/lifeos_backup_20260908_101112.json',
        '/old/Documents/lifeos_backups/export_abc/nested/lifeos_backup_20260908_101112.json',
        '/old/Documents/lifeos_backups/export_abc/other.json',
        '/old/Documents/lifeos_backups/../lifeos_backups/export_abc/lifeos_backup_20260908_101112.json',
        'lifeos_backups/export_abc/lifeos_backup_20260908_101112.json',
      ]) {
        expect(
          HiveService.canResolveBackupHistoryPath(other),
          isFalse,
          reason: other,
        );
      }
    });

    test('$os resolves a managed path to the current documents folder', () async {
      HiveService.debugBackupOperatingSystem = os;
      final file = File(
        '${documents.path}/lifeos_backups/export_abc/lifeos_backup_20260908_101112.json',
      );
      await file.parent.create(recursive: true);
      await file.writeAsString(await HiveService.exportBackupJson());
      final resolved = await BackupLifecycle.run(
        (operation) => HiveService.resolveBackupHistoryPath(
          '/old/container/Documents/lifeos_backups/export_abc/lifeos_backup_20260908_101112.json',
          operation: operation,
        ),
      );
      expect(resolved, file.path);
      expect(paths.documentCalls, 1);
    });
  }

  test('debug output directory disables relocation', () async {
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupExportDirectory = documents.path;
    expect(
      HiveService.canResolveBackupHistoryPath(
        '/old/Documents/lifeos_backups/export_abc/lifeos_backup_20260908_101112.json',
      ),
      isFalse,
    );
    expect(paths.documentCalls, 0);
  });

  for (final os in ['macos', 'linux', 'windows']) {
    test(
      '$os never relocates history and never looks up mobile documents',
      () async {
        HiveService.debugBackupOperatingSystem = os;
        const path =
            '/Users/x/Documents/lifeos_backups/export_abc/lifeos_backup_20260908_101112.json';
        expect(HiveService.canResolveBackupHistoryPath(path), isFalse);
        final resolved = await BackupLifecycle.run(
          (operation) =>
              HiveService.resolveBackupHistoryPath(path, operation: operation),
        );
        expect(resolved, path);
        expect(paths.documentCalls, 0);
      },
    );
  }
}
