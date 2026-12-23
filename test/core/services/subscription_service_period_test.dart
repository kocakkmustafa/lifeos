import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';

void main() {
  test('IAP-TRUTH-01 new-sale registry is the monthly Premium only', () {
    expect(SubscriptionService.kNewSaleProductIds, {'lifeos.premium.monthly'});
    expect(
      SubscriptionService.kNewSaleProductIds,
      everyElement(contains('.premium.')),
    );
  });

  test('IAP-TRUTH-02 legacy registry is restore and migration only', () {
    expect(SubscriptionService.kLegacyRestoreProductIds, {
      'lifeos.premium.yearly',
      'com.mustafakaankocak.lifeos.plus.monthly',
      'com.mustafakaankocak.lifeos.plus.yearly',
      'com.mustafakaankocak.lifeos.pro.lifetime',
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
      SubscriptionService.periodFromProductId('lifeos.premium.yearly'),
      SubscriptionPeriod.yearly,
    );
    expect(
      SubscriptionService.periodFromProductId(
        'com.mustafakaankocak.lifeos.pro.lifetime',
      ),
      SubscriptionPeriod.lifetime,
    );
    expect(
      SubscriptionService.tierFromProductId('lifeos.premium.monthly'),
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
