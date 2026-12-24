// LIFEOS-P0-03 — complete wipe measured against a PRODUCTION-MIRRORING harness.
//
// Why this file exists next to complete_wipe_test.dart:
// that file builds its world with a raw `Hive.init()` and then opens feature
// boxes through `EncryptedBoxOpener.open()`. Because those boxes are not
// already open, open() runs its full path and REGISTERS each one — so the
// registry-driven wipe pass sees them and the test goes green.
//
// Production does the opposite. `HiveService.init()` runs `_openAllBoxes()`
// first, so every box HiveService owns is already open by the time anything
// calls `EncryptedBoxOpener.open()`, which then short-circuits on
// `isBoxOpen` and registers nothing. Measured 2026-08-19 under
// `initForTesting`: the registry was literally `[]`.
//
// The harness therefore enforced a rule reality does not, and four boxes of
// real user data survived "delete my data" in production while the suite
// stayed green: streak_day_statuses, streak_user_status, lifeos_events and
// lifeos_snapshots (none of them are in _sensitiveBoxNames, so nothing
// registers them, ever).
//
// Two changes make this measurable and keep it measurable:
//   1. initForTesting() now performs init()'s registerExternallyEncrypted
//      step, so this harness matches production.
//   2. clearAllUserData() unions the registry with a DISK scan, so a box's
//      fate no longer depends on which code path happened to open it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 7 + 5) % 256);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_p0_03_prod_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    // Passing the cipher is what makes this harness mirror production:
    // init() only registers the sensitive set when a cipher exists, and
    // without one the boxes are written in the clear.
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  // Boxes HiveService opens itself AND that no code path registers, so the
  // registry can never see them. Only the disk scan reaches these.
  // YENİ-10b: streak_* artık EncryptedBoxOpener defterinde (registeredBoxNames).
  const unregisterableBoxNames = <String>[];

  // Opened by _openV2Boxes as Box<String>, so they need their own typing.
  const v2BoxNames = <String>['lifeos_events', 'lifeos_snapshots'];

  // Boxes HiveService opens itself but that ARE in _sensitiveBoxNames, so
  // production's registerExternallyEncrypted covers them.
  const registeredBoxNames = <String>[
    'finance_daily_entries',
    'education_tasks',
    'vehicles_data',
    'ai_memory_facts',
    'lifecenter_entries',
    'streak_day_statuses',
    'streak_user_status',
  ];

  Future<Box<Map>> boxOf(String name) async => Hive.isBoxOpen(name)
      ? Hive.box<Map>(name)
      : await Hive.openBox<Map>(name);

  test(
    'initForTesting registers the sensitive set, like init() does',
    () async {
      expect(
        await EncryptedBoxOpener.registeredBoxNames(),
        isNotEmpty,
        reason:
            'an empty registry here means the harness no longer mirrors '
            'production and every registry-driven wipe assertion is vacuous',
      );
    },
  );

  test('wipe reaches boxes no code path ever registers', () async {
    for (final name in unregisterableBoxNames) {
      await (await boxOf(name)).put('row-1', {'v': 'kullanıcı verisi'});
    }
    for (final name in v2BoxNames) {
      await Hive.box<String>(name).put('row-1', 'kullanıcı verisi');
    }

    final registry = await EncryptedBoxOpener.registeredBoxNames();
    for (final name in [...unregisterableBoxNames, ...v2BoxNames]) {
      expect(
        registry,
        isNot(contains(name)),
        reason:
            'precondition: this box must be unreachable via the '
            'registry, otherwise the test is not exercising the disk scan',
      );
    }

    await HiveService.clearAllUserData();

    for (final name in unregisterableBoxNames) {
      expect(
        (await boxOf(name)).get('row-1'),
        isNull,
        reason: '"delete my data" left user data in "$name"',
      );
    }
    for (final name in v2BoxNames) {
      expect(
        Hive.box<String>(name).get('row-1'),
        isNull,
        reason: '"delete my data" left user data in "$name"',
      );
    }
  });

  test('wipe still reaches registry-covered boxes', () async {
    for (final name in registeredBoxNames) {
      await (await boxOf(name)).put('row-1', {'v': 'kullanıcı verisi'});
    }

    await HiveService.clearAllUserData();

    for (final name in registeredBoxNames) {
      expect(
        (await boxOf(name)).get('row-1'),
        isNull,
        reason: '"delete my data" left user data in "$name"',
      );
    }
  });

  test('app is still usable after a wipe', () async {
    // Deleting a box from disk closes it, and init() returns early once
    // _initialized is true, so nothing reopens them. Before the reopen pass
    // this sequence threw "HiveError: Box not found" — the real-world path
    // is: delete account, land on onboarding, write anything, crash.
    await (await boxOf('vehicles_data')).put('row-1', {'v': 'x'});

    await HiveService.clearAllUserData();

    await HiveService.writeJournalEntries(<Map<String, dynamic>>[]);
    await HiveService.writeTracker('t-after-wipe', {
      'id': 't-after-wipe',
      'title': 'Yeni başlangıç',
    });
    expect(
      HiveService.readTrackers().map((t) => t['id']),
      contains('t-after-wipe'),
    );
  });

  test('wipe keeps other scopes in app_meta but drops this one', () async {
    ScopeService.setCurrentUserId('user-b');
    await HiveService.writeScopedMeta({'keep': 'diğer kullanıcı'});

    ScopeService.setCurrentUserId('user-a');
    await HiveService.writeScopedMeta({'mine': 'silinecek'});
    await HiveService.clearAllUserData();

    ScopeService.setCurrentUserId('user-b');
    expect(
      HiveService.readScopedMeta()['keep'],
      'diğer kullanıcı',
      reason:
          'app_meta is shared across scopes; the wholesale disk pass '
          'must not delete the file',
    );

    ScopeService.setCurrentUserId('user-a');
    expect(
      HiveService.readScopedMeta(),
      isEmpty,
      reason: 'the wiped scope\'s own slice must be gone',
    );
  });

  test('wipe leaves other scopes\' identity intact (F7)', () async {
    // user_identity is keyed '<scope>::current', so deleting the whole file
    // destroyed the guest scope's and every other user's identity too.
    ScopeService.setCurrentUserId('user-b');
    await HiveService.saveUserIdentity({'name': 'Diğer kullanıcı'});

    ScopeService.setCurrentUserId('user-a');
    await HiveService.saveUserIdentity({'name': 'Silinecek'});
    await HiveService.clearAllUserData();

    expect(
      HiveService.readUserIdentity(),
      isNull,
      reason: 'the wiped scope\'s identity must be gone',
    );
    ScopeService.setCurrentUserId('user-b');
    expect(
      HiveService.readUserIdentity()?['name'],
      'Diğer kullanıcı',
      reason: 'wiping one account destroyed another account\'s identity',
    );
  });

  test('wipe reopens the V2 boxes too, not just _openAllBoxes (F9)', () async {
    await Hive.box<String>('lifeos_events').put('row-1', 'x');

    await HiveService.clearAllUserData();

    for (final name in ['lifeos_events', 'lifeos_snapshots']) {
      expect(
        Hive.isBoxOpen(name),
        isTrue,
        reason:
            '"$name" is deleted by the disk scan and reopened only by '
            '_openV2Boxes(); leaving it closed is the very bug the '
            'post-wipe reopen was added to fix',
      );
    }
  });

  test(
    'a stale .hivec sidecar cannot resurrect wiped data (R2 finding R1)',
    () async {
      // Hive.deleteBoxFromDisk branches on whether the box is OPEN. During a
      // wipe every box is open, so it takes the VM path that deletes only the
      // .hive and orphans the .hivec compaction sidecar. On the next open
      // BackendManager sees no .hive but a .hivec, logs "Restoring compacted
      // file." and RENAMES the sidecar into place — and the post-wipe reopen
      // fires that inside the same wipe. The deleted data comes back LIVE
      // through the normal API, not merely as residue on disk.
      //
      // A .hivec exists whenever a compaction was interrupted — and this wipe
      // now runs ~10 compactions, so it opens that window itself.
      final box = await boxOf('vehicles_data');
      await box.put('v1', {'plaka': 'RESURRECT_PROBE_34ABC'});
      await box.flush();

      // Simulate the interrupted compaction: a byte-exact sidecar alongside it.
      final live = File('${tempDir.path}/vehicles_data.hive');
      await live.copy('${tempDir.path}/vehicles_data.hivec');

      await HiveService.clearAllUserData();

      expect(
        File('${tempDir.path}/vehicles_data.hivec').existsSync(),
        isFalse,
        reason: 'the orphaned sidecar is what Hive restores from',
      );
      expect(
        (await boxOf('vehicles_data')).get('v1'),
        isNull,
        reason:
            'deleted vehicle record came back through the normal API '
            'after "delete my data"',
      );
    },
  );

  test('a row with no scope prefix is not immortal (R2 finding R3)', () async {
    // Per-key deletion only reaches '<scope>::' keys. F7 moved user_identity
    // from wholesale-file-delete to per-key delete, so anything written
    // without a prefix would now survive every wipe forever.
    final box = await boxOf('user_identity');
    await box.put('current', {'name': 'kapsamsız satır'});

    await HiveService.clearAllUserData();

    expect(
      box.get('current'),
      isNull,
      reason:
          'an unprefixed row survives every wipe, and nothing enforces '
          'that one cannot be written',
    );
  });

  test('a corrupt app_meta does not abort the wipe (R2 finding R2)', () async {
    // Nothing writes a non-Map under 'scopes' today, which is exactly why an
    // unguarded cast here would only ever fail in the field — and it would
    // escape AFTER the boxes are deleted but BEFORE the caller's key resets,
    // widget/notification clears and receipt.
    await (await boxOf('vehicles_data')).put('row-1', {'v': 'x'});
    await HiveService.writeAppMeta({
      'scopes': 'bozuk',
      'userProfile': {'bloodType': 'A_RH_PROBE'},
    });

    await expectLater(
      HiveService.clearAllUserData(),
      completes,
      reason: 'a corrupt app_meta must not abort account deletion partway',
    );
    expect(
      (await boxOf('vehicles_data')).get('row-1'),
      isNull,
      reason: 'the rest of the wipe still has to happen',
    );
    // The outer try/catch alone is not enough: if the cast throws, the
    // exception escapes BEFORE writeAppMeta and the profile is never wiped —
    // the wipe merely LOOKS like it completed.
    expect(
      HiveService.readUserProfile(),
      isNull,
      reason:
          'a corrupt scopes value must not leave the medical profile '
          'on the device',
    );
  });

  test(
    'wipe preserves bookkeeping whose loss is destructive (F2/F8)',
    () async {
      // Neither is user data. Deleting the migration marker re-arms
      // _migrateUnencryptedBoxes, which opens all 23 sensitive boxes on the
      // next cold start; deleting the cipher registry makes the next plain open
      // of a surviving encrypted box destroy it.
      await (await boxOf('vehicles_data')).put('row-1', {'v': 'x'});
      // initForTesting does not run the encryption migration, so create the
      // marker the way production does before checking it survives.
      await (await Hive.openBox<String>(
        'hive_encryption_migration',
      )).put('migrated', 'v1');
      for (final name in ['hive_encryption_migration', 'box_cipher_registry']) {
        expect(
          File('${tempDir.path}/$name.hive').existsSync(),
          isTrue,
          reason: 'fixture precondition: "$name" must exist before the wipe',
        );
      }

      await HiveService.clearAllUserData();

      for (final name in ['hive_encryption_migration', 'box_cipher_registry']) {
        expect(
          File('${tempDir.path}/$name.hive').existsSync(),
          isTrue,
          reason:
              '"$name" is bookkeeping, not user data; deleting it arms a '
              'later silent data loss',
        );
      }
    },
  );

  group('app_meta holds UNSCOPED user data (R2 finding F1)', () {
    // writeScopedMeta({}) only ever cleared meta['scopes'][scope]. Every
    // top-level key survived: the user's medical profile among them, in a box
    // that is not in _sensitiveBoxNames and therefore plaintext on disk.
    const bloodProbe = 'KAN_GRUBU_PROBE_0RH';
    const conditionProbe = 'KRONIK_PROBE_ASTIM';

    Future<void> seedProfile() async {
      await HiveService.writeUserProfile({
        'bloodType': bloodProbe,
        'chronicConditions': [conditionProbe],
        'heightCm': 178,
        'weightKg': 74,
      });
      await HiveService.writeHydrationGoalMl(3100);
      await HiveService.writeOnboardingCompleted(true);
    }

    test('wipe clears the medical profile and personal settings', () async {
      await seedProfile();
      expect(
        HiveService.readUserProfile(),
        isNotNull,
        reason: 'fixture precondition',
      );

      await HiveService.clearAllUserData();

      expect(
        HiveService.readUserProfile(),
        isNull,
        reason:
            'the user asked to delete their data and their blood type '
            'and chronic conditions are still on the device',
      );
      expect(HiveService.readHydrationGoalMl(), isNot(3100));
      expect(
        HiveService.readOnboardingCompleted(),
        isFalse,
        reason: 'the delete flow claims the user lands back on onboarding',
      );
    });

    test('wiped profile is not recoverable from the raw box file', () async {
      // Hive box files are append-only: deleting or overwriting a key writes a
      // new record and leaves the old bytes in place until compaction. For a
      // privacy wipe "the getter returns null" is not the bar — the bytes have
      // to be gone.
      await seedProfile();
      await HiveService.clearAllUserData();

      final file = File('${tempDir.path}/app_meta.hive');
      expect(file.existsSync(), isTrue, reason: 'box file should still exist');
      final bytes = await file.readAsBytes();
      final asText = String.fromCharCodes(bytes.where((b) => b < 128));

      expect(
        asText,
        isNot(contains(bloodProbe)),
        reason: 'the blood type is still readable in app_meta.hive',
      );
      expect(
        asText,
        isNot(contains(conditionProbe)),
        reason: 'the chronic condition is still readable in app_meta.hive',
      );
    });

    test('scoped box files keep no residue of wiped rows', () async {
      const noteProbe = 'GUNLUK_NOT_PROBE_XYZ';
      await HiveService.writeTracker('t-1', {'id': 't-1', 'title': noteProbe});

      await HiveService.clearAllUserData();

      // Asserted unconditionally: wrapping this in `if (file.existsSync())`
      // made the test silently vacuous the day the file stopped existing.
      final file = File('${tempDir.path}/lifeos_categories.hive');
      expect(
        file.existsSync(),
        isTrue,
        reason:
            'scoped boxes are cleared per key, not deleted, so the '
            'file must still be here for this assertion to mean anything',
      );
      final bytes = await file.readAsBytes();
      final asText = String.fromCharCodes(bytes.where((b) => b < 128));
      expect(
        asText,
        isNot(contains(noteProbe)),
        reason:
            'per-key deletion leaves the old value in the '
            'append-only file until the box is compacted',
      );
    });
  });
}
