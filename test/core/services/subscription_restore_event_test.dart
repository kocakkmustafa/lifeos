import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

PurchaseDetails _restored(
  String id, {
  String? transactionId,
  String token = '',
  String source = 'google_play',
  PurchaseStatus status = PurchaseStatus.restored,
}) => PurchaseDetails(
  purchaseID: transactionId ?? 'restored-$id',
  productID: id,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: token,
    source: source,
  ),
  transactionDate: '1',
  status: status,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  late SupabaseClient client;
  late List<http.Request> requests;
  late Future<http.Response> Function(http.Request) reply;
  final testKey = List<int>.generate(32, (i) => (i * 17 + 3) % 256);
  const owner = 'user-restore-event';

  Map<String, dynamic> row(
    String id, {
    String? transaction,
    String status = 'active',
  }) => {
    'tier': SubscriptionService.tierFromProductId(id)?.name,
    'status': status,
    'product_id': id,
    'latest_transaction_id': transaction ?? 'restored-$id',
    'original_transaction_id': transaction ?? 'restored-$id',
    'expires_at': DateTime.now()
        .add(const Duration(days: 90))
        .toIso8601String(),
    'grace_period_expires_at': null,
  };

  http.Response response(List<Map<String, dynamic>> rows) => http.Response(
    jsonEncode(rows),
    200,
    headers: {'content-type': 'application/json'},
  );

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_restore_event_');
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
    ScopeService.setCurrentUserId(owner);
    SubscriptionService.debugStoreSupportedOverride = true;
    requests = [];
    reply = (request) async {
      final id = request.url.queryParameters['product_id']!.substring(3);
      return response([row(id)]);
    };
    client = SupabaseClient(
      'https://lifeos-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.host, 'lifeos-fixture.invalid');
        expect(request.url.path, '/rest/v1/subscriptions');
        expect(request.url.queryParameters['user_id'], 'eq.$owner');
        requests.add(request);
        final result = await reply(request);
        return http.Response.bytes(
          result.bodyBytes,
          result.statusCode,
          headers: result.headers,
          request: request,
        );
      }),
    );
    // Synthetic unsigned session only; every HTTP call is caught by MockClient.
    final header = base64Url
        .encode(utf8.encode('{"alg":"HS256"}'))
        .replaceAll('=', '');
    final payload = base64Url
        .encode(
          utf8.encode(
            jsonEncode({
              'sub': owner,
              'exp':
                  DateTime.now()
                      .add(const Duration(hours: 2))
                      .millisecondsSinceEpoch ~/
                  1000,
            }),
          ),
        )
        .replaceAll('=', '');
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken: '$header.$payload.fixture-signature',
          refreshToken: 'fixture-refresh',
          tokenType: 'bearer',
          user: const User(
            id: owner,
            appMetadata: {},
            userMetadata: {},
            aud: 'authenticated',
            createdAt: '2026-09-13T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
  });

  tearDown(() async {
    await client.dispose();
    SubscriptionService.debugStoreSupportedOverride = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  SubscriptionService restoringService(
    String id, {
    String? transactionId,
    String token = '',
    String source = 'google_play',
    bool throws = false,
    bool buyAsNew = false,
  }) {
    final updates = StreamController<List<PurchaseDetails>>.broadcast();
    final service = SubscriptionService.testStore(
      purchaseStream: updates.stream,
      isAvailable: () async => true,
      queryProductDetails: (_) async {
        if (!buyAsNew) throw StateError('restore must not query products');
        return ProductDetailsResponse(
          productDetails: [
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
        );
      },
      buyNonConsumable: (_) async {
        if (!buyAsNew) throw StateError('restore must not buy');
        updates.add([
          _restored(
            id,
            transactionId: transactionId,
            token: token,
            source: source,
            status: PurchaseStatus.purchased,
          ),
        ]);
        return true;
      },
      premiumService: PremiumService(client: client),
      restorePurchases: () async {
        if (throws) throw StateError('fixture native restore failure');
        updates.add([
          _restored(
            id,
            transactionId: transactionId,
            token: token,
            source: source,
          ),
        ]);
      },
    );
    addTearDown(() async {
      await service.dispose();
      await updates.close();
    });
    return service;
  }

  // Restarted-process approvals use no native purchase/restore call. The
  // stream, server responses and Hive directory are entirely synthetic.
  ({
    SubscriptionService service,
    Future<void> Function(List<PurchaseDetails>) emit,
    List<PurchaseDetails> completions,
  })
  approvalListener({bool failCompletion = false, void Function()? onComplete}) {
    final updates = StreamController<List<PurchaseDetails>>.broadcast(
      sync: true,
    );
    final completions = <PurchaseDetails>[];
    final service = SubscriptionService.testStore(
      purchaseStream: updates.stream,
      isAvailable: () async => true,
      queryProductDetails: (_) async =>
          throw StateError('approval must not query'),
      buyNonConsumable: (_) async => throw StateError('approval must not buy'),
      restorePurchases: () async =>
          throw StateError('approval must not restore'),
      premiumService: PremiumService(client: client),
      completePurchase: (purchase) async {
        completions.add(purchase);
        onComplete?.call();
        if (failCompletion && completions.length == 1) {
          throw StateError('synthetic completion failure');
        }
      },
    );
    addTearDown(() async {
      await service.dispose();
      await updates.close();
    });
    return (
      service: service,
      completions: completions,
      emit: (events) async {
        updates.add(events);
        // A synchronous stream callback enqueues before this empty drain.
        await service.debugApplyPurchaseUpdates([]);
      },
    );
  }

  PurchaseDetails approval({
    String? transaction = 'approved-after-restart',
    String token = '',
    String source = 'app_store',
    PurchaseStatus status = PurchaseStatus.purchased,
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
  )..pendingCompletePurchase = status == PurchaseStatus.purchased;

  test(
    'restart approval verifies owner and completes once without manual restore',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      final previous = approvalListener();
      await previous.service.initialize();
      await previous.emit([approval(status: PurchaseStatus.pending)]);
      expect(requests, isEmpty);
      expect(HiveService.readEntitlement(), isNull);
      await previous.service.dispose();

      final restarted = approvalListener();
      final tiers = <SubscriptionTier>[];
      final listener = restarted.service.tierStream.listen(tiers.add);
      addTearDown(listener.cancel);
      reply = (_) async =>
          response([row(id, transaction: 'approved-after-restart')]);
      await restarted.service.initialize();
      await restarted.emit([approval()]);
      expect(requests, hasLength(2));
      expect(const PremiumService().isEntitlementVerified, isTrue);
      expect(
        HiveService.readEntitlement()?['premiumTransactionId'],
        'approved-after-restart',
      );
      expect(restarted.completions, hasLength(1));
      await restarted.emit([approval(), approval()]);
      expect(requests, hasLength(2));
      expect(restarted.completions, hasLength(1));
      expect(tiers, [SubscriptionTier.pro]);
    },
  );

  test(
    'unbound pending token can be verified when approval adds an order ID',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      final restarted = approvalListener();
      await restarted.service.initialize();
      await restarted.emit([
        approval(
          transaction: null,
          token: 'pending-token',
          source: 'google_play',
          status: PurchaseStatus.pending,
        ),
      ]);
      expect(requests, isEmpty);
      reply = (_) async => response([
        {
          ...row(id, transaction: 'approved-after-restart'),
          'original_transaction_id': 'pending-token',
        },
      ]);
      await restarted.emit([
        approval(token: 'pending-token', source: 'google_play'),
      ]);
      expect(requests, hasLength(2));
      expect(const PremiumService().isEntitlementVerified, isTrue);
      expect(restarted.completions, hasLength(1));
      await restarted.emit([
        approval(
          transaction: null,
          token: 'pending-token',
          source: 'google_play',
        ),
      ]);
      expect(restarted.completions, hasLength(1));
    },
  );

  test(
    'approval without server evidence stays retryable until webhook evidence arrives',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      final restarted = approvalListener();
      await restarted.service.initialize();
      reply = (_) async => response([]);
      await restarted.emit([approval()]);
      expect(requests, hasLength(2));
      expect(HiveService.readEntitlement(), isNull);
      expect(restarted.completions, isEmpty);
      reply = (_) async =>
          response([row(id, transaction: 'approved-after-restart')]);
      await restarted.emit([approval()]);
      expect(const PremiumService().isEntitlementVerified, isTrue);
      expect(restarted.completions, hasLength(1));
    },
  );

  for (final mismatch in ['transaction', 'product', 'pending', 'refunded']) {
    test(
      'unsolicited approval rejects $mismatch evidence without completing',
      () async {
        const id = SubscriptionService.kPremiumMonthlyId;
        final restarted = approvalListener();
        await restarted.service.initialize();
        reply = (_) async => response([
          switch (mismatch) {
            'transaction' => row(id, transaction: 'foreign-order'),
            'product' => row(
              SubscriptionService.kPremiumYearlyId,
              transaction: 'approved-after-restart',
            ),
            _ => row(
              id,
              transaction: 'approved-after-restart',
              status: mismatch,
            ),
          },
        ]);
        await restarted.emit([approval()]);
        expect(requests, hasLength(2));
        expect(HiveService.readEntitlement(), isNull);
        expect(restarted.completions, isEmpty);
      },
    );
  }

  for (final roundtrip in [false, true]) {
    test(
      'approval verification cannot cross account transition ($roundtrip)',
      () async {
        const id = SubscriptionService.kPremiumMonthlyId;
        final requested = Completer<void>();
        final serverResponse = Completer<http.Response>();
        reply = (_) async {
          if (!requested.isCompleted) requested.complete();
          return serverResponse.future;
        };
        final restarted = approvalListener();
        await restarted.service.initialize();
        final applying = restarted.emit([approval()]);
        // Bounded wait also makes this regression fail on the old no-op path.
        await requested.future.timeout(const Duration(seconds: 2));
        ScopeService.setCurrentUserId('user-b');
        if (roundtrip) ScopeService.setCurrentUserId(owner);
        serverResponse.complete(
          response([row(id, transaction: 'approved-after-restart')]),
        );
        await applying;
        expect(HiveService.readEntitlementForScope(owner), isNull);
        expect(HiveService.readEntitlementForScope('user-b'), isNull);
        expect(restarted.completions, isEmpty);
      },
    );
  }

  test(
    'failed approval completion retries acknowledgement without re-verifying',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      final restarted = approvalListener(failCompletion: true);
      final tiers = <SubscriptionTier>[];
      final listener = restarted.service.tierStream.listen(tiers.add);
      addTearDown(listener.cancel);
      await restarted.service.initialize();
      reply = (_) async =>
          response([row(id, transaction: 'approved-after-restart')]);
      await restarted.emit([approval()]);
      expect(const PremiumService().isEntitlementVerified, isTrue);
      expect(restarted.completions, hasLength(1));
      await restarted.emit([approval(), approval()]);
      expect(requests, hasLength(2));
      expect(restarted.completions, hasLength(2));
      expect(tiers, [SubscriptionTier.pro]);
    },
  );

  test('queued approval keeps its arrival lifetime across A-B-A', () async {
    const id = SubscriptionService.kPremiumMonthlyId;
    final requested = Completer<void>();
    final serverResponse = Completer<http.Response>();
    reply = (_) async {
      if (!requested.isCompleted) requested.complete();
      return serverResponse.future;
    };
    final restarted = approvalListener();
    await restarted.service.initialize();
    final first = restarted.emit([approval()]);
    await requested.future.timeout(const Duration(seconds: 2));
    final queued = restarted.emit([approval(transaction: 'queued-approval')]);
    ScopeService.setCurrentUserId('user-b');
    ScopeService.setCurrentUserId(owner);
    serverResponse.complete(
      response([row(id, transaction: 'approved-after-restart')]),
    );
    await first;
    await queued;
    expect(requests, hasLength(2));
    expect(HiveService.readEntitlementForScope(owner), isNull);
    expect(HiveService.readEntitlementForScope('user-b'), isNull);
    expect(restarted.completions, isEmpty);
  });

  test(
    'approval with no transaction identity cannot grant or complete',
    () async {
      final restarted = approvalListener();
      await restarted.service.initialize();
      await restarted.emit([approval(transaction: null)]);
      expect(requests, isEmpty);
      expect(HiveService.readEntitlement(), isNull);
      expect(restarted.completions, isEmpty);
    },
  );

  for (final roundtrip in [false, true]) {
    test(
      'approval completion cannot announce a tier across account change ($roundtrip)',
      () async {
        const id = SubscriptionService.kPremiumMonthlyId;
        final restarted = approvalListener(
          onComplete: () {
            ScopeService.setCurrentUserId('user-b');
            if (roundtrip) ScopeService.setCurrentUserId(owner);
          },
        );
        final tiers = <SubscriptionTier>[];
        final listener = restarted.service.tierStream.listen(tiers.add);
        addTearDown(listener.cancel);
        await restarted.service.initialize();
        reply = (_) async =>
            response([row(id, transaction: 'approved-after-restart')]);
        await restarted.emit([approval()]);
        expect(
          HiveService.readEntitlementForScope(owner)?['premiumVerified'],
          isTrue,
        );
        expect(HiveService.readEntitlementForScope('user-b'), isNull);
        expect(restarted.completions, hasLength(1));
        expect(tiers, isEmpty);
      },
    );
  }

  // These tests drive the actual SDK-shaped stream plus an owner-filtered mock
  // server read. They do not establish real StoreKit/Play receipt acceptance.
  test('unsolicited restored event cannot claim an app account', () async {
    final service = restoringService(SubscriptionService.kPremiumMonthlyId);
    await service.debugApplyPurchaseUpdates([
      _restored(SubscriptionService.kPremiumMonthlyId),
    ]);
    expect(requests, isEmpty);
    expect(HiveService.readEntitlement(), isNull);
  });

  test(
    'restore can verify a purchase granted optimistically in this lifetime',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      final service = restoringService(id, buyAsNew: true);
      final purchase = await service.purchase(
        const SubscriptionProduct(
          id: id,
          tier: SubscriptionTier.pro,
          period: SubscriptionPeriod.monthly,
          title: 'Premium',
          description: '',
          price: r'$9.99',
          currencyCode: 'USD',
          rawPrice: 9.99,
        ),
      );
      expect(purchase, isA<PurchaseSuccess>());
      expect(const PremiumService().isEntitlementVerified, isFalse);
      expect(requests, isEmpty);
      await service.restorePurchases();
      await Future<void>(() {});
      expect(requests, hasLength(2));
      expect(const PremiumService().isEntitlementVerified, isTrue);
    },
  );

  test(
    'verified restore writes atomically and never emits a foreign tier',
    () async {
      ScopeService.setCurrentUserId('user-b');
      await HiveService.writeEntitlement({
        'marker': 'B unchanged',
        'isPremium': false,
      });
      final other = HiveService.readEntitlement();
      ScopeService.setCurrentUserId(owner);
      final service = restoringService(SubscriptionService.kPremiumYearlyId);
      final tiers = <SubscriptionTier>[];
      final tierSubscription = service.tierStream.listen(tiers.add);
      addTearDown(tierSubscription.cancel);
      var writes = 0;
      final storageSubscription = Hive.box<Map>('app_meta')
          .watch(key: 'meta')
          .listen((_) {
            writes++;
            if (writes == 1) ScopeService.setCurrentUserId('user-b');
          });
      addTearDown(storageSubscription.cancel);
      await service.restorePurchases();
      await Future<void>(() {});
      expect(writes, 1);
      expect(HiveService.readEntitlementForScope('user-b'), other);
      final original = HiveService.readEntitlementForScope(owner)!;
      expect(original['subscriptionTier'], 'pro');
      expect(
        original['subscriptionProductId'],
        SubscriptionService.kPremiumYearlyId,
      );
      expect(original['premiumVerified'], isTrue);
      expect(tiers, isEmpty);
    },
  );

  for (final id in {
    ...SubscriptionService.kLegacyRestoreProductIds,
    ...SubscriptionService.kNewSaleProductIds,
  }) {
    test('matching verified owner can restore $id', () async {
      final service = restoringService(id);
      final observed = service.tierStream.first;
      await service.restorePurchases();
      expect(
        await observed.timeout(const Duration(seconds: 3)),
        SubscriptionService.tierFromProductId(id),
      );
      expect(HiveService.readEntitlement()?['subscriptionProductId'], id);
      expect(
        HiveService.readEntitlement()?['subscriptionTier'],
        SubscriptionService.tierFromProductId(id)!.name,
      );
      expect(const PremiumService().isPremium, isTrue);
      expect(const PremiumService().isEntitlementVerified, isTrue);
      expect(
        requests.map((request) => request.url.queryParameters['product_id']),
        everyElement('eq.$id'),
      );
    });
  }

  test(
    'matching token restores a verified lineage behind over twenty other rows',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      final lineages = [
        for (var index = 0; index < 25; index++)
          row(id, transaction: 'unrelated-newer-order-$index'),
        {
          ...row(id, transaction: 'verified-latest-order'),
          'original_transaction_id': 'native-purchase-token',
        },
      ];
      reply = (request) async {
        final parameters = request.url.queryParameters;
        final field = parameters.containsKey('original_transaction_id')
            ? 'original_transaction_id'
            : 'latest_transaction_id';
        expect(parameters[field], startsWith('in.('));
        expect(parameters[field], contains('native-purchase-token'));
        expect(parameters[field], contains('historical-native-order'));
        expect(parameters.containsKey('or'), isFalse);
        final selected = lineages.where(
          (lineage) => {
            'native-purchase-token',
            'historical-native-order',
          }.contains(lineage[field]),
        );
        return response(
          selected.take(int.parse(parameters['limit']!)).toList(),
        );
      };
      final service = restoringService(
        id,
        transactionId: 'historical-native-order',
        token: 'native-purchase-token',
      );
      await service.restorePurchases();
      await Future<void>(() {});
      expect(requests, hasLength(2));
      expect(
        requests.map((request) => request.url.queryParameters['limit']),
        everyElement('1'),
      );
      expect(
        HiveService.readEntitlement()?['premiumTransactionId'],
        'verified-latest-order',
      );
      expect(const PremiumService().isEntitlementVerified, isTrue);
    },
  );

  test(
    'Apple restore matches a transaction ID, never the shared app receipt',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      reply = (_) async =>
          response([row(id, transaction: 'shared-apple-app-receipt')]);
      final service = restoringService(
        id,
        transactionId: 'apple-transaction',
        token: 'shared-apple-app-receipt',
        source: 'app_store',
      );
      await service.restorePurchases();
      await Future<void>(() {});
      expect(HiveService.readEntitlement(), isNull);
      reply = (_) async =>
          response([row(id, transaction: 'apple-transaction')]);
      final tier = service.tierStream.first;
      await service.restorePurchases();
      expect(
        await tier.timeout(const Duration(seconds: 3)),
        SubscriptionTier.pro,
      );
      expect(
        HiveService.readEntitlement()?['premiumTransactionId'],
        'apple-transaction',
      );
      expect(const PremiumService().isEntitlementVerified, isTrue);
    },
  );

  for (final newerStatus in ['active', 'refunded']) {
    test(
      'restore uses the newer exact row across both ID filters ($newerStatus)',
      () async {
        const id = SubscriptionService.kPremiumMonthlyId;
        await const PremiumService().activatePremium(
          transactionId: 'original-token',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: true,
          subscriptionTier: 'pro',
          subscriptionProductId: id,
        );
        reply = (request) async {
          final originalFilter = request.url.queryParameters.containsKey(
            'original_transaction_id',
          );
          return response([
            {
              ...row(
                id,
                transaction: originalFilter
                    ? 'latest-server-order'
                    : 'native-order',
                status: originalFilter
                    ? newerStatus
                    : newerStatus == 'active'
                    ? 'refunded'
                    : 'active',
              ),
              'original_transaction_id': 'original-token',
              'last_notification_at': originalFilter
                  ? '2026-10-01T00:00:00Z'
                  : '2026-09-30T00:00:00Z',
            },
          ]);
        };
        final service = restoringService(
          id,
          transactionId: 'native-order',
          token: 'original-token',
        );
        await service.restorePurchases();
        await Future<void>(() {});
        expect(const PremiumService().isPremium, newerStatus == 'active');
        expect(
          const PremiumService().isEntitlementVerified,
          newerStatus == 'active',
        );
        if (newerStatus == 'active') {
          expect(
            HiveService.readEntitlement()?['premiumTransactionId'],
            'latest-server-order',
          );
        }
      },
    );
  }

  for (final status in ['refunded', 'expired']) {
    for (final oldProduct in [
      'com.mustafakaankocak.lifeos.plus.monthly',
      SubscriptionService.kPremiumYearlyId,
    ]) {
      test(
        'restoring old $oldProduct $status preserves verified current yearly Y',
        () async {
          final expiry = DateTime.now().add(const Duration(days: 300));
          await const PremiumService().activatePremium(
            transactionId: 'current-yearly-Y',
            expiresAt: expiry,
            verified: true,
            subscriptionTier: 'pro',
            subscriptionProductId: SubscriptionService.kPremiumYearlyId,
          );
          final current = HiveService.readEntitlement();
          reply = (_) async => response([
            row(oldProduct, transaction: 'old-lineage-X', status: status),
          ]);
          final service = restoringService(
            oldProduct,
            transactionId: 'old-lineage-X',
          );
          final tiers = <SubscriptionTier>[];
          final listener = service.tierStream.listen(tiers.add);
          addTearDown(listener.cancel);
          await service.restorePurchases();
          await Future<void>(() {});
          expect(HiveService.readEntitlement(), current);
          expect(const PremiumService().isPremium, isTrue);
          expect(const PremiumService().isEntitlementVerified, isTrue);
          expect(const PremiumService().currentTier, PremiumTier.pro);
          expect(
            HiveService.readEntitlement()?['premiumExpiresAt'],
            expiry.toIso8601String(),
          );
          expect(tiers, isEmpty);
        },
      );
    }

    test(
      'restoring current yearly Y $status revokes that same lineage',
      () async {
        const id = SubscriptionService.kPremiumYearlyId;
        await const PremiumService().activatePremium(
          transactionId: 'current-yearly-Y',
          expiresAt: DateTime.now().add(const Duration(days: 300)),
          verified: true,
          subscriptionTier: 'pro',
          subscriptionProductId: id,
        );
        reply = (_) async => response([
          row(id, transaction: 'current-yearly-Y', status: status),
        ]);
        final service = restoringService(id, transactionId: 'current-yearly-Y');
        await service.restorePurchases();
        await Future<void>(() {});
        expect(const PremiumService().isPremium, isFalse);
        expect(const PremiumService().isEntitlementVerified, isFalse);
        expect(const PremiumService().currentTier, PremiumTier.free);
        expect(HiveService.readEntitlement()?['subscriptionProductId'], isNull);
      },
    );
  }

  for (final mismatch in [
    'missing',
    'transaction',
    'product',
    'pending',
    'unknown',
  ]) {
    test('restore $mismatch evidence cannot create a grant', () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      reply = (_) async => response(switch (mismatch) {
        'missing' => [],
        'transaction' => [row(id, transaction: 'somebody-elses-order')],
        'product' => [row(SubscriptionService.kPremiumYearlyId)],
        'pending' => [row(id, status: 'pending')],
        _ => [row(id, status: 'new_unknown_state')],
      });
      final service = restoringService(id);
      final tiers = <SubscriptionTier>[];
      final subscription = service.tierStream.listen(tiers.add);
      addTearDown(subscription.cancel);
      await service.restorePurchases();
      await Future<void>(() {});
      expect(HiveService.readEntitlement(), isNull);
      expect(tiers, isEmpty);
    });
  }

  for (final roundtrip in [false, true]) {
    test(
      'verified restore cannot cross a pending account transition ($roundtrip)',
      () async {
        final requested = Completer<void>();
        final serverResponse = Completer<http.Response>();
        reply = (_) async {
          if (!requested.isCompleted) requested.complete();
          return serverResponse.future;
        };
        final service = restoringService(SubscriptionService.kPremiumMonthlyId);
        final restoring = service.restorePurchases();
        await requested.future;
        ScopeService.setCurrentUserId('user-b');
        if (roundtrip) ScopeService.setCurrentUserId(owner);
        serverResponse.complete(
          response([row(SubscriptionService.kPremiumMonthlyId)]),
        );
        await restoring;
        await Future<void>(() {});
        expect(HiveService.readEntitlementForScope(owner), isNull);
        expect(HiveService.readEntitlementForScope('user-b'), isNull);
      },
    );
  }

  test(
    'failed native restore does not lease later unsolicited events',
    () async {
      const id = SubscriptionService.kPremiumMonthlyId;
      final service = restoringService(id, throws: true);
      await expectLater(service.restorePurchases(), throwsStateError);
      await service.debugApplyPurchaseUpdates([_restored(id)]);
      expect(requests, isEmpty);
      expect(HiveService.readEntitlement(), isNull);
    },
  );

  test(
    'unknown restored product grants no entitlement or tier event',
    () async {
      final service = restoringService('unknown.premium.yearly');
      final tiers = <SubscriptionTier>[];
      final subscription = service.tierStream.listen(tiers.add);
      addTearDown(subscription.cancel);
      await service.restorePurchases();
      await Future<void>(() {});
      expect(requests, isEmpty);
      expect(HiveService.readEntitlement(), isNull);
      expect(tiers, isEmpty);
    },
  );
}
