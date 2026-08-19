// LIFEOS-P0-04 — per-account data isolation on a shared device.
//
// The app keeps every account's rows in the SAME Hive boxes, separated only by
// a '<scope>::' key prefix, and ScopeService switches that prefix in reaction
// to an auth-state change (app.dart:44-46). So "sign out, sign in as someone
// else" is not backed by separate storage — it is backed entirely by this
// prefix being applied on every read and write. If one accessor forgets it,
// the next person to use the device sees the previous person's health and
// finance records.
//
// There was no test for this before P0-04. The scope only appeared incidentally
// in the wipe and export suites, which exercise it but do not assert isolation.
//
// The box list is DERIVED from HiveService.scopedBoxNamesForTesting rather than
// copied, so a scoped box added later is covered here automatically. Two
// hand-copied versions of that list had already drifted and broken silently
// (see the note on that getter).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 13 + 7) % 256);

  const userA = 'user-a-1111';
  const userB = 'user-b-2222';

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_p0_04_scope_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    await HiveService.initForTesting(tempDir.path,
        cipher: HiveAesCipher(testKey));
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  /// Writes one row into every scoped box, keyed for the CURRENT scope,
  /// bypassing the typed accessors so this covers the raw storage contract
  /// rather than one feature's happy path.
  Future<void> seedEveryScopedBox(String marker) async {
    final scope = ScopeService.currentScope();
    for (final name in HiveService.scopedBoxNamesForTesting) {
      await Hive.box<Map>(name).put('$scope::row', {'owner': marker});
    }
  }

  List<String> boxesLeaking(String foreignMarker) {
    final scope = ScopeService.currentScope();
    final leaked = <String>[];
    for (final name in HiveService.scopedBoxNamesForTesting) {
      final box = Hive.box<Map>(name);
      for (final key in box.keys) {
        if (!key.toString().startsWith('$scope::')) continue;
        if (box.get(key)?['owner'] == foreignMarker) leaked.add(name);
      }
    }
    return leaked;
  }

  test('signing in as another account exposes none of the first one\'s rows',
      () async {
    ScopeService.setCurrentUserId(userA);
    await seedEveryScopedBox('A');

    ScopeService.setCurrentUserId(userB);

    expect(boxesLeaking('A'), isEmpty,
        reason: 'user B is reading user A\'s rows on the same device');
    for (final name in HiveService.scopedBoxNamesForTesting) {
      expect(Hive.box<Map>(name).get('$userB::row'), isNull,
          reason: '"$name" served A\'s row to B under B\'s own key');
    }
  });

  test('switching back shows the first account its own rows (positive control)',
      () async {
    ScopeService.setCurrentUserId(userA);
    await seedEveryScopedBox('A');
    ScopeService.setCurrentUserId(userB);
    await seedEveryScopedBox('B');

    ScopeService.setCurrentUserId(userA);

    // Without this the isolation assertions above would also pass on a build
    // where the boxes are simply empty or unreadable.
    for (final name in HiveService.scopedBoxNamesForTesting) {
      expect(Hive.box<Map>(name).get('$userA::row')?['owner'], 'A',
          reason: '"$name" lost user A\'s own row across an account switch');
    }
    expect(boxesLeaking('B'), isEmpty);
  });

  test('guest data written before sign-in stays out of the account scope',
      () async {
    ScopeService.setCurrentUserId(null); // guest
    await seedEveryScopedBox('GUEST');

    ScopeService.setCurrentUserId(userA);

    expect(boxesLeaking('GUEST'), isEmpty,
        reason: 'pre-login guest rows appeared inside a signed-in account');
  });

  test('signing out does not expose the account\'s rows to guest', () async {
    ScopeService.setCurrentUserId(userA);
    await seedEveryScopedBox('A');

    ScopeService.setCurrentUserId(null); // sign out

    expect(boxesLeaking('A'), isEmpty,
        reason: 'after sign-out the device still shows the account\'s rows');
  });

  test('the public accessors filter by scope, not just the key format',
      () async {
    // The tests above write and read through the '<scope>::' prefix directly,
    // so on their own they mostly restate the key format. The realistic bug is
    // an ACCESSOR that forgets to filter — _scopedValues losing its where(),
    // or a new read method querying box.values. That returns every account's
    // rows through the ordinary API, and the raw-key tests cannot see it.
    // This one goes through the public surface in both directions.
    ScopeService.setCurrentUserId(userA);
    await HiveService.writeTracker('t-a', {'id': 't-a', 'title': 'A uykusu'});
    await HiveService.writeTrackerEntry(
        'e-a', {'id': 'e-a', 'trackerId': 't-a', 'valueNum': 7.0});
    await HiveService.writeTrackerPlan(
        'p-a', {'id': 'p-a', 'trackerId': 't-a'});
    await HiveService.writeLifestyleActivity(
        'l-a', {'id': 'l-a', 'name': 'A yürüyüşü'});
    await HiveService.addSupplement(
        {'name': 'A-vitamini', 'currentServings': 5});
    await HiveService.writeTombstone(
        id: 'tomb-a', entityType: 'tracker_entry', deviceId: 'dev-a');
    await HiveService.writeAiContextSummary('ai-a', {'summary': 'A özeti'});
    await HiveService.writeWeeklyInsight(
        {'startDate': '2026-08-17', 'text': 'A haftalık'});
    await HiveService.addDailyLog({
      'id': 'log-a',
      'timestamp': DateTime.utc(2026, 8, 19, 10).toIso8601String(),
      'note': 'A günlüğü',
    });

    ScopeService.setCurrentUserId(userB);

    expect(HiveService.readTrackers(), isEmpty,
        reason: 'readTrackers() returned another account\'s trackers');
    expect(HiveService.readTrackerEntries(), isEmpty,
        reason: 'readTrackerEntries() returned another account\'s entries');
    expect(HiveService.readTrackerPlans(), isEmpty,
        reason: 'readTrackerPlans() returned another account\'s plans');
    expect(HiveService.readLifestyleActivities(), isEmpty,
        reason: 'readLifestyleActivities() leaked across accounts');
    expect(HiveService.readSupplementInventory(), isEmpty,
        reason: 'readSupplementInventory() leaked health data across accounts');
    expect(HiveService.readTombstones(), isEmpty,
        reason: 'readTombstones() leaked another account\'s deletion records');
    expect(HiveService.readAiContextSummaries(), isEmpty,
        reason: 'readAiContextSummaries() leaked another account\'s AI '
            'summaries — these are derived from their health and finance rows');
    expect(HiveService.readWeeklyInsights(), isEmpty,
        reason: 'readWeeklyInsights() leaked another account\'s insights');
    expect(HiveService.readDailyLogs(DateTime.utc(2026, 8, 19)), isEmpty,
        reason: 'readDailyLogs() leaked another account\'s daily entries');

    // Positive control: A still sees its own rows through the same accessors,
    // so the emptiness above is scoping and not a failed write.
    ScopeService.setCurrentUserId(userA);
    expect(HiveService.readTrackers().map((t) => t['id']), contains('t-a'));
    expect(HiveService.readTrackerEntries().map((e) => e['id']), contains('e-a'));
    expect(HiveService.readTrackerPlans().map((e) => e['id']), contains('p-a'));
    expect(HiveService.readLifestyleActivities().map((e) => e['id']),
        contains('l-a'));
    expect(HiveService.readSupplementInventory().map((e) => e['name']),
        contains('A-vitamini'));
    expect(HiveService.readTombstones().map((e) => e['id']), contains('tomb-a'));
    expect(HiveService.readAiContextSummaries(), isNotEmpty);
    expect(HiveService.readWeeklyInsights(), isNotEmpty);
    expect(HiveService.readDailyLogs(DateTime.utc(2026, 8, 19)), isNotEmpty);
  });

  test('writes made under one account do not overwrite the other\'s row',
      () async {
    // Same id, two accounts. If the key were not scoped, the second write
    // would silently replace the first account's record.
    ScopeService.setCurrentUserId(userA);
    await HiveService.writeTracker('shared-id', {'id': 'shared-id', 'title': 'A'});
    ScopeService.setCurrentUserId(userB);
    await HiveService.writeTracker('shared-id', {'id': 'shared-id', 'title': 'B'});

    ScopeService.setCurrentUserId(userA);
    expect(HiveService.readTrackers().single['title'], 'A',
        reason: 'user B\'s write overwrote user A\'s record of the same id');
    ScopeService.setCurrentUserId(userB);
    expect(HiveService.readTrackers().single['title'], 'B');
  });

  test('an id containing "::" cannot reach another scope', () async {
    // The separator is not escaped, so a record id that itself contains '::'
    // is the obvious way to try to forge a key into someone else's scope.
    ScopeService.setCurrentUserId(userA);
    await Hive.box<Map>('lifeos_categories')
        .put('$userA::$userB::forged', {'owner': 'A-forged'});

    ScopeService.setCurrentUserId(userB);

    final box = Hive.box<Map>('lifeos_categories');
    final visibleToB = box.keys
        .where((k) => k.toString().startsWith('$userB::'))
        .map((k) => box.get(k)?['owner'])
        .toList();
    expect(visibleToB, isNot(contains('A-forged')),
        reason: 'a crafted id let one account plant a row inside another');
  });

  test('every scoped box has a named accessor exercised above', () {
    // ENUMERATES rather than counts. The earlier version only asserted the set
    // had at least nine members, which says nothing about whether any of them
    // is actually read through a scoped accessor — and four boxes really were
    // uncovered: removing the scope filter from readTombstones,
    // readAiContextSummaries, readWeeklyInsights and readDailyLogs left the
    // ENTIRE suite green while each returned every account's rows.
    //
    // A box added to the scoped set now fails here until someone decides how
    // its accessor is covered.
    const accessorCovered = <String, String>{
      'lifeos_categories': 'readTrackers',
      'lifeos_category_entries': 'readTrackerEntries',
      'lifeos_category_plans': 'readTrackerPlans',
      'lifeos_lifestyle': 'readLifestyleActivities',
      'health_inventory': 'readSupplementInventory',
      'lifeos_tombstones': 'readTombstones',
      'ai_summary_cache': 'readAiContextSummaries',
      'weekly_insights': 'readWeeklyInsights',
      'daily_log_entries': 'readDailyLogs',
      'user_identity': 'readUserIdentity (covered by the P0-03 wipe suite)',
    };

    final uncovered = HiveService.scopedBoxNamesForTesting
        .where((b) => !accessorCovered.containsKey(b))
        .toList();
    expect(uncovered, isEmpty,
        reason: 'scoped box(es) $uncovered have no accessor listed as covered; '
            'a missing scope filter in their read path would leak silently');
  });
}
