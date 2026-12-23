import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';

void main() {
  test('new-sale IDs satisfy Play syntax and length', () {
    expect(SubscriptionService.kNewSaleProductIds, {'lifeos.premium.monthly'});
    for (final id in SubscriptionService.kNewSaleProductIds) {
      expect(id.length, lessThanOrEqualTo(40));
      expect(RegExp(r'^[a-z0-9][a-z0-9._]*$').hasMatch(id), isTrue);
      expect(SubscriptionService.tierFromProductId(id), SubscriptionTier.pro);
    }
  });

  // L2-181: a product only the server knows cannot be restored in the app.
  test('the client recognizes every product of the server catalogue', () {
    final server = File(
      'supabase/functions/_shared/types.ts',
    ).readAsStringSync();
    final block = RegExp(
      r'PRODUCT_IDS = \{(.*?)\}',
      dotAll: true,
    ).firstMatch(server)!.group(1)!;
    final ids = RegExp(
      r'\w+:\s*"([^"]+)"',
    ).allMatches(block).map((match) => match.group(1)!).toSet();
    expect(ids, contains('com.mustafakaankocak.lifeos.pro.lifetime'));
    expect({
      ...SubscriptionService.kNewSaleProductIds,
      ...SubscriptionService.kLegacyRestoreProductIds,
    }, ids);
    for (final id in ids) {
      expect(SubscriptionService.tierFromProductId(id), isNotNull);
    }
  });

  test('client and actual server catalogue share Premium IDs', () {
    final server = File(
      'supabase/functions/_shared/types.ts',
    ).readAsStringSync();
    for (final entry in {
      'premiumMonthly': SubscriptionService.kPremiumMonthlyId,
      'premiumYearly': SubscriptionService.kPremiumYearlyId,
    }.entries) {
      expect(server, contains('${entry.key}: "${entry.value}"'));
    }
  });
}
