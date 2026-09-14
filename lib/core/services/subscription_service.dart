import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Internal subscription tier exposed to the UI (paywall, settings, gates).
///
/// `free` is the default for unauthenticated/expired users; `plus` and `pro`
/// remain internal entitlement levels. New sales expose only Premium; legacy
/// Plus/Pro IDs are recognized solely for restore and migration continuity.
enum SubscriptionTier { free, plus, pro }

/// Billing period for a subscription product.
///
/// Premium has monthly/yearly periods; prices and trial eligibility come only
/// from App Store Connect / Play Console and are never hard-coded here.
enum SubscriptionPeriod { monthly, yearly }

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
    : _iap = iap ?? InAppPurchase.instance,
      _testPurchaseStream = null,
      _testIsAvailable = null,
      _testQueryProductDetails = null,
      _testBuyNonConsumable = null,
      _testRestorePurchases = null;

  @visibleForTesting
  SubscriptionService.testStore({
    required Stream<List<PurchaseDetails>> purchaseStream,
    required Future<bool> Function() isAvailable,
    required Future<ProductDetailsResponse> Function(Set<String>)
    queryProductDetails,
    required Future<bool> Function(PurchaseParam) buyNonConsumable,
    required Future<void> Function() restorePurchases,
  }) : _iap = null,
       _testPurchaseStream = purchaseStream,
       _testIsAvailable = isAvailable,
       _testQueryProductDetails = queryProductDetails,
       _testBuyNonConsumable = buyNonConsumable,
       _testRestorePurchases = restorePurchases;

  final InAppPurchase? _iap;
  final Stream<List<PurchaseDetails>>? _testPurchaseStream;
  final Future<bool> Function()? _testIsAvailable;
  final Future<ProductDetailsResponse> Function(Set<String>)?
  _testQueryProductDetails;
  final Future<bool> Function(PurchaseParam)? _testBuyNonConsumable;
  final Future<void> Function()? _testRestorePurchases;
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
  // Premium IDs are the sole new-sale catalog. Historical Plus/Pro IDs stay
  // in a separate restore/migration registry and must never cross into query,
  // render, selection or purchase-initiation paths.
  static const kPremiumMonthlyId = 'lifeos.premium.monthly';
  static const kPremiumYearlyId = 'lifeos.premium.yearly';
  static const _kPlusMonthlyId = 'com.mustafakaankocak.lifeos.plus.monthly';
  static const _kProMonthlyId = 'com.mustafakaankocak.lifeos.pro.monthly';
  static const _kProYearlyId = 'com.mustafakaankocak.lifeos.pro.yearly';

  /// The only products that may be queried, rendered, selected or purchased.
  static const Set<String> kNewSaleProductIds = {
    kPremiumMonthlyId,
    kPremiumYearlyId,
  };

  /// Historical products recognized solely for restore and migration.
  static const Set<String> kLegacyRestoreProductIds = {
    _kPlusMonthlyId,
    _kProMonthlyId,
    _kProYearlyId,
  };

  @Deprecated('Use kNewSaleProductIds; legacy SKUs are not purchasable.')
  static const Set<String> kProductIds = kNewSaleProductIds;

  static bool isNewSaleProductId(String id) => kNewSaleProductIds.contains(id);

  static bool isLegacyRestoreProductId(String id) =>
      kLegacyRestoreProductIds.contains(id);

  Stream<List<PurchaseDetails>> get _storePurchaseStream =>
      _testPurchaseStream ?? _iap!.purchaseStream;

  Future<bool> _storeIsAvailable() =>
      _testIsAvailable?.call() ?? _iap!.isAvailable();

  Future<ProductDetailsResponse> _storeQuery(Set<String> ids) =>
      _testQueryProductDetails?.call(ids) ?? _iap!.queryProductDetails(ids);

  Future<bool> _storeBuy(PurchaseParam param) =>
      _testBuyNonConsumable?.call(param) ??
      _iap!.buyNonConsumable(purchaseParam: param);

  Future<void> _storeRestore() =>
      _testRestorePurchases?.call() ?? _iap!.restorePurchases();

  bool _initialized = false;
  List<SubscriptionProduct> _cachedProducts = const [];

  /// True when the platform supports IAP (excludes desktop, web).
  /// Test seam for [isStoreSupported].
  ///
  /// Without it the purchase-stream path is UNREACHABLE from tests: the getter
  /// below is false on macOS, so `initialize()` returns before subscribing and
  /// a test that drives a fake store silently exercises nothing — the same
  /// shape as awesome_notifications no-opping on macOS (DEFTER L-146 era).
  @visibleForTesting
  static bool? debugStoreSupportedOverride;

  bool get isStoreSupported =>
      debugStoreSupportedOverride ?? (Platform.isIOS || Platform.isAndroid);

  /// Initialize the IAP stream listener. Idempotent — safe to call multiple
  /// times during app lifecycle (e.g. after auth state changes).
  Future<void> initialize() async {
    if (_initialized) return;
    if (!isStoreSupported) {
      _log.info('Subscription: store not supported on this platform.');
      _initialized = true;
      return;
    }

    final available = await _storeIsAvailable();
    if (!available) {
      _log.warning('Subscription: store unavailable (sandbox/region issue?).');
      _initialized = true;
      return;
    }

    _purchaseSubscription = _storePurchaseStream.listen(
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
    if (!await _storeIsAvailable()) return const [];

    final response = await _storeQuery(kNewSaleProductIds);
    if (response.error != null) {
      _log.warning('queryProductDetails error: ${response.error}');
    }
    if (response.notFoundIDs.isNotEmpty) {
      _log.warning('Products not found: ${response.notFoundIDs}');
    }

    final unexpected = response.productDetails
        .where((details) => !isNewSaleProductId(details.id))
        .map((details) => details.id)
        .toSet();
    if (unexpected.isNotEmpty) {
      throw StateError('Store returned non-new-sale product IDs.');
    }

    final products =
        response.productDetails.map(_toSubscriptionProduct).toList()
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
    if (!isNewSaleProductId(product.id)) {
      return const PurchaseError('Bu ürün yeni satış için kullanılamaz.');
    }
    if (!isStoreSupported) {
      return const PurchaseError('Bu platformda satın alma desteklenmiyor.');
    }
    if (!await _storeIsAvailable()) {
      return const PurchaseError('Mağaza şu anda erişilebilir değil.');
    }

    final response = await _storeQuery({product.id});
    if (response.error != null ||
        response.productDetails.any((p) => p.id != product.id) ||
        response.productDetails.any((p) => !isNewSaleProductId(p.id))) {
      return const PurchaseError('Mağaza ürün doğrulaması başarısız.');
    }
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
    sub = _storePurchaseStream.listen((updates) {
      for (final purchase in updates) {
        if (purchase.productID != product.id) continue;
        switch (purchase.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            _persistEntitlement(product.tier, purchase);
            if (purchase.pendingCompletePurchase) {
              _iap?.completePurchase(purchase);
            }
            if (!completer.isCompleted) {
              completer.complete(
                PurchaseSuccess(product.tier, purchase.purchaseID ?? ''),
              );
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
              completer.complete(
                PurchaseError(
                  purchase.error?.message ?? 'Bilinmeyen satın alma hatası.',
                ),
              );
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

    final launched = await _storeBuy(purchaseParam);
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
    if (!await _storeIsAvailable()) return;
    await _storeRestore();
  }

  /// Internal purchase-stream handler — applies entitlements for
  /// out-of-band events (e.g. parental approval flow on Android).
  Future<void> _onPurchaseUpdate(List<PurchaseDetails> updates) async {
    for (final purchase in updates) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        final tier = tierFromProductId(purchase.productID);
        if (tier != null) {
          await _persistEntitlement(tier, purchase);
        }
        if (purchase.pendingCompletePurchase) {
          await _iap?.completePurchase(purchase);
        }
      }
    }
  }

  @visibleForTesting
  Future<void> debugApplyPurchaseUpdates(List<PurchaseDetails> updates) =>
      _onPurchaseUpdate(updates);

  Future<void> _persistEntitlement(
    SubscriptionTier tier,
    PurchaseDetails purchase,
  ) async {
    final revision = BackupLifecycle.revision;
    if (BackupLifecycle.isWiping) return;
    // Default subscription duration; the source of truth for the actual
    // expiration date is the receipt verified server-side. The Hive cache
    // here is best-effort offline state.
    final expiresAt = DateTime.now().add(_durationFor(purchase.productID));
    await const PremiumService().activatePremium(
      transactionId: purchase.purchaseID ?? '',
      expiresAt: expiresAt,
      // NOT verified: everything known here came from the platform SDK on this
      // device, and the expiry above is a client-side guess. The grant is kept
      // for UX — a user who has just paid must not be told they are not
      // premium while a webhook crosses the network — but it is recorded as
      // unconfirmed until reconcileFromServer sees the row the webhook wrote.
      verified: false,
      subscriptionTier: tier.name,
      subscriptionProductId: purchase.productID,
    );
    // All entitlement fields were written together into the initiating scope.
    // Its delayed completion must not announce a tier for a new account/wipe.
    if (BackupLifecycle.isWiping || BackupLifecycle.revision != revision) return;
    _statusController.add(tier);
  }

  Duration _durationFor(String productId) {
    // Offline yetki önbelleği için kaba süre; gerçek bitiş tarihi sunucu
    // tarafında doğrulanan makbuzdur. Yıllıkta artık yıl payı için 366.
    return periodFromProductId(productId) == SubscriptionPeriod.yearly
        ? const Duration(days: 366)
        : const Duration(days: 31);
  }

  /// Ürün kimliği → tier. Bilinmeyen kimlikte `null` — uydurma tier üretilmez.
  static SubscriptionTier? tierFromProductId(String id) {
    if (id == kPremiumMonthlyId || id == kPremiumYearlyId) {
      return SubscriptionTier.pro;
    }
    if (id == _kPlusMonthlyId) return SubscriptionTier.plus;
    if (id == _kProMonthlyId || id == _kProYearlyId) {
      return SubscriptionTier.pro;
    }
    return null;
  }

  /// Ürün kimliği → periyot, SONEKTEN türetilir (L-077/L-081: id'ye
  /// bakmayan sabit `monthly`, yıllık SKU açıldığı gün yanlış fiyat
  /// etiketi üretiyordu).
  static SubscriptionPeriod periodFromProductId(String id) {
    return id.endsWith('.yearly')
        ? SubscriptionPeriod.yearly
        : SubscriptionPeriod.monthly;
  }

  SubscriptionProduct _toSubscriptionProduct(ProductDetails details) {
    if (!isNewSaleProductId(details.id)) {
      throw StateError('Legacy product cannot be converted for new sale.');
    }
    final tier = tierFromProductId(details.id)!;
    final period = periodFromProductId(details.id);
    return SubscriptionProduct(
      id: details.id,
      tier: tier,
      period: period,
      title: details.title.isNotEmpty
          ? details.title
          : _defaultTitle(tier, period),
      description: details.description,
      price: details.price,
      currencyCode: details.currencyCode,
      rawPrice: details.rawPrice,
    );
  }

  String _defaultTitle(SubscriptionTier tier, SubscriptionPeriod period) {
    final periodLabel = period == SubscriptionPeriod.yearly
        ? 'Yıllık'
        : 'Aylık';
    return 'LifeOS Premium — $periodLabel';
  }

  Future<void> dispose() async {
    await _purchaseSubscription?.cancel();
    await _statusController.close();
  }
}

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  final service = SubscriptionService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Async provider for product list — consumed by the paywall UI.
final subscriptionProductsProvider = FutureProvider<List<SubscriptionProduct>>((
  ref,
) async {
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
