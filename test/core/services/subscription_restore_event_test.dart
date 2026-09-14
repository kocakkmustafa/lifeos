import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 17 + 3) % 256);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_restore_event_');
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
    ScopeService.setCurrentUserId('user-restore-event');
    SubscriptionService.debugStoreSupportedOverride = true;
  });

  tearDown(() async {
    SubscriptionService.debugStoreSupportedOverride = null;
    ScopeService.setCurrentUserId(null);
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  SubscriptionService restoringService(String id) {
    final updates = StreamController<List<PurchaseDetails>>.broadcast();
    final service = SubscriptionService.testStore(
      purchaseStream: updates.stream,
      isAvailable: () async => true,
      queryProductDetails: (_) async =>
          throw StateError('restore must not query'),
      buyNonConsumable: (_) async => throw StateError('restore must not buy'),
      restorePurchases: () async {
        updates.add([
          PurchaseDetails(
            purchaseID: 'restored-$id',
            productID: id,
            verificationData: PurchaseVerificationData(
              localVerificationData: '',
              serverVerificationData: '',
              source: 'test',
            ),
            transactionDate: '1',
            status: PurchaseStatus.restored,
          ),
        ]);
      },
    );
    addTearDown(() async {
      await service.dispose();
      await updates.close();
    });
    return service;
  }

  // Synthetic platform events exercise the actual restore stream and local
  // persistence; they do not prove StoreKit/Play receipt verification.
  test(
    'restored event cannot split entitlement fields or emit a foreign tier',
    () async {
      ScopeService.setCurrentUserId('user-b');
      await HiveService.writeEntitlement({
        'marker': 'B unchanged',
        'isPremium': false,
      });
      final other = HiveService.readEntitlement();
      ScopeService.setCurrentUserId('user-restore-event');
      final service = restoringService('lifeos.premium.yearly');
      final tiers = <SubscriptionTier>[];
      final tierSubscription = service.tierStream.listen(tiers.add);
      addTearDown(tierSubscription.cancel);
      var writes = 0;
      final storageSubscription = Hive.box<Map>('app_meta')
          .watch(key: 'meta')
          .listen((_) {
            writes++;
            if (writes == 1) ScopeService.setCurrentUserId('user-b');
          });
      addTearDown(storageSubscription.cancel);
      await service.debugApplyPurchaseUpdates([
        PurchaseDetails(
          purchaseID: 'fixture-restored-transaction',
          productID: 'lifeos.premium.yearly',
          verificationData: PurchaseVerificationData(
            localVerificationData: '',
            serverVerificationData: '',
            source: 'test',
          ),
          transactionDate: '1',
          status: PurchaseStatus.restored,
        ),
      ]);
      await Future<void>(() {});
      expect(writes, 1);
      expect(HiveService.readEntitlementForScope('user-b'), other);
      final original = HiveService.readEntitlementForScope(
        'user-restore-event',
      )!;
      expect(original['subscriptionTier'], 'pro');
      expect(original['subscriptionProductId'], 'lifeos.premium.yearly');
      expect(original['premiumVerified'], isFalse);
      expect(tiers, isEmpty);
    },
  );

  for (final id in {
    ...SubscriptionService.kLegacyRestoreProductIds,
    'lifeos.premium.monthly',
    'lifeos.premium.yearly',
  }) {
    test(
      'restored event persists the recognized entitlement for $id',
      () async {
        final service = restoringService(id);
        await service.initialize();
        final observed = service.tierStream.first;

        await service.restorePurchases();

        expect(
          await observed.timeout(const Duration(seconds: 3)),
          SubscriptionService.tierFromProductId(id),
        );
        expect(HiveService.readEntitlement()?['subscriptionProductId'], id);
        expect(
          HiveService.readEntitlement()?['subscriptionTier'],
          SubscriptionService.tierFromProductId(id)!.name,
        );
        expect(const PremiumService().isPremium, isTrue);
        expect(const PremiumService().isEntitlementVerified, isFalse);
      },
    );
  }

  test(
    'unknown restored product grants no entitlement or tier event',
    () async {
      final service = restoringService('unknown.premium.yearly');
      await service.initialize();
      final emittedTiers = <SubscriptionTier>[];
      final subscription = service.tierStream.listen(emittedTiers.add);
      addTearDown(subscription.cancel);

      await service.restorePurchases();
      // Cross an event-loop turn so the asynchronous broadcast can deliver the
      // restored event and drain its microtasks without a timing-based sleep.
      await Future<void>(() {});

      expect(HiveService.readEntitlement(), isNull);
      expect(emittedTiers, isEmpty);
      expect(const PremiumService().isPremium, isFalse);
      expect(const PremiumService().isEntitlementVerified, isFalse);
    },
  );
}
