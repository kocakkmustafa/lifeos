import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';

void main() {
  test('IAP-TRUTH-01 new-sale registry contains Premium only', () {
    expect(SubscriptionService.kNewSaleProductIds, {
      'com.mustafakaankocak.lifeos.premium.monthly',
      'com.mustafakaankocak.lifeos.premium.yearly',
    });
    expect(
      SubscriptionService.kNewSaleProductIds,
      everyElement(contains('.premium.')),
    );
  });

  test('IAP-TRUTH-02 legacy registry is restore and migration only', () {
    expect(SubscriptionService.kLegacyRestoreProductIds, {
      'com.mustafakaankocak.lifeos.plus.monthly',
      'com.mustafakaankocak.lifeos.pro.monthly',
      'com.mustafakaankocak.lifeos.pro.yearly',
    });
    expect(
      SubscriptionService.kNewSaleProductIds.intersection(
        SubscriptionService.kLegacyRestoreProductIds,
      ),
      isEmpty,
    );
  });

  test('IAP-TRUTH-03 periods and entitlement migration stay deterministic', () {
    expect(
      SubscriptionService.periodFromProductId(
        'com.mustafakaankocak.lifeos.premium.yearly',
      ),
      SubscriptionPeriod.yearly,
    );
    expect(
      SubscriptionService.tierFromProductId(
        'com.mustafakaankocak.lifeos.premium.monthly',
      ),
      SubscriptionTier.pro,
    );
    expect(
      SubscriptionService.tierFromProductId(
        'com.mustafakaankocak.lifeos.plus.monthly',
      ),
      SubscriptionTier.plus,
    );
    expect(
      SubscriptionService.tierFromProductId(
        'com.mustafakaankocak.lifeos.pro.yearly',
      ),
      SubscriptionTier.pro,
    );
    expect(
      SubscriptionService.tierFromProductId('com.example.unknown.lifetime'),
      isNull,
    );
  });
}
