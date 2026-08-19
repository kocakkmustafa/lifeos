// LIFEOS-P0-03 — backup export/restore round-trip (roadmap §9, items 4-5).
//
// SCOPE CLARIFICATION (DEFTER L-148, resolved by measurement here):
// the roadmap names this file `test/features/export/export_roundtrip_test.dart`
// and asks for "tombstone and source metadata round-trip". That is meaningless
// for `lib/features/export/` — the CSV/JSON *human-readable* export screen
// filters tombstones out by design and never had a source-metadata field to
// round-trip. The surface that actually round-trips is
// `HiveService.exportBackupJson()` / `restoreBackupFromJson()` (the full Hive
// snapshot behind `lib/features/backup_restore/`). This file keeps the
// roadmap's path and covers the real surface; the deviation is recorded in
// EVIDENCE-LEDGER.md.
//
// REGRESSION FOUND WHILE MEASURING (this is what the first group locks):
// `restoreBackupFromJson()` calls `clearAllUserData()`. Yesterday's L-145 fix
// (commit 05e0de4) widened that primitive from 5 hand-listed boxes to EVERY
// registered box, because its OTHER caller — account deletion — must erase
// everything. Restore inherited that widening silently. The backup format only
// carries categories/entries/plans/journal, so a restore now deletes finance,
// education, habits, bloodwork, vehicles, brain memory, health inventory and
// every other box, and cannot put them back. The pre-restore safety export is
// no safety net: it holds the same four sections.
//
// Same class of bug L-146 warned about one level up (SecureWipeService is not
// AccountDeletionService): one primitive, two callers, divergent semantics.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 7 + 5) % 256);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_p0_03_rt_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    await HiveService.initForTesting(tempDir.path);
    HiveService.debugBackupExportDirectory = tempDir.path;
    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  // Boxes real features own via EncryptedBoxOpener. The backup format has
  // never carried them, so restore must not touch them.
  const registryBoxNames = <String>[
    'finance_daily_entries',
    'life_habits',
    'bloodwork_results',
  ];

  Future<void> seedUnrelatedFeatureData() async {
    for (final name in registryBoxNames) {
      final box = await EncryptedBoxOpener.open<Map>(name);
      await box.put('row-1', {'v': '$name-1'});
      await box.put('row-2', {'v': '$name-2'});
    }
  }

  Future<void> seedBackedUpData() async {
    await HiveService.writeTracker('tracker-1', {
      'id': 'tracker-1',
      'name': 'Uyku',
      'unit': 'saat',
    });
    await HiveService.writeTrackerEntry('entry-1', {
      'id': 'entry-1',
      'trackerId': 'tracker-1',
      'value': 7.5,
    });
  }

  group('restore must not destroy what the backup cannot restore', () {
    test('feature boxes outside the backup format survive a restore',
        () async {
      await seedBackedUpData();
      await seedUnrelatedFeatureData();

      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json,
          mode: RestoreMode.replace);

      for (final name in registryBoxNames) {
        final box = await EncryptedBoxOpener.open<Map>(name);
        expect(
          box.get('row-1'),
          isNotNull,
          reason: 'restoring a backup deleted "$name", which the backup '
              'format never carried — the data is unrecoverable because the '
              'pre-restore safety export does not contain it either',
        );
        expect(box.get('row-2'), isNotNull, reason: 'same box, second row');
      }
    });

    test('scoped boxes outside the backup format survive a restore',
        () async {
      await seedBackedUpData();
      await HiveService.addSupplement({
        'name': 'D vitamini',
        'currentServings': 30,
      });

      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json,
          mode: RestoreMode.replace);

      expect(
        HiveService.readSupplementInventory().map((e) => e['name']),
        contains('D vitamini'),
        reason: 'health_inventory is scoped user data that the backup '
            'format does not carry; restore cleared it anyway',
      );
    });

    test('lifestyle activities survive a restore', () async {
      // Pre-existing loss, older than the L-145 widening: the five boxes the
      // original clearAllUserData() cleared already included lifestyle, which
      // the backup format has never carried. Restore silently deleted it.
      await seedBackedUpData();
      await HiveService.writeLifestyleActivity('act-1', {
        'id': 'act-1',
        'name': 'Sabah yürüyüşü',
      });

      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json,
          mode: RestoreMode.replace);

      expect(
        HiveService.readLifestyleActivities().map((a) => a['id']),
        contains('act-1'),
        reason: 'lifestyle is user data the backup does not carry; restore '
            'must not clear it',
      );
    });

    test('another scope\'s data survives a restore', () async {
      ScopeService.setCurrentUserId('user-b');
      await HiveService.writeTracker('tracker-b', {
        'id': 'tracker-b',
        'name': 'Diğer kullanıcı',
      });

      ScopeService.setCurrentUserId('user-a');
      await seedBackedUpData();
      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json,
          mode: RestoreMode.replace);

      ScopeService.setCurrentUserId('user-b');
      expect(
        HiveService.readTrackers().map((t) => t['id']),
        contains('tracker-b'),
        reason: 'restore ran in user-a\'s scope; user-b\'s trackers are not '
            'in that backup and must be untouched',
      );
    });
  });

  group('restore still replaces what the backup DOES carry', () {
    test('trackers/entries present before restore are replaced, not merged',
        () async {
      await seedBackedUpData();
      final json = await HiveService.exportBackupJson();

      await HiveService.writeTracker('tracker-later', {
        'id': 'tracker-later',
        'name': 'Yedekten sonra eklendi',
      });

      await HiveService.restoreBackupFromJson(json,
          mode: RestoreMode.replace);

      final ids = HiveService.readTrackers().map((t) => t['id']).toSet();
      expect(ids, contains('tracker-1'));
      expect(
        ids,
        isNot(contains('tracker-later')),
        reason: 'replace mode must not leave rows the backup does not have',
      );
    });
  });
}
