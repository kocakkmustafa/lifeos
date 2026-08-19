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
// one the server confirmed. Whether an unconfirmed grant should eventually
// expire is a policy question with money attached, and belongs to the founder.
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
    test('replaying the same transaction does not extend the expiry',
        () async {
      final expiry = DateTime.now().add(const Duration(days: 31));
      await premium.activatePremium(
        transactionId: 'tx-dup',
        expiresAt: expiry,
        verified: true,
      );
      final first = HiveService.readAppMeta()?['premiumExpiresAt'] as String?;

      // A duplicate webhook delivery, which stores retry freely.
      await premium.activatePremium(
        transactionId: 'tx-dup',
        expiresAt: expiry.add(const Duration(days: 31)),
        verified: true,
      );
      final second = HiveService.readAppMeta()?['premiumExpiresAt'] as String?;

      expect(second, first,
          reason: 'a redelivered webhook for the SAME transaction extended the '
              'subscription — stores retry deliveries, so this is free '
              'premium for anyone who triggers a retry');
    });

    test('a genuinely new transaction DOES move the expiry (positive control)',
        () async {
      final expiry = DateTime.now().add(const Duration(days: 31));
      await premium.activatePremium(
        transactionId: 'tx-a',
        expiresAt: expiry,
        verified: true,
      );
      final first = HiveService.readAppMeta()?['premiumExpiresAt'] as String?;

      await premium.activatePremium(
        transactionId: 'tx-b-renewal',
        expiresAt: expiry.add(const Duration(days: 31)),
        verified: true,
      );
      final second = HiveService.readAppMeta()?['premiumExpiresAt'] as String?;

      expect(second, isNot(first),
          reason: 'without this, the idempotency test above would pass on a '
              'build that never updates the expiry at all');
    });
  });
}
