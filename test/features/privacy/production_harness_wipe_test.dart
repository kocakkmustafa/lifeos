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
    await HiveService.initForTesting(tempDir.path);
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
  const unregisterableBoxNames = <String>[
    'streak_day_statuses',
    'streak_user_status',
    'lifeos_events',
    'lifeos_snapshots',
  ];

  // Boxes HiveService opens itself but that ARE in _sensitiveBoxNames, so
  // production's registerExternallyEncrypted covers them.
  const registeredBoxNames = <String>[
    'finance_daily_entries',
    'education_tasks',
    'vehicles_data',
    'ai_memory_facts',
    'lifecenter_entries',
  ];

  Future<Box<Map>> boxOf(String name) async =>
      Hive.isBoxOpen(name) ? Hive.box<Map>(name) : await Hive.openBox<Map>(name);

  test('initForTesting registers the sensitive set, like init() does',
      () async {
    expect(
      await EncryptedBoxOpener.registeredBoxNames(),
      isNotEmpty,
      reason: 'an empty registry here means the harness no longer mirrors '
          'production and every registry-driven wipe assertion is vacuous',
    );
  });

  test('wipe reaches boxes no code path ever registers', () async {
    for (final name in unregisterableBoxNames) {
      await (await boxOf(name)).put('row-1', {'v': 'kullanıcı verisi'});
    }

    final registry = await EncryptedBoxOpener.registeredBoxNames();
    for (final name in unregisterableBoxNames) {
      expect(registry, isNot(contains(name)),
          reason: 'precondition: this box must be unreachable via the '
              'registry, otherwise the test is not exercising the disk scan');
    }

    await HiveService.clearAllUserData();

    for (final name in unregisterableBoxNames) {
      expect((await boxOf(name)).get('row-1'), isNull,
          reason: '"delete my data" left user data in "$name"');
    }
  });

  test('wipe still reaches registry-covered boxes', () async {
    for (final name in registeredBoxNames) {
      await (await boxOf(name)).put('row-1', {'v': 'kullanıcı verisi'});
    }

    await HiveService.clearAllUserData();

    for (final name in registeredBoxNames) {
      expect((await boxOf(name)).get('row-1'), isNull,
          reason: '"delete my data" left user data in "$name"');
    }
  });

  test('app is still usable after a wipe', () async {
      // Deleting a box from disk closes it, and init() returns early once
      // _initialized is true, so nothing reopens them. Before the reopen pass
      // this sequence threw "HiveError: Box not found" — the real-world path
      // is: delete account, land on onboarding, write anything, crash.
      await (await boxOf('vehicles_data')).put('row-1', {'v': 'x'});

      await HiveService.clearAllUserData();

      await HiveService.writeBox('journal_entries', <Map<String, dynamic>>[]);
      await HiveService.writeTracker('t-after-wipe', {
        'id': 't-after-wipe',
        'title': 'Yeni başlangıç',
      });
      expect(HiveService.readTrackers().map((t) => t['id']),
          contains('t-after-wipe'));
    });

    test('wipe does not destroy app_meta, which holds every scope', () async {
    ScopeService.setCurrentUserId('user-b');
    await HiveService.writeScopedMeta({'keep': 'diğer kullanıcı'});

    ScopeService.setCurrentUserId('user-a');
    await HiveService.writeScopedMeta({'mine': 'silinecek'});
    await HiveService.clearAllUserData();

    ScopeService.setCurrentUserId('user-b');
    expect(HiveService.readScopedMeta()['keep'], 'diğer kullanıcı',
        reason: 'app_meta is shared across scopes; the wholesale disk pass '
            'must not delete the file');
  });
}
