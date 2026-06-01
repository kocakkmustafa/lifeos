import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/subscription_tier.dart';

void main() {
  group('TierPolicy.allows', () {
    test('1-ay deneme → her şey açık (her katmanda)', () {
      for (final t in SubscriptionTier.values) {
        for (final c in AppCapability.values) {
          expect(TierPolicy.allows(t, c, inTrial: true), isTrue);
        }
      }
    });

    test('Free: AI/içgörü/dış-veri KAPALI, sesli Z-rapor AÇIK', () {
      expect(TierPolicy.allows(SubscriptionTier.free, AppCapability.aiBrain), isFalse);
      expect(TierPolicy.allows(SubscriptionTier.free, AppCapability.externalData), isFalse);
      expect(TierPolicy.allows(SubscriptionTier.free, AppCapability.multiDomain), isFalse);
      expect(TierPolicy.allows(SubscriptionTier.free, AppCapability.voiceZReport), isTrue);
    });

    test('Orta: AI + içgörü + çoklu-alan AÇIK, dış-veri KAPALI', () {
      expect(TierPolicy.allows(SubscriptionTier.mid, AppCapability.aiBrain), isTrue);
      expect(TierPolicy.allows(SubscriptionTier.mid, AppCapability.crossDomainInsight), isTrue);
      expect(TierPolicy.allows(SubscriptionTier.mid, AppCapability.multiDomain), isTrue);
      expect(TierPolicy.allows(SubscriptionTier.mid, AppCapability.externalData), isFalse);
    });

    test('Tam: her şey açık', () {
      for (final c in AppCapability.values) {
        expect(TierPolicy.allows(SubscriptionTier.full, c), isTrue);
      }
    });
  });

  group('limitler', () {
    test('maxDomains: Free=1, Orta/Tam=sınırsız, deneme=sınırsız', () {
      expect(TierPolicy.maxDomains(SubscriptionTier.free), kFreeDomainLimit);
      expect(TierPolicy.maxDomains(SubscriptionTier.mid), greaterThan(100));
      expect(TierPolicy.maxDomains(SubscriptionTier.full), greaterThan(100));
      expect(TierPolicy.maxDomains(SubscriptionTier.free, inTrial: true), greaterThan(100));
    });

    test('historyDays: Free=30, diğerleri sınırsız', () {
      expect(TierPolicy.historyDays(SubscriptionTier.free), kFreeHistoryDays);
      expect(TierPolicy.historyDays(SubscriptionTier.full), greaterThan(1000));
    });
  });
}
