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
    test('feature boxes outside the backup format survive a restore', () async {
      await seedBackedUpData();
      await seedUnrelatedFeatureData();

      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

      for (final name in registryBoxNames) {
        final box = await EncryptedBoxOpener.open<Map>(name);
        expect(
          box.get('row-1'),
          isNotNull,
          reason:
              'restoring a backup deleted "$name", which the backup '
              'format never carried — the data is unrecoverable because the '
              'pre-restore safety export does not contain it either',
        );
        expect(box.get('row-2'), isNotNull, reason: 'same box, second row');
      }
    });

    test('scoped boxes outside the backup format survive a restore', () async {
      await seedBackedUpData();
      await HiveService.addSupplement({
        'name': 'D vitamini',
        'currentServings': 30,
      });

      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

      expect(
        HiveService.readSupplementInventory().map((e) => e['name']),
        contains('D vitamini'),
        reason:
            'health_inventory is scoped user data that the backup '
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
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

      expect(
        HiveService.readLifestyleActivities().map((a) => a['id']),
        contains('act-1'),
        reason:
            'lifestyle is user data the backup does not carry; restore '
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
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

      ScopeService.setCurrentUserId('user-b');
      expect(
        HiveService.readTrackers().map((t) => t['id']),
        contains('tracker-b'),
        reason:
            'restore ran in user-a\'s scope; user-b\'s trackers are not '
            'in that backup and must be untouched',
      );
    });
  });

  group('malformed backup sections clear nothing (R2 finding F4)', () {
    // Presence is not validity. `data.containsKey('entries')` is satisfied by
    // a map, a string or null, and _readList() turns all of those into an
    // empty list — so the box was cleared and nothing was restored.
    test('a section that is not a list leaves its box alone', () async {
      await seedBackedUpData();

      await HiveService.restoreBackupFromJson(
        '{"meta":{},"data":{"entries":{"0":{"id":"e1"}}}}',
        mode: RestoreMode.replace,
      );

      expect(
        HiveService.readTrackerEntries(),
        isNotEmpty,
        reason:
            'a malformed entries section restored nothing, so it must '
            'not have deleted the entries that were there',
      );
    });

    test('a garbage journal section leaves the journal alone', () async {
      await seedBackedUpData();
      await HiveService.writeJournalEntries([
        {'id': 'j-1', 'date': '2026-08-19T00:00:00.000', 'content': 'kalmalı'},
      ]);

      await HiveService.restoreBackupFromJson(
        '{"meta":{},"data":{"journal":"bozuk"}}',
        mode: RestoreMode.replace,
      );

      expect(
        HiveService.readJournalEntriesRaw(),
        hasLength(1),
        reason:
            'containsKey is type-blind; a string journal section wiped '
            'the real journal',
      );
    });

    test('an empty data object touches nothing', () async {
      await seedBackedUpData();

      await HiveService.restoreBackupFromJson(
        '{"meta":{},"data":{}}',
        mode: RestoreMode.replace,
      );

      expect(HiveService.readTrackers(), isNotEmpty);
      expect(HiveService.readTrackerEntries(), isNotEmpty);
    });
  });

  group('round-trip fidelity (roadmap §9 item 4)', () {
    test('tombstones survive a backup round-trip', () async {
      // Without this the backup is a deletion-resurrection machine: restore
      // a snapshot, sync, and every entry the user deleted comes back,
      // because the record of the deletion never left the device.
      await seedBackedUpData();
      await HiveService.writeTombstone(
        id: 'entry-deleted-1',
        entityType: 'tracker_entry',
        deviceId: 'device-a',
      );
      final before = HiveService.readTombstones();
      expect(before, hasLength(1), reason: 'fixture precondition');

      final json = await HiveService.exportBackupJson();

      // FRESH-DEVICE simulation. Without this the assertion is vacuous:
      // restore leaves the tombstone box alone, so the tombstone would still
      // be there having never left the device — proving nothing about what
      // the backup FILE carries. Restoring a backup onto a new device (or
      // after a wipe) is the scenario that matters.
      await HiveService.clearAllUserData();
      expect(
        HiveService.readTombstones(),
        isEmpty,
        reason: 'fresh-device precondition',
      );

      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

      final after = HiveService.readTombstones();
      expect(
        after,
        hasLength(1),
        reason:
            'the backup did not carry the tombstone, so restoring onto '
            'a new device resurrects every deleted record on the next sync',
      );
      expect(after.single['id'], 'entry-deleted-1');
      expect(after.single['entityType'], 'tracker_entry');
      expect(
        after.single['deviceId'],
        'device-a',
        reason: 'source metadata must survive the round-trip',
      );
      expect(
        after.single['deletedAtEpochMs'],
        before.single['deletedAtEpochMs'],
        reason:
            'the ORIGINAL deletion time must survive; re-stamping it '
            'with now() would make the tombstone lose its ordering against '
            'concurrent edits from other devices',
      );
    });

    test('a crafted tombstone cannot smuggle fields through restore', () async {
      await seedBackedUpData();
      await HiveService.clearAllUserData();

      await HiveService.restoreBackupFromJson(
        '{"meta":{},"data":{"tombstones":['
        '{"id":"ok-1","entityType":"tracker_entry",'
        '"deletedAtEpochMs":123,"deviceId":"d1","evil":"payload"},'
        '{"id":"no-type","deletedAtEpochMs":1},'
        '{"id":"bad-time","entityType":"x","deletedAtEpochMs":"yarın"}'
        ']}}',
        mode: RestoreMode.replace,
      );

      final rows = HiveService.readTombstones();
      expect(
        rows.map((t) => t['id']),
        ['ok-1'],
        reason:
            'rows missing entityType or with a non-int timestamp are '
            'not tombstones and must not be restored',
      );
      expect(
        rows.single.containsKey('evil'),
        isFalse,
        reason:
            'only the fields a tombstone is defined by cross the '
            'boundary from an untrusted backup file',
      );
    });

    test('unicode survives the round-trip through a real file', () async {
      // Goes through a real file write + readAsString so the file encoding
      // is part of the assertion, not just in-memory jsonEncode.
      const samples = <String, String>{
        'tr': 'Şeker ölçümü — ığüşöç İĞÜŞÖÇ',
        'de': 'Blutzuckermessung größer',
        'fr': "Mesure d'énergie à jeun",
        'es': 'Medición de energía',
        'ru': 'Измерение уровня энергии',
        'ar': 'قياس مستوى الطاقة',
        'he': 'מדידת רמת אנרגיה',
        'zh': '能量水平测量',
        'ja': 'エネルギー測定',
        'emoji': 'Uyku 😴🌙 7½ saat',
      };

      var i = 0;
      for (final entry in samples.entries) {
        await HiveService.writeTracker('t-${entry.key}', {
          'id': 't-${entry.key}',
          'title': entry.value,
          'unit': 'saat',
          'note': entry.value,
        });
        i++;
      }
      expect(i, samples.length);

      // LIFE-142 PR3: the plain-file writer is gone; the fixture file is
      // written here so the encoding is still part of the assertion.
      final file = File('${tempDir.path}/lifeos_backup_20260101_000000.json');
      await file.writeAsString(await HiveService.exportBackupJson());
      final restoredJson = await file.readAsString();
      await HiveService.restoreBackupFromJson(
        restoredJson,
        mode: RestoreMode.replace,
      );

      final byId = {for (final t in HiveService.readTrackers()) t['id']: t};
      for (final entry in samples.entries) {
        expect(
          byId['t-${entry.key}']?['title'],
          entry.value,
          reason: '${entry.key} title did not survive the file round-trip',
        );
      }
    });

    test('finance decimals and health units round-trip exactly', () async {
      await HiveService.writeTracker('t-finance', {
        'id': 't-finance',
        'title': 'Harcama',
        'unit': '₺',
        'valueType': 'numeric',
      });
      const amounts = <double>[0.1, 1234.56, 0.07, 19.99, 1e-7, 123456789.12];
      for (var i = 0; i < amounts.length; i++) {
        await HiveService.writeTrackerEntry('e-$i', {
          'id': 'e-$i',
          'trackerId': 't-finance',
          'valueNum': amounts[i],
          'deviceId': 'device-a',
          'meta': {
            'currency': 'TRY',
            'nested': {'source': 'manual'},
          },
        });
      }

      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

      final byId = {
        for (final e in HiveService.readTrackerEntries()) e['id']: e,
      };
      for (var i = 0; i < amounts.length; i++) {
        expect(
          byId['e-$i']?['valueNum'],
          amounts[i],
          reason: 'decimal ${amounts[i]} lost precision in the round-trip',
        );
        expect(
          byId['e-$i']?['deviceId'],
          'device-a',
          reason: 'source metadata must survive',
        );
        expect((byId['e-$i']?['meta'] as Map?)?['nested'], {
          'source': 'manual',
        }, reason: 'nested meta must survive');
      }
      expect(
        HiveService.readTrackers().single['unit'],
        '₺',
        reason: 'health/finance unit must survive',
      );
    });

    test(
      'timestamps are absolute, so DST and timezone cannot shift them',
      () async {
        // Türkiye is UTC+3 year-round now, but backups move between devices;
        // a value stored as wall-clock text would shift across a DST boundary.
        final dstBoundary = DateTime.utc(
          2026,
          3,
          29,
          1,
          0,
        ).millisecondsSinceEpoch;
        await HiveService.writeTracker('t-tz', {'id': 't-tz', 'title': 'Uyku'});
        await HiveService.writeTrackerEntry('e-tz', {
          'id': 'e-tz',
          'trackerId': 't-tz',
          'occurredAtEpochMs': dstBoundary,
          'entryDateEpochMs': dstBoundary,
          'valueNum': 7.5,
        });

        final json = await HiveService.exportBackupJson();
        await HiveService.restoreBackupFromJson(
          json,
          mode: RestoreMode.replace,
        );

        final restored = HiveService.readTrackerEntries().single;
        expect(restored['occurredAtEpochMs'], dstBoundary);
        expect(restored['entryDateEpochMs'], dstBoundary);
      },
    );

    test('soft-deleted entries keep their isDeleted flag', () async {
      await HiveService.writeTracker('t-1', {'id': 't-1', 'title': 'Uyku'});
      await HiveService.writeTrackerEntry('e-live', {
        'id': 'e-live',
        'trackerId': 't-1',
        'valueNum': 1.0,
      });
      await HiveService.writeTrackerEntry('e-gone', {
        'id': 'e-gone',
        'trackerId': 't-1',
        'valueNum': 2.0,
        'isDeleted': true,
      });

      final json = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

      final byId = {
        for (final e in HiveService.readTrackerEntries()) e['id']: e,
      };
      expect(
        byId['e-gone']?['isDeleted'],
        isTrue,
        reason:
            'a soft-deleted entry that comes back as live is a '
            'resurrection bug',
      );
      expect(byId['e-live']?['isDeleted'], anyOf(isNull, isFalse));
    });
  });

  group('restore still replaces what the backup DOES carry', () {
    test(
      'trackers/entries present before restore are replaced, not merged',
      () async {
        await seedBackedUpData();
        final json = await HiveService.exportBackupJson();

        await HiveService.writeTracker('tracker-later', {
          'id': 'tracker-later',
          'name': 'Yedekten sonra eklendi',
        });

        await HiveService.restoreBackupFromJson(
          json,
          mode: RestoreMode.replace,
        );

        final ids = HiveService.readTrackers().map((t) => t['id']).toSet();
        expect(ids, contains('tracker-1'));
        expect(
          ids,
          isNot(contains('tracker-later')),
          reason: 'replace mode must not leave rows the backup does not have',
        );
      },
    );
  });
}
