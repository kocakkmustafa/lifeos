import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';

void main() {
  test('new-sale IDs satisfy Play syntax and length', () {
    expect(SubscriptionService.kNewSaleProductIds, {
      'lifeos.premium.monthly',
      'lifeos.premium.yearly',
    });
    for (final id in SubscriptionService.kNewSaleProductIds) {
      expect(id.length, lessThanOrEqualTo(40));
      expect(RegExp(r'^[a-z0-9][a-z0-9._]*$').hasMatch(id), isTrue);
      expect(SubscriptionService.tierFromProductId(id), SubscriptionTier.pro);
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
