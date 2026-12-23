import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart'
    show GooglePlayPurchaseDetails;
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart'
    show AppStorePurchaseDetails, SK2PurchaseDetails;
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/purchase_verification.dart';
import 'package:lifeos/core/services/scope_service.dart';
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
/// Only the monthly plan is sold. Yearly plans and the one-time lifetime
/// purchase exist for the people who hold one. Prices and trial eligibility come
/// only from App Store Connect / Play Console and are never hard-coded here.
enum SubscriptionPeriod { monthly, yearly, lifetime }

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

/// Captured before store work or at stream arrival, never during queued work.
final class _StoreOwner {
  _StoreOwner()
    : scope = ScopeService.currentScope(),
      userId = ScopeService.currentUserId(),
      revision = BackupLifecycle.revision;

  final String scope;
  final String? userId;
  final int revision;

  /// Purchases the server already answered in this restore. The store may
  /// deliver one twice; one restore asks once.
  final checked = <String>{};

  /// The server could not be reached in this restore; the rest is not asked.
  bool unreachable = false;
}

final class _PurchaseOperation {
  _PurchaseOperation(this.owner, this.productId);

  final _StoreOwner owner;
  final String productId;
  final result = Completer<PurchaseResult>();
  final launched = Completer<bool>();
  final transactionIdentities = <String>{};
  Timer? timeout;
  bool nativeLaunchAccepted = false;
  bool retired = false;
}

final class _StoreEvent {
  const _StoreEvent(
    this.purchase,
    this.operation,
    this.restoreOwner,
    this.arrivalOwner,
  );

  final PurchaseDetails purchase;
  final _PurchaseOperation? operation;
  final _StoreOwner? restoreOwner;
  // An unsolicited approval can only verify against the account/lifetime in
  // which it arrived. This snapshot is not proof of transaction ownership.
  final _StoreOwner arrivalOwner;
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
/// Receipts are validated on the server (App Store Server API + Google Play
/// Developer API): the store webhooks write the `subscriptions` rows, and a
/// restore that no row of this account answers asks the server to check and
/// bind the purchase ([PurchaseVerifier]).
class SubscriptionService {
  SubscriptionService({
    InAppPurchase? iap,
    PremiumService? premiumService,
    this._verifier = const PurchaseVerifier(),
    this._refusals,
  }) : _iap = iap ?? InAppPurchase.instance,
       _premium = premiumService ?? const PremiumService(),
       _testPurchaseStream = null,
       _testIsAvailable = null,
       _testQueryProductDetails = null,
       _testBuyNonConsumable = null,
       _testRestorePurchases = null,
       _testCompletePurchase = null,
       _purchaseTimeout = const Duration(minutes: 5);

  @visibleForTesting
  SubscriptionService.testStore({
    required Stream<List<PurchaseDetails>> purchaseStream,
    required Future<bool> Function() isAvailable,
    required Future<ProductDetailsResponse> Function(Set<String>)
    queryProductDetails,
    required Future<bool> Function(PurchaseParam) buyNonConsumable,
    required Future<void> Function() restorePurchases,
    PremiumService? premiumService,
    Future<void> Function(PurchaseDetails)? completePurchase,
    this._verifier,
    this._refusals,
    Duration purchaseTimeout = const Duration(minutes: 5),
  }) : _iap = null,
       _premium = premiumService ?? const PremiumService(),
       _testPurchaseStream = purchaseStream,
       _testIsAvailable = isAvailable,
       _testQueryProductDetails = queryProductDetails,
       _testBuyNonConsumable = buyNonConsumable,
       _testRestorePurchases = restorePurchases,
       _testCompletePurchase = completePurchase,
       // External test fixtures need this public named parameter; the field
       // stays private because production uses the fixed five-minute timeout.
       // ignore: prefer_initializing_formals
       _purchaseTimeout = purchaseTimeout;

  final InAppPurchase? _iap;
  final PremiumService _premium;
  final PurchaseVerifier? _verifier;
  final RestoreRefusals? _refusals;
  final Stream<List<PurchaseDetails>>? _testPurchaseStream;
  final Future<bool> Function()? _testIsAvailable;
  final Future<ProductDetailsResponse> Function(Set<String>)?
  _testQueryProductDetails;
  final Future<bool> Function(PurchaseParam)? _testBuyNonConsumable;
  final Future<void> Function()? _testRestorePurchases;
  final Future<void> Function(PurchaseDetails)? _testCompletePurchase;
  final Duration _purchaseTimeout;
  final _log = Logger('SubscriptionService');
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  Future<void>? _initializing;
  Future<void> _eventTail = Future<void>.value();
  final _operations = <String, _PurchaseOperation>{};
  // Keep retired bindings for this service lifetime. A repeated old pending
  // transaction must never borrow a later operation for the same product.
  final _transactionOperations = <String, _PurchaseOperation>{};
  // A native launch can outlive its account before it delivers any ID/token.
  // Keep each operation and its owner/revision while acceptance is unknown.
  final _retiredUnidentifiedOperations = <String, Set<_PurchaseOperation>>{};
  final _unownedTransactions = <String>{};
  final _appliedTransactions = <String, _StoreOwner>{};
  final _verifiedTransactions = <String>{};
  final _completedTransactions = <String>{};
  _StoreOwner? _restoreOwner;
  bool _disposed = false;

  final _statusController = StreamController<SubscriptionTier>.broadcast();

  /// Stream of subscription tier changes — UI components subscribe to react
  /// to entitlement updates without polling.
  Stream<SubscriptionTier> get tierStream => _statusController.stream;

  // ── Product IDs (must match App Store Connect & Play Console) ─────────────
  // Güncel fiyatlar App Store Connect / Play Console'da yönetilir (kodda
  // sabit fiyat yok; UI store'dan gelen fiyatı gösterir).
  //
  // The monthly Premium ID is the sole new-sale catalog. Every other ID stays
  // in a separate restore/migration registry and must never cross into query,
  // render, selection or purchase-initiation paths.
  static const kPremiumMonthlyId = 'lifeos.premium.monthly';
  static const kPremiumYearlyId = 'lifeos.premium.yearly';
  static const _kPlusMonthlyId = 'com.mustafakaankocak.lifeos.plus.monthly';
  static const _kPlusYearlyId = 'com.mustafakaankocak.lifeos.plus.yearly';
  static const _kProMonthlyId = 'com.mustafakaankocak.lifeos.pro.monthly';
  static const _kProYearlyId = 'com.mustafakaankocak.lifeos.pro.yearly';
  static const _kProLifetimeId = 'com.mustafakaankocak.lifeos.pro.lifetime';

  /// The only products that may be queried, rendered, selected or purchased.
  static const Set<String> kNewSaleProductIds = {kPremiumMonthlyId};

  /// Products recognized solely for restore and migration: their holders keep
  /// them, nobody can start one.
  static const Set<String> kLegacyRestoreProductIds = {
    kPremiumYearlyId,
    _kPlusMonthlyId,
    _kPlusYearlyId,
    _kProMonthlyId,
    _kProYearlyId,
    _kProLifetimeId,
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

  Future<void> _storeComplete(PurchaseDetails purchase) =>
      _testCompletePurchase?.call(purchase) ??
      _iap?.completePurchase(purchase) ??
      Future<void>.value();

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
  Future<void> initialize() {
    if (_disposed || _initialized) return Future<void>.value();
    return _initializing ??= _initializeStore().whenComplete(() {
      _initializing = null;
    });
  }

  Future<void> _initializeStore() async {
    if (!isStoreSupported) {
      _log.info('Subscription: store not supported on this platform.');
      _initialized = true;
      return;
    }

    final available = await _storeIsAvailable();
    if (_disposed) return;
    if (!available) {
      _log.warning('Subscription: store unavailable (sandbox/region issue?).');
      // A transient boot failure must remain retryable from the paywall.
      return;
    }

    late StreamSubscription<List<PurchaseDetails>> subscription;
    subscription = _storePurchaseStream.listen(
      _queuePurchaseUpdates,
      onError: (Object e, StackTrace s) {
        _log.severe('Subscription stream error', e, s);
      },
      onDone: () {
        if (identical(_purchaseSubscription, subscription)) {
          _purchaseSubscription = null;
          _initialized = false;
        }
      },
    );
    _purchaseSubscription = subscription;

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
    final owner = _StoreOwner();
    if (!isNewSaleProductId(product.id)) {
      return const PurchaseError('Bu ürün yeni satış için kullanılamaz.');
    }
    if (!isStoreSupported) {
      return const PurchaseError('Bu platformda satın alma desteklenmiyor.');
    }
    if (!_ownerIsCurrent(owner)) return _retiredPurchase;
    await initialize();
    if (!_ownerIsCurrent(owner)) return _retiredPurchase;
    if (!_initialized) {
      return const PurchaseError('Mağaza şu anda erişilebilir değil.');
    }

    final outstanding = _operations[product.id];
    if (outstanding != null) {
      return _ownerIsCurrent(outstanding.owner)
          ? const PurchasePending()
          : _retiredPurchase;
    }

    final response = await _storeQuery({product.id});
    if (!_ownerIsCurrent(owner)) return _retiredPurchase;
    if (response.error != null ||
        response.productDetails.any((p) => p.id != product.id) ||
        response.productDetails.any((p) => !isNewSaleProductId(p.id))) {
      return const PurchaseError('Mağaza ürün doğrulaması başarısız.');
    }
    if (response.productDetails.isEmpty) {
      return const PurchaseError('Mağaza ürün doğrulaması başarısız.');
    }
    final details = response.productDetails.first;

    // Link the purchase to the authenticated Supabase user so the store
    // webhooks (apple-asn-v2 / google-rtdn) can resolve `user_id`:
    //   * iOS:     applicationUserName → appAccountToken on the verified JWS
    //              transaction (must be a UUID — Supabase auth.users.id is one).
    //   * Android: applicationUserName → obfuscatedExternalAccountId on the
    //              SubscriptionPurchaseV2 API response.
    // Without this the webhook upserts the subscription row with user_id=NULL
    // and the purchase cannot be attributed to a user. Null when signed out —
    // the purchase still completes; the founder can backfill via the dashboard.
    final client = SupabaseService.clientOrNull;
    if (client != null && client.auth.currentUser?.id != owner.userId) {
      return _retiredPurchase;
    }
    final purchaseParam = PurchaseParam(
      productDetails: details,
      applicationUserName: owner.userId,
    );

    // The single stream handler owns both interactive and pending completion.
    // A second same-product operation cannot replace an unresolved owner.
    final concurrent = _operations[product.id];
    if (concurrent != null) {
      return _ownerIsCurrent(concurrent.owner)
          ? const PurchasePending()
          : _retiredPurchase;
    }
    final operation = _PurchaseOperation(owner, product.id);
    _operations[product.id] = operation;
    unawaited(_launchPurchase(operation, purchaseParam));
    return operation.result.future;
  }

  Future<void> _launchPurchase(
    _PurchaseOperation operation,
    PurchaseParam purchaseParam,
  ) async {
    try {
      final launched = await _storeBuy(purchaseParam);
      operation.nativeLaunchAccepted = launched;
      if (!operation.launched.isCompleted) {
        operation.launched.complete(launched);
      }
      if (!launched) {
        _forgetUnacceptedLaunch(operation);
        _finishOperation(
          operation,
          const PurchaseError('Mağaza penceresi açılamadı.'),
        );
      } else if (operation.retired || !_ownerIsCurrent(operation.owner)) {
        _finishOperation(operation, _retiredPurchase);
      } else if (!operation.result.isCompleted) {
        operation.timeout = Timer(_purchaseTimeout, () {
          _finishOperation(
            operation,
            const PurchaseError('Satın alma zaman aşımına uğradı.'),
          );
        });
      }
    } catch (_) {
      if (!operation.launched.isCompleted) operation.launched.complete(false);
      _forgetUnacceptedLaunch(operation);
      _finishOperation(
        operation,
        const PurchaseError('Mağaza penceresi açılamadı.'),
      );
    }
  }

  /// Restore historical purchases for a returning user (e.g. after reinstall
  /// or device migration). Required by App Store Review Guideline 3.1.1.
  Future<void> restorePurchases() async {
    if (!isStoreSupported) return;
    final owner = _StoreOwner();
    if (!_ownerIsCurrent(owner)) return;
    await initialize();
    if (!_ownerIsCurrent(owner)) return;
    if (!_initialized) throw StateError('Mağaza şu anda erişilebilir değil.');
    _restoreOwner = owner;
    _refusals?.restoreStarted();
    try {
      await _storeRestore();
    } catch (_) {
      if (identical(_restoreOwner, owner)) _restoreOwner = null;
      rethrow;
    }
    // This drains delivered events, not a receipt-verification promise. Later
    // restored events still have to prove their owner through the server row.
    await _eventTail;
  }

  static const _retiredPurchase = PurchaseError(
    'Satın alma başlatılan hesap oturumunda tamamlanamadı.',
  );

  bool _ownerIsCurrent(_StoreOwner owner) {
    final client = SupabaseService.clientOrNull;
    return !_disposed &&
        !BackupLifecycle.isWiping &&
        BackupLifecycle.revision == owner.revision &&
        ScopeService.currentScope() == owner.scope &&
        (client == null || client.auth.currentUser?.id == owner.userId);
  }

  void _finishOperation(_PurchaseOperation operation, PurchaseResult result) {
    if ((operation.nativeLaunchAccepted || !operation.launched.isCompleted) &&
        operation.transactionIdentities.isEmpty &&
        !_disposed) {
      // Even a timeout in the original account can leave a later first native
      // delivery outstanding. An unknown acceptance reply is ambiguous too.
      _retiredUnidentifiedOperations
          .putIfAbsent(
            operation.productId,
            () => Set<_PurchaseOperation>.identity(),
          )
          .add(operation);
    }
    operation.retired = true;
    operation.timeout?.cancel();
    if (identical(_operations[operation.productId], operation)) {
      _operations.remove(operation.productId);
    }
    if (!operation.result.isCompleted) operation.result.complete(result);
  }

  void _forgetUnacceptedLaunch(_PurchaseOperation operation) {
    if (operation.nativeLaunchAccepted) return;
    final retired = _retiredUnidentifiedOperations[operation.productId];
    if (retired == null) return;
    // Remove only this definitive failure. Another accepted launch for the
    // same account and revision must keep its ambiguity record.
    retired.remove(operation);
    if (retired.isEmpty) {
      _retiredUnidentifiedOperations.remove(operation.productId);
    }
  }

  String? _transactionKey(PurchaseDetails purchase) {
    final id = purchase.purchaseID;
    final token = _googlePurchaseToken(purchase);
    final identity = id != null && id.isNotEmpty ? id : token;
    return identity == null || identity.isEmpty
        ? null
        : '${purchase.productID}:$identity';
  }

  String? _googlePurchaseToken(PurchaseDetails purchase) {
    final verification = purchase.verificationData;
    return verification.source == 'google_play' &&
            verification.serverVerificationData.isNotEmpty
        ? verification.serverVerificationData
        : null;
  }

  String? _nativeAccountId(PurchaseDetails purchase) {
    final String? accountId;
    if (purchase is GooglePlayPurchaseDetails) {
      accountId = purchase.billingClientPurchase.obfuscatedAccountId;
    } else if (purchase is AppStorePurchaseDetails) {
      accountId = purchase.skPaymentTransaction.payment.applicationUsername;
    } else if (purchase is SK2PurchaseDetails) {
      accountId = purchase.appAccountToken;
    } else {
      accountId = null;
    }
    // Supabase UIDs are UUIDs; StoreKit may change their letter casing.
    return accountId == null || accountId.isEmpty
        ? null
        : accountId.toLowerCase();
  }

  bool _canAttributePurchase(
    PurchaseDetails purchase,
    _PurchaseOperation operation, {
    required bool hasTransactionOwner,
  }) {
    final accountId = _nativeAccountId(purchase);
    if (accountId != null &&
        accountId != operation.owner.userId?.toLowerCase()) {
      return false;
    }
    if (hasTransactionOwner) return true;

    // A same-lifetime retry cannot grant a different app account. Keep its
    // records so a later scope or revision change still makes them ambiguous.
    final retired = _retiredUnidentifiedOperations[operation.productId]?.where(
      (previous) => !_sameOwnerLifetime(previous.owner, operation.owner),
    );
    if (retired == null || retired.isEmpty) return true;
    if (accountId == null) return false;
    // A UID proves the account, not a new auth revision. A first delivery
    // from an unidentified old A launch cannot claim a fresh A -> B -> A buy.
    return !retired.any(
      (previous) => previous.owner.userId?.toLowerCase() == accountId,
    );
  }

  bool _sameOwnerLifetime(_StoreOwner first, _StoreOwner second) =>
      first.scope == second.scope &&
      first.userId == second.userId &&
      first.revision == second.revision;

  Set<String> _transactionIdentities(PurchaseDetails purchase) {
    final token = _googlePurchaseToken(purchase);
    return {
      if (purchase.purchaseID?.isNotEmpty == true)
        '${purchase.productID}:id:${purchase.purchaseID}',
      // StoreKit 1's app receipt contains multiple transactions. Even StoreKit
      // 2 needs no receipt alias here: Apple's transaction ID is sufficient.
      if (token != null) '${purchase.productID}:token:$token',
    };
  }

  Future<void> _queuePurchaseUpdates(List<PurchaseDetails> updates) {
    // Capture at arrival: a queued pre-launch event must not borrow an
    // operation added before this asynchronous queue reaches it.
    final arrivalOwner = _StoreOwner();
    final events = [
      for (final purchase in updates)
        _StoreEvent(
          purchase,
          _operations[purchase.productID],
          _restoreOwner,
          arrivalOwner,
        ),
    ];
    return _eventTail = _eventTail.then((_) async {
      for (final event in events) {
        try {
          await _handleStoreEvent(event);
        } catch (_) {
          final operation = event.operation;
          if (operation != null) {
            _finishOperation(
              operation,
              const PurchaseError('Satın alma doğrulanırken hata oluştu.'),
            );
          }
          _log.warning('Subscription event could not be applied.');
        }
      }
    });
  }

  Future<void> _completeOnce(PurchaseDetails purchase, String? key) async {
    final identities = _transactionIdentities(purchase);
    if (!purchase.pendingCompletePurchase) return;
    if (identities.any(_completedTransactions.contains) ||
        (key != null && _completedTransactions.contains(key))) {
      _completedTransactions.addAll(identities);
      if (key != null) _completedTransactions.add(key);
      return;
    }
    await _storeComplete(purchase);
    _completedTransactions.addAll(identities);
    if (key != null) _completedTransactions.add(key);
  }

  Future<void> _handleStoreEvent(_StoreEvent event) async {
    if (_disposed) return;
    final purchase = event.purchase;
    final tier = tierFromProductId(purchase.productID);
    if (tier == null) return;
    final key = _transactionKey(purchase);
    final identities = _transactionIdentities(purchase);
    if (purchase.status != PurchaseStatus.restored &&
        identities.any(_unownedTransactions.contains)) {
      _unownedTransactions.addAll(identities);
      if (purchase.status == PurchaseStatus.purchased) {
        await _reconcileUnownedPurchase(event, key);
      }
      return;
    }
    final appliedOwner = identities
        .map((identity) => _appliedTransactions[identity])
        .whereType<_StoreOwner>()
        .firstOrNull;
    if (purchase.status == PurchaseStatus.restored) {
      final owner = event.restoreOwner ?? event.operation?.owner;
      if (owner == null || !_ownerIsCurrent(owner)) return;
      if (identical(appliedOwner, owner) &&
          identities.any(_verifiedTransactions.contains)) {
        await _completeOnce(purchase, key);
        return;
      }
      final operation = event.operation;
      if (operation != null && !await operation.launched.future) return;
      // A restore must still reach the verified path after an earlier
      // optimistic purchase. Retired native bindings cannot claim ownership.
      final verified =
          await _applyVerifiedPurchase(purchase, owner, key) ||
          (identical(owner, event.restoreOwner) &&
              await _checkRestoredPurchase(purchase, owner, key));
      if (operation != null && !operation.retired) {
        _finishOperation(
          operation,
          verified
              ? PurchaseSuccess(tier, purchase.purchaseID ?? '')
              : const PurchaseError('Satın alma bu hesap için doğrulanamadı.'),
        );
      }
      return;
    }
    if (appliedOwner != null) {
      // Remember an observed order ID even when its token was first seen in a
      // retired lifetime, so a later ID-only replay cannot borrow a new owner.
      for (final identity in identities) {
        _appliedTransactions.putIfAbsent(identity, () => appliedOwner);
      }
      if (_ownerIsCurrent(appliedOwner)) await _completeOnce(purchase, key);
      return;
    }

    final boundOperations = identities
        .map((identity) => _transactionOperations[identity])
        .whereType<_PurchaseOperation>()
        .toSet();
    if (boundOperations.length > 1) return;
    final boundOperation = boundOperations.firstOrNull;
    final operation = boundOperation ?? event.operation;
    if (operation != null) {
      if (!_canAttributePurchase(
        purchase,
        operation,
        hasTransactionOwner: boundOperation != null,
      )) {
        _unownedTransactions.addAll(identities);
        return;
      }
      if (operation.transactionIdentities.isNotEmpty &&
          identities.isNotEmpty &&
          !identities.any(operation.transactionIdentities.contains)) {
        _unownedTransactions.addAll(identities);
        return;
      }
      // Learn the terminal ID under the initiating owner even if its lifetime
      // already ended. Its next delivery cannot borrow a newer operation.
      operation.transactionIdentities.addAll(identities);
      for (final identity in identities) {
        _transactionOperations[identity] = operation;
      }
      if (operation.retired || !_ownerIsCurrent(operation.owner)) {
        _finishOperation(operation, _retiredPurchase);
        return;
      }
      if (!await operation.launched.future ||
          operation.retired ||
          !_ownerIsCurrent(operation.owner)) {
        return;
      }
      // A pending Google purchase can have only its token; approval then adds
      // an order ID. Preserve both identities under the same captured owner.
      switch (purchase.status) {
        case PurchaseStatus.pending:
          operation.timeout?.cancel();
          if (!operation.result.isCompleted) {
            operation.result.complete(const PurchasePending());
          }
          return;
        case PurchaseStatus.canceled:
          await _completeOnce(purchase, key);
          _finishOperation(operation, const PurchaseCancelled());
          return;
        case PurchaseStatus.error:
          await _completeOnce(purchase, key);
          _finishOperation(
            operation,
            PurchaseError(
              purchase.error?.message ?? 'Bilinmeyen satın alma hatası.',
            ),
          );
          return;
        case PurchaseStatus.purchased:
          if (identities.isEmpty) {
            _finishOperation(
              operation,
              const PurchaseError('Satın alma işlemi tanımlanamadı.'),
            );
            return;
          }
          final persisted = await _persistEntitlement(
            tier,
            purchase,
            operation.owner,
          );
          if (!persisted) {
            _finishOperation(operation, _retiredPurchase);
            return;
          }
          for (final identity in operation.transactionIdentities) {
            _appliedTransactions[identity] = operation.owner;
          }
          await _completeOnce(purchase, key);
          _finishOperation(
            operation,
            _ownerIsCurrent(operation.owner)
                ? PurchaseSuccess(tier, purchase.purchaseID ?? '')
                : _retiredPurchase,
          );
          return;
        case PurchaseStatus.restored:
          // Handled above through the current-owner verified path.
          return;
      }
    }

    if (purchase.status == PurchaseStatus.purchased ||
        purchase.status == PurchaseStatus.pending) {
      _unownedTransactions.addAll(identities);
    }
    if (purchase.status == PurchaseStatus.purchased) {
      await _reconcileUnownedPurchase(event, key);
    }
  }

  Future<void> _reconcileUnownedPurchase(_StoreEvent event, String? key) async {
    // Ask-to-Buy/Play approvals can arrive after a process restart, when no
    // initiating operation survives. Require the server's exact ownership
    // evidence; neither the open account nor a native SKU can grant access.
    if (!_ownerIsCurrent(event.arrivalOwner)) return;
    try {
      await _applyVerifiedPurchase(event.purchase, event.arrivalOwner, key);
    } catch (_) {
      // Native acknowledgement may fail after the verified cache was written.
      // A replay retries completion; an unrelated interactive buy stays live.
      _log.warning('Unsolicited subscription event could not be completed.');
    }
  }

  /// No row of this account answers a purchase the user asked to restore: it
  /// was bought signed out, before purchases carried an account, or its store
  /// notification never arrived. The server checks it with the store and binds
  /// it at most once; then the row is read like any other. A refusal is told to
  /// the user and leaves the present entitlement as it is.
  Future<bool> _checkRestoredPurchase(
    PurchaseDetails purchase,
    _StoreOwner owner,
    String? key,
  ) async {
    final verifier = _verifier;
    if (verifier == null || !_ownerIsCurrent(owner)) return false;
    final identities = _transactionIdentities(purchase);
    if (identities.isEmpty || identities.any(owner.checked.contains)) {
      return false;
    }
    owner.checked.addAll(identities);

    final userId = owner.userId;
    if (userId == null) {
      _refusals?.add(RestoreRefusal.signIn);
      return false;
    }
    final account = _nativeAccountId(purchase);
    if (account != null && account != userId.toLowerCase()) {
      _refusals?.add(RestoreRefusal.otherAccount);
      return false;
    }
    // Without a connection every purchase would wait for its own time limit.
    if (owner.unreachable) {
      _refusals?.add(RestoreRefusal.unreachable);
      return false;
    }
    final check = await verifier.check(purchase);
    if (!_ownerIsCurrent(owner)) return false;
    var refusal = check.refusal;
    // An answer that was lost on the way can still have bound the purchase, so
    // the row is read again before "could not check".
    if (refusal == null || refusal == RestoreRefusal.unreachable) {
      if (await _applyVerifiedPurchase(purchase, owner, key, check: check)) {
        return true;
      }
      if (!_ownerIsCurrent(owner)) return false;
      owner.unreachable = check.noAnswer;
      refusal ??= check.active
          ? RestoreRefusal.unreachable
          : RestoreRefusal.notConfirmed;
    }
    _refusals?.add(refusal);
    return false;
  }

  Future<bool> _applyVerifiedPurchase(
    PurchaseDetails purchase,
    _StoreOwner owner,
    String? key, {
    PurchaseCheck? check,
  }) async {
    final verified = await _premium.reconcilePurchaseFromServer(
      // The server may know a later product or transaction of this purchase.
      productId: check?.productId ?? purchase.productID,
      transactionId: purchase.purchaseID ?? '',
      receiptTransactionId:
          _googlePurchaseToken(purchase) ?? check?.originalTransactionId,
      isCurrent: () => _ownerIsCurrent(owner),
    );
    if (!verified || !_ownerIsCurrent(owner)) return false;
    final identities = _transactionIdentities(purchase);
    _unownedTransactions.removeAll(identities);
    _verifiedTransactions.addAll(identities);
    for (final identity in identities) {
      _appliedTransactions[identity] = owner;
    }
    try {
      await _completeOnce(purchase, key);
    } finally {
      // Verified access is visible even when acknowledgement needs a replay.
      // Native completion can itself span an account transition, so recheck
      // the captured lifetime before publishing a tier, including on failure.
      if (_ownerIsCurrent(owner)) {
        // The stored right, not this purchase: a better one may have stayed.
        final tier = switch (_premium.currentTier) {
          PremiumTier.pro => SubscriptionTier.pro,
          PremiumTier.plus => SubscriptionTier.plus,
          _ => null,
        };
        if (tier != null) _statusController.add(tier);
      }
    }
    return _ownerIsCurrent(owner);
  }

  @visibleForTesting
  Future<void> debugApplyPurchaseUpdates(List<PurchaseDetails> updates) =>
      _queuePurchaseUpdates(updates);

  Future<bool> _persistEntitlement(
    SubscriptionTier tier,
    PurchaseDetails purchase,
    _StoreOwner owner,
  ) async {
    if (!_ownerIsCurrent(owner)) return false;
    // Default subscription duration; the source of truth for the actual
    // expiration date is the receipt verified server-side. The Hive cache
    // here is best-effort offline state.
    final expiresAt = fallbackExpiry(purchase.productID);
    await _premium.activatePremium(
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
    if (!_ownerIsCurrent(owner)) return false;
    _statusController.add(tier);
    return true;
  }

  /// Offline yetki önbelleği için bitiş, sunucu tarih vermediğinde; gerçek bitiş
  /// tarihi sunucu tarafında doğrulanan makbuzdur. Yıllıkta artık yıl payı için
  /// 366. Ömür boyu alım bitmez: onu yalnız iade kapatır.
  static DateTime fallbackExpiry(String? productId) => switch (productId == null
      ? null
      : periodFromProductId(productId)) {
    SubscriptionPeriod.lifetime => DateTime.utc(9999),
    SubscriptionPeriod.yearly => DateTime.now().add(const Duration(days: 366)),
    _ => DateTime.now().add(const Duration(days: 31)),
  };

  /// Ürün kimliği → tier. Bilinmeyen kimlikte `null` — uydurma tier üretilmez.
  static SubscriptionTier? tierFromProductId(String id) {
    if (id == kPremiumMonthlyId || id == kPremiumYearlyId) {
      return SubscriptionTier.pro;
    }
    if (id == _kPlusMonthlyId || id == _kPlusYearlyId) {
      return SubscriptionTier.plus;
    }
    if (id == _kProMonthlyId || id == _kProYearlyId || id == _kProLifetimeId) {
      return SubscriptionTier.pro;
    }
    return null;
  }

  /// Ürün kimliği → periyot, SONEKTEN türetilir (L-077/L-081: id'ye
  /// bakmayan sabit `monthly`, yıllık SKU açıldığı gün yanlış fiyat
  /// etiketi üretiyordu).
  static SubscriptionPeriod periodFromProductId(String id) {
    if (id.endsWith('.lifetime')) return SubscriptionPeriod.lifetime;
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
          : 'LifeOS Premium — Aylık',
      description: details.description,
      price: details.price,
      currencyCode: details.currencyCode,
      rawPrice: details.rawPrice,
    );
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _restoreOwner = null;
    for (final operation in _operations.values.toList()) {
      if (!operation.launched.isCompleted) operation.launched.complete(false);
      _finishOperation(operation, _retiredPurchase);
    }
    await _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    await _statusController.close();
  }
}

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  final service = SubscriptionService(
    refusals: ref.watch(restoreRefusalsProvider),
  );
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
