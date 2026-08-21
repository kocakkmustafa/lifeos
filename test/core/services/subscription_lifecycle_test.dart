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
// FOUNDER DECISION 2026-08-20, after the independent review found the flag had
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
    await HiveService.initForTesting(tempDir.path,
        cipher: HiveAesCipher(testKey));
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

      expect(premium.isPremium, isTrue,
          reason: 'the paying user keeps immediate access — that is the whole '
              'reason the optimistic grant exists');
      expect(premium.isEntitlementVerified, isFalse,
          reason: 'an entitlement nothing has verified must not be '
              'indistinguishable from one the server confirmed');
    });

    test('a server-confirmed grant is marked VERIFIED (positive control)',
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
    });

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

      expect(premium.isEntitlementVerified, isTrue,
          reason: 'the webhook arriving must promote the local state');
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

      expect(premium.isEntitlementVerified, isTrue,
          reason: 'a replayed local event must not un-verify a confirmed '
              'entitlement');
    });
  });

  group('deactivation', () {
    test('a re-grant after deactivation does not inherit the old verification',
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
      expect(premium.isEntitlementVerified, isFalse,
          reason: 'a cancelled entitlement left its verified flag behind and '
              'an unverified re-grant inherited it');
    });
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
          HiveService.readEntitlement()!['premiumExpiresAt'] as String);
      expect(stored.difference(renewed).inSeconds.abs(), lessThan(2),
          reason: 'the server said the subscription now runs to $renewed and '
              'the stored expiry stayed at $original — a paying subscriber '
              'whose renewal was confirmed is locked out');
      expect(premium.isPremium, isTrue);
    });

    test('replaying the same CLIENT purchase does not extend the expiry',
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
      final first = HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

      await premium.activatePremium(
        transactionId: 'tx-dup',
        expiresAt: expiry.add(const Duration(days: 31)),
        verified: false,
      );
      final second = HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

      expect(second, first,
          reason: 'a re-emitted local purchase for the SAME transaction '
              'extended the subscription — free premium for anyone who can '
              'make the purchase stream fire twice');
    });

    test('a genuinely new transaction DOES move the expiry (positive control)',
        () async {
      final expiry = DateTime.now().add(const Duration(days: 31));
      await premium.activatePremium(
        transactionId: 'tx-a',
        expiresAt: expiry,
        verified: false,
      );
      final first = HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

      await premium.activatePremium(
        transactionId: 'tx-b-renewal',
        expiresAt: expiry.add(const Duration(days: 31)),
        verified: false,
      );
      final second = HiveService.readEntitlement()?['premiumExpiresAt'] as String?;

      expect(second, isNot(first),
          reason: 'without this, the idempotency test above would pass on a '
              'build that never updates the expiry at all');
    });
  });

  // LIFEOS-P0-05, the review's finding (a): before this, isEntitlementVerified
  // had ZERO production consumers. Verified and unverified entitlements were
  // measured to grant byte-identical access (5/9 features each), so the field
  // asserted an invariant the app did not keep — the worst of the three
  // possible states, because it reads as kept.
  group('an unconfirmed grant asks to be repaired, and never revokes access',
      () {
    test('an unverified grant starts a repair clock', () async {
      await premium.activatePremium(
        transactionId: 'tx-pending',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
      expect(premium.unverifiedSince, isNotNull,
          reason: 'nothing records WHEN the grant went unconfirmed, so no '
              'consumer can ever tell a webhook in flight from one that is '
              'never coming');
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
          DateTime.now().subtract(const Duration(days: 3)));
      expect(premium.needsEntitlementRepair, isTrue);

      // What reconcileFromServer does on an authoritative row.
      await premium.activatePremium(
        transactionId: 'tx-heals',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: true,
      );

      expect(premium.needsEntitlementRepair, isFalse,
          reason: 'the prompt keeps nagging a user whose subscription the '
              'server has since confirmed');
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
      expect(premium.needsEntitlementRepair, isFalse,
          reason: 'a grant seconds old is being called broken');

      await premium.debugSetUnverifiedSince(DateTime.now()
          .subtract(PremiumService.entitlementRepairGrace)
          .subtract(const Duration(minutes: 1)));
      expect(premium.needsEntitlementRepair, isTrue,
          reason: 'a grant older than the grace window is still silent — the '
              'unattributed buyer is never told anything is wrong');
    });

    test('the repair prompt NEVER costs the user access', () async {
      // The whole point of the founder decision. If this ever inverts, someone
      // has turned a support signal into a revocation.
      await premium.activatePremium(
        transactionId: 'tx-never-confirmed',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
      await premium.debugSetUnverifiedSince(
          DateTime.now().subtract(const Duration(days: 3650)));

      expect(premium.needsEntitlementRepair, isTrue);
      expect(premium.isPremium, isTrue,
          reason: 'an unconfirmed grant was revoked — the founder decision was '
              'explicitly a prompt, not a downgrade');
      expect(premium.currentTier, isNot(PremiumTier.free));
      // Named gates, not a tautology: these are what the paying user came for.
      expect(premium.hasAccess(PremiumFeature.crossDomainInsights), isTrue,
          reason: 'a decade-unconfirmed grant lost a Plus feature — access '
              'must be decided by tier alone, never by verification');
      expect(premium.hasAccess(PremiumFeature.unlimitedTrackers), isTrue);
    });

    test('a free user is never asked to repair anything', () async {
      expect(premium.isPremium, isFalse);
      expect(premium.needsEntitlementRepair, isFalse,
          reason: 'someone who never bought anything is being shown a '
              '"we could not confirm your subscription" prompt');
    });

    test('the repair clock is per-account, like the entitlement', () async {
      await premium.activatePremium(
        transactionId: 'tx-a',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
      await premium.debugSetUnverifiedSince(
          DateTime.now().subtract(const Duration(days: 3)));
      expect(premium.needsEntitlementRepair, isTrue);

      ScopeService.setCurrentUserId('user-iap-2');
      expect(premium.needsEntitlementRepair, isFalse,
          reason: 'the second account inherits the first one\'s repair state');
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
          DateTime.now().subtract(const Duration(days: 90)));
      await premium.deactivatePremium();

      await premium.activatePremium(
        transactionId: 'tx-brand-new',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );

      expect(premium.needsEntitlementRepair, isFalse,
          reason: 'a purchase made seconds ago is already being called '
              'unconfirmed — it inherited the cancelled subscription\'s clock');
      final since = premium.unverifiedSince;
      expect(since, isNotNull);
      expect(DateTime.now().difference(since!).inMinutes, lessThan(5),
          reason: 'the new grant is carrying a 90-day-old timestamp');
    });
  });
}
