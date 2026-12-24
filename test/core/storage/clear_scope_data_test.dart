// lifeos-02: per-scope Hive purge removes exactly one scope's keys and its
// app-meta slice; other scopes, unscoped rows and device-wide meta remain.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/data/repositories/hive_today_focus_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_scope_purge_');
    await HiveService.initForTesting(
      root.path,
      cipher: HiveAesCipher(List<int>.generate(32, (i) => 255 - i)),
    );
    for (final scope in ['scope-a', 'scope-b', null]) {
      ScopeService.setCurrentUserId(scope);
      await HiveService.writeTracker('tracker-${scope ?? 'guest'}', {
        'id': 'tracker-${scope ?? 'guest'}',
        'title': 'synthetic',
      });
    }
    await Hive.box<Map>('lifeos_categories').put('unscoped-legacy', {'v': 1});
    await HiveService.writeAppMeta({
      'deviceId': 'synthetic-device',
      'scopes': {
        'scope-a': {'locale': 'tr'},
        'scope-b': {'locale': 'de'},
      },
    });
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await root.delete(recursive: true);
  });

  test('clears only the target scope and its meta slice', () async {
    final deleted = await HiveService.clearScopeData('scope-a');
    expect(deleted, 2, reason: 'one tracker key + one meta slice');
    ScopeService.setCurrentUserId('scope-a');
    expect(HiveService.readTrackers(), isEmpty);
    ScopeService.setCurrentUserId('scope-b');
    expect(HiveService.readTrackers().map((t) => t['id']), ['tracker-scope-b']);
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readTrackers().map((t) => t['id']), ['tracker-guest']);
    expect(Hive.box<Map>('lifeos_categories').get('unscoped-legacy'), {'v': 1});
    final meta = HiveService.readAppMeta()!;
    expect(meta['deviceId'], 'synthetic-device');
    expect((meta['scopes'] as Map).keys, ['scope-b']);
    // Idempotent: a retry of an already-erased scope finds nothing.
    expect(await HiveService.clearScopeData('scope-a'), 0);
  });

  // L2-083: account deletion removes only that account's people cards; the
  // bare cards of the device and the other account's stay.
  test('clears only the target scope people cards', () async {
    final box = Hive.box<dynamic>('lifeos');
    // The old memory (and the bare 1.6.1 cards) belongs to another account.
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      GuestDataClaim.memoryLegacyMetaKey: {'owner': 'scope-b'},
    });
    await box.put(PeopleStore.keyOf('scope-a'), ['a']);
    await box.put(PeopleStore.keyOf('scope-b'), ['b']);
    await box.put(PeopleStore.legacyKey, ['bare']);
    await HiveService.clearScopeData('scope-a');
    expect(box.containsKey(PeopleStore.keyOf('scope-a')), isFalse);
    expect(box.get(PeopleStore.keyOf('scope-b')), ['b']);
    expect(box.get(PeopleStore.legacyKey), ['bare']);
  });

  // L2-083: the bare 1.6.1 cards are erased with the account that owns them.
  test('clears the bare people cards of the owner of the old memory', () async {
    final box = Hive.box<dynamic>('lifeos');
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      GuestDataClaim.memoryLegacyMetaKey: {'owner': 'scope-a'},
    });
    await box.put(PeopleStore.legacyKey, ['bare']);
    await box.put(PeopleStore.keyOf('scope-b'), ['b']);
    await HiveService.clearScopeData('scope-a');
    expect(box.containsKey(PeopleStore.legacyKey), isFalse);
    expect(box.get(PeopleStore.keyOf('scope-b')), ['b']);
  });

  // YENI-80a: account deletion removes only that account's memory facts.
  test('clears only the target scope memory facts', () async {
    final box = await EncryptedBoxOpener.open<Map>('ai_memory_facts');
    await box.put('scope-a::1', {'id': '1', 'content': 'a'});
    await box.put('scope-b::2', {'id': '2', 'content': 'b'});
    await HiveService.clearScopeData('scope-a');
    expect(box.keys, ['scope-b::2']);
  });

  // YENI-80a: legacy memory facts (key == id) die with the account the
  // legacy rule gave them to, and only with that one.
  test('clears the legacy memory facts the scope claimed', () async {
    final box = await EncryptedBoxOpener.open<Map>('ai_memory_facts');
    await box.put('old-1', {'id': 'old-1', 'content': 'legacy'});
    await box.put('guest::3', {'id': '3', 'content': 'g'});
    await HiveService.writeAppMeta({
      ...HiveService.readAppMeta()!,
      'memoryLegacyClaim': {'owner': 'scope-a'},
    });
    await HiveService.clearScopeData('scope-b');
    expect(box.keys, ['guest::3', 'old-1'], reason: 'another owner: kept');
    await HiveService.clearScopeData('scope-a');
    expect(box.keys, ['guest::3']);
  });

  test('legacy memory facts that nobody owns are kept', () async {
    final box = await EncryptedBoxOpener.open<Map>('ai_memory_facts');
    await box.put('old-1', {'id': 'old-1', 'content': 'legacy'});
    // Two account scopes are known: the rule hides the row from both.
    await HiveService.clearScopeData('scope-a');
    await HiveService.clearScopeData('scope-b');
    expect(box.keys, ['old-1']);
  });

  test(
    'L2-056: raw chat drafts of the scope go, another scope keeps its own',
    () async {
      await HiveService.writeSecureSetting(
        HiveService.chatRawDraftsKeyFor('scope-a'),
        'synthetic-draft-a',
      );
      await HiveService.writeSecureSetting(
        HiveService.chatRawDraftsKeyFor('scope-b'),
        'synthetic-draft-b',
      );
      await HiveService.clearScopeData('scope-a');
      expect(
        HiveService.readSecureSetting(
          HiveService.chatRawDraftsKeyFor('scope-a'),
        ),
        isNull,
      );
      expect(
        HiveService.readSecureSetting(
          HiveService.chatRawDraftsKeyFor('scope-b'),
        ),
        'synthetic-draft-b',
      );
    },
  );

  // LIFE-DEL-01: secure_settings closed is safe only when no file is on disk.
  test('closed secure_settings with a file on disk fails closed', () async {
    await HiveService.writeSecureSetting(
      HiveService.chatPendingNotesKeyFor('scope-a'),
      'synthetic-note',
    );
    await Hive.box<dynamic>('secure_settings').close();
    expect(File('${root.path}/secure_settings.hive').existsSync(), isTrue);
    await expectLater(
      HiveService.clearScopeData('scope-a'),
      throwsA(isA<HiveWipeIncomplete>()),
    );
  });

  test('closed secure_settings with no file on disk is skipped', () async {
    await Hive.box<dynamic>('secure_settings').deleteFromDisk();
    expect(File('${root.path}/secure_settings.hive').existsSync(), isFalse);
    expect(Hive.isBoxOpen('secure_settings'), isFalse);
    expect(await HiveService.clearScopeData('scope-a'), 2);
  });

  // LIFE-P0-06: production account erasure = FinanceOwnerPurge (candidates) +
  // clearScopeData (Hive slice), in that order (AccountDeletionService
  // ._purgeLocal). clearAllUserData is not on this path.
  test(
    'account purge keeps B candidates and focus; removes every A trace',
    () async {
      final cipher = HiveAesCipher(List<int>.generate(32, (i) => 255 - i));
      EncryptedBoxOpener.debugCipherProvider = () async => cipher;
      addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final store = DriftCaptureCandidateStore(db);
      const focus = HiveTodayFocusStore();
      final t0 = DateTime(2026, 11, 8, 10);
      CaptureCandidate candidate(String raw, double amount) => CaptureCandidate(
        kind: CandidateKind.receipt,
        raw: raw,
        amount: amount,
        unit: 'tl',
        date: DateTime(2026, 11, 3),
        provenance: SourceProvenance(
          source: CaptureSource.photoOcr,
          createdAt: t0,
          confidence: 1,
        ),
      ).confirm(t0);
      final refA = FinanceOwnerRefs.forScope('scope-a');
      final refB = FinanceOwnerRefs.forScope('scope-b');
      await store.write(candidate('a-dekont-1', 101), ownerRef: refA);
      await store.write(candidate('a-dekont-2', 102), ownerRef: refA);
      await store.write(candidate('b-dekont-1', 103), ownerRef: refB);
      ScopeService.setCurrentUserId('scope-a');
      await focus.write({TodayFocusArea.bills, TodayFocusArea.warranties});
      ScopeService.setCurrentUserId('scope-b');
      await focus.write({TodayFocusArea.appointments});
      // Preconditions: both owners' data genuinely exists.
      expect(await store.confirmedFor(refA), hasLength(2));
      expect(await store.confirmedFor(refB), hasLength(1));
      expect(await focus.read(), {TodayFocusArea.appointments});
      ScopeService.setCurrentUserId('scope-a');
      expect(await focus.read(), hasLength(2));

      final rows = await FinanceOwnerPurge(db).purge(refA);
      final deleted = await HiveService.clearScopeData('scope-a');

      expect(rows, greaterThanOrEqualTo(2));
      expect(deleted, greaterThanOrEqualTo(2), reason: 'tracker + meta slice');
      expect(await store.confirmedFor(refA), isEmpty);
      expect(await focus.read(), isEmpty);
      expect(
        (HiveService.readAppMeta()!['scopes'] as Map).containsKey('scope-a'),
        isFalse,
      );
      ScopeService.setCurrentUserId('scope-b');
      final bCandidates = await store.confirmedFor(refB);
      expect(bCandidates.map((c) => c.raw), ['b-dekont-1']);
      expect(await focus.read(), {TodayFocusArea.appointments});
      expect(HiveService.readScopedMeta()['locale'], 'de');
      expect(HiveService.readTrackers().map((t) => t['id']), [
        'tracker-scope-b',
      ]);
    },
  );
}
