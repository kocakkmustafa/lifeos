import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late SupabaseClient client;
  late PremiumService service;
  late Completer<http.Response> response;
  late Completer<void> requested;
  late List<http.Request> requests;
  late DateTime futureExpiry;

  Future<void> authAs(String id) async {
    // Synthetic unsigned fixture only. All HTTP is captured by MockClient.
    final header = base64Url
        .encode(utf8.encode('{"alg":"HS256"}'))
        .replaceAll('=', '');
    final payload = base64Url
        .encode(
          utf8.encode(
            jsonEncode({
              'sub': id,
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
          refreshToken: 'fixture-refresh-$id',
          tokenType: 'bearer',
          user: User(
            id: id,
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: '2026-09-13T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
  }

  Map<String, dynamic> cached(String owner) => {
    'owner': owner,
    'isPremium': true,
    'subscriptionTier': 'plus',
    'subscriptionProductId': 'com.mustafakaankocak.lifeos.plus.monthly',
    'premiumTransactionId': 'transaction-$owner',
    'premiumExpiresAt': futureExpiry.toIso8601String(),
    'premiumVerified': false,
    'premiumUnverifiedSince': '2026-09-12T00:00:00Z',
  };

  http.Response rowResponse(
    String status, {
    String? tier = 'pro',
    bool omitExpiry = false,
    DateTime? expiry,
    DateTime? graceExpiry,
  }) => http.Response(
    jsonEncode([
      {
        'status': status,
        'tier': tier,
        'expires_at': omitExpiry
            ? null
            : (expiry ?? futureExpiry).toIso8601String(),
        'grace_period_expires_at': graceExpiry?.toIso8601String(),
      },
    ]),
    200,
    headers: {'content-type': 'application/json'},
  );

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_premium_lifetime_');
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List<int>.generate(32, (i) => (i * 17 + 3) % 256)),
    );
    futureExpiry = DateTime.now().add(const Duration(days: 90));
    for (final id in ['user-a', 'user-b', null]) {
      ScopeService.setCurrentUserId(id);
      await HiveService.writeEntitlement(cached(id ?? 'guest'));
    }
    ScopeService.setCurrentUserId('user-a');
    response = Completer<http.Response>();
    requested = Completer<void>();
    requests = [];
    client = SupabaseClient(
      'https://lifeos-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.host, 'lifeos-fixture.invalid');
        expect(request.url.path, '/rest/v1/subscriptions');
        requests.add(request);
        if (!requested.isCompleted) requested.complete();
        final reply = await response.future;
        // PostgREST inspects the originating request while decoding a response.
        return http.Response.bytes(
          reply.bodyBytes,
          reply.statusCode,
          headers: reply.headers,
          request: request,
        );
      }),
    );
    await authAs('user-a');
    service = PremiumService(client: client);
  });

  tearDown(() async {
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  for (final status in ['active', 'refunded']) {
    for (final transition in ['other', 'guest', 'roundtrip']) {
      test(
        '$status response cannot change caches after scope $transition',
        () async {
          final before = jsonEncode(HiveService.readAppMeta());
          final pending = service.reconcileFromServer();
          await requested.future;
          ScopeService.setCurrentUserId(
            transition == 'guest' ? null : 'user-b',
          );
          if (transition == 'roundtrip') {
            ScopeService.setCurrentUserId('user-a');
          }
          response.complete(rowResponse(status));
          await pending;
          expect(jsonEncode(HiveService.readAppMeta()), before);
        },
      );
    }
  }

  test(
    'changed auth user is rejected even before scope listener catches up',
    () async {
      final before = jsonEncode(HiveService.readAppMeta());
      final pending = service.reconcileFromServer();
      await requested.future;
      await authAs('user-b');
      response.complete(rowResponse('active'));
      await pending;
      expect(jsonEncode(HiveService.readAppMeta()), before);
    },
  );

  test(
    'same-user replacement auth session invalidates the old request',
    () async {
      final before = jsonEncode(HiveService.readAppMeta());
      final pending = service.reconcileFromServer();
      await requested.future;
      await authAs('user-a');
      response.complete(rowResponse('active'));
      await pending;
      expect(jsonEncode(HiveService.readAppMeta()), before);
    },
  );

  test('mismatched auth and storage scope never start a query', () async {
    ScopeService.setCurrentUserId('user-b');
    response.complete(rowResponse('active'));
    final before = jsonEncode(HiveService.readAppMeta());
    await service.reconcileFromServer();
    expect(requests, isEmpty);
    expect(jsonEncode(HiveService.readAppMeta()), before);
  });

  test('same-account wipe boundary invalidates a pending response', () async {
    final before = jsonEncode(HiveService.readAppMeta());
    final pending = service.reconcileFromServer();
    await requested.future;
    await BackupLifecycle.wipe(() async {});
    response.complete(rowResponse('active'));
    await pending;
    expect(jsonEncode(HiveService.readAppMeta()), before);
  });

  test(
    'automatic HTTP retry cannot apply a response after the account changes',
    () async {
      final before = jsonEncode(HiveService.readAppMeta());
      final pending = service.reconcileFromServer();
      await requested.future;
      ScopeService.setCurrentUserId('user-b');
      response.complete(
        http.Response('{"message":"fixture transient failure"}', 503),
      );
      response = Completer<http.Response>()..complete(rowResponse('active'));
      await pending;
      expect(requests, hasLength(2), reason: 'The actual SDK retry must run.');
      expect(jsonEncode(HiveService.readAppMeta()), before);
    },
  );

  test('an active wipe prevents starting a query', () async {
    response.complete(rowResponse('active'));
    final before = jsonEncode(HiveService.readAppMeta());
    await BackupLifecycle.wipe(() => service.reconcileFromServer());
    expect(requests, isEmpty);
    expect(jsonEncode(HiveService.readAppMeta()), before);
  });

  test('a signed-out client performs no HTTP or entitlement write', () async {
    var signedOutRequests = 0;
    final signedOut = SupabaseClient(
      'https://lifeos-fixture.invalid',
      'fixture-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((_) async {
        signedOutRequests++;
        throw StateError('No HTTP is permitted');
      }),
    );
    addTearDown(signedOut.dispose);
    final before = jsonEncode(HiveService.readAppMeta());
    await PremiumService(client: signedOut).reconcileFromServer();
    expect(signedOutRequests, 0);
    expect(jsonEncode(HiveService.readAppMeta()), before);
  });

  for (final period in [('monthly', 31), ('yearly', 366)]) {
    test(
      '${period.$1} fallback duration survives an absent server expiry',
      () async {
        await HiveService.writeEntitlement({
          ...?HiveService.readEntitlement(),
          'subscriptionProductId': 'lifeos.premium.${period.$1}',
        });
        response.complete(rowResponse('active', omitExpiry: true));
        final before = DateTime.now();
        await service.reconcileFromServer();
        final expiry = DateTime.parse(
          HiveService.readEntitlement()!['premiumExpiresAt'] as String,
        );
        expect(expiry.difference(before).inDays, period.$2);
        expect(HiveService.readEntitlement()!['premiumVerified'], isTrue);
      },
    );
  }

  for (final status in ['in_grace_period', 'cancelled']) {
    test(
      '$status with a paid period remaining still preserves paid access',
      () async {
        response.complete(rowResponse(status));
        await service.reconcileFromServer();
        expect(service.isPremium, isTrue);
        expect(service.isEntitlementVerified, isTrue);
        expect(service.currentTier, PremiumTier.pro);
      },
    );
  }

  test('Apple grace preserves access after the paid period expires', () async {
    final graceExpiry = DateTime.now().add(const Duration(days: 3));
    response.complete(
      rowResponse(
        'in_grace_period',
        expiry: DateTime.now().subtract(const Duration(days: 1)),
        graceExpiry: graceExpiry,
      ),
    );
    await service.reconcileFromServer();
    expect(service.isPremium, isTrue);
    expect(service.isEntitlementVerified, isTrue);
    expect(
      HiveService.readEntitlement()?['premiumExpiresAt'],
      graceExpiry.toIso8601String(),
    );
  });

  test('elapsed Apple grace does not extend paid access', () async {
    response.complete(
      rowResponse(
        'in_grace_period',
        expiry: DateTime.now().subtract(const Duration(days: 4)),
        graceExpiry: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );
    await service.reconcileFromServer();
    expect(service.isPremium, isFalse);
  });

  test(
    'a cancelled row with an explicit null tier retains prior row semantics',
    () async {
      await HiveService.writeEntitlement({
        ...?HiveService.readEntitlement(),
        'subscriptionTier': 'pro',
      });
      response.complete(rowResponse('cancelled', tier: null));
      await service.reconcileFromServer();
      expect(service.isPremium, isTrue);
      expect(HiveService.readEntitlement()!['subscriptionTier'], isNull);
      expect(HiveService.readEntitlement()!['premiumVerified'], isTrue);
    },
  );

  for (final tier in ['plus', 'pro']) {
    test(
      'current $tier response uses the real owner-filtered query and cache write',
      () async {
        response.complete(rowResponse('active', tier: tier));
        final other = HiveService.readEntitlementForScope('user-b');
        await service.reconcileFromServer();
        expect(requests, hasLength(1));
        expect(requests.single.url.queryParameters, {
          'select':
              'tier,status,expires_at,grace_period_expires_at,product_id,latest_transaction_id,original_transaction_id',
          'user_id': 'eq.user-a',
          'order': 'last_notification_at.desc.nullslast',
          'limit': '50',
        });
        expect(HiveService.readEntitlement()!['subscriptionTier'], tier);
        expect(HiveService.readEntitlement()!['premiumVerified'], isTrue);
        expect(
          HiveService.readEntitlement()!['premiumTransactionId'],
          'transaction-user-a',
        );
        expect(
          HiveService.readEntitlement()!['premiumExpiresAt'],
          futureExpiry.toIso8601String(),
        );
        expect(HiveService.readEntitlementForScope('user-b'), other);
      },
    );
  }

  test('current refund revokes only the current account', () async {
    response.complete(rowResponse('refunded'));
    final other = HiveService.readEntitlementForScope('user-b');
    await service.reconcileFromServer();
    expect(service.isPremium, isFalse);
    expect(HiveService.readEntitlement()!['premiumVerified'], isFalse);
    expect(HiveService.readEntitlementForScope('user-b'), other);
  });

  test('empty response keeps existing paid access exactly', () async {
    response.complete(http.Response('[]', 200));
    final before = jsonEncode(HiveService.readAppMeta());
    await service.reconcileFromServer();
    expect(requests, hasLength(1));
    expect(jsonEncode(HiveService.readAppMeta()), before);
  });

  test('inconclusive HTTP error cannot revoke paid access', () async {
    response.complete(
      http.Response('{"message":"fixture table unavailable"}', 400),
    );
    final before = jsonEncode(HiveService.readAppMeta());
    await service.reconcileFromServer();
    expect(requests, hasLength(1));
    expect(jsonEncode(HiveService.readAppMeta()), before);
  });

  test(
    'a scope switch on the first durable write cannot redirect the tier',
    () async {
      final other = HiveService.readEntitlementForScope('user-b');
      var writes = 0;
      final subscription = Hive.box<Map>('app_meta').watch(key: 'meta').listen((
        _,
      ) {
        writes++;
        if (writes == 1) ScopeService.setCurrentUserId('user-b');
      });
      addTearDown(subscription.cancel);
      response.complete(rowResponse('active'));
      await service.reconcileFromServer();
      expect(writes, 1);
      expect(
        HiveService.readEntitlementForScope('user-a')!['subscriptionTier'],
        'pro',
      );
      expect(HiveService.readEntitlementForScope('user-b'), other);
    },
  );
}
