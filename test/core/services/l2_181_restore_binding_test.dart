// L2-181: a restore that no row of this account answers asks the server once.
// Every store, server and session here is synthetic; no network is used.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/purchase_verification.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

const _owner = '11111111-1111-4111-8111-111111111111';
const _other = '22222222-2222-4222-8222-222222222222';
const _monthly = SubscriptionService.kPremiumMonthlyId;
const _plus = 'com.mustafakaankocak.lifeos.plus.monthly';
const _lifetime = 'com.mustafakaankocak.lifeos.pro.lifetime';

PurchaseDetails _google(
  String product, {
  PurchaseStatus status = PurchaseStatus.restored,
  String order = 'order-1',
  String token = 'token-1',
}) => PurchaseDetails(
  purchaseID: order,
  productID: product,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: token,
    source: 'google_play',
  ),
  transactionDate: '1',
  status: status,
);

PurchaseDetails _apple(String product, {String? account}) => SK2PurchaseDetails(
  purchaseID: '20',
  productID: product,
  verificationData: PurchaseVerificationData(
    localVerificationData: '',
    serverVerificationData: ['signed', 'by', 'store'].join('.'),
    source: 'app_store',
  ),
  transactionDate: '1',
  status: PurchaseStatus.restored,
  appAccountToken: account,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  late SupabaseClient client;
  late List<Map<String, dynamic>> rows;
  late List<({String path, Map<String, dynamic> body})> checks;
  late Future<http.Response> Function() answer;
  late StreamController<List<PurchaseDetails>> updates;
  late RestoreRefusals refusals;
  late List<RestoreRefusal> told;
  late List<String?> completed;

  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  Map<String, dynamic> row(
    String product, {
    String status = 'active',
    String latest = 'order-1',
    String original = 'token-1',
    DateTime? expires,
    String? at,
  }) => {
    'tier': SubscriptionService.tierFromProductId(product)!.name,
    'status': status,
    'product_id': product,
    'latest_transaction_id': latest,
    'original_transaction_id': original,
    'expires_at': product == _lifetime
        ? null
        : (expires ?? DateTime.now().add(const Duration(days: 20)))
              .toIso8601String(),
    'grace_period_expires_at': null,
    'last_notification_at': at ?? '2026-12-20T00:00:00Z',
  };

  /// The server binds the purchase: its row belongs to this account from now.
  void serverBinds(Map<String, dynamic> bound, {String? status}) {
    answer = () async {
      rows.add(bound);
      return json({
        'ok': true,
        'status': status ?? bound['status'],
        'product_id': bound['product_id'],
        'original_transaction_id': bound['original_transaction_id'],
      });
    };
  }

  Future<void> signIn() async {
    String part(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final expiry =
        DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/
        1000;
    final access = [
      part({'alg': 'HS256'}),
      part({'sub': _owner, 'exp': expiry}),
      'fixture',
    ].join('.');
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken: access,
          refreshToken: 'fixture-refresh',
          tokenType: 'bearer',
          user: const User(
            id: _owner,
            appMetadata: {},
            userMetadata: {},
            aud: 'authenticated',
            createdAt: '2026-09-13T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_l2_181_');
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(List<int>.generate(32, (i) => (i * 17 + 3) % 256)),
    );
    ScopeService.setCurrentUserId(_owner);
    SubscriptionService.debugStoreSupportedOverride = true;
    rows = [];
    checks = [];
    answer = () async => json({'error': 'store_api_failed'}, 502);
    client = SupabaseClient(
      'https://lifeos-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        final http.Response result;
        if (request.url.path.startsWith('/functions/v1/')) {
          checks.add((
            path: request.url.path.substring('/functions/v1/'.length),
            body: jsonDecode(request.body) as Map<String, dynamic>,
          ));
          result = await answer();
        } else {
          final query = request.url.queryParameters;
          expect(query['user_id'], 'eq.$_owner');
          bool fits(Map<String, dynamic> row, String field) =>
              query[field] == null ||
              query[field] == 'eq.${row[field]}' ||
              (query[field]!.startsWith('in.') &&
                  query[field]!.contains('"${row[field]}"'));
          result = json([
            for (final row in rows)
              if (fits(row, 'product_id') &&
                  fits(row, 'latest_transaction_id') &&
                  fits(row, 'original_transaction_id'))
                row,
          ]);
        }
        return http.Response.bytes(
          result.bodyBytes,
          result.statusCode,
          headers: result.headers,
          request: request,
        );
      }),
    );
    updates = StreamController<List<PurchaseDetails>>.broadcast();
    refusals = RestoreRefusals();
    told = [];
    completed = [];
    refusals.stream.listen(told.add);
    await signIn();
  });

  tearDown(() async {
    await updates.close();
    await refusals.dispose();
    await client.dispose();
    SubscriptionService.debugStoreSupportedOverride = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  SubscriptionService storeWith(List<PurchaseDetails> purchases) {
    final service = SubscriptionService.testStore(
      purchaseStream: updates.stream,
      isAvailable: () async => true,
      queryProductDetails: (_) async => throw StateError('no query'),
      buyNonConsumable: (_) async => throw StateError('no purchase'),
      restorePurchases: () async => updates.add(purchases),
      completePurchase: (purchase) async => completed.add(purchase.purchaseID),
      premiumService: PremiumService(client: client),
      verifier: PurchaseVerifier(
        client: client,
        timeout: const Duration(milliseconds: 300),
      ),
      refusals: refusals,
    );
    addTearDown(service.dispose);
    return service;
  }

  Future<void> restore(SubscriptionService service) async {
    await service.restorePurchases();
    // An event the store delivers after the call returned is handled too.
    await service.debugApplyPurchaseUpdates(const []);
    await Future<void>(() {});
  }

  const premium = PremiumService();

  test('an unlinked Play purchase is bound once and gives the right', () async {
    serverBinds(row(_monthly));
    final service = storeWith([_google(_monthly)]);
    await restore(service);

    expect(checks, hasLength(1));
    expect(checks.single.path, 'google-rtdn/verify');
    expect(checks.single.body, {
      'purchaseToken': 'token-1',
      'productId': _monthly,
      'bindUnlinked': true,
    });
    expect(premium.currentTier, PremiumTier.pro);
    expect(premium.isEntitlementVerified, isTrue);
    expect(told, isEmpty);

    // From now on the account's own row answers; the server is not asked again.
    await restore(service);
    await restore(storeWith([_google(_monthly)]));
    expect(checks, hasLength(1));
  });

  test('an Apple purchase sends the signed transaction', () async {
    // The stored row can be newer than the transaction on the device.
    serverBinds(row(_monthly, latest: '30', original: '10'));
    await restore(storeWith([_apple(_monthly)]));

    expect(checks.single.path, 'apple-asn-v2/verify');
    expect(checks.single.body, {
      'transactionId': '20',
      'signedTransaction': 'signed.by.store',
      'bindUnlinked': true,
    });
    expect(premium.currentTier, PremiumTier.pro);
    expect(told, isEmpty);
  });

  test(
    'a lifetime purchase is restored and does not run out offline',
    () async {
      serverBinds(row(_lifetime));
      await restore(storeWith([_google(_lifetime)]));

      expect(premium.currentTier, PremiumTier.pro);
      final expiry = DateTime.parse(
        HiveService.readEntitlement()!['premiumExpiresAt'] as String,
      );
      expect(expiry.year, greaterThan(3000));
    },
  );

  test('a new phone: the own row is enough, no check is made', () async {
    rows.add(row(_lifetime));
    await restore(storeWith([_google(_lifetime)]));
    expect(premium.currentTier, PremiumTier.pro);
    expect(checks, isEmpty);
  });

  for (final code in ['owner_conflict', 'account_id_mismatch']) {
    test('the second account gets nothing and is told ($code)', () async {
      answer = () async => json({'error': code}, 403);
      await restore(storeWith([_google(_monthly)]));
      expect(HiveService.readEntitlement(), isNull);
      expect(told, [RestoreRefusal.otherAccount]);
    });
  }

  group('a purchase that names another account', () {
    test('is asked about, and bound when that account is gone', () async {
      serverBinds(row(_monthly, latest: '20', original: '10'));
      await restore(storeWith([_apple(_monthly, account: _other)]));
      expect(checks.single.path, 'apple-asn-v2/verify');
      expect(checks.single.body['bindUnlinked'], isTrue);
      expect(premium.currentTier, PremiumTier.pro);
      expect(premium.isEntitlementVerified, isTrue);
      expect(told, isEmpty);
    });

    test('stays with a living account, and the user is told so', () async {
      answer = () async => json({'error': 'account_token_mismatch'}, 403);
      await restore(storeWith([_apple(_monthly, account: _other)]));
      expect(checks, hasLength(1));
      expect(HiveService.readEntitlement(), isNull);
      expect(completed, isEmpty);
      expect(told, [RestoreRefusal.otherAccount]);
    });

    test('is not called a living one without a clear answer', () async {
      for (final unclear in [
        () async => json({'error': 'account_lookup_failed'}, 500),
        () async => json({'error': 'refund_unclear'}, 409),
        () async => throw const SocketException('offline'),
      ]) {
        told.clear();
        answer = unclear;
        await restore(storeWith([_apple(_monthly, account: _other)]));
        expect(HiveService.readEntitlement(), isNull);
        expect(told, [RestoreRefusal.unreachable]);
      }
    });

    test('a family copy is not confirmed, whoever bought it', () async {
      answer = () async => json({'error': 'not_the_purchaser'}, 403);
      await restore(storeWith([_apple(_monthly, account: _other)]));
      expect(HiveService.readEntitlement(), isNull);
      expect(told, [RestoreRefusal.notConfirmed]);
    });
  });

  test('a signed-out restore asks for an account and checks nothing', () async {
    ScopeService.setCurrentUserId(null);
    await restore(storeWith([_google(_monthly)]));
    expect(checks, isEmpty);
    expect(told, [RestoreRefusal.signIn]);
  });

  final unclear = <String, Future<http.Response> Function()>{
    'offline': () async => throw const SocketException('offline'),
    'no answer in time': () => Completer<http.Response>().future,
    'server error': () async => json({'error': 'db_write_failed'}, 500),
    'store error': () async => json({'error': 'store_api_failed'}, 502),
    'pending': () async => json({'error': 'purchase_pending'}, 409),
    'missing route': () async => json({'message': 'not found'}, 404),
    'unknown refusal': () async => json({'error': 'something_new'}, 403),
    'broken answer': () async => json([1]),
  };
  for (final entry in unclear.entries) {
    test('unclear answer (${entry.key}) keeps the present right', () async {
      await premium.activatePremium(
        transactionId: 'order-1',
        expiresAt: DateTime.now().add(const Duration(days: 9)),
        verified: false,
        subscriptionTier: 'pro',
        subscriptionProductId: _monthly,
      );
      final before = HiveService.readEntitlement();
      answer = entry.value;
      await restore(storeWith([_google(_monthly)]));
      expect(checks, hasLength(1));
      expect(HiveService.readEntitlement(), before);
      expect(premium.currentTier, PremiumTier.pro);
      expect(told, [RestoreRefusal.unreachable]);
    });
  }

  test('a stored right counts although the store was not told yet', () async {
    answer = () async {
      rows.add(row(_monthly));
      return json({
        'error': 'acknowledge_failed',
        'entitlement_written': true,
      }, 502);
    };
    await restore(
      storeWith([_google(_monthly)..pendingCompletePurchase = true]),
    );
    expect(premium.currentTier, PremiumTier.pro);
    expect(told, isEmpty);
    expect(completed, ['order-1']);
  });

  test('a lost answer after the binding still gives the right', () async {
    answer = () {
      rows.add(row(_monthly));
      return Completer<http.Response>().future;
    };
    await restore(storeWith([_google(_monthly)]));
    expect(premium.currentTier, PremiumTier.pro);
    expect(told, isEmpty);
  });

  test('a refused purchase is not completed at the store', () async {
    answer = () async => json({'error': 'owner_conflict'}, 403);
    await restore(
      storeWith([_google(_monthly)..pendingCompletePurchase = true]),
    );
    expect(completed, isEmpty);
  });

  test('two purchases: no connection is asked once, a refusal not', () async {
    final both = [
      _google(_monthly),
      _google(_lifetime, order: 'order-2', token: 'token-2'),
    ];
    answer = () async => throw const SocketException('offline');
    await restore(storeWith(both));
    expect(checks, hasLength(1));
    expect(told, everyElement(RestoreRefusal.unreachable));
    expect(told, hasLength(2), reason: 'the skipped one is told too');

    told.clear();
    checks.clear();
    answer = () async {
      if (checks.last.body['purchaseToken'] == 'token-1') {
        return json({'error': 'owner_conflict'}, 403);
      }
      rows.add(row(_lifetime, latest: 'order-2', original: 'token-2'));
      return json({'ok': true, 'status': 'active', 'product_id': _lifetime});
    };
    await restore(storeWith(both));
    expect(checks, hasLength(2));
    expect(premium.currentTier, PremiumTier.pro);
    expect(told, [RestoreRefusal.otherAccount]);
  });

  for (final (code, status) in [
    ('purchase_pending', 409),
    ('store_api_failed', 502),
  ]) {
    test('an unclear first purchase does not block the next ($code)', () async {
      answer = () async {
        if (checks.last.body['purchaseToken'] == 'token-1') {
          return json({'error': code}, status);
        }
        rows.add(row(_lifetime, latest: 'order-2', original: 'token-2'));
        return json({'ok': true, 'status': 'active'});
      };
      await restore(
        storeWith([
          _google(_monthly),
          _google(_lifetime, order: 'order-2', token: 'token-2'),
        ]),
      );
      expect(checks, hasLength(2));
      expect(premium.currentTier, PremiumTier.pro);
    });
  }

  test('each restore is counted', () async {
    final service = storeWith(const []);
    await restore(service);
    await restore(service);
    expect(refusals.restores, 2);
  });

  test('a refusal never takes the present right away', () async {
    await premium.activatePremium(
      transactionId: 'order-1',
      expiresAt: DateTime.now().add(const Duration(days: 9)),
      verified: false,
      subscriptionTier: 'pro',
      subscriptionProductId: _monthly,
    );
    final before = HiveService.readEntitlement();
    answer = () async => json({'error': 'owner_conflict'}, 403);
    await restore(storeWith([_google(_monthly)]));
    expect(HiveService.readEntitlement(), before);
    expect(told, [RestoreRefusal.otherAccount]);
  });

  test('a refunded purchase loses the right', () async {
    await premium.activatePremium(
      transactionId: 'order-1',
      expiresAt: DateTime.utc(9999),
      verified: true,
      subscriptionTier: 'pro',
      subscriptionProductId: _lifetime,
    );
    serverBinds(row(_lifetime, status: 'refunded'));
    await restore(storeWith([_google(_lifetime)]));
    expect(premium.currentTier, PremiumTier.free);
    expect(told, [RestoreRefusal.notConfirmed]);
  });

  test(
    'one restore asks once for a purchase that is delivered twice',
    () async {
      answer = () async => json({'error': 'owner_conflict'}, 403);
      final service = storeWith([_google(_monthly), _google(_monthly)]);
      await restore(service);
      expect(checks, hasLength(1));
      expect(told, hasLength(1));
      // Asking again is a new restore.
      await restore(service);
      expect(checks, hasLength(2));
    },
  );

  test('a purchase nobody asked to restore never reaches the check', () async {
    final service = storeWith(const []);
    await service.initialize();
    await service.debugApplyPurchaseUpdates([
      _google(_monthly),
      _google(_monthly, status: PurchaseStatus.purchased),
    ]);
    expect(checks, isEmpty);
    expect(told, isEmpty);
    expect(HiveService.readEntitlement(), isNull);
  });

  test('an account change during the check grants and tells nothing', () async {
    final asked = Completer<void>();
    final reply = Completer<http.Response>();
    answer = () {
      asked.complete();
      return reply.future;
    };
    final done = storeWith([_google(_monthly)]).restorePurchases();
    await asked.future;
    ScopeService.setCurrentUserId(_other);
    rows.add(row(_monthly));
    reply.complete(json({'ok': true, 'status': 'active'}));
    await done;
    expect(HiveService.readEntitlementForScope(_owner), isNull);
    expect(HiveService.readEntitlementForScope(_other), isNull);
    expect(told, isEmpty);
  });

  group('more than one purchase', () {
    test('a newer ended plan does not take a lifetime right away', () async {
      rows = [
        row(_plus, status: 'expired', latest: 'x', original: 'y'),
        row(_lifetime, at: '2025-01-01T00:00:00Z'),
      ];
      await PremiumService(client: client).reconcileFromServer();
      expect(premium.currentTier, PremiumTier.pro);
      expect(
        HiveService.readEntitlement()!['subscriptionProductId'],
        _lifetime,
      );
    });

    test(
      'a refunded lifetime purchase does not hide behind an old row',
      () async {
        await premium.activatePremium(
          transactionId: 'order-1',
          expiresAt: DateTime.utc(9999),
          verified: true,
          subscriptionTier: 'pro',
          subscriptionProductId: _lifetime,
        );
        rows = [
          row(_lifetime, status: 'refunded'),
          row(
            _monthly,
            latest: 'x',
            original: 'y',
            expires: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ];
        await PremiumService(client: client).reconcileFromServer();
        expect(premium.currentTier, PremiumTier.free);
      },
    );

    test('restoring an old Plus keeps a verified lifetime right', () async {
      await premium.activatePremium(
        transactionId: 'life-1',
        expiresAt: DateTime.utc(9999),
        verified: true,
        subscriptionTier: 'pro',
        subscriptionProductId: _lifetime,
      );
      final before = HiveService.readEntitlement();
      rows = [row(_plus)];
      await restore(storeWith([_google(_plus)]));
      expect(HiveService.readEntitlement(), before);
      expect(told, isEmpty);
    });

    test('a plan kept back returns when the better right ends', () async {
      await premium.activatePremium(
        transactionId: 'order-2',
        expiresAt: DateTime.utc(9999),
        verified: true,
        subscriptionTier: 'pro',
        subscriptionProductId: _lifetime,
      );
      rows = [
        row(_plus),
        row(
          _lifetime,
          status: 'refunded',
          latest: 'order-2',
          original: 'token-2',
        ),
      ];
      final service = storeWith([
        _google(_plus),
        _google(_lifetime, order: 'order-2', token: 'token-2'),
      ]);
      final tiers = <SubscriptionTier>[];
      service.tierStream.listen(tiers.add);
      serverBinds(rows.last);
      await restore(service);
      expect(premium.currentTier, PremiumTier.plus);
      expect(tiers, [SubscriptionTier.pro], reason: 'the right held then');
    });

    test('an older plan without an end does not outrank a newer row', () {
      final open = row(_monthly)..['expires_at'] = null;
      final ended = row(_plus, status: 'expired');
      expect(PremiumService.bestServerRow([ended, open]), same(ended));
      expect(PremiumService.bestServerRow([open, ended]), same(open));
      final life = row(_lifetime);
      expect(PremiumService.bestServerRow([ended, life]), same(life));
    });

    test('an unverified right does not block a verified one', () async {
      await premium.activatePremium(
        transactionId: 'guess',
        expiresAt: DateTime.now().add(const Duration(days: 300)),
        verified: false,
        subscriptionTier: 'pro',
        subscriptionProductId: _monthly,
      );
      rows = [row(_plus)];
      await restore(storeWith([_google(_plus)]));
      expect(premium.currentTier, PremiumTier.plus);
      expect(premium.isEntitlementVerified, isTrue);
    });
  });
}
