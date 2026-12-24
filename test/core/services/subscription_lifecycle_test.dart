// LIFEOS-P0-05 — entitlement lifecycle (roadmap §9, first checklist item).
//
// The roadmap's invariant for this task: "entitlement YALNIZ server-verified
// event ile değişsin" — an entitlement may only change on a server-verified
// event. Measured before writing this, that is violated today.
//
// subscription_service.dart grants on the platform SDK's word alone. Both the
// interactive purchase listener and the out-of-band _onPurchaseUpdate handler
// react to PurchaseStatus.purchased/restored by calling
// PremiumService.activatePremium() immediately, and the expiry is GUESSED
// client-side as DateTime.now() + a duration derived from the product id. The
// file's own comment already concedes the intent — "the source of truth for
// the actual expiration date is the receipt verified server-side" — so the
// design expects verification that the code never waits for.
//
// WHAT THIS FILE DOES NOT DO, and why:
// it does not assert that the optimistic grant is REMOVED. A user who has just
// paid must not be told they are not premium while a webhook makes its way
// across the network, and this project has a known webhook backfill gap
// (2026-08-05 → 08-16), so revoking on "no server row yet" would take access
// from people who paid. What it asserts instead is that the two states are
// DISTINGUISHABLE: a local optimistic grant must not be indistinguishable from
// one the server confirmed.
//
// DECISION 2026-08-20, after the independent review found the flag had
// zero production consumers: the flag drives a REPAIR PROMPT, never a
// revocation. Downgrading was considered and rejected on measurement — every
// premium gate in this app is client-side (kPremiumGatingEnabled is a const
// bool), so anyone able to patch activatePremium can patch isPremium too and
// revocation buys close to nothing against a real attacker. What it would
// reliably do is take access from people who paid. The population the flag
// actually identifies is the one v_unattributed_purchases counts server-side:
// buyers whose purchase carried no store account token, who are silently
// broken today and lose everything on reinstall. They get a prompt and a
// self-heal attempt instead.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 17 + 3) % 256);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_p0_05_');
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
    ScopeService.setCurrentUserId('user-iap-1');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  const premium = PremiumService();

  group('a grant records whether the server verified it', () {
    test('an optimistic client-side grant is marked UNVERIFIED', () async {
      // This is what the purchase stream does today: the platform SDK said
      // "purchased", nothing has confirmed the receipt.
      await premium.activatePremium(
        transactionId: 'tx-local-1',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );

      expect(
        premium.isPremium,
        isTrue,
        reason:
            'the paying user keeps immediate access — that is the whole '
            'reason the optimistic grant exists',
      );
      expect(
        premium.isEntitlementVerified,
        isFalse,
        reason:
            'an entitlement nothing has verified must not be '
            'indistinguishable from one the server confirmed',
      );
    });

    test(
      'a server-confirmed grant is marked VERIFIED (positive control)',
      () async {
        // Without this the test above passes on a build where nothing is ever
        // verified — "always false" would satisfy it.
        await premium.activatePremium(
          transactionId: 'tx-server-1',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: true,
        );

        expect(premium.isPremium, isTrue);
        expect(premium.isEntitlementVerified, isTrue);
      },
    );

    test('server confirmation upgrades an existing optimistic grant', () async {
      await premium.activatePremium(
        transactionId: 'tx-1',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
      expect(premium.isEntitlementVerified, isFalse);

      await premium.activatePremium(
        transactionId: 'tx-1',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: true,
      );

      expect(
        premium.isEntitlementVerified,
        isTrue,
        reason: 'the webhook arriving must promote the local state',
      );
    });

    test('an optimistic grant cannot DOWNGRADE a verified one', () async {
      // Order matters on a device that re-emits a restored purchase after the
      // webhook already confirmed it. Losing the verified flag there would
      // make the state oscillate.
      await premium.activatePremium(
        transactionId: 'tx-1',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: true,
      );

      await premium.activatePremium(
        transactionId: 'tx-1',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );

      expect(
        premium.isEntitlementVerified,
        isTrue,
        reason:
            'a replayed local event must not un-verify a confirmed '
            'entitlement',
      );
    });
  });

  group('deactivation', () {
    test(
      'a re-grant after deactivation does not inherit the old verification',
      () async {
        // Asserting isEntitlementVerified directly here would prove nothing: the
        // getter short-circuits on `if (!isPremium) return false`, so it reads
        // false once deactivated whether or not the stored flag was cleared.
        // Removing the clear from deactivatePremium left this file fully green
        // in its first version.
        //
        // The reachable consequence is inheritance. activatePremium ratchets
        // verification up when the transaction id matches, so a stale flag plus
        // a replayed purchase for the SAME transaction produces an entitlement
        // marked verified that nothing ever verified.
        await premium.activatePremium(
          transactionId: 'tx-1',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: true,
        );
        await premium.deactivatePremium();
        expect(premium.isPremium, isFalse);

        // The device re-emits the same restored purchase — no server involved.
        await premium.activatePremium(
          transactionId: 'tx-1',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );

        expect(premium.isPremium, isTrue);
        expect(
          premium.isEntitlementVerified,
          isFalse,
          reason:
              'a cancelled entitlement left its verified flag behind and '
              'an unverified re-grant inherited it',
        );
      },
    );
  });

  group('idempotency', () {
    test('a SERVER refresh always takes the server expiry, even for the same '
        'transaction', () async {
      // The regression this exists to prevent. reconcileFromServer passes the
      // transaction id ALREADY in app_meta, so the replay guard saw
      // sameTransaction on every single reconcile and kept the stored expiry —
      // discarding the authoritative expires_at the webhook had just written.
      // A subscriber whose renewal the server confirmed stayed locked out.
      //
      // The guard belongs to the CLIENT path, where the expiry is computed as
      // DateTime.now() + duration and a replayed purchase event really would
      // extend the subscription. A server expiry is not computed by us; it is
      // reported, and a redelivered webhook reports the SAME value, so taking
      // it is idempotent by construction.
      final original = DateTime.now().add(const Duration(days: 31));
      await premium.activatePremium(
        transactionId: 'tx-renewing',
        expiresAt: original,
        verified: true,
      );

      // The subscription renews; the webhook writes a later expires_at and
      // reconcileFromServer replays the SAME cached transaction id.
      final renewed = original.add(const Duration(days: 31));
      await premium.activatePremium(
        transactionId: 'tx-renewing',
        expiresAt: renewed,
        verified: true,
      );

      final stored = DateTime.parse(
        HiveService.readEntitlement()!['premiumExpiresAt'] as String,
      );
      expect(
        stored.difference(renewed).inSeconds.abs(),
        lessThan(2),
        reason:
            'the server said the subscription now runs to $renewed and '
            'the stored expiry stayed at $original — a paying subscriber '
            'whose renewal was confirmed is locked out',
      );
      expect(premium.isPremium, isTrue);
    });

    test(
      'replaying the same CLIENT purchase does not extend the expiry',
      () async {
        // The client path computes the expiry itself as DateTime.now() +
        // duration, so a re-emitted purchase event for the same transaction
        // would walk the expiry forward every time the stream fired.
        final expiry = DateTime.now().add(const Duration(days: 31));
        await premium.activatePremium(
          transactionId: 'tx-dup',
          expiresAt: expiry,
          verified: false,
        );
        final first =
            HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

        await premium.activatePremium(
          transactionId: 'tx-dup',
          expiresAt: expiry.add(const Duration(days: 31)),
          verified: false,
        );
        final second =
            HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

        expect(
          second,
          first,
          reason:
              'a re-emitted local purchase for the SAME transaction '
              'extended the subscription — free premium for anyone who can '
              'make the purchase stream fire twice',
        );
      },
    );

    test(
      'a genuinely new transaction DOES move the expiry (positive control)',
      () async {
        final expiry = DateTime.now().add(const Duration(days: 31));
        await premium.activatePremium(
          transactionId: 'tx-a',
          expiresAt: expiry,
          verified: false,
        );
        final first =
            HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

        await premium.activatePremium(
          transactionId: 'tx-b-renewal',
          expiresAt: expiry.add(const Duration(days: 31)),
          verified: false,
        );
        final second =
            HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

        expect(
          second,
          isNot(first),
          reason:
              'without this, the idempotency test above would pass on a '
              'build that never updates the expiry at all',
        );
      },
    );
  });

  // LIFEOS-P0-05, the review's finding (a): before this, isEntitlementVerified
  // had ZERO production consumers. Verified and unverified entitlements were
  // measured to grant byte-identical access (5/9 features each), so the field
  // asserted an invariant the app did not keep — the worst of the three
  // possible states, because it reads as kept.
  group(
    'an unconfirmed grant asks to be repaired, and never revokes access',
    () {
      test('an unverified grant starts a repair clock', () async {
        await premium.activatePremium(
          transactionId: 'tx-pending',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );
        expect(
          premium.unverifiedSince,
          isNotNull,
          reason:
              'nothing records WHEN the grant went unconfirmed, so no '
              'consumer can ever tell a webhook in flight from one that is '
              'never coming',
        );
      });

      test('a grant the server confirmed has no repair clock', () async {
        await premium.activatePremium(
          transactionId: 'tx-ok',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: true,
        );
        expect(premium.unverifiedSince, isNull);
        expect(premium.needsEntitlementRepair, isFalse);
      });

      test('a webhook confirming the grant stops the clock', () async {
        await premium.activatePremium(
          transactionId: 'tx-heals',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );
        await premium.debugSetUnverifiedSince(
          DateTime.now().subtract(const Duration(days: 3)),
        );
        expect(premium.needsEntitlementRepair, isTrue);

        // What reconcileFromServer does on an authoritative row.
        await premium.activatePremium(
          transactionId: 'tx-heals',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: true,
        );

        expect(
          premium.needsEntitlementRepair,
          isFalse,
          reason:
              'the prompt keeps nagging a user whose subscription the '
              'server has since confirmed',
        );
        expect(premium.unverifiedSince, isNull);
      });

      test('the prompt waits out the grace window', () async {
        // A webhook normally lands in seconds. Prompting immediately would show
        // every honest buyer a scary message during the seconds after paying.
        await premium.activatePremium(
          transactionId: 'tx-fresh',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );
        expect(
          premium.needsEntitlementRepair,
          isFalse,
          reason: 'a grant seconds old is being called broken',
        );

        await premium.debugSetUnverifiedSince(
          DateTime.now()
              .subtract(PremiumService.entitlementRepairGrace)
              .subtract(const Duration(minutes: 1)),
        );
        expect(
          premium.needsEntitlementRepair,
          isTrue,
          reason:
              'a grant older than the grace window is still silent — the '
              'unattributed buyer is never told anything is wrong',
        );
      });

      test('the repair prompt NEVER costs the user access', () async {
        // The whole point of the decision. If this ever inverts, someone
        // has turned a support signal into a revocation.
        await premium.activatePremium(
          transactionId: 'tx-never-confirmed',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );
        await premium.debugSetUnverifiedSince(
          DateTime.now().subtract(const Duration(days: 3650)),
        );

        expect(premium.needsEntitlementRepair, isTrue);
        expect(
          premium.isPremium,
          isTrue,
          reason:
              'an unconfirmed grant was revoked — the decision was '
              'explicitly a prompt, not a downgrade',
        );
        expect(premium.currentTier, isNot(PremiumTier.free));
        // Named gates, not a tautology: these are what the paying user came for.
        expect(
          premium.hasAccess(PremiumFeature.crossDomainInsights),
          isTrue,
          reason:
              'a decade-unconfirmed grant lost a Plus feature — access '
              'must be decided by tier alone, never by verification',
        );
        expect(premium.hasAccess(PremiumFeature.unlimitedTrackers), isTrue);
      });

      test('a free user is never asked to repair anything', () async {
        expect(premium.isPremium, isFalse);
        expect(
          premium.needsEntitlementRepair,
          isFalse,
          reason:
              'someone who never bought anything is being shown a '
              '"we could not confirm your subscription" prompt',
        );
      });

      test('the repair clock is per-account, like the entitlement', () async {
        await premium.activatePremium(
          transactionId: 'tx-a',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );
        await premium.debugSetUnverifiedSince(
          DateTime.now().subtract(const Duration(days: 3)),
        );
        expect(premium.needsEntitlementRepair, isTrue);

        ScopeService.setCurrentUserId('user-iap-2');
        expect(
          premium.needsEntitlementRepair,
          isFalse,
          reason: 'the second account inherits the first one\'s repair state',
        );
      });

      test('a cancelled account does not bequeath its repair clock to the next '
          'purchase', () async {
        // Asserting unverifiedSince directly after deactivation would prove
        // nothing: the getter short-circuits on !isPremium and returns null
        // whether or not the stored timestamp was cleared, so the sabotage that
        // removes the clearing line survives it. (Same masking as L-164.)
        //
        // The reachable consequence is INHERITANCE. activatePremium keeps any
        // timestamp already stored, so a stale one from a months-old cancelled
        // subscription hands the next optimistic grant an already-expired grace
        // window — the buyer is told their brand-new purchase could not be
        // confirmed, seconds after paying.
        await premium.activatePremium(
          transactionId: 'tx-old',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );
        await premium.debugSetUnverifiedSince(
          DateTime.now().subtract(const Duration(days: 90)),
        );
        await premium.deactivatePremium();

        await premium.activatePremium(
          transactionId: 'tx-brand-new',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );

        expect(
          premium.needsEntitlementRepair,
          isFalse,
          reason:
              'a purchase made seconds ago is already being called '
              'unconfirmed — it inherited the cancelled subscription\'s clock',
        );
        final since = premium.unverifiedSince;
        expect(since, isNotNull);
        expect(
          DateTime.now().difference(since!).inMinutes,
          lessThan(5),
          reason: 'the new grant is carrying a 90-day-old timestamp',
        );
      });
    },
  );

  // ── R2 review 2026-08-21 ──────────────────────────────────────────────────
  group('legacy adoption survives the real boot order', () {
    test('adoption before Hive is open changes nothing and does NOT consume '
        'the one-shot flag', () async {
      // The reproduced P0: adoption was called from LifeOSApp.initState, but
      // HiveService.init() is owned by BootScreen, which is CONSTRUCTED in
      // LifeOSApp.build — strictly after initState. So it ran against unopened
      // boxes, threw into unawaited's error zone, and every existing
      // subscriber lost the premium they had paid for. Silent: no crash, no
      // log the user sees, no adoption.
      //
      // The call site is fixed, but the guard is what makes the next
      // miswiring survivable — and it must not mark adoption DONE, or the
      // correctly-placed call would find nothing left to do.
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'isPremium': true,
        'subscriptionTier': 'pro',
        'premiumVerified': true,
        'premiumExpiresAt': DateTime.now()
            .add(const Duration(days: 300))
            .toIso8601String(),
      });

      HiveService.debugResetInitializedForTesting();
      await expectLater(
        PremiumService.adoptLegacyEntitlementForCurrentScope(),
        completes,
        reason:
            'adoption threw when storage was not ready; in production '
            'that exception goes to unawaited and is never seen',
      );

      // The load-bearing half: it must not have consumed the one-shot flag,
      // or the correctly-timed call finds nothing left to adopt and the
      // subscriber's 300 remaining days are gone for good.
      await HiveService.initForTesting(
        tempDir.path,
        cipher: HiveAesCipher(testKey),
      );
      ScopeService.setCurrentUserId('user-iap-1');
      await PremiumService.adoptLegacyEntitlementForCurrentScope();

      expect(
        premium.isPremium,
        isTrue,
        reason:
            'a paying subscriber lost 300 days of premium because the '
            'first adoption attempt ran before storage was open',
      );
      expect(premium.currentTier, PremiumTier.pro);
    });

    test('the adoption call lives where storage is open, not in initState', () {
      // The behavioural test above pins the GUARD. This pins the CALL SITE,
      // which is the thing that actually broke: correct code wired to run at a
      // moment when it cannot work. Neither analyze nor the type checker can
      // see the difference, and no runtime error surfaces because the throw
      // goes to unawaited.
      final app = File('lib/app/app.dart').readAsStringSync();
      // LIFE-226: açılış adımları `BootPreparation.run`a taşındı (davranış
      // aynı); BootScreen onu çağırır. Sıra denetimi adımların bulunduğu
      // dosyada yapılır, çağrı bağı ayrıca sabitlenir.
      final boot = File(
        'lib/features/system/recovery/boot_preparation.dart',
      ).readAsStringSync();
      expect(
        File(
          'lib/features/system/recovery/boot_screen.dart',
        ).readAsStringSync().contains('BootPreparation.run('),
        isTrue,
        reason:
            'BootScreen açılış adımlarını BootPreparation üzerinden koşmalı',
      );

      expect(
        boot.contains('adoptLegacyEntitlementForCurrentScope'),
        isTrue,
        reason:
            'nothing adopts the legacy entitlement after HiveService '
            'init() — every existing subscriber loses their premium',
      );
      expect(
        RegExp(
          r'HiveService\.init\(\)[\s\S]*adoptLegacyEntitlementForCurrentScope',
        ).hasMatch(boot),
        isTrue,
        reason:
            'adoption is in boot_screen but BEFORE HiveService.init(), '
            'which is the same failure with a different address',
      );

      final initState = app.substring(
        app.indexOf('void initState()'),
        app.indexOf('_authSub ='),
      );
      expect(
        initState.contains('adoptLegacyEntitlementForCurrentScope'),
        isFalse,
        reason:
            'adoption is back in initState, where the Hive boxes it '
            'writes are not open yet (BootScreen is built afterwards)',
      );
    });
  });

  group('a cancelled subscription is entitled until it expires', () {
    test('cancelled with time remaining keeps premium', () {
      // Reproduced by the reviewer: inactiveStates contained 'cancelled', and
      // Google maps SUBSCRIPTION_CANCELED to it — the webhook's own comment
      // says "user cancelled; entitled until expiry". Turning off auto-renew
      // with three weeks paid for was downgrading the user on next resume.
      //
      // Reachable from the new repair button, which makes it this task's
      // problem: _repair() calls reconcileFromServer FIRST, so pressing
      // "restore my purchase" could revoke premium — and then
      // needsEntitlementRepair short-circuits on !isPremium, so the restore
      // that would have fixed it is skipped in the same tap.
      expect(
        PremiumService.decideFromServerRow(
          status: 'cancelled',
          tier: 'pro',
          expiresAt: DateTime.now().add(const Duration(days: 21)),
        ),
        ServerEntitlementDecision.activate,
        reason:
            'a subscriber who turned off auto-renew lost three weeks they '
            'had already paid for',
      );
    });

    test('cancelled and past its expiry does end', () {
      expect(
        PremiumService.decideFromServerRow(
          status: 'cancelled',
          tier: 'pro',
          expiresAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        ServerEntitlementDecision.deactivate,
        reason:
            'positive control: an expired cancellation must still end the '
            'entitlement, or nothing ever does',
      );
    });

    test('cancelled with no expiry date is left alone, not revoked', () {
      expect(
        PremiumService.decideFromServerRow(
          status: 'cancelled',
          tier: 'pro',
          expiresAt: null,
        ),
        ServerEntitlementDecision.leave,
        reason:
            'an inconclusive row must never cost someone access — the '
            'fail-safe rule the rest of reconcileFromServer already follows',
      );
    });

    test('terminal states still end the entitlement', () {
      for (final status in ['expired', 'revoked', 'refunded']) {
        expect(
          PremiumService.decideFromServerRow(
            status: status,
            tier: 'pro',
            expiresAt: DateTime.now().add(const Duration(days: 21)),
          ),
          ServerEntitlementDecision.deactivate,
          reason:
              '"$status" is terminal regardless of the date on the row — '
              'a refund with time left on the clock is still a refund',
        );
      }
    });

    test('active and grace grant access', () {
      for (final status in ['active', 'in_grace_period']) {
        expect(
          PremiumService.decideFromServerRow(
            status: status,
            tier: 'plus',
            expiresAt: DateTime.now().add(const Duration(days: 5)),
          ),
          ServerEntitlementDecision.activate,
          reason: '"$status" stopped granting access',
        );
      }
    });

    test('on_hold and paused do NOT grant access', () {
      // R2 round-2: these were in the active set, and extracting the table into
      // a tested function had locked in two wrong answers out of four. Play's
      // contract is the opposite of what the names suggest — account hold means
      // payment FAILED after the grace period ended, and a paused subscription
      // confers no access for the duration of the pause. Both resolve back to
      // 'active' with their own notification when they end, so treating them as
      // terminal costs nothing and stops giving away paid access.
      for (final status in ['on_hold', 'paused']) {
        expect(
          PremiumService.decideFromServerRow(
            status: status,
            tier: 'pro',
            expiresAt: DateTime.now().add(const Duration(days: 5)),
          ),
          ServerEntitlementDecision.deactivate,
          reason:
              '"$status" is still granting access — Play says the user '
              'does not have it',
        );
      }
    });

    test('a refunded lifetime purchase ends the entitlement', () {
      // The one-time handler mapped ONE_TIME_PRODUCT_CANCELED (its own comment:
      // "refund issued") to 'cancelled', and a lifetime row has expires_at
      // null by construction — so the cancelled branch read it as inconclusive
      // and left the entitlement alone. A refunded lifetime buyer kept Pro
      // forever. Fixed upstream by mapping the refund to 'refunded'; this pins
      // the decision side of it.
      expect(
        PremiumService.decideFromServerRow(
          status: 'refunded',
          tier: 'pro',
          expiresAt: null,
        ),
        ServerEntitlementDecision.deactivate,
      );
    });

    test('an unknown status is left alone', () {
      expect(
        PremiumService.decideFromServerRow(
          status: 'some_state_the_store_added_last_week',
          tier: 'pro',
          expiresAt: DateTime.now().add(const Duration(days: 5)),
        ),
        ServerEntitlementDecision.leave,
      );
    });
  });
}
