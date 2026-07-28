import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// Internal subscription tier exposed to the UI (paywall, settings, gates).
///
/// `free` is the default for unauthenticated/expired users; `plus` and `pro`
/// map to the StoreKit / Play Billing product groups defined below.
enum SubscriptionTier {
  free,
  plus,
  pro,
}

/// Billing period for a subscription product.
///
/// Tek dönem: aylık. Yearly ve lifetime varyantları v1.5.0+ ile kaldırıldı —
/// piyasa testi sonucu yıllık discount + lifetime SKU'nun fiyat algısı
/// zayıflattığı tespit edildi (tek sabit aylık fiyat; güncel fiyat App Store
/// Connect / Play Console'da yönetilir, kodda sabitlenmez).
enum SubscriptionPeriod { monthly }

/// A purchasable product surfaced on the paywall — combines a tier with a
/// billing period and the resolved store metadata (price, currency, locale).
class SubscriptionProduct {
  const SubscriptionProduct({
    required this.id,
    required this.tier,
    required this.period,
    required this.title,
    required this.description,
    required this.price,
    required this.currencyCode,
    required this.rawPrice,
  });

  final String id;
  final SubscriptionTier tier;
  final SubscriptionPeriod period;
  final String title;
  final String description;

  /// Localized formatted price string (e.g. "$8.90").
  final String price;
  final String currencyCode;

  /// Raw numeric price (in major units) — used for "save X%" calculations
  /// between monthly and yearly variants.
  final double rawPrice;
}

/// Outcome of [SubscriptionService.purchase].
sealed class PurchaseResult {
  const PurchaseResult();
}

class PurchaseSuccess extends PurchaseResult {
  const PurchaseSuccess(this.tier, this.transactionId);
  final SubscriptionTier tier;
  final String transactionId;
}

class PurchaseCancelled extends PurchaseResult {
  const PurchaseCancelled();
}

class PurchasePending extends PurchaseResult {
  const PurchasePending();
}

class PurchaseError extends PurchaseResult {
  const PurchaseError(this.message);
  final String message;
}

/// Manages in-app purchase flows on iOS (StoreKit 2) and Android (Play
/// Billing v6+). Wraps the `in_app_purchase` plugin with a higher-level API
/// surfaced to the rest of the app.
///
/// Lifecycle:
///   1. `initialize()` — opens the purchase stream listener
///   2. `loadProducts()` — fetches store metadata
///   3. `purchase(product)` — launches the native sheet
///   4. `restorePurchases()` — re-applies historical entitlements
///   5. `dispose()` — closes the stream subscription
///
/// Receipt validation is performed locally for v1.0; server-side validation
/// (App Store Server API + Google Play Developer API) lives in the
/// `subscriptions` Supabase Edge Function and is the source of truth in v1.1+.
class SubscriptionService {
  SubscriptionService({InAppPurchase? iap})
      : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;
  final _log = Logger('SubscriptionService');
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  final _statusController = StreamController<SubscriptionTier>.broadcast();

  /// Stream of subscription tier changes — UI components subscribe to react
  /// to entitlement updates without polling.
  Stream<SubscriptionTier> get tierStream => _statusController.stream;

  // ── Product IDs (must match App Store Connect & Play Console) ─────────────
  // Güncel fiyatlar App Store Connect / Play Console'da yönetilir (kodda
  // sabit fiyat yok; UI store'dan gelen fiyatı gösterir).
  //
  // ── Pro YILLIK: kod HAZIR DEĞİL, bilinçli olarak KAPALI ────────────────
  //
  // L-053'te `_kProYearlyId`'yi `kProductIds`'e ekledim ve "ürün konsolda
  // yoksa güvenlidir" diye gerekçelendirdim. Adversarial tur (2026-07-28)
  // eksik yarıyı gösterdi: gerekçe yalnız ürün YOKKEN doğruydu. Ürün
  // konsolda açıldığı GÜN şu zincir canlıya çıkıyordu —
  //   • `SubscriptionPeriod` enum'unun tek üyesi `monthly`
  //   • `_periodFromProductId` id'ye HİÇ bakmadan `monthly` dönüyor
  //   • `_defaultTitle` sabit "… — Aylık" yazıyor
  //   • paywall `_find(products, tier)` bir tier için İLK ürünü seçiyor,
  //     iki Pro SKU'sunu ayırt etmiyor
  //   • `pw2PriceCaption` = "{price}/ay · otomatik yenilenir"
  // → Kullanıcı YILLIK tutarla ücretlendirilip ekranda "/ay" görebilirdi;
  //   aylık planı seçme imkânı da kaybolurdu. Para + App Review 3.1.2.
  //
  // Yarım bir özelliği "hazır" ilan etmektense kapalı tutmak doğrudur.
  // AÇMADAN ÖNCE gerekenler (DEFTER L-077):
  //   1. `SubscriptionPeriod`'a `yearly` ekle
  //   2. `_periodFromProductId`'yi ürün kimliği sonekinden türet
  //   3. `_defaultTitle`'ı periyoda göre kur
  //   4. paywall'da `(tier, period)` ikilisiyle ara + aylık/yıllık seçici
  //   5. `pw2PriceCaption`'ın yıllık varyantını ekle (10 dil)
  static const _kPlusMonthlyId = 'com.mustafakaankocak.lifeos.plus.monthly';
  static const _kProMonthlyId = 'com.mustafakaankocak.lifeos.pro.monthly';

  static const Set<String> kProductIds = {
    _kPlusMonthlyId,
    _kProMonthlyId,
  };

  bool _initialized = false;
  List<SubscriptionProduct> _cachedProducts = const [];

  /// True when the platform supports IAP (excludes desktop, web).
  bool get isStoreSupported => Platform.isIOS || Platform.isAndroid;

  /// Initialize the IAP stream listener. Idempotent — safe to call multiple
  /// times during app lifecycle (e.g. after auth state changes).
  Future<void> initialize() async {
    if (_initialized) return;
    if (!isStoreSupported) {
      _log.info('Subscription: store not supported on this platform.');
      _initialized = true;
      return;
    }

    final available = await _iap.isAvailable();
    if (!available) {
      _log.warning('Subscription: store unavailable (sandbox/region issue?).');
      _initialized = true;
      return;
    }

    _purchaseSubscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onError: (Object e, StackTrace s) {
        _log.severe('Subscription stream error', e, s);
      },
      onDone: () => _purchaseSubscription?.cancel(),
    );

    _initialized = true;
    _log.info('Subscription service initialized.');
  }

  /// Fetch all subscription products from the platform store. Returns an
  /// empty list when running on an unsupported platform or when the store
  /// rejects the request (e.g. unsigned debug builds).
  Future<List<SubscriptionProduct>> loadProducts() async {
    if (!isStoreSupported) return const [];
    if (!await _iap.isAvailable()) return const [];

    final response = await _iap.queryProductDetails(kProductIds);
    if (response.error != null) {
      _log.warning('queryProductDetails error: ${response.error}');
    }
    if (response.notFoundIDs.isNotEmpty) {
      _log.warning('Products not found: ${response.notFoundIDs}');
    }

    final products = response.productDetails.map(_toSubscriptionProduct).toList()
      ..sort((a, b) {
        // Sort tier-first (free, plus, pro), then period (yearly first to
        // surface the better value at the top).
        final tierCmp = a.tier.index.compareTo(b.tier.index);
        if (tierCmp != 0) return tierCmp;
        return b.period.index.compareTo(a.period.index);
      });

    _cachedProducts = products;
    return products;
  }

  /// Cached product list — populated by [loadProducts]. Use when the UI
  /// re-renders and needs synchronous access without a network round-trip.
  List<SubscriptionProduct> get cachedProducts => _cachedProducts;

  /// Launch the platform purchase sheet for the given product. Returns the
  /// [PurchaseResult] when the transaction is finalized (or cancelled).
  Future<PurchaseResult> purchase(SubscriptionProduct product) async {
    if (!isStoreSupported) {
      return const PurchaseError('Bu platformda satın alma desteklenmiyor.');
    }
    if (!await _iap.isAvailable()) {
      return const PurchaseError('Mağaza şu anda erişilebilir değil.');
    }

    final response = await _iap.queryProductDetails({product.id});
    final details = response.productDetails.firstWhere(
      (p) => p.id == product.id,
      orElse: () => throw StateError('Product missing: ${product.id}'),
    );

    // Link the purchase to the authenticated Supabase user so the store
    // webhooks (apple-asn-v2 / google-rtdn) can resolve `user_id`:
    //   * iOS:     applicationUserName → appAccountToken on the verified JWS
    //              transaction (must be a UUID — Supabase auth.users.id is one).
    //   * Android: applicationUserName → obfuscatedExternalAccountId on the
    //              SubscriptionPurchaseV2 API response.
    // Without this the webhook upserts the subscription row with user_id=NULL
    // and the purchase cannot be attributed to a user. Null when signed out —
    // the purchase still completes; the founder can backfill via the dashboard.
    final userId = SupabaseService.clientOrNull?.auth.currentUser?.id;
    final purchaseParam = PurchaseParam(
      productDetails: details,
      applicationUserName: userId,
    );

    final completer = Completer<PurchaseResult>();
    late StreamSubscription<List<PurchaseDetails>> sub;
    sub = _iap.purchaseStream.listen((updates) {
      for (final purchase in updates) {
        if (purchase.productID != product.id) continue;
        switch (purchase.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            _persistEntitlement(product.tier, purchase);
            if (purchase.pendingCompletePurchase) {
              _iap.completePurchase(purchase);
            }
            if (!completer.isCompleted) {
              completer.complete(PurchaseSuccess(
                product.tier,
                purchase.purchaseID ?? '',
              ));
            }
            sub.cancel();
            break;
          case PurchaseStatus.canceled:
            if (!completer.isCompleted) {
              completer.complete(const PurchaseCancelled());
            }
            sub.cancel();
            break;
          case PurchaseStatus.error:
            if (!completer.isCompleted) {
              completer.complete(PurchaseError(
                purchase.error?.message ?? 'Bilinmeyen satın alma hatası.',
              ));
            }
            sub.cancel();
            break;
          case PurchaseStatus.pending:
            if (!completer.isCompleted) {
              completer.complete(const PurchasePending());
            }
            break;
        }
      }
    });

    final launched = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    if (!launched) {
      sub.cancel();
      return const PurchaseError('Mağaza penceresi açılamadı.');
    }

    return completer.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () {
        sub.cancel();
        return const PurchaseError('Satın alma zaman aşımına uğradı.');
      },
    );
  }

  /// Restore historical purchases for a returning user (e.g. after reinstall
  /// or device migration). Required by App Store Review Guideline 3.1.1.
  Future<void> restorePurchases() async {
    if (!isStoreSupported) return;
    if (!await _iap.isAvailable()) return;
    await _iap.restorePurchases();
  }

  /// Internal purchase-stream handler — applies entitlements for
  /// out-of-band events (e.g. parental approval flow on Android).
  Future<void> _onPurchaseUpdate(List<PurchaseDetails> updates) async {
    for (final purchase in updates) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        final tier = _tierFromProductId(purchase.productID);
        if (tier != null) {
          await _persistEntitlement(tier, purchase);
        }
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
      }
    }
  }

  Future<void> _persistEntitlement(
    SubscriptionTier tier,
    PurchaseDetails purchase,
  ) async {
    // Default subscription duration; the source of truth for the actual
    // expiration date is the receipt verified server-side. The Hive cache
    // here is best-effort offline state.
    final expiresAt = DateTime.now().add(_durationFor(purchase.productID));
    await const PremiumService().activatePremium(
      transactionId: purchase.purchaseID ?? '',
      expiresAt: expiresAt,
    );
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      'subscriptionTier': tier.name,
      'subscriptionProductId': purchase.productID,
    });
    _statusController.add(tier);
  }

  Duration _durationFor(String productId) {
    // Tüm SKU'lar aylık (31 gün) — yearly/lifetime kaldırıldı.
    return const Duration(days: 31);
  }

  SubscriptionTier? _tierFromProductId(String id) {
    if (id == _kPlusMonthlyId) return SubscriptionTier.plus;
    if (id == _kProMonthlyId) return SubscriptionTier.pro;
    return null;
  }

  SubscriptionPeriod _periodFromProductId(String id) {
    return SubscriptionPeriod.monthly;
  }

  SubscriptionProduct _toSubscriptionProduct(ProductDetails details) {
    final tier = _tierFromProductId(details.id) ?? SubscriptionTier.free;
    final period = _periodFromProductId(details.id);
    return SubscriptionProduct(
      id: details.id,
      tier: tier,
      period: period,
      title: details.title.isNotEmpty ? details.title : _defaultTitle(tier, period),
      description: details.description,
      price: details.price,
      currencyCode: details.currencyCode,
      rawPrice: details.rawPrice,
    );
  }

  String _defaultTitle(SubscriptionTier tier, SubscriptionPeriod period) {
    final tierLabel = tier == SubscriptionTier.pro ? 'Pro' : 'Plus';
    return 'LifeOS $tierLabel — Aylık';
  }

  Future<void> dispose() async {
    await _purchaseSubscription?.cancel();
    await _statusController.close();
  }
}

final subscriptionServiceProvider =
    Provider<SubscriptionService>((ref) {
  final service = SubscriptionService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Async provider for product list — consumed by the paywall UI.
final subscriptionProductsProvider =
    FutureProvider<List<SubscriptionProduct>>((ref) async {
  final service = ref.watch(subscriptionServiceProvider);
  await service.initialize();
  return service.loadProducts();
});

/// Stream provider for live tier updates — used by feature gates that need
/// to react to subscription changes without restarting the app.
final subscriptionTierProvider = StreamProvider<SubscriptionTier>((ref) {
  final service = ref.watch(subscriptionServiceProvider);
  return service.tierStream;
});
