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

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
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
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
  });

  tearDown(() async {
    ScopeService.debugResetInteractiveAuthForTesting();
    PremiumService.debugEndAdoptionSessionForTesting();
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

  test(
    'signing in as another account exposes none of the first one\'s rows',
    () async {
      ScopeService.setCurrentUserId(userA);
      await seedEveryScopedBox('A');

      ScopeService.setCurrentUserId(userB);

      expect(
        boxesLeaking('A'),
        isEmpty,
        reason: 'user B is reading user A\'s rows on the same device',
      );
      for (final name in HiveService.scopedBoxNamesForTesting) {
        expect(
          Hive.box<Map>(name).get('$userB::row'),
          isNull,
          reason: '"$name" served A\'s row to B under B\'s own key',
        );
      }
    },
  );

  test(
    'switching back shows the first account its own rows (positive control)',
    () async {
      ScopeService.setCurrentUserId(userA);
      await seedEveryScopedBox('A');
      ScopeService.setCurrentUserId(userB);
      await seedEveryScopedBox('B');

      ScopeService.setCurrentUserId(userA);

      // Without this the isolation assertions above would also pass on a build
      // where the boxes are simply empty or unreadable.
      for (final name in HiveService.scopedBoxNamesForTesting) {
        expect(
          Hive.box<Map>(name).get('$userA::row')?['owner'],
          'A',
          reason: '"$name" lost user A\'s own row across an account switch',
        );
      }
      expect(boxesLeaking('B'), isEmpty);
    },
  );

  // LIFEOS-P0-05 — the paid entitlement is not in a scoped BOX at all.
  //
  // It lives in `app_meta`, the one Hive box deliberately left unscoped
  // because most of what it holds — deviceId, schemaVersion, crash-reporting
  // consent — genuinely belongs to the device rather than to an account. The
  // entitlement was written into that same flat map, so it inherited
  // device-wide visibility: the second person to sign in on a shared or
  // resold phone reads the first person's paid tier.
  //
  // Isolation here therefore has to be per-KEY, not per-box, which is why the
  // box-derived sweep above cannot cover it.
  group('paid entitlement is owned by an account, not by the device', () {
    Future<void> grantTo(String scope) async {
      ScopeService.setCurrentUserId(scope);
      await const PremiumService().activatePremium(
        transactionId: 'txn-$scope',
        expiresAt: DateTime.now().add(const Duration(days: 30)),
        verified: true,
      );
      await HiveService.writeEntitlement({
        ...?HiveService.readEntitlement(),
        'subscriptionTier': 'pro',
      });
    }

    test('a second account on the same device does not inherit the first\'s '
        'premium', () async {
      await grantTo(userA);

      ScopeService.setCurrentUserId(userB);

      const premium = PremiumService();
      expect(
        premium.isPremium,
        isFalse,
        reason: 'user B reads user A\'s paid entitlement on this device',
      );
      expect(premium.currentTier, PremiumTier.free);
      expect(premium.isEntitlementVerified, isFalse);
    });

    test('the first account keeps its own premium across the switch '
        '(positive control)', () async {
      await grantTo(userA);
      ScopeService.setCurrentUserId(userB);
      ScopeService.setCurrentUserId(userA);

      const premium = PremiumService();
      expect(
        premium.isPremium,
        isTrue,
        reason:
            'scoping the entitlement must not cost the owner their own '
            'access — that would be worse than the leak it fixes',
      );
      expect(premium.currentTier, PremiumTier.pro);
    });

    test('signing out does not hand the account\'s premium to guest', () async {
      await grantTo(userA);

      ScopeService.setCurrentUserId(null);

      expect(
        const PremiumService().isPremium,
        isFalse,
        reason: 'after sign-out the device still grants the paid tier',
      );
    });

    test(
      'deactivating one account does not revoke the other\'s premium',
      () async {
        await grantTo(userA);
        await grantTo(userB);

        ScopeService.setCurrentUserId(userA);
        await const PremiumService().deactivatePremium();

        ScopeService.setCurrentUserId(userB);
        expect(
          const PremiumService().isPremium,
          isTrue,
          reason:
              'a cancellation on one account cleared the other\'s '
              'entitlement — the same shared-blob bug, in the write direction',
        );
      },
    );

    test('device-wide app_meta keys stay device-wide', () async {
      // The fix must not over-correct. deviceId and schemaVersion identify the
      // INSTALL; scoping them would mint a new device identity per account and
      // re-run migrations on every sign-in.
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'deviceId': 'device-xyz',
        'schemaVersion': 21,
      });

      ScopeService.setCurrentUserId(userA);
      expect(HiveService.readAppMeta()?['deviceId'], 'device-xyz');
      expect(HiveService.readSchemaVersion(), 21);

      ScopeService.setCurrentUserId(userB);
      expect(HiveService.readAppMeta()?['deviceId'], 'device-xyz');
      expect(HiveService.readSchemaVersion(), 21);
    });

    test('wiping one account does not destroy the other account\'s '
        'entitlement', () async {
      // The obvious way to scope this — a new top-level `entitlements` map
      // keyed by scope — passes every isolation test above and still loses
      // every OTHER account's entitlement the first time anyone deletes their
      // account, because the app_meta wipe keeps an allowlist of top-level
      // keys and drops the rest. Storing the record inside the per-scope slice
      // the wipe already understands is what makes this hold.
      await grantTo(userA);
      await grantTo(userB);

      ScopeService.setCurrentUserId(userA);
      await HiveService.clearAllUserData();

      ScopeService.setCurrentUserId(userB);
      expect(
        const PremiumService().isPremium,
        isTrue,
        reason:
            'deleting account A took account B\'s paid entitlement with '
            'it',
      );

      ScopeService.setCurrentUserId(userA);
      expect(
        const PremiumService().isPremium,
        isFalse,
        reason: 'the wiped account kept its entitlement (positive control)',
      );
    });

    test(
      'a legacy top-level entitlement grants nothing until it is adopted',
      () async {
        // Pins the absence of a FALLBACK read, which is the tempting way to keep
        // old installs working and is the device-wide leak restored verbatim:
        // every scope would fall back to the same flat map. The adopt-once test
        // below cannot pin this, because adoption REMOVES the legacy keys — it
        // proves the removal, not that a scope ignores them while they exist.
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'isPremium': true,
          'subscriptionTier': 'pro',
          'premiumVerified': true,
          'premiumExpiresAt': DateTime.now()
              .add(const Duration(days: 30))
              .toIso8601String(),
        });

        ScopeService.setCurrentUserId(userA);
        expect(
          const PremiumService().isPremium,
          isFalse,
          reason:
              'the entitlement is being read out of the flat app_meta map '
              'again — every account on this device now shares it',
        );
        expect(const PremiumService().currentTier, PremiumTier.free);
        expect(const PremiumService().isEntitlementVerified, isFalse);
      },
    );

    test('an entitlement written before this change is adopted once, by the '
        'scope that is active when the app upgrades', () async {
      // Existing installs have the entitlement at the TOP level of app_meta.
      // Dropping it would log every current subscriber out of what they paid
      // for, so it is adopted — but exactly once, into one scope, rather than
      // read as a fallback by everyone (the fallback IS the leak).
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'isPremium': true,
        'subscriptionTier': 'plus',
        'premiumTransactionId': 'legacy-txn',
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 30))
            .toIso8601String(),
        'premiumVerified': true,
      });

      ScopeService.setCurrentUserId(userA);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      expect(
        const PremiumService().isPremium,
        isTrue,
        reason: 'the upgrading subscriber lost the premium they paid for',
      );
      expect(const PremiumService().currentTier, PremiumTier.plus);

      ScopeService.setCurrentUserId(userB);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();
      expect(
        const PremiumService().isPremium,
        isFalse,
        reason:
            'adoption ran a second time and handed the legacy '
            'entitlement to another account as well',
      );
    });
    test(
      'adoption leaves no legacy entitlement behind in the flat map',
      () async {
        // Adoption has two independent guards — the one-shot flag and removing
        // the legacy keys — and each alone is enough for the happy path, so
        // neither was pinned until this test and the next one separated them.
        // A stale `isPremium: true` sitting in the device-wide map is exactly
        // the artefact the next reader reintroduces a fallback read for.
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'isPremium': true,
          'subscriptionTier': 'pro',
          'premiumVerified': true,
          'premiumExpiresAt': DateTime.now()
              .add(const Duration(days: 30))
              .toIso8601String(),
        });

        ScopeService.setCurrentUserId(userA);
        await PremiumService.adoptLegacyEntitlementForCurrentScope();

        final meta = HiveService.readAppMeta() ?? {};
        for (final key in const [
          'isPremium',
          'subscriptionTier',
          'subscriptionProductId',
          'premiumTransactionId',
          'premiumExpiresAt',
          'premiumVerified',
        ]) {
          expect(
            meta.containsKey(key),
            isFalse,
            reason:
                'adoption copied "$key" instead of moving it — the '
                'device-wide entitlement is still sitting in app_meta',
          );
        }
        expect(
          const PremiumService().isPremium,
          isTrue,
          reason: 'positive control: the adopter still holds the entitlement',
        );
      },
    );

    test('a concurrent deviceId write does not revert the entitlement', () async {
      // R2 round-2, the FOURTH stale-read of this task and the only one that
      // is live-reachable: device_id_service reads app_meta, awaits a keychain
      // round-trip, then writes back {...meta}. Anything stored during that
      // suspension is reverted — and since bac80fe the entitlement lives in
      // app_meta['scopes'], so "anything" now includes EVERY account's
      // entitlement.
      //
      // Reached on first launch after install (empty keychain), which is the
      // same launch BootScreen runs adoption on: SyncService.startBackground
      // calls getOrCreateDeviceId inside the unawaited Supabase-init future in
      // main(), concurrently with the bootstrap.
      ScopeService.setCurrentUserId(userA);

      // The entitlement is stored INSIDE the suspension, deterministically.
      // Racing it by hand does not reproduce: the interleaving depends on how
      // the secure-storage plugin fails in a test process.
      DeviceIdService.debugResetCacheForTesting();
      DeviceIdService.debugBeforeHivePersist = () async {
        await const PremiumService().activatePremium(
          transactionId: 'tx-race',
          expiresAt: DateTime.now().add(const Duration(days: 300)),
          verified: true,
        );
      };
      addTearDown(() => DeviceIdService.debugBeforeHivePersist = null);

      await DeviceIdService.getOrCreateDeviceId();

      expect(
        const PremiumService().isPremium,
        isTrue,
        reason:
            'a deviceId write reverted the entitlement stored while it '
            'was waiting on the keychain — on first launch that is every '
            'account on the device losing what they paid for',
      );
      expect(
        HiveService.readAppMeta()?['deviceId'],
        isNotNull,
        reason: 'positive control: the deviceId itself must still persist',
      );
    });

    test('a guest-scope adoption is provisional and the real account claims '
        'it', () async {
      // R2 review: SupabaseService.initialize() is unawaited in main(), so the
      // scope can still be 'guest' when adoption runs even for a signed-in
      // subscriber. Treating that as final would strand a paying user on a
      // scope they never use again — and the one-shot flag would block any
      // recovery, permanently.
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'isPremium': true,
        'subscriptionTier': 'pro',
        'premiumVerified': true,
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 300))
            .toIso8601String(),
      });

      ScopeService.setCurrentUserId(null); // session not restored yet
      await PremiumService.adoptLegacyEntitlementForCurrentScope();
      expect(
        const PremiumService().isPremium,
        isTrue,
        reason:
            'guest must still hold it — a purchase made signed out is '
            'genuinely device-local',
      );

      ScopeService.setSessionRestoredOnly(true);
      ScopeService.setCurrentUserId(userA); // session arrives a moment later
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      expect(
        const PremiumService().isPremium,
        isTrue,
        reason:
            'the subscriber signed in and their 300 remaining days were '
            'left behind on the guest scope, unreachable forever',
      );
      expect(const PremiumService().currentTier, PremiumTier.pro);

      // Claimed, not copied: guest must not keep a second live entitlement.
      ScopeService.setCurrentUserId(null);
      expect(
        const PremiumService().isPremium,
        isFalse,
        reason:
            'the entitlement was duplicated onto two scopes instead of '
            'moved',
      );
    });

    test('only initialSession counts as a restore', () {
      // Derived from AuthChangeEvent.values, not a hand-copied list. The first
      // version enumerated six members by hand out of eight, so `userDeleted`
      // was in neither the test nor a case arm and a new library event would
      // have been caught by neither guard — the same duplication drift
      // scopedBoxNamesForTesting exists in this codebase to prevent.
      for (final e in AuthChangeEvent.values) {
        expect(
          ScopeService.isRestoreEvent(e),
          e == AuthChangeEvent.initialSession,
          reason:
              '$e is classified wrongly; if it counts as a restore, an '
              'account arriving through it can claim the legacy entitlement',
        );
      }
      expect(AuthChangeEvent.values, isNotEmpty);
    });

    test('the real auth stream mapping drives that classification', () {
      // The chain event → isRestoreEvent → flag, exercised through the actual
      // production function with Supabase's own type, rather than asserted by
      // grepping the source for an identifier that could be sitting in a
      // comment. classifyAndMap is what the stream's .map() calls.
      final svc = SupabaseAuthService();

      svc.classifyAndMap(const AuthState(AuthChangeEvent.initialSession, null));
      expect(
        ScopeService.isRestoredSession,
        isTrue,
        reason:
            'a restored session is not being recognised as one, so the '
            'subscriber whose session restores late cannot recover',
      );

      svc.classifyAndMap(const AuthState(AuthChangeEvent.signedIn, null));
      expect(
        ScopeService.isRestoredSession,
        isFalse,
        reason:
            'a sign-in is being treated as a restore — on a shared '
            'device that hands the payer\'s tier to whoever signs in',
      );

      // Order matters: the flag must reflect THIS event, not stay latched from
      // an earlier one.
      svc.classifyAndMap(const AuthState(AuthChangeEvent.initialSession, null));
      expect(ScopeService.isRestoredSession, isTrue);
      svc.classifyAndMap(
        const AuthState(AuthChangeEvent.passwordRecovery, null),
      );
      expect(
        ScopeService.isRestoredSession,
        isFalse,
        reason:
            'the flag latched — password recovery inherited the previous '
            'event\'s answer',
      );
    });

    test(
      'a stranger signing in during the SAME session cannot claim either',
      () async {
        // The reviewer's R3-a attack, which failed against the session-only
        // narrowing. "Same run" is not "same person": if the payer's session
        // never restores and somebody else signs in, they were still handed the
        // tier. The claim now additionally requires that no one AUTHENTICATED —
        // a restored session never calls signInWithPassword/signUp.
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'isPremium': true,
          'subscriptionTier': 'pro',
          'premiumVerified': true,
          'premiumExpiresAt': DateTime.now()
              .add(const Duration(days: 300))
              .toIso8601String(),
        });

        ScopeService.setCurrentUserId(null);
        await PremiumService.adoptLegacyEntitlementForCurrentScope();

        // Same app run — but this account arrived by AUTHENTICATING, not by a
        // session restore. Anything that is not AuthChangeEvent.initialSession
        // leaves this false.
        ScopeService.setSessionRestoredOnly(false);
        ScopeService.setCurrentUserId(userB);
        await PremiumService.adoptLegacyEntitlementForCurrentScope();

        expect(
          const PremiumService().isPremium,
          isFalse,
          reason:
              'a non-paying account signed in and took the payer\'s tier '
              'within the same session',
        );
      },
    );

    test(
      'a session that merely RESTORES still claims (positive control)',
      () async {
        // The whole reason the claim exists. If this ever goes red the guard has
        // stopped distinguishing and started just refusing.
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'isPremium': true,
          'subscriptionTier': 'pro',
          'premiumVerified': true,
          'premiumExpiresAt': DateTime.now()
              .add(const Duration(days: 300))
              .toIso8601String(),
        });

        ScopeService.setCurrentUserId(null);
        await PremiumService.adoptLegacyEntitlementForCurrentScope();

        // AuthChangeEvent.initialSession: Supabase finished restoring the
        // session that was already there.
        ScopeService.setSessionRestoredOnly(true);
        ScopeService.setCurrentUserId(userA);
        await PremiumService.adoptLegacyEntitlementForCurrentScope();

        expect(
          const PremiumService().isPremium,
          isTrue,
          reason:
              'the subscriber whose session restored late lost their own '
              'entitlement — this guard is now refusing rather than choosing',
        );
        expect(const PremiumService().currentTier, PremiumTier.pro);
      },
    );

    test('a housemate signing in on a later launch cannot claim the payer\'s '
        'tier', () async {
      // R2 round-2: provisional claiming narrowed original finding 2 to one
      // shot rather than eliminating it. On a shared device the FIRST real
      // account to sign in took the guest-held tier — so a non-paying
      // housemate could end up with Pro while the payer got nothing.
      //
      // The race the provisional rule exists for is milliseconds wide:
      // SupabaseService.initialize() is unawaited in main(), so a session can
      // restore just after BootScreen runs adoption. That is the SAME app
      // session. A claim on a later launch is not that race — it is a
      // different person picking up a phone.
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'isPremium': true,
        'subscriptionTier': 'pro',
        'premiumVerified': true,
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 300))
            .toIso8601String(),
      });

      ScopeService.setCurrentUserId(null);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      // The app restarts: whatever was provisional about this session is over.
      PremiumService.debugEndAdoptionSessionForTesting();

      // Presented as a RESTORE on purpose, so the session boundary is the only
      // thing refusing this claim — otherwise the test would pass for the
      // wrong reason once the restore check exists.
      ScopeService.setSessionRestoredOnly(true);
      ScopeService.setCurrentUserId(userB); // the housemate
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      expect(
        const PremiumService().isPremium,
        isFalse,
        reason:
            'a different account on a later launch walked off with the '
            'entitlement someone else paid for',
      );
    });

    test(
      'the claim never overwrites an entitlement the account already holds',
      () async {
        // R2 round-2 flagged this as latent — the claim was an unconditional
        // whole-map replace, so a current subscriber could be overwritten by a
        // stale guest record. No reachable production sequence was found, which
        // is exactly the moment to guard it rather than argue about it.
        ScopeService.setCurrentUserId(null);
        await HiveService.writeEntitlement({
          'isPremium': true,
          'subscriptionTier': 'plus',
          'premiumExpiresAt': DateTime.now()
              .subtract(const Duration(days: 400))
              .toIso8601String(),
        });
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'entitlementScopeAdopted': true,
          'entitlementAdoptedBy': 'guest',
        });

        ScopeService.setCurrentUserId(userA);
        await const PremiumService().activatePremium(
          transactionId: 'tx-live',
          expiresAt: DateTime.now().add(const Duration(days: 340)),
          verified: true,
        );
        await HiveService.writeEntitlement({
          ...?HiveService.readEntitlement(),
          'subscriptionTier': 'pro',
        });

        await PremiumService.adoptLegacyEntitlementForCurrentScope();

        expect(
          const PremiumService().isPremium,
          isTrue,
          reason:
              'a live Pro subscriber was overwritten by an expired guest '
              'record the claim replaced their entitlement with',
        );
        expect(const PremiumService().currentTier, PremiumTier.pro);
      },
    );

    test('a real account\'s adoption is final — a later account claims '
        'nothing', () async {
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'isPremium': true,
        'subscriptionTier': 'pro',
        'premiumVerified': true,
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 300))
            .toIso8601String(),
      });

      ScopeService.setCurrentUserId(userA);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();
      ScopeService.setCurrentUserId(userB);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      expect(
        const PremiumService().isPremium,
        isFalse,
        reason:
            'provisional-claim logic let a second real account take the '
            'first one\'s entitlement — the leak, reintroduced through the '
            'migration path',
      );
    });

    test('the adoption marker survives an account wipe', () async {
      // R2 review: the marker is a top-level app_meta key and the wipe keeps an
      // allowlist, so it was being dropped. That re-arms exactly the threat the
      // one-shot exists to stop — a restore from an old backup re-introduces
      // the legacy keys and the next account to sign in adopts them.
      ScopeService.setCurrentUserId(userA);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();
      await HiveService.clearAllUserData();

      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'isPremium': true,
        'subscriptionTier': 'pro',
        'premiumVerified': true,
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 30))
            .toIso8601String(),
      });

      ScopeService.setCurrentUserId(userB);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      expect(
        const PremiumService().isPremium,
        isFalse,
        reason:
            'the wipe reset the one-shot marker, so a restored legacy '
            'record was adopted by the next account to sign in',
      );
    });

    test('legacy keys written again after adoption are never adopted a second '
        'time', () async {
      // Pins the one-shot flag on its own. Removal cannot cover this: the keys
      // are back. A restore-from-backup that re-injects an old flat app_meta,
      // or a resurrected write path, is how they return — and the account that
      // happens to sign in next must not inherit them.
      ScopeService.setCurrentUserId(userA);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'isPremium': true,
        'subscriptionTier': 'pro',
        'premiumVerified': true,
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 30))
            .toIso8601String(),
      });

      ScopeService.setCurrentUserId(userB);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      expect(
        const PremiumService().isPremium,
        isFalse,
        reason:
            'adoption ran twice — a reappearing legacy record was handed '
            'to the next account to sign in',
      );
    });
  });

  test(
    'guest data written before sign-in stays out of the account scope',
    () async {
      ScopeService.setCurrentUserId(null); // guest
      await seedEveryScopedBox('GUEST');

      ScopeService.setCurrentUserId(userA);

      expect(
        boxesLeaking('GUEST'),
        isEmpty,
        reason: 'pre-login guest rows appeared inside a signed-in account',
      );
    },
  );

  test('signing out does not expose the account\'s rows to guest', () async {
    ScopeService.setCurrentUserId(userA);
    await seedEveryScopedBox('A');

    ScopeService.setCurrentUserId(null); // sign out

    expect(
      boxesLeaking('A'),
      isEmpty,
      reason: 'after sign-out the device still shows the account\'s rows',
    );
  });

  test('the public accessors filter by scope, not just the key format', () async {
    // The tests above write and read through the '<scope>::' prefix directly,
    // so on their own they mostly restate the key format. The realistic bug is
    // an ACCESSOR that forgets to filter — _scopedValues losing its where(),
    // or a new read method querying box.values. That returns every account's
    // rows through the ordinary API, and the raw-key tests cannot see it.
    // This one goes through the public surface in both directions.
    ScopeService.setCurrentUserId(userA);
    await HiveService.writeTracker('t-a', {'id': 't-a', 'title': 'A uykusu'});
    await HiveService.writeTrackerEntry('e-a', {
      'id': 'e-a',
      'trackerId': 't-a',
      'valueNum': 7.0,
    });
    await HiveService.writeTrackerPlan('p-a', {
      'id': 'p-a',
      'trackerId': 't-a',
    });
    await HiveService.writeLifestyleActivity('l-a', {
      'id': 'l-a',
      'name': 'A yürüyüşü',
    });
    await HiveService.addSupplement({
      'name': 'A-vitamini',
      'currentServings': 5,
    });
    await HiveService.writeTombstone(
      id: 'tomb-a',
      entityType: 'tracker_entry',
      deviceId: 'dev-a',
    );
    await HiveService.writeAiContextSummary('ai-a', {'summary': 'A özeti'});
    await HiveService.writeWeeklyInsight({
      'startDate': '2026-08-17',
      'text': 'A haftalık',
    });
    // Anchored to LOCAL noon, not UTC. readDailyLogs builds its window with
    // DateTime(y,m,d) — local time — so a UTC fixture falls outside the day in
    // timezones 11-14 hours off, and this suite went red on a CI runner set to
    // Pacific/Kiritimati or Pacific/Midway. A security gate that reddens for
    // environmental reasons is one people learn to ignore.
    await HiveService.addDailyLog({
      'id': 'log-a',
      'timestamp': DateTime(2026, 8, 19, 12).toIso8601String(),
      'note': 'A günlüğü',
    });

    ScopeService.setCurrentUserId(userB);

    expect(
      HiveService.readTrackers(),
      isEmpty,
      reason: 'readTrackers() returned another account\'s trackers',
    );
    expect(
      HiveService.readTrackerEntries(),
      isEmpty,
      reason: 'readTrackerEntries() returned another account\'s entries',
    );
    expect(
      HiveService.readTrackerPlans(),
      isEmpty,
      reason: 'readTrackerPlans() returned another account\'s plans',
    );
    expect(
      HiveService.readLifestyleActivities(),
      isEmpty,
      reason: 'readLifestyleActivities() leaked across accounts',
    );
    expect(
      HiveService.readSupplementInventory(),
      isEmpty,
      reason: 'readSupplementInventory() leaked health data across accounts',
    );
    expect(
      HiveService.readTombstones(),
      isEmpty,
      reason: 'readTombstones() leaked another account\'s deletion records',
    );
    expect(
      HiveService.readAiContextSummaries(),
      isEmpty,
      reason:
          'readAiContextSummaries() leaked another account\'s AI '
          'summaries — these are derived from their health and finance rows',
    );
    expect(
      HiveService.readWeeklyInsights(),
      isEmpty,
      reason: 'readWeeklyInsights() leaked another account\'s insights',
    );
    expect(
      HiveService.readDailyLogs(DateTime(2026, 8, 19)),
      isEmpty,
      reason: 'readDailyLogs() leaked another account\'s daily entries',
    );

    // Positive control: A still sees its own rows through the same accessors,
    // so the emptiness above is scoping and not a failed write.
    ScopeService.setCurrentUserId(userA);
    expect(HiveService.readTrackers().map((t) => t['id']), contains('t-a'));
    expect(
      HiveService.readTrackerEntries().map((e) => e['id']),
      contains('e-a'),
    );
    expect(HiveService.readTrackerPlans().map((e) => e['id']), contains('p-a'));
    expect(
      HiveService.readLifestyleActivities().map((e) => e['id']),
      contains('l-a'),
    );
    expect(
      HiveService.readSupplementInventory().map((e) => e['name']),
      contains('A-vitamini'),
    );
    expect(
      HiveService.readTombstones().map((e) => e['id']),
      contains('tomb-a'),
    );
    expect(HiveService.readAiContextSummaries(), isNotEmpty);
    expect(HiveService.readWeeklyInsights(), isNotEmpty);
    expect(HiveService.readDailyLogs(DateTime(2026, 8, 19)), isNotEmpty);
  });

  test(
    'writes made under one account do not overwrite the other\'s row',
    () async {
      // Same id, two accounts. If the key were not scoped, the second write
      // would silently replace the first account's record.
      ScopeService.setCurrentUserId(userA);
      await HiveService.writeTracker('shared-id', {
        'id': 'shared-id',
        'title': 'A',
      });
      ScopeService.setCurrentUserId(userB);
      await HiveService.writeTracker('shared-id', {
        'id': 'shared-id',
        'title': 'B',
      });

      ScopeService.setCurrentUserId(userA);
      expect(
        HiveService.readTrackers().single['title'],
        'A',
        reason: 'user B\'s write overwrote user A\'s record of the same id',
      );
      ScopeService.setCurrentUserId(userB);
      expect(HiveService.readTrackers().single['title'], 'B');
    },
  );

  test('an id containing "::" cannot reach another scope', () async {
    // The separator is not escaped, so a record id that itself contains '::'
    // is the obvious way to try to forge a key into someone else's scope.
    ScopeService.setCurrentUserId(userA);
    await Hive.box<Map>(
      'lifeos_categories',
    ).put('$userA::$userB::forged', {'owner': 'A-forged'});

    ScopeService.setCurrentUserId(userB);

    final box = Hive.box<Map>('lifeos_categories');
    final visibleToB = box.keys
        .where((k) => k.toString().startsWith('$userB::'))
        .map((k) => box.get(k)?['owner'])
        .toList();
    expect(
      visibleToB,
      isNot(contains('A-forged')),
      reason: 'a crafted id let one account plant a row inside another',
    );
  });

  test('every scoped box is read through an accessor in THIS test', () async {
    // LIFE-246: another account's health log exists; the accessor must not
    // return it for an empty scope (positive control: its owner sees it).
    ScopeService.setCurrentUserId('user-health-1');
    await HiveService.writeHealthEntry('2026-08-19', {
      'dateKey': '2026-08-19',
      'sleepHours': 7,
    });
    expect(HiveService.readRecentHealthEntries(36500), hasLength(1));
    // The map holds the READS, not labels. An earlier version mapped box names
    // to accessor names as strings, and deleting the four leak assertions left
    // it green — it could catch a new box with no entry, but never notice that
    // a listed accessor had stopped being asserted. Here the entry IS the
    // assertion: an accessor that is not called cannot be listed, and a box
    // with no entry fails the check below.
    final readers = <String, List<Map<String, dynamic>> Function()>{
      'lifeos_categories': HiveService.readTrackers,
      'lifeos_category_entries': HiveService.readTrackerEntries,
      'lifeos_category_plans': HiveService.readTrackerPlans,
      'lifeos_lifestyle': HiveService.readLifestyleActivities,
      'health_inventory': HiveService.readSupplementInventory,
      'lifeos_tombstones': HiveService.readTombstones,
      'ai_summary_cache': HiveService.readAiContextSummaries,
      'weekly_insights': HiveService.readWeeklyInsights,
      'daily_log_entries': () =>
          HiveService.readDailyLogs(DateTime(2026, 8, 19)),
      'health_daily_entries': () => HiveService.readRecentHealthEntries(36500),
      'user_identity': () {
        final id = HiveService.readUserIdentity();
        return id == null ? const [] : [id];
      },
    };

    final uncovered = HiveService.scopedBoxNamesForTesting
        .where((b) => !readers.containsKey(b))
        .toList();
    expect(
      uncovered,
      isEmpty,
      reason:
          'scoped box(es) $uncovered are read by no accessor here; a '
          'missing scope filter in their read path would leak silently',
    );

    // Executed, so every entry is a live call rather than a claim: under a
    // scope with nothing written, each accessor must return nothing.
    ScopeService.setCurrentUserId('user-empty-9999');
    for (final entry in readers.entries) {
      expect(
        entry.value(),
        isEmpty,
        reason: '${entry.key} returned rows for a scope that never wrote any',
      );
    }
  });
}
