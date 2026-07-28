// L-077 — Pro yıllık SKU kod desteği: periyot/tier türetme sözleşmesi.
//
// L-081'in kök nedeni: `_periodFromProductId` ürün kimliğine hiç bakmadan
// `monthly` dönüyordu → konsolda yıllık SKU açıldığı gün kullanıcı yıllık
// tutarla ücretlendirilip ekranda "/ay" görecekti (para + App Review 3.1.2).
// Bu test o sınıf hatayı kilitler: periyot ürün kimliği SONEKİNDEN türetilir,
// bilinmeyen kimlik için tier UYDURULMAZ (null).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';

void main() {
  group('SubscriptionService.periodFromProductId', () {
    test('.yearly soneki yearly döner', () {
      expect(
        SubscriptionService.periodFromProductId(
            'com.mustafakaankocak.lifeos.pro.yearly'),
        SubscriptionPeriod.yearly,
      );
    });

    test('.monthly soneki monthly döner', () {
      expect(
        SubscriptionService.periodFromProductId(
            'com.mustafakaankocak.lifeos.pro.monthly'),
        SubscriptionPeriod.monthly,
      );
      expect(
        SubscriptionService.periodFromProductId(
            'com.mustafakaankocak.lifeos.plus.monthly'),
        SubscriptionPeriod.monthly,
      );
    });
  });

  group('SubscriptionService.tierFromProductId', () {
    test('pro.yearly ve pro.monthly aynı tier: pro', () {
      expect(
        SubscriptionService.tierFromProductId(
            'com.mustafakaankocak.lifeos.pro.yearly'),
        SubscriptionTier.pro,
      );
      expect(
        SubscriptionService.tierFromProductId(
            'com.mustafakaankocak.lifeos.pro.monthly'),
        SubscriptionTier.pro,
      );
    });

    test('plus.monthly → plus', () {
      expect(
        SubscriptionService.tierFromProductId(
            'com.mustafakaankocak.lifeos.plus.monthly'),
        SubscriptionTier.plus,
      );
    });

    test('bilinmeyen kimlik → null (tier uydurulmaz)', () {
      expect(
        SubscriptionService.tierFromProductId('com.example.unknown.lifetime'),
        isNull,
      );
    });
  });

  test('kProductIds Pro yıllık SKU kimliğini içerir', () {
    // K17 kararı: tek yıllık SKU = Pro yıllık. Konsolda ürün açıldığında
    // kodun onu mağazadan İSTEMESİ bu kümeye bağlı — kimlik buradan düşerse
    // ürün konsolda var olduğu hâlde paywall'da asla görünmez.
    expect(
      SubscriptionService.kProductIds,
      contains('com.mustafakaankocak.lifeos.pro.yearly'),
    );
  });
}
