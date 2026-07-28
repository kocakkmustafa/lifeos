// Paywall dürüstlük katmanı (v2 LOOP 10.3 + 10.7) — render sözleşmesi.
//
// Bu satırlar ürünler (fiyatlar) yüklenemese bile GÖRÜNMELİ: gizlilik
// vaadi ve "ücretsiz katman kaldırılmaz" ilkesi mağaza durumundan bağımsız
// tek doğrudur. Bu yüzden test kasıtlı olarak BOŞ ürün listesiyle (mağaza
// başarısız senaryosu) çalışır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness({List<SubscriptionProduct> products = const []}) {
  return ProviderScope(
    overrides: [
      subscriptionProductsProvider.overrideWith(
        (ref) async => products,
      ),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PaywallScreen(),
    ),
  );
}

SubscriptionProduct _product(
  SubscriptionTier tier,
  SubscriptionPeriod period,
  String price,
  double rawPrice,
) {
  return SubscriptionProduct(
    id: 'com.mustafakaankocak.lifeos.${tier.name}.${period.name}',
    tier: tier,
    period: period,
    title: 'LifeOS ${tier.name}',
    description: '',
    price: price,
    currencyCode: 'USD',
    rawPrice: rawPrice,
  );
}

void main() {
  testWidgets(
      '10.3 gizlilik cümlesi + 10.7 fiyat ilkesi mağaza durumundan '
      'bağımsız render edilir', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.pump(const Duration(milliseconds: 50));

    // 10.3 gizlilik cümle #5 — yükseltmeyle değişmeyen tek şey.
    expect(
      find.text(
          'Yükselttiğinizde de değişmeyen tek şey: verileriniz hâlâ '
          'telefonunuzda — sen senkronu açmadıkça hiçbir şey cihazdan '
          'çıkmaz.'),
      findsOneWidget,
    );
    // 10.7 TR fiyat ilkesi — KURUCU-ONAYLI GENİŞ vaat (2026-07-24):
    // "bugün ücretsiz olan, ücretsiz kalır" — K17 fiyat çalışması serbest
    // katmanı DARALTAMAZ. Bu test o vaadin metnini kilitler.
    expect(
      find.text('Ücretsiz katman asla kaldırılmaz — bugün '
          'ücretsiz olan, ücretsiz kalır.'),
      findsOneWidget,
    );
  });

  // ── L-077: aylık/yıllık periyot davranışı ────────────────────────────
  //
  // L-081'in UI yarısı: yıllık ürün varken paywall (tier, period) ikilisiyle
  // aramalı, "/ay" yerine "/yıl" göstermeli ve deneme CTA'sını (K17: deneme
  // yalnız aylıklarda) yıllıkta ÇİZMEMELİ. Yıllık ürün yokken ise hiçbir
  // yıllık öge görünmemeli — konsol SKU'su açılmadan yıllık UI sızarsa
  // olmayan ürünü tanıtmış oluruz.

  testWidgets('yıllık ürün YOKKEN periyot seçici çizilmez, etiket /ay',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(products: [
      _product(SubscriptionTier.plus, SubscriptionPeriod.monthly, r'$8.99',
          8.99),
      _product(SubscriptionTier.pro, SubscriptionPeriod.monthly, r'$15.99',
          15.99),
    ]));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Yıllık'), findsNothing);
    expect(find.text('Aylık'), findsNothing);
    expect(find.textContaining('/yıl'), findsNothing);
    expect(find.textContaining(r'$15.99/ay'), findsOneWidget);
  });

  testWidgets(
      'yıllık ürün VARKEN: seçici çizilir, yıllık seçilince /yıl etiketi + '
      'tasarruf rozeti, deneme CTA\'sı kaybolur', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(products: [
      _product(SubscriptionTier.plus, SubscriptionPeriod.monthly, r'$8.99',
          8.99),
      _product(SubscriptionTier.pro, SubscriptionPeriod.monthly, r'$15.99',
          15.99),
      _product(SubscriptionTier.pro, SubscriptionPeriod.yearly, r'$129.99',
          129.99),
    ]));
    await tester.pump(const Duration(milliseconds: 50));

    // Varsayılan: aylık seçili — deneme CTA'sı ve "/ay" etiketi var.
    expect(find.text('Yıllık'), findsOneWidget);
    expect(find.text('14 gün ücretsiz dene'), findsOneWidget);
    expect(find.textContaining(r'$15.99/ay'), findsOneWidget);
    // 129.99 / (15.99×12) → %32 tasarruf; iki fiyat da mağazadan bilinirken
    // hesaplanır, aksi hâlde rozet hiç çizilmez.
    expect(find.text('%32 tasarruf'), findsOneWidget);

    await tester.tap(find.text('Yıllık'));
    await tester.pump();

    expect(find.textContaining(r'$129.99/yıl'), findsOneWidget);
    expect(find.textContaining('/ay ·'), findsNothing);
    expect(find.text('14 gün ücretsiz dene'), findsNothing);
    expect(find.text("Pro'ya geç"), findsOneWidget);
    // K17 dürüst notu: deneme aylık planlarda.
    expect(
      find.textContaining('Ücretsiz deneme aylık planlarda'),
      findsOneWidget,
    );
  });
}
