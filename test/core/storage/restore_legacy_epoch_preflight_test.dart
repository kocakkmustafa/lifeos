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

// PREPARED/UNRUN. The sole SDK coordinator owns execution and TMPDIR.
// Only platform path lookup and secure-storage/cipher setup use existing test
// seams. Restore, JSON conversion, encrypted Hive and file close/reopen are real.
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
  const owner = 'synthetic-legacy-preflight-owner';

  Map<String, Object?> replacement({Object? notes}) => {
    'meta': {'schemaVersion': 4},
    'data': {
      'categories': [
        {'id': 'imported-tracker', 'name': 'Synthetic imported tracker'},
      ],
      'entries': [
        {'id': 'imported-entry', 'trackerId': 'imported-tracker', 'value': 2},
      ],
      'plans': [
        {'id': 'imported-plan', 'trackerId': 'imported-tracker', 'target': 3},
      ],
      'journal': <Object?>[],
      'tombstones': <Object?>[],
      if (notes != null) 'notes': notes,
    },
  };

  Future<Map<String, Object?>> snapshot() async => {
    'data': (await HiveService.exportBackupMap())['data'],
    'schemaVersion': HiveService.readSchemaVersion(),
  };

  Future<void> reopen() async {
    await Hive.close();
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(owner);
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_legacy_preflight_');
    documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FixturePaths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-legacy-device',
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
    await HiveService.writeTrackerPlan('original-plan', {
      'id': 'original-plan',
      'trackerId': 'original-tracker',
      'target': 19,
    });
    await HiveService.writeBox('journal_entries', [
      {
        'id': 'original-journal',
        'date': '2026-10-19T00:00:00.000Z',
        'content': 'Synthetic original journal',
      },
    ]);
    await HiveService.writeTombstoneRaw({
      'id': 'original-deletion',
      'entityType': 'entry',
      'deletedAtEpochMs': 1,
      'deviceId': 'synthetic-legacy-device',
    });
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

  for (final epoch in [8640000000000001, -8640000000000001]) {
    test(
      'legacy epoch $epoch rejects before replacing any persistent section',
      () async {
        final before = await snapshot();
        final json = jsonEncode(
          replacement(
            notes: [
              {
                'dateKey': '2026-10-20',
                'note': 'Synthetic valid first note',
                'updatedAtEpochMs': 0,
              },
              {
                'dateKey': '2026-10-21',
                'note': 'Synthetic out-of-range last note',
                'updatedAtEpochMs': epoch,
              },
            ],
          ),
        );
        // This documents the existing UI preview/skip contract, rather than
        // turning preview success into a promise of successful conversion.
        final preview = await HiveService.previewBackupFromJson(json);
        expect(preview.invalidCount, 0);
        expect(preview.journalCount, 2);
        expect(
          () => DateTime.fromMillisecondsSinceEpoch(epoch),
          throwsArgumentError,
        );
        Object? error;
        try {
          await HiveService.restoreBackupFromJson(
            json,
            mode: RestoreMode.replace,
          );
        } catch (caught) {
          error = caught;
        }
        // Observe the disk even when the vulnerable method partially applied
        // the replacement. A thrown error by itself is not a sufficient oracle.
        await reopen();
        final after = await snapshot();
        expect(
          {'errorIsArgumentError': error is ArgumentError, 'data': after},
          {'errorIsArgumentError': true, 'data': before},
        );
      },
    );
  }

  test(
    'valid legacy epoch keeps imported values after encrypted Hive reopen',
    () async {
      final before = (await snapshot())['data'];
      final json = jsonEncode(
        replacement(
          notes: [
            {
              'dateKey': '2026-10-20',
              'note': 'Synthetic title\nSynthetic body',
              'updatedAtEpochMs': 0,
            },
          ],
        ),
      );
      final preview = await HiveService.previewBackupFromJson(json);
      expect(preview.invalidCount, 0);
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
      final exported = await Directory('${documents.path}/lifeos_backups')
          .list(recursive: true, followLinks: false)
          .where((entry) => entry is File && entry.path.endsWith('.json'))
          .cast<File>()
          .toList();
      expect(exported, hasLength(1));
      expect(
        (jsonDecode(await exported.single.readAsString()) as Map)['data'],
        before,
      );
      await reopen();
      expect(HiveService.readTrackers().single['id'], 'imported-tracker');
      expect(HiveService.readTrackerEntries().single['id'], 'imported-entry');
      expect(HiveService.readTrackerPlans().single['id'], 'imported-plan');
      final journal = HiveService.readJournalEntriesRaw().single;
      expect(journal['id'], 'legacy-note-2026-10-20');
      expect(journal['title'], 'Synthetic title');
      expect(journal['content'], 'Synthetic title\nSynthetic body');
      final updated = DateTime.fromMillisecondsSinceEpoch(0).toIso8601String();
      expect(journal['createdAt'], updated);
      expect(journal['updatedAt'], updated);
      expect(HiveService.readTombstones(), isEmpty);
      expect(HiveService.readSchemaVersion(), 4);
    },
  );

  test(
    'mixed invalid records retain existing preview and skipped-count rules',
    () async {
      final json = jsonEncode({
        'meta': {'schemaVersion': 4},
        'data': {
          'categories': [
            {'id': 'imported-tracker', 'name': 'Synthetic tracker'},
            null,
          ],
          'entries': [
            {
              'id': 'imported-entry',
              'trackerId': 'imported-tracker',
              'value': 2,
            },
            {'id': 'skipped-entry', 'value': 3},
          ],
          'plans': [
            {'id': 'imported-plan', 'trackerId': 'imported-tracker'},
            null,
          ],
          'journal': [
            {
              'id': 'imported-journal',
              'date': '2026-10-20',
              'content': 'Synthetic',
            },
            {'id': 'skipped-journal', 'date': 'not-a-date'},
          ],
          'tombstones': <Object?>[],
          'notes': [
            {
              'dateKey': '2026-10-21',
              'note': 'Synthetic legacy note',
              'updatedAtEpochMs': 0,
            },
            null,
            {'dateKey': 'not-a-date', 'note': null},
          ],
        },
      });
      final preview = await HiveService.previewBackupFromJson(json);
      expect(preview.invalidCount, 6);
      expect(preview.journalCount, 5);
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
      final log = HiveService.getRecentLogs(
        200,
      ).firstWhere((entry) => entry['message'] == 'backup_restore_success');
      expect((log['data'] as Map)['skipped'], 6);
      await reopen();
      expect(HiveService.readTrackers().single['id'], 'imported-tracker');
      expect(HiveService.readTrackerEntries().single['id'], 'imported-entry');
      expect(HiveService.readTrackerPlans().single['id'], 'imported-plan');
      expect(HiveService.readJournalEntriesRaw().map((e) => e['id']).toSet(), {
        'imported-journal',
        'legacy-note-2026-10-21',
      });
    },
  );

  test(
    'non-list sections preserve data and explicit empty lists still replace',
    () async {
      final before = (await HiveService.exportBackupMap())['data'] as Map;
      final json = jsonEncode({
        'data': {
          'categories': {'not': 'a list'},
          'entries': 'not a list',
          'plans': null,
          'journal': 'not a list',
          'notes': [
            {
              'dateKey': '2026-10-22',
              'note': 'Synthetic legacy only',
              'updatedAtEpochMs': 0,
            },
          ],
        },
      });
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
      await reopen();
      final after = (await HiveService.exportBackupMap())['data'] as Map;
      for (final section in ['categories', 'entries', 'plans', 'tombstones']) {
        expect(after[section], before[section], reason: section);
      }
      expect(
        HiveService.readJournalEntriesRaw().single['id'],
        'legacy-note-2026-10-22',
      );
      expect(HiveService.readSchemaVersion(), 4);
      // In the same section-shape control, an explicit empty List intentionally
      // replaces the carried section; malformed/absent shape above does not.
      final emptyJson = jsonEncode({
        'data': {
          'categories': <Object?>[],
          'entries': <Object?>[],
          'plans': <Object?>[],
          'journal': <Object?>[],
          'tombstones': <Object?>[],
        },
      });
      await HiveService.restoreBackupFromJson(
        emptyJson,
        mode: RestoreMode.replace,
      );
      await reopen();
      final data = (await HiveService.exportBackupMap())['data'] as Map;
      for (final section in [
        'categories',
        'entries',
        'plans',
        'journal',
        'tombstones',
      ]) {
        expect(data[section], isEmpty, reason: section);
      }
      expect(HiveService.readSchemaVersion(), 4);
    },
  );
}
