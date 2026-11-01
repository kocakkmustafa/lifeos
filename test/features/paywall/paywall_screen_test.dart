// Paywall dürüstlük katmanı (v2 LOOP 10.3 + 10.7) — render sözleşmesi.
//
// Bu satırlar ürünler (fiyatlar) yüklenemese bile GÖRÜNMELİ: gizlilik
// vaadi ve "ücretsiz katman kaldırılmaz" ilkesi mağaza durumundan bağımsız
// tek doğrudur. Bu yüzden test kasıtlı olarak BOŞ ürün listesiyle (mağaza
// başarısız senaryosu) çalışır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness({
  List<SubscriptionProduct> products = const [],
  Locale locale = const Locale('tr'),
  bool aiAvailable = false,
}) {
  return ProviderScope(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => aiAvailable),
      subscriptionProductsProvider.overrideWith((ref) async => products),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const PaywallScreen(),
    ),
  );
}

SubscriptionProduct _product(
  SubscriptionPeriod period,
  String price,
  double rawPrice,
) {
  return SubscriptionProduct(
    id: 'lifeos.premium.${period.name}',
    tier: SubscriptionTier.pro,
    period: period,
    title: 'LifeOS Premium',
    description: '',
    price: price,
    currencyCode: 'USD',
    rawPrice: rawPrice,
  );
}

void main() {
  // Owner rule 2026-10-23: the paywall promises AI rows only while the AI
  // provider is live; the rest of the comparison is unchanged.
  for (final aiAvailable in [false, true]) {
    testWidgets('AI rows follow provider availability ($aiAvailable)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 5000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _harness(
          locale: const Locale('en'),
          aiAvailable: aiAvailable,
          products: [_product(SubscriptionPeriod.monthly, r'$9.99', 9.99)],
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PaywallScreen)),
      )!;
      expect(find.text(l10n.pw2TableTitle), findsOneWidget);
      final ai = aiAvailable ? findsOneWidget : findsNothing;
      expect(find.text(l10n.pw2RowAiJournal), ai);
      expect(find.text(l10n.pw2RowVoiceZ), ai);
      expect(find.text(l10n.pw2RowCross), findsOneWidget);
    });
  }

  for (final locale in ['en', 'tr']) {
    testWidgets('unknown offer eligibility never promises a trial ($locale)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _harness(
          locale: Locale(locale),
          products: [_product(SubscriptionPeriod.monthly, r'$15.99', 15.99)],
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PaywallScreen)),
      )!;
      expect(find.text(l10n.pw2TrialCta), findsNothing);
      expect(find.text(l10n.pw2TrialTitle), findsNothing);
      expect(find.text(l10n.pw2GoPro), findsOneWidget);
      expect(
        find.textContaining(l10n.pw2OfferConfirmationNote),
        findsOneWidget,
      );
    });
  }

  testWidgets('10.3 gizlilik cümlesi + 10.7 fiyat ilkesi mağaza durumundan '
      'bağımsız render edilir', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.pump(const Duration(milliseconds: 50));

    // Upgrading never enables optional cloud connections implicitly.
    expect(
      find.text(
        'Planın bulut senkronunu kendiliğinden açmaz. '
        'İsteğe bağlı bağlantılar ayarlarından ayrıca yönetilir.',
      ),
      findsOneWidget,
    );
    // 10.7 TR fiyat ilkesi — KURUCU-ONAYLI GENİŞ vaat (2026-07-24):
    // "bugün ücretsiz olan, ücretsiz kalır" — K17 fiyat çalışması serbest
    // katmanı DARALTAMAZ. Bu test o vaadin metnini kilitler.
    expect(
      find.text(
        'Ücretsiz katman asla kaldırılmaz — bugün '
        'ücretsiz olan, ücretsiz kalır.',
      ),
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

  testWidgets('yıllık ürün YOKKEN periyot seçici çizilmez, etiket /ay', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _harness(
        products: [_product(SubscriptionPeriod.monthly, r'$15.99', 15.99)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Yıllık'), findsNothing);
    expect(find.text('Aylık'), findsNothing);
    expect(find.textContaining('/yıl'), findsNothing);
    expect(find.textContaining(r'$15.99/ay'), findsOneWidget);
    expect(find.text('Premium'), findsOneWidget);
    expect(find.text('Plus'), findsNothing);
    expect(find.text('Pro'), findsNothing);
  });

  testWidgets(
    'yıllık ürün VARKEN: seçici çizilir, yıllık seçilince /yıl etiketi + '
    'tasarruf rozeti, deneme CTA\'sı kaybolur',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _harness(
          products: [
            _product(SubscriptionPeriod.monthly, r'$15.99', 15.99),
            _product(SubscriptionPeriod.yearly, r'$129.99', 129.99),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      // Varsayılan: aylık seçili — deneme CTA'sı ve "/ay" etiketi var.
      expect(find.text('Yıllık'), findsOneWidget);
      expect(find.text('14 gün ücretsiz dene'), findsNothing);
      expect(find.textContaining(r'$15.99/ay'), findsOneWidget);
      // 129.99 / (15.99×12) → %32 tasarruf; iki fiyat da mağazadan bilinirken
      // hesaplanır, aksi hâlde rozet hiç çizilmez.
      expect(find.text('%32 tasarruf'), findsOneWidget);

      await tester.tap(find.text('Yıllık'));
      await tester.pump();

      expect(find.textContaining(r'$129.99/yıl'), findsOneWidget);
      expect(find.textContaining('/ay ·'), findsNothing);
      expect(find.text('14 gün ücretsiz dene'), findsNothing);
      expect(find.text("Premium'a geç"), findsOneWidget);
      // K17 dürüst notu: deneme aylık planlarda.
      expect(
        find.textContaining('Onaylamadan önce mağaza fiyatı'),
        findsOneWidget,
      );
    },
  );

  testWidgets('IAP-TRUTH-09 legacy products are never rendered or selected', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _harness(
        products: [
          const SubscriptionProduct(
            id: 'com.mustafakaankocak.lifeos.plus.monthly',
            tier: SubscriptionTier.plus,
            period: SubscriptionPeriod.monthly,
            title: 'LifeOS Plus',
            description: '',
            price: r'$8.99',
            currencyCode: 'USD',
            rawPrice: 8.99,
          ),
          const SubscriptionProduct(
            id: 'com.mustafakaankocak.lifeos.pro.monthly',
            tier: SubscriptionTier.pro,
            period: SubscriptionPeriod.monthly,
            title: 'LifeOS Pro',
            description: '',
            price: r'$15.99',
            currencyCode: 'USD',
            rawPrice: 15.99,
          ),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Plus'), findsNothing);
    expect(find.text('Pro'), findsNothing);
    expect(find.text(r'$8.99'), findsNothing);
    expect(find.text(r'$15.99'), findsNothing);
    final purchaseButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('premium-purchase-button')),
    );
    expect(purchaseButton.onPressed, isNull);
  });
}
