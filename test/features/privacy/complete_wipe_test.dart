// LIFEOS-P0-03 — complete wipe (roadmap §9): "delete my data" must clear
// EVERY Hive box, not a hand-picked subset.
//
// Found before writing this test (by enumerating every box HiveService
// owns and checking ScopeService usage): `clearAllUserData()` only ever
// cleared 5 of the ~30+ boxes this app has accumulated since that method
// was written. Four MORE boxes turned out to be scoped
// (ai_summary_cache/weekly_insights/daily_log_entries/health_inventory)
// and were never touched; everything else this app's features open via
// `EncryptedBoxOpener` (finance, education, habits, lifecenter, brain
// memory, bloodwork, nutrition, capture events, ...) was never touched
// either. A user asking to delete their data would have kept most of it.
//
// This test does NOT attempt Drift DB / Brain DB / Secure Storage key /
// widget cache / notification schedule yet — those are a separate,
// larger follow-up (each needs its own encrypted-DB or platform-channel
// test setup). Tracked honestly in EVIDENCE-LEDGER.md, not silently
// dropped from the roadmap's full checklist.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 11 + 3) % 256);

  // Mirrors HiveService's private _scopedBoxNames — these nine boxes key
  // their contents by ScopeService.currentScope() and can hold more than
  // one scope's data at once.
  const scopedBoxNames = [
    'lifeos_categories',
    'lifeos_category_entries',
    'lifeos_category_plans',
    'lifeos_tombstones',
    'lifeos_lifestyle',
    'ai_summary_cache',
    'weekly_insights',
    'daily_log_entries',
    'health_inventory',
  ];

  const onboardingBoxName = 'onboarding_flags';

  // A representative sample of boxes real features open via
  // EncryptedBoxOpener (not scoped, not hand-listed anywhere in
  // HiveService) — proves the registry-driven pass actually reaches boxes
  // clearAllUserData has no hardcoded knowledge of.
  const registryBoxNames = ['finance_daily_entries', 'life_habits'];

  String scopedKey(String scope, String id) => '$scope::$id';

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_p0_03_wipe_');
    Hive.init(tempDir.path);
    EncryptedBoxOpener.debugCipherProvider =
        () async => HiveAesCipher(testKey);

    for (final name in scopedBoxNames) {
      final box = await Hive.openBox<Map>(name);
      await box.put(scopedKey('user-a', 'row-1'), {'v': 'a1'});
      await box.put(scopedKey('user-a', 'row-2'), {'v': 'a2'});
      await box.put(scopedKey('user-b', 'row-1'), {'v': 'b1'});
    }

    final onboarding = await Hive.openBox<Map>(onboardingBoxName);
    await onboarding.put('completed', {'v': true});

    // app_meta ('scopes' nested map, not scope::id key-prefixing) is what
    // writeScopedMeta({}) — called unconditionally at the end of
    // clearAllUserData — needs open.
    await Hive.openBox<Map>('app_meta');

    for (final name in registryBoxNames) {
      final box = await EncryptedBoxOpener.open<Map>(name);
      await box.put('id-1', {'v': 'x'});
      await box.put('id-2', {'v': 'y'});
    }

    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test(
      'clearAllUserData removes the active scope\'s keys from every scoped box, '
      'leaves other scopes untouched', () async {
    for (final name in scopedBoxNames) {
      final before = Hive.box<Map>(name);
      expect(before.get(scopedKey('user-a', 'row-1')), isNotNull,
          reason: '$name: fixture setup sanity check');
    }

    await HiveService.clearAllUserData();

    for (final name in scopedBoxNames) {
      final box = Hive.box<Map>(name);
      expect(box.get(scopedKey('user-a', 'row-1')), isNull,
          reason: '$name: user-a row-1 must be gone');
      expect(box.get(scopedKey('user-a', 'row-2')), isNull,
          reason: '$name: user-a row-2 must be gone');
      expect(box.get(scopedKey('user-b', 'row-1')), isNotNull,
          reason: '$name: user-b\'s data must survive — it is not the '
              'scope being wiped, and this box can hold both');
    }
  });

  test('clearAllUserData wholesale-clears the onboarding box', () async {
    await HiveService.clearAllUserData();
    final onboarding = Hive.box<Map>(onboardingBoxName);
    expect(onboarding.get('completed'), isNull);
  });

  test(
      'clearAllUserData reaches boxes it has no hardcoded name for — '
      'REGRESSION: this is the bug that shipped for however long '
      '(only 5 of 30+ boxes were ever cleared)', () async {
    for (final name in registryBoxNames) {
      final before = await EncryptedBoxOpener.open<Map>(name);
      expect(before.length, 2, reason: '$name: fixture setup sanity check');
    }

    await HiveService.clearAllUserData();

    for (final name in registryBoxNames) {
      // The box was deleted from disk entirely — re-opening it must come
      // back empty, not throw.
      final after = await EncryptedBoxOpener.open<Map>(name);
      expect(after.length, 0, reason: '$name should be fully wiped');
    }
  });

  test(
      'a registered box name with no actual file on disk does not abort '
      'the wipe — the try/catch in _deleteBoxFromDiskSafely is exercised, '
      'not just present', () async {
    // Register a box name that was never actually opened/created — a
    // plausible real-world shape for this failure mode (a feature
    // pre-registers via _sensitiveBoxNames-style upfront registration but
    // the user never touched that feature, so no file exists yet).
    await EncryptedBoxOpener.registerExternallyEncrypted(['never_opened_box']);

    await HiveService.clearAllUserData();

    final onboarding = Hive.box<Map>(onboardingBoxName);
    expect(onboarding.get('completed'), isNull);
    for (final name in scopedBoxNames) {
      expect(Hive.box<Map>(name).get(scopedKey('user-a', 'row-1')), isNull,
          reason: 'the never-opened box must not have aborted the rest of the wipe');
    }
    for (final name in registryBoxNames) {
      final after = await EncryptedBoxOpener.open<Map>(name);
      expect(after.length, 0);
    }
  });
}
