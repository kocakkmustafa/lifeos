import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

const _monthly = SubscriptionProduct(
  id: SubscriptionService.kPremiumMonthlyId,
  tier: SubscriptionTier.pro,
  period: SubscriptionPeriod.monthly,
  title: 'Premium',
  description: '',
  price: r'$9.99',
  currencyCode: 'USD',
  rawPrice: 9.99,
);

PurchaseDetails _event(
  PurchaseStatus status, {
  String? transaction = 'tx-a',
  String token = '',
  String source = 'google_play',
  bool complete = false,
}) => PurchaseDetails(
  purchaseID: transaction,
  productID: SubscriptionService.kPremiumMonthlyId,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: token,
    source: source,
  ),
  transactionDate: '1',
  status: status,
)..pendingCompletePurchase = complete;

Future<void> _drainEvents() => Future<void>(() {});

/// Makes the service's purchase-timeout timer manual instead of wall-clock.
///
/// The service arms `Timer(purchaseTimeout, …)` once the native launch is
/// accepted. With a real 100 ms timeout the timer also covered the *retry* in
/// these tests: any stall above 100 ms between the retry launch and the
/// delivered purchase event (a loaded full-suite run) ended the retry with
/// `PurchaseError` before the event arrived (LIFE-222). Timers of exactly
/// [duration] created inside [run] are recorded; the test fires the ones it
/// wants to expire. Other timers pass through to the real zone.
class _ManualPurchaseTimers {
  _ManualPurchaseTimers(this.duration);

  final Duration duration;
  final _timers = <_ManualTimer>[];

  T run<T>(T Function() body) => runZoned(
    body,
    zoneSpecification: ZoneSpecification(
      createTimer: (self, parent, zone, requested, callback) {
        if (requested != duration) {
          return parent.createTimer(zone, requested, callback);
        }
        final timer = _ManualTimer(callback);
        _timers.add(timer);
        return timer;
      },
    ),
  );

  /// Waits (bounded) until the [index]-th purchase timer exists, then expires it.
  Future<void> fire(int index) async {
    final waited = Stopwatch()..start();
    while (_timers.length <= index) {
      if (waited.elapsed > const Duration(seconds: 3)) {
        throw TestFailure('Purchase timeout timer #$index was never armed');
      }
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    _timers[index].fire();
  }
}

class _ManualTimer implements Timer {
  _ManualTimer(this._callback);

  final void Function() _callback;
  bool _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    _callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

// Typed native value fixtures from locked Android 0.5.0 / StoreKit 0.4.10.
// No native call or receipt verification is performed by these constructors.
PurchaseDetails _nativeEvent(
  String platform,
  String transaction,
  String? account,
) {
  const id = SubscriptionService.kPremiumMonthlyId;
  if (platform == 'google') {
    return GooglePlayPurchaseDetails.fromPurchase(
      PurchaseWrapper(
        orderId: transaction,
        packageName: 'com.mustafakaankocak.lifeos',
        purchaseTime: 1,
        purchaseToken: 'token-$transaction',
        signature: 'fixture-signature',
        products: const [id],
        isAutoRenewing: true,
        originalJson: '{}',
        isAcknowledged: false,
        purchaseState: PurchaseStateWrapper.purchased,
        obfuscatedAccountId: account,
      ),
    ).single;
  }
  if (platform == 'sk1') {
    return AppStorePurchaseDetails.fromSKTransaction(
      SKPaymentTransactionWrapper(
        payment: SKPaymentWrapper(
          productIdentifier: id,
          applicationUsername: account,
        ),
        transactionState: SKPaymentTransactionStateWrapper.purchased,
        transactionIdentifier: transaction,
        transactionTimeStamp: 1,
      ),
      'shared-apple-app-receipt',
    );
  }
  return SK2PurchaseDetails(
    productID: id,
    purchaseID: transaction,
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: 'fixture-jws-$transaction',
      source: 'app_store',
    ),
    transactionDate: '1',
    status: PurchaseStatus.purchased,
    appAccountToken: account,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late StreamController<List<PurchaseDetails>> updates;
  late Completer<void> launched;
  late bool available;
  late bool launchThrows;
  Completer<bool>? launchReply;
  late int completions;
  late bool completionThrows;
  late List<String?> launchedAccounts;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_iap_events_');
    await HiveService.initForTesting(
      directory.path,
      cipher: HiveAesCipher(List.generate(32, (index) => index)),
    );
    ScopeService.setCurrentUserId('user-a');
    SubscriptionService.debugStoreSupportedOverride = true;
    updates = StreamController<List<PurchaseDetails>>.broadcast();
    launched = Completer<void>();
    available = true;
    launchThrows = false;
    launchReply = null;
    completions = 0;
    completionThrows = false;
    launchedAccounts = [];
  });

  tearDown(() async {
    await updates.close();
    SubscriptionService.debugStoreSupportedOverride = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await directory.delete(recursive: true);
  });

  SubscriptionService store({
    Duration purchaseTimeout = const Duration(minutes: 5),
  }) {
    final service = SubscriptionService.testStore(
      purchaseStream: updates.stream,
      isAvailable: () async => available,
      queryProductDetails: (ids) async => ProductDetailsResponse(
        productDetails: [
          for (final id in ids)
            ProductDetails(
              id: id,
              title: 'Premium',
              description: '',
              price: r'$9.99',
              rawPrice: 9.99,
              currencyCode: 'USD',
            ),
        ],
        notFoundIDs: const [],
      ),
      buyNonConsumable: (param) async {
        launchedAccounts.add(param.applicationUserName);
        if (!launched.isCompleted) launched.complete();
        if (launchThrows) throw StateError('fixture launch failure');
        if (launchReply != null) return launchReply!.future;
        return true;
      },
      restorePurchases: () async {},
      purchaseTimeout: purchaseTimeout,
      completePurchase: (_) async {
        completions++;
        if (completionThrows) {
          throw StateError('fixture acknowledgement failure');
        }
      },
    );
    addTearDown(service.dispose);
    return service;
  }

  Future<({Future<PurchaseResult> result})> retireUnseenAAndStartCurrent(
    SubscriptionService service, {
    bool roundtrip = false,
  }) async {
    launchReply = Completer<bool>();
    final original = service.purchase(_monthly);
    await launched.future;
    // No purchase stream event has been received, so no transaction ID/token
    // tombstone can identify A's later first delivery.
    ScopeService.setCurrentUserId('user-b');
    if (roundtrip) ScopeService.setCurrentUserId('user-a');
    launchReply!.complete(true);
    expect(await original, isA<PurchaseError>());
    launchReply = null;
    launched = Completer<void>();
    final next = service.purchase(_monthly);
    await launched.future;
    expect(launchedAccounts, ['user-a', roundtrip ? 'user-a' : 'user-b']);
    return (result: next);
  }

  Future<({Completer<bool> heldLaunch, Future<PurchaseResult> result})>
  retireBeforeLaunchReplyAndStartCurrent(
    SubscriptionService service, {
    bool roundtrip = false,
  }) async {
    final heldLaunch = Completer<bool>();
    launchReply = heldLaunch;
    addTearDown(() async {
      if (!heldLaunch.isCompleted) heldLaunch.complete(true);
      await _drainEvents();
    });
    final original = service.purchase(_monthly);
    await launched.future;
    ScopeService.setCurrentUserId('user-b');
    if (roundtrip) ScopeService.setCurrentUserId('user-a');
    // The old invocation already captured heldLaunch. Future invocations can
    // return independently while its native acceptance reply remains unknown.
    launchReply = null;
    // This ID-less stale delivery takes the real retirement branch before
    // launched.future completes. No transaction binding can identify A yet.
    await service.debugApplyPurchaseUpdates([
      _event(PurchaseStatus.pending, transaction: null),
    ]);
    expect(await original, isA<PurchaseError>());
    expect(heldLaunch.isCompleted, isFalse);
    launched = Completer<void>();
    final next = service.purchase(_monthly);
    await launched.future.timeout(const Duration(seconds: 3));
    expect(launchedAccounts, ['user-a', roundtrip ? 'user-a' : 'user-b']);
    return (heldLaunch: heldLaunch, result: next);
  }

  for (final platform in ['google', 'sk1', 'sk2']) {
    for (final roundtrip in [false, true]) {
      test(
        roundtrip
            ? 'native $platform A first delivery before launch reply cannot claim fresh A-B-A'
            : 'unattributed $platform A first delivery before launch reply cannot claim B',
        () async {
          final service = store();
          final tiers = <SubscriptionTier>[];
          final listener = service.tierStream.listen(tiers.add);
          addTearDown(listener.cancel);
          final next = await retireBeforeLaunchReplyAndStartCurrent(
            service,
            roundtrip: roundtrip,
          );
          var success = false;
          final observed = next.result.then((result) {
            success = result is PurchaseSuccess;
            return result;
          });
          await service.debugApplyPurchaseUpdates([
            _nativeEvent(
              platform,
              'old-A-before-launch-reply',
              roundtrip ? 'user-a' : null,
            ),
          ]);
          expect(next.heldLaunch.isCompleted, isFalse);
          next.heldLaunch.complete(true);
          await _drainEvents();
          expect(HiveService.readEntitlementForScope('user-a'), isNull);
          expect(HiveService.readEntitlementForScope('user-b'), isNull);
          expect(success, isFalse);
          expect(tiers, isEmpty);
          expect(completions, 0);
          await service.dispose();
          expect(await observed, isA<PurchaseError>());
        },
      );
    }

    test(
      'native $platform B purchase succeeds while retired A launch reply is held',
      () async {
        final service = store();
        final next = await retireBeforeLaunchReplyAndStartCurrent(service);
        await service.debugApplyPurchaseUpdates([
          _nativeEvent(platform, 'real-B-before-A-reply', 'user-b'),
        ]);
        expect(await next.result, isA<PurchaseSuccess>());
        expect(next.heldLaunch.isCompleted, isFalse);
        next.heldLaunch.complete(true);
        await _drainEvents();
        expect(HiveService.readEntitlementForScope('user-a'), isNull);
        expect(
          HiveService.readEntitlement()?['premiumTransactionId'],
          'real-B-before-A-reply',
        );
        expect(const PremiumService().isPremium, isTrue);
        expect(const PremiumService().isEntitlementVerified, isFalse);
        expect(completions, 1);
      },
    );
  }

  for (final failedLaunch in ['false', 'throw']) {
    test(
      'retired unresolved $failedLaunch launch releases ambiguity for current B',
      () async {
        final service = store();
        final next = await retireBeforeLaunchReplyAndStartCurrent(service);
        if (failedLaunch == 'false') {
          next.heldLaunch.complete(false);
        } else {
          next.heldLaunch.completeError(StateError('fixture launch failure'));
        }
        await _drainEvents();
        await service.debugApplyPurchaseUpdates([
          _event(
            PurchaseStatus.purchased,
            transaction: 'fresh-B-after-retired-$failedLaunch',
            complete: true,
          ),
        ]);
        expect(await next.result, isA<PurchaseSuccess>());
        expect(HiveService.readEntitlementForScope('user-a'), isNull);
        expect(const PremiumService().isPremium, isTrue);
        expect(const PremiumService().isEntitlementVerified, isFalse);
        expect(completions, 1);
      },
    );
  }

  for (final platform in ['google', 'sk1', 'sk2']) {
    for (final attributed in [true, false]) {
      test(
        attributed
            ? 'first unseen $platform A transaction after held launch cannot claim B'
            : 'unattributed $platform transaction after retired launch stays ambiguous',
        () async {
          final service = store();
          final tiers = <SubscriptionTier>[];
          final listener = service.tierStream.listen(tiers.add);
          addTearDown(listener.cancel);
          final next = await retireUnseenAAndStartCurrent(service);
          var success = false;
          final observed = next.result.then((result) {
            success = result is PurchaseSuccess;
            return result;
          });
          await service.debugApplyPurchaseUpdates([
            _nativeEvent(
              platform,
              'first-unseen-A',
              attributed ? 'user-a' : null,
            ),
          ]);
          await _drainEvents();
          expect(HiveService.readEntitlementForScope('user-a'), isNull);
          expect(HiveService.readEntitlementForScope('user-b'), isNull);
          expect(success, isFalse);
          expect(tiers, isEmpty);
          expect(completions, 0);
          await service.dispose();
          expect(await observed, isA<PurchaseError>());
        },
      );
    }

    test(
      'first unseen $platform A transaction cannot claim a fresh A-B-A revision',
      () async {
        final service = store();
        final tiers = <SubscriptionTier>[];
        final listener = service.tierStream.listen(tiers.add);
        addTearDown(listener.cancel);
        final next = await retireUnseenAAndStartCurrent(
          service,
          roundtrip: true,
        );
        var success = false;
        final observed = next.result.then((result) {
          success = result is PurchaseSuccess;
          return result;
        });
        await service.debugApplyPurchaseUpdates([
          _nativeEvent(platform, 'first-unseen-old-A', 'user-a'),
        ]);
        await _drainEvents();
        expect(HiveService.readEntitlementForScope('user-a'), isNull);
        expect(success, isFalse);
        expect(tiers, isEmpty);
        expect(completions, 0);
        await service.dispose();
        expect(await observed, isA<PurchaseError>());
      },
    );

    test(
      'native $platform B attribution remains purchasable after retired A launch',
      () async {
        final service = store();
        final next = await retireUnseenAAndStartCurrent(service);
        await service.debugApplyPurchaseUpdates([
          _nativeEvent(platform, 'real-B-transaction', 'user-b'),
        ]);
        expect(await next.result, isA<PurchaseSuccess>());
        expect(HiveService.readEntitlementForScope('user-a'), isNull);
        expect(
          HiveService.readEntitlement()?['premiumTransactionId'],
          'real-B-transaction',
        );
        expect(const PremiumService().isPremium, isTrue);
        expect(const PremiumService().isEntitlementVerified, isFalse);
        expect(completions, 1);
      },
    );
  }

  for (final ending in ['canceled', 'error', 'timeout']) {
    for (final platform in ['google', 'sk1', 'sk2']) {
      for (final attributed in [true, false]) {
        test(
          'same A lifetime $platform retry after unidentified $ending accepts '
          '${attributed ? 'native A' : 'unattributed'} purchase',
          () async {
            final purchaseTimeout = ending == 'timeout'
                ? const Duration(milliseconds: 100)
                : const Duration(minutes: 5);
            final timers = _ManualPurchaseTimers(purchaseTimeout);
            final service = store(purchaseTimeout: purchaseTimeout);
            final revision = BackupLifecycle.revision;
            final scope = ScopeService.currentScope();
            final original = timers.run(() => service.purchase(_monthly));
            await launched.future.timeout(const Duration(seconds: 3));
            if (ending == 'timeout') {
              await timers.fire(0);
            } else {
              await service.debugApplyPurchaseUpdates([
                _event(
                  ending == 'canceled'
                      ? PurchaseStatus.canceled
                      : PurchaseStatus.error,
                  transaction: null,
                ),
              ]);
            }
            expect(
              await original.timeout(const Duration(seconds: 3)),
              ending == 'canceled'
                  ? isA<PurchaseCancelled>()
                  : isA<PurchaseError>(),
            );
            expect(HiveService.readEntitlement(), isNull);
            expect(ScopeService.currentUserId(), 'user-a');
            expect(ScopeService.currentScope(), scope);
            expect(BackupLifecycle.revision, revision);

            launched = Completer<void>();
            final retry = timers.run(() => service.purchase(_monthly));
            await launched.future.timeout(const Duration(seconds: 3));
            const transaction = 'fresh-A-in-same-lifetime';
            await service.debugApplyPurchaseUpdates([
              _nativeEvent(platform, transaction, attributed ? 'user-a' : null),
            ]);
            await _drainEvents();
            expect(ScopeService.currentScope(), scope);
            expect(BackupLifecycle.revision, revision);
            expect(
              const PremiumService().isPremium,
              isTrue,
              reason: 'an unchanged owner lifetime can retry a terminal launch',
            );
            expect(
              await retry.timeout(const Duration(seconds: 3)),
              isA<PurchaseSuccess>(),
            );
            expect(
              HiveService.readEntitlement()?['premiumTransactionId'],
              transaction,
            );
            expect(const PremiumService().isEntitlementVerified, isFalse);
            expect(HiveService.readEntitlementForScope('user-b'), isNull);
            expect(completions, 1);
          },
        );
      }
    }
  }

  for (final attributedToB in [false, true]) {
    test(
      attributedToB
          ? 'native B attribution remains purchasable after unidentified A timeout'
          : 'unattributed first A delivery after timeout cannot claim B',
      () async {
        const purchaseTimeout = Duration(milliseconds: 100);
        final timers = _ManualPurchaseTimers(purchaseTimeout);
        final service = store(purchaseTimeout: purchaseTimeout);
        final original = timers.run(() => service.purchase(_monthly));
        await launched.future;
        await timers.fire(0);
        expect(
          await original.timeout(const Duration(seconds: 3)),
          isA<PurchaseError>(),
        );

        ScopeService.setCurrentUserId('user-b');
        launched = Completer<void>();
        final next = timers.run(() => service.purchase(_monthly));
        await launched.future;
        var success = false;
        final observed = next.then((result) {
          success = result is PurchaseSuccess;
          return result;
        });
        await service.debugApplyPurchaseUpdates([
          _nativeEvent(
            'google',
            attributedToB ? 'real-B-after-timeout' : 'old-A-after-timeout',
            attributedToB ? 'user-b' : null,
          ),
        ]);
        await _drainEvents();
        expect(HiveService.readEntitlementForScope('user-a'), isNull);
        if (attributedToB) {
          expect(await observed, isA<PurchaseSuccess>());
          expect(const PremiumService().isPremium, isTrue);
          expect(const PremiumService().isEntitlementVerified, isFalse);
          expect(completions, 1);
        } else {
          expect(HiveService.readEntitlementForScope('user-b'), isNull);
          expect(success, isFalse);
          expect(completions, 0);
        }
        await service.dispose();
        if (!attributedToB) {
          expect(await observed, isA<PurchaseError>());
        }
      },
    );
  }

  for (final failedLaunch in ['false', 'throw']) {
    test('a $failedLaunch launch does not block a fresh B retry', () async {
      final service = store();
      launchThrows = failedLaunch == 'throw';
      if (!launchThrows) {
        launchReply = Completer<bool>()..complete(false);
      }
      expect(await service.purchase(_monthly), isA<PurchaseError>());
      launchThrows = false;
      launchReply = null;
      ScopeService.setCurrentUserId('user-b');
      launched = Completer<void>();
      final next = service.purchase(_monthly);
      await launched.future;
      await service.debugApplyPurchaseUpdates([
        _event(
          PurchaseStatus.purchased,
          transaction: 'fresh-B-after-$failedLaunch',
          complete: true,
        ),
      ]);
      expect(await next, isA<PurchaseSuccess>());
      expect(HiveService.readEntitlementForScope('user-a'), isNull);
      expect(const PremiumService().isPremium, isTrue);
      expect(const PremiumService().isEntitlementVerified, isFalse);
      expect(completions, 1);
    });
  }

  test(
    'same-account purchase is persisted once before reporting success',
    () async {
      final service = store();
      await service.initialize();
      var writes = 0;
      final watcher = Hive.box<Map>('app_meta').watch(key: 'meta').listen((_) {
        writes++;
      });
      addTearDown(watcher.cancel);
      final purchase = service.purchase(_monthly);
      await launched.future;
      updates.add([_event(PurchaseStatus.purchased)]);
      expect(await purchase, isA<PurchaseSuccess>());
      expect(HiveService.readEntitlement()?['premiumTransactionId'], 'tx-a');
      await _drainEvents();
      expect(
        writes,
        1,
        reason: 'the interactive and global listeners must not both write',
      );
      expect(const PremiumService().isPremium, isTrue);
      expect(const PremiumService().isEntitlementVerified, isFalse);
    },
  );

  for (final roundtrip in [false, true]) {
    test(
      'pending purchase rejects account transition (roundtrip=$roundtrip)',
      () async {
        ScopeService.setCurrentUserId('user-b');
        await HiveService.writeEntitlement({
          'marker': 'B unchanged',
          'isPremium': false,
        });
        final other = HiveService.readEntitlement();
        ScopeService.setCurrentUserId('user-a');
        final service = store();
        await service.initialize();
        final tiers = <SubscriptionTier>[];
        final subscription = service.tierStream.listen(tiers.add);
        addTearDown(subscription.cancel);
        final purchase = service.purchase(_monthly);
        await launched.future;
        updates.add([_event(PurchaseStatus.pending)]);
        expect(await purchase, isA<PurchasePending>());
        expect(HiveService.readEntitlement(), isNull);
        ScopeService.setCurrentUserId('user-b');
        if (roundtrip) ScopeService.setCurrentUserId('user-a');
        updates.add([_event(PurchaseStatus.purchased)]);
        await _drainEvents();
        expect(HiveService.readEntitlementForScope('user-a'), isNull);
        expect(HiveService.readEntitlementForScope('user-b'), other);
        expect(tiers, isEmpty);
      },
    );
  }

  test(
    'a purchase event before a launch cannot claim the current account',
    () async {
      final service = store();
      await service.initialize();
      final tiers = <SubscriptionTier>[];
      final subscription = service.tierStream.listen(tiers.add);
      addTearDown(subscription.cancel);
      updates.add([
        _event(PurchaseStatus.purchased, transaction: 'foreign-before-launch'),
      ]);
      await _drainEvents();
      expect(HiveService.readEntitlement(), isNull);
      expect(tiers, isEmpty);
    },
  );

  test('pending approval in the original lifetime remains usable', () async {
    final service = store();
    await service.initialize();
    final tier = service.tierStream.first;
    final purchase = service.purchase(_monthly);
    await launched.future;
    updates.add([_event(PurchaseStatus.pending)]);
    expect(await purchase, isA<PurchasePending>());
    expect(const PremiumService().isPremium, isFalse);
    updates.add([_event(PurchaseStatus.purchased)]);
    expect(
      await tier.timeout(const Duration(seconds: 3)),
      SubscriptionTier.pro,
    );
    expect(HiveService.readEntitlement()?['premiumTransactionId'], 'tx-a');
  });

  test(
    'pre-launch transaction replay cannot borrow a later interactive owner',
    () async {
      final service = store();
      await service.initialize();
      await service.debugApplyPurchaseUpdates([
        _event(
          PurchaseStatus.purchased,
          transaction: 'pre-launch-order',
          token: 'pre-launch-token',
          complete: true,
        ),
      ]);
      final purchase = service.purchase(_monthly);
      await launched.future;
      await service.debugApplyPurchaseUpdates([
        _event(
          PurchaseStatus.purchased,
          transaction: 'pre-launch-order',
          complete: true,
        ),
      ]);
      expect(HiveService.readEntitlement(), isNull);
      expect(completions, 0);
      updates.add([
        _event(
          PurchaseStatus.purchased,
          transaction: 'new-order',
          complete: true,
        ),
      ]);
      expect(await purchase, isA<PurchaseSuccess>());
      expect(
        HiveService.readEntitlement()?['premiumTransactionId'],
        'new-order',
      );
      expect(completions, 1);
    },
  );

  test('pending operation leaves no listener after dispose', () async {
    final service = store();
    await service.initialize();
    final purchase = service.purchase(_monthly);
    await launched.future;
    updates.add([_event(PurchaseStatus.pending)]);
    expect(await purchase, isA<PurchasePending>());
    await service.dispose();
    expect(updates.hasListener, isFalse);
  });

  test('pending token can acquire an order ID in the same lifetime', () async {
    final service = store();
    final tier = service.tierStream.first;
    final purchase = service.purchase(_monthly);
    await launched.future;
    updates.add([
      _event(PurchaseStatus.pending, transaction: null, token: 'token-a'),
    ]);
    expect(await purchase, isA<PurchasePending>());
    updates.add([
      _event(
        PurchaseStatus.purchased,
        transaction: 'order-a',
        token: 'token-a',
        complete: true,
      ),
    ]);
    expect(
      await tier.timeout(const Duration(seconds: 3)),
      SubscriptionTier.pro,
    );
    await _drainEvents();
    expect(HiveService.readEntitlement()?['premiumTransactionId'], 'order-a');
    expect(completions, 1);
  });

  test(
    'dispose settles a purchase while the native launch is still waiting',
    () async {
      final service = store();
      launchReply = Completer<bool>();
      final purchase = service.purchase(_monthly);
      await launched.future;
      await service.dispose();
      expect(
        await purchase.timeout(const Duration(seconds: 3)),
        isA<PurchaseError>(),
      );
      expect(updates.hasListener, isFalse);
      launchReply!.complete(true);
      await _drainEvents();
      expect(HiveService.readEntitlement(), isNull);
    },
  );

  test(
    'retired token and observed order ID cannot borrow a later launch',
    () async {
      final service = store();
      final original = service.purchase(_monthly);
      await launched.future;
      updates.add([
        _event(PurchaseStatus.pending, transaction: null, token: 'old-token'),
      ]);
      expect(await original, isA<PurchasePending>());
      ScopeService.setCurrentUserId('user-b');
      ScopeService.setCurrentUserId('user-a');
      await service.debugApplyPurchaseUpdates([
        _event(
          PurchaseStatus.purchased,
          transaction: 'old-order',
          token: 'old-token',
          complete: true,
        ),
      ]);
      ScopeService.setCurrentUserId('user-b');
      launched = Completer<void>();
      final next = service.purchase(_monthly);
      var nextFinished = false;
      final observed = next.then((result) {
        nextFinished = true;
        return result;
      });
      await launched.future;
      await service.debugApplyPurchaseUpdates([
        _event(
          PurchaseStatus.purchased,
          transaction: 'old-order',
          complete: true,
        ),
      ]);
      await _drainEvents();
      expect(nextFinished, isFalse);
      expect(HiveService.readEntitlementForScope('user-a'), isNull);
      expect(HiveService.readEntitlementForScope('user-b'), isNull);
      expect(completions, 0);
      updates.add([
        _event(
          PurchaseStatus.purchased,
          transaction: 'new-order',
          token: 'new-token',
          complete: true,
        ),
      ]);
      expect(await observed, isA<PurchaseSuccess>());
      expect(
        HiveService.readEntitlement()?['premiumTransactionId'],
        'new-order',
      );
      expect(completions, 1);
    },
  );

  test('duplicate purchase delivery persists and acknowledges once', () async {
    final service = store();
    var writes = 0;
    final watcher = Hive.box<Map>(
      'app_meta',
    ).watch(key: 'meta').listen((_) => writes++);
    addTearDown(watcher.cancel);
    final purchase = service.purchase(_monthly);
    await launched.future;
    updates.add([
      _event(PurchaseStatus.purchased, complete: true),
      _event(PurchaseStatus.purchased, complete: true),
    ]);
    expect(await purchase, isA<PurchaseSuccess>());
    await _drainEvents();
    expect(writes, 1);
    expect(completions, 1);
  });

  test(
    'token-only completion plus order-ID replay acknowledges once',
    () async {
      final service = store();
      var writes = 0;
      final watcher = Hive.box<Map>(
        'app_meta',
      ).watch(key: 'meta').listen((_) => writes++);
      addTearDown(watcher.cancel);
      final purchase = service.purchase(_monthly);
      await launched.future;
      updates.add([
        _event(
          PurchaseStatus.purchased,
          transaction: null,
          token: 'purchase-token',
          complete: true,
        ),
      ]);
      expect(await purchase, isA<PurchaseSuccess>());
      await service.debugApplyPurchaseUpdates([
        _event(
          PurchaseStatus.purchased,
          transaction: 'purchase-order',
          token: 'purchase-token',
          complete: true,
        ),
        _event(
          PurchaseStatus.purchased,
          transaction: 'purchase-order',
          complete: true,
        ),
      ]);
      await _drainEvents();
      expect(writes, 1);
      expect(completions, 1);
    },
  );

  test(
    'two Apple transactions sharing one app receipt both remain usable',
    () async {
      final service = store();
      var writes = 0;
      final watcher = Hive.box<Map>(
        'app_meta',
      ).watch(key: 'meta').listen((_) => writes++);
      addTearDown(watcher.cancel);
      for (final transaction in [
        'apple-transaction-1',
        'apple-transaction-2',
      ]) {
        launched = Completer<void>();
        final purchase = service.purchase(_monthly);
        await launched.future;
        updates.add([
          _event(
            PurchaseStatus.purchased,
            transaction: transaction,
            token: 'shared-apple-app-receipt',
            source: 'app_store',
            complete: true,
          ),
        ]);
        expect(await purchase, isA<PurchaseSuccess>());
        expect(
          HiveService.readEntitlement()?['premiumTransactionId'],
          transaction,
        );
      }
      await _drainEvents();
      expect(writes, 2);
      expect(completions, 2);
    },
  );

  test('acknowledgement retry does not repeat an optimistic grant', () async {
    final service = store();
    var writes = 0;
    final watcher = Hive.box<Map>(
      'app_meta',
    ).watch(key: 'meta').listen((_) => writes++);
    addTearDown(watcher.cancel);
    completionThrows = true;
    final purchase = service.purchase(_monthly);
    await launched.future;
    updates.add([_event(PurchaseStatus.purchased, complete: true)]);
    expect(await purchase, isA<PurchaseError>());
    completionThrows = false;
    await service.debugApplyPurchaseUpdates([
      _event(PurchaseStatus.purchased, complete: true),
    ]);
    await _drainEvents();
    expect(writes, 1);
    expect(completions, 2);
    expect(const PremiumService().isPremium, isTrue);
    expect(const PremiumService().isEntitlementVerified, isFalse);
  });

  test(
    'unavailable boot can retry and install the purchase listener',
    () async {
      final service = store();
      available = false;
      await service.initialize();
      expect(updates.hasListener, isFalse);
      available = true;
      await service.initialize();
      expect(updates.hasListener, isTrue);
    },
  );

  test(
    'launch exception reports a result and releases the operation',
    () async {
      final service = store();
      launchThrows = true;
      expect(await service.purchase(_monthly), isA<PurchaseError>());
      await service.dispose();
      expect(updates.hasListener, isFalse);
      expect(HiveService.readEntitlement(), isNull);
    },
  );
}
