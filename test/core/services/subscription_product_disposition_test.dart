import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:lifeos/core/services/subscription_service.dart';

ProductDetails _details(String id, {String price = r'$9.99'}) => ProductDetails(
  id: id,
  title: '',
  description: '',
  price: price,
  rawPrice: 9.99,
  currencyCode: 'USD',
);

void main() {
  late List<Set<String>> queries;
  late List<String> purchases;
  late int restores;
  late StreamController<List<PurchaseDetails>> purchaseUpdates;

  setUp(() {
    queries = [];
    purchases = [];
    restores = 0;
    purchaseUpdates = StreamController<List<PurchaseDetails>>.broadcast();
    SubscriptionService.debugStoreSupportedOverride = true;
  });

  tearDown(() async {
    SubscriptionService.debugStoreSupportedOverride = null;
    await purchaseUpdates.close();
  });

  SubscriptionService service({
    required List<ProductDetails> Function(Set<String>) productsFor,
  }) => SubscriptionService.testStore(
    purchaseStream: purchaseUpdates.stream,
    isAvailable: () async => true,
    queryProductDetails: (ids) async {
      queries.add(Set.of(ids));
      return ProductDetailsResponse(
        productDetails: productsFor(ids),
        notFoundIDs: const [],
      );
    },
    buyNonConsumable: (param) async {
      purchases.add(param.productDetails.id);
      scheduleMicrotask(() {
        purchaseUpdates.add([
          PurchaseDetails(
            purchaseID: 'purchase-1',
            productID: param.productDetails.id,
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: 'server',
              source: 'test',
            ),
            transactionDate: '1',
            status: PurchaseStatus.canceled,
          ),
        ]);
      });
      return true;
    },
    restorePurchases: () async => restores++,
  );

  test('IAP-TRUTH-04 catalog queries only Premium', () async {
    final sut = service(productsFor: (ids) => ids.map(_details).toList());
    final products = await sut.loadProducts();

    expect(queries, [SubscriptionService.kNewSaleProductIds]);
    expect(
      products.map((p) => p.id).toSet(),
      SubscriptionService.kNewSaleProductIds,
    );
    expect(products.map((p) => p.tier).toSet(), {SubscriptionTier.pro});
    await sut.dispose();
  });

  test('IAP-TRUTH-05 catalog fails closed on a legacy SKU', () async {
    final sut = service(
      productsFor: (_) => [
        _details('com.mustafakaankocak.lifeos.premium.monthly'),
        _details('com.mustafakaankocak.lifeos.plus.monthly'),
      ],
    );

    await expectLater(sut.loadProducts(), throwsStateError);
    expect(sut.cachedProducts, isEmpty);
    await sut.dispose();
  });

  test('IAP-TRUTH-06 purchase rejects legacy before query or launch', () async {
    final sut = service(productsFor: (ids) => ids.map(_details).toList());
    const legacy = SubscriptionProduct(
      id: 'com.mustafakaankocak.lifeos.pro.monthly',
      tier: SubscriptionTier.pro,
      period: SubscriptionPeriod.monthly,
      title: 'Pro',
      description: '',
      price: r'$15.99',
      currencyCode: 'USD',
      rawPrice: 15.99,
    );

    final result = await sut.purchase(legacy);

    expect(result, isA<PurchaseError>());
    expect(queries, isEmpty);
    expect(purchases, isEmpty);
    await sut.dispose();
  });

  test('IAP-TRUTH-07 Premium purchase launches exact selected SKU', () async {
    final sut = service(productsFor: (ids) => ids.map(_details).toList());
    const premium = SubscriptionProduct(
      id: 'com.mustafakaankocak.lifeos.premium.monthly',
      tier: SubscriptionTier.pro,
      period: SubscriptionPeriod.monthly,
      title: 'Premium',
      description: '',
      price: r'$9.99',
      currencyCode: 'USD',
      rawPrice: 9.99,
    );

    final result = await sut.purchase(premium);

    expect(result, isA<PurchaseCancelled>());
    expect(queries, [
      {'com.mustafakaankocak.lifeos.premium.monthly'},
    ]);
    expect(purchases, ['com.mustafakaankocak.lifeos.premium.monthly']);
    await sut.dispose();
  });

  test('IAP-TRUTH-08 restore does not query or launch legacy sales', () async {
    final sut = service(productsFor: (_) => const []);
    await sut.restorePurchases();

    expect(restores, 1);
    expect(queries, isEmpty);
    expect(purchases, isEmpty);
    await sut.dispose();
  });
}
