// LO-T3-D07: full restore fault injection. A fault (IO error, disk full) at
// every clear/apply step rolls back in-process to the EXACT pre-restore raw
// content; a simulated process death at every step leaves a durable
// encrypted intent that recovery at the next start rolls back exactly.
// Other scopes are never touched. Synthetic data only.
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
import 'dart:convert';

final class _Paths extends PathProviderPlatform {
  _Paths(this.documents);
  final Directory documents;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
}

const _owner = 'synthetic-d07-owner';
const _other = 'synthetic-d07-other';
const _boxes = [
  'lifeos_categories',
  'lifeos_category_entries',
  'lifeos_category_plans',
  'lifeos_tombstones',
];
const _steps = [
  'cleared',
  'categories',
  'entries',
  'plans',
  'tombstones',
  'journal',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late PathProviderPlatform previousPaths;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => 200 - i));

  /// Every raw key/value of the restore-owned boxes plus the journal.
  Map<String, Object?> raw() =>
      jsonDecode(
            jsonEncode({
              for (final name in _boxes)
                name: {
                  for (final key in Hive.box<Map>(name).keys)
                    key.toString(): Hive.box<Map>(name).get(key),
                },
              'journal': Hive.box<dynamic>(
                'lifeos',
              ).get('${ScopeService.currentScope()}::journal_entries'),
            }),
          )
          as Map<String, Object?>;

  String backup() => jsonEncode({
    'meta': {'schemaVersion': 4},
    'data': {
      'categories': [
        {'id': 'imported-tracker', 'name': 'imported'},
      ],
      'entries': [
        for (var i = 0; i < 5; i++)
          {
            'id': 'imported-entry-$i',
            'trackerId': 'imported-tracker',
            'value': i,
          },
      ],
      'plans': [
        {'id': 'imported-plan', 'trackerId': 'imported-tracker', 'target': 3},
      ],
      'journal': [
        {
          'id': 'imported-journal',
          'date': '2026-10-01T00:00:00.000',
          'title': 'imported',
          'content': 'imported',
        },
      ],
      'tombstones': [
        {
          'id': 'imported-gone',
          'entityType': 'entry',
          'deletedAtEpochMs': 1700000000000,
          'deviceId': 'synthetic',
        },
      ],
    },
  });

  Future<void> reopen() async {
    await Hive.close();
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(_owner);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_d07_fault_');
    final documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-d07-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = root.path;
    await HiveService.writeSchemaVersion(4);
    // Another scope's data that a restore of _owner must never touch.
    ScopeService.setCurrentUserId(_other);
    await HiveService.writeTracker('other-tracker', {
      'id': 'other-tracker',
      'name': 'other scope',
    });
    ScopeService.setCurrentUserId(_owner);
    await HiveService.writeTracker('original-tracker', {
      'id': 'original-tracker',
      'name': 'original',
    });
    for (var i = 0; i < 4; i++) {
      await HiveService.writeTrackerEntry('original-entry-$i', {
        'id': 'original-entry-$i',
        'trackerId': 'original-tracker',
        'value': i * 10,
        'deletedAt': i == 2 ? '2026-09-09T00:00:00.000' : null,
      });
    }
    await HiveService.writeTrackerPlan('original-plan', {
      'id': 'original-plan',
      'trackerId': 'original-tracker',
      'target': 19,
    });
    await HiveService.writeTombstone(
      id: 'original-gone',
      entityType: 'entry',
      deviceId: 'synthetic-d07-device',
    );
    await HiveService.writeJournalEntries([
      {
        'id': 'original-journal',
        'date': '2026-09-01T00:00:00.000',
        'title': 'original',
        'content': 'original',
      },
    ]);
  });

  tearDown(() async {
    HiveService.debugRestoreFault = null;
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await root.delete(recursive: true);
  });

  for (final step in _steps) {
    test('disk full after "$step" rolls back to the exact original', () async {
      final before = raw();
      HiveService.debugRestoreFault = (at) async {
        if (at == step) {
          throw const FileSystemException(
            'No space left on device',
            'synthetic',
            OSError('No space left on device', 28),
          );
        }
      };
      await expectLater(
        HiveService.restoreBackupFromJson(backup(), mode: RestoreMode.replace),
        throwsA(isA<FileSystemException>()),
      );
      expect(raw(), before);
      await reopen();
      expect(raw(), before, reason: 'durable after close/reopen');
      expect(await HiveService.recoverInterruptedRestore(), 0);
    });

    test('process death after "$step" is rolled back at next start', () async {
      final before = raw();
      HiveService.debugRestoreFault = (at) async {
        if (at == step) throw HiveRestoreSimulatedCrash();
      };
      await expectLater(
        HiveService.restoreBackupFromJson(backup(), mode: RestoreMode.replace),
        throwsA(isA<HiveRestoreSimulatedCrash>()),
      );
      HiveService.debugRestoreFault = null;
      // "Restart": the partially applied state is on disk with the intent.
      await reopen();
      expect(await HiveService.recoverInterruptedRestore(), 1);
      expect(raw(), before);
      expect(await HiveService.recoverInterruptedRestore(), 0);
      await reopen();
      expect(raw(), before);
    });
  }

  test('intent write failure leaves everything untouched', () async {
    final before = raw();
    HiveService.debugRestoreFault = (at) async {
      if (at == 'intent') {
        throw const FileSystemException('No space left on device', 'x');
      }
    };
    await expectLater(
      HiveService.restoreBackupFromJson(backup(), mode: RestoreMode.replace),
      throwsA(isA<FileSystemException>()),
    );
    expect(raw(), before);
    expect(await HiveService.recoverInterruptedRestore(), 0);
  });

  test('a completed restore applies the backup and leaves no intent', () async {
    await HiveService.restoreBackupFromJson(
      backup(),
      mode: RestoreMode.replace,
    );
    final after = raw();
    final entries = after['lifeos_category_entries'] as Map;
    expect(entries.keys.where((k) => k.startsWith('$_owner::')).toSet(), {
      for (var i = 0; i < 5; i++) '$_owner::imported-entry-$i',
    });
    expect(
      (after['lifeos_categories'] as Map).containsKey('$_other::other-tracker'),
      isTrue,
    );
    expect(await HiveService.recoverInterruptedRestore(), 0);
    final intents = await EncryptedBoxOpener.open<Map>(
      HiveService.restoreIntentBoxName,
    );
    expect(intents.isEmpty, isTrue);
  });
}
