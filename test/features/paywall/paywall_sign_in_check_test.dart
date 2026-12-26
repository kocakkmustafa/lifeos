// L2-181: a holder who has just signed in was offered
// the purchase until the app went to the background and came back. After
// every sign-in the server is now asked once for that account before a price
// is shown. Real sign-in (Supabase SDK + SupabaseAuthService, HTTP the only
// double), real encrypted storage, real PremiumService read, real plans page.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/entitlement_sign_in_check.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/auth_sdk_fixture.dart';

const _price = r'$15.99';

/// The plans a person can hold. Lifetime and yearly are no longer sold.
final _plans = <String, Map<String, Object?>>{
  'lifetime': {
    'tier': 'pro',
    'status': 'active',
    'product_id': 'com.mustafakaankocak.lifeos.pro.lifetime',
    'expires_at': null,
  },
  'yearly': {
    'tier': 'pro',
    'status': 'active',
    'product_id': SubscriptionService.kPremiumYearlyId,
    'expires_at': '2027-11-01T00:00:00Z',
  },
  'old Plus': {
    'tier': 'plus',
    'status': 'active',
    'product_id': 'com.mustafakaankocak.lifeos.plus.monthly',
    'expires_at': '2027-02-01T00:00:00Z',
  },
  'old Pro': {
    'tier': 'pro',
    'status': 'active',
    'product_id': 'com.mustafakaankocak.lifeos.pro.monthly',
    'expires_at': '2027-02-01T00:00:00Z',
  },
};

/// The server side: rows per account, a held answer, or no network.
class _Server {
  final rows = <String, List<Map<String, Object?>>>{};
  final held = <String, Completer<void>>{};
  final asked = <String>[];
  bool offline = false;

  Future<http.Response> answer(http.Request request) async {
    expect(request.method, 'GET');
    expect(request.url.path, '/rest/v1/subscriptions');
    final user = request.url.queryParameters['user_id']!.replaceFirst(
      'eq.',
      '',
    );
    asked.add(user);
    await held[user]?.future;
    if (offline) throw const SocketException('offline');
    return http.Response(
      jsonEncode([
        for (final row in rows[user] ?? const <Map<String, Object?>>[])
          {
            ...row,
            'grace_period_expires_at': null,
            'latest_transaction_id': 'transaction-$user',
            'original_transaction_id': 'transaction-$user',
            'last_notification_at': '2026-12-01T00:00:00Z',
          },
      ]),
      200,
      headers: {'content-type': 'application/json'},
    );
  }
}

/// A server read that answers when the test says so.
class _Held extends PremiumService {
  const _Held(this.answer);
  final Future<bool> answer;

  @override
  Future<bool> readAfterSignIn() => answer;
}

/// A server read that answers at once and counts.
class _Counted extends PremiumService {
  const _Counted(this.onRead);
  final int Function() onRead;

  @override
  Future<bool> readAfterSignIn() async {
    onRead();
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storage;
  late AuthSdkFixture fixture;
  late _Server server;
  late EntitlementSignInCheck check;

  Future<void> start(WidgetTester tester) async {
    await tester.runAsync(() async {
      storage = await Directory.systemTemp.createTemp('lifeos_l2_181_r3_');
      await HiveService.initForTesting(
        storage.path,
        cipher: HiveAesCipher(
          List<int>.generate(32, (i) => (i * 13 + 5) % 256),
        ),
      );
      fixture = AuthSdkFixture();
      server = _Server();
      fixture.onRest = server.answer;
      // Signed in as user-a at start, as a restored session.
      await fixture.initialize();
      check = EntitlementSignInCheck(
        premium: PremiumService(client: fixture.client),
        networkReady: () async {},
      );
      check.listen(
        fixture.service.onAuthStateChange,
        initialUserId: fixture.service.currentUser?.id,
      );
      await fixture.service.signOut();
      await pumpEventQueue();
    });
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    for (final hold in server.held.values) {
      if (!hold.isCompleted) hold.complete();
    }
    await tester.runAsync(() async {
      await pumpEventQueue();
      check.dispose();
      await fixture.dispose();
      await Hive.close();
      await storage.delete(recursive: true);
    });
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => pumpEventQueue());
    await tester.pump();
  }

  /// The SDK works on the real event loop; under load it takes more turns.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    await tester.runAsync(() async {
      final end = DateTime.now().add(const Duration(seconds: 30));
      while (!done() && DateTime.now().isBefore(end)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
  }

  /// The account is the one in use and its answer has come. Before the event
  /// of a sign-in arrives nothing is being checked yet: so the account counts
  /// too, not only the phase.
  Future<void> untilSettledFor(WidgetTester tester, String? user) => until(
    tester,
    () =>
        ScopeService.currentUserId() == user &&
        check.current == EntitlementCheckPhase.settled,
  );

  /// The server has been asked [times] times.
  Future<void> untilAsked(WidgetTester tester, int times) =>
      until(tester, () => server.asked.length >= times);

  /// Offline the SDK tries a read again after 1, 2 and 4 seconds of real time.
  Future<void> untilAnswered(WidgetTester tester) async {
    await tester.runAsync(() async {
      final end = DateTime.now().add(const Duration(seconds: 30));
      while (check.current == EntitlementCheckPhase.checking &&
          DateTime.now().isBefore(end)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
  }

  Future<void> openPlans(WidgetTester tester, {String language = 'en'}) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          entitlementSignInCheckProvider.overrideWithValue(check),
          aiAvailableProvider.overrideWith((ref) async => false),
          subscriptionProductsProvider.overrideWith(
            (ref) async => const [
              SubscriptionProduct(
                id: SubscriptionService.kPremiumMonthlyId,
                tier: SubscriptionTier.pro,
                period: SubscriptionPeriod.monthly,
                title: 'LifeOS Premium',
                description: '',
                price: _price,
                currencyCode: 'USD',
                rawPrice: 15.99,
              ),
            ],
          ),
        ],
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PaywallScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  AppLocalizations l10n(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(PaywallScreen)))!;

  void expectOffer(WidgetTester tester) {
    expect(find.textContaining(_price), findsWidgets);
    expect(find.byKey(const ValueKey('premium-purchase-button')), findsOne);
  }

  void expectNoOffer(WidgetTester tester) {
    expect(find.textContaining(_price), findsNothing);
    expect(find.byKey(const ValueKey('premium-purchase-button')), findsNothing);
  }

  for (final plan in _plans.keys) {
    for (final language in ['en', 'tr', 'ar']) {
      testWidgets('$language · $plan holder signs in: no price while the '
          'answer is open, then the right', (tester) async {
        await start(tester);
        try {
          server.rows['user-b'] = [_plans[plan]!];
          server.held['user-b'] = Completer<void>();
          await openPlans(tester, language: language);
          // A guest sees the offer.
          expectOffer(tester);

          await tester.runAsync(() => fixture.authAs('user-b'));
          await until(tester, () => server.asked.isNotEmpty);
          expect(server.asked, ['user-b']);
          expect(
            find.byKey(const ValueKey('paywall-checking-account')),
            findsOne,
          );
          expect(find.text(l10n(tester).pw2CheckingAccount), findsOne);
          expectNoOffer(tester);
          expect(tester.takeException(), isNull);

          server.held['user-b']!.complete();
          await until(
            tester,
            () => check.current == EntitlementCheckPhase.settled,
          );
          expectNoOffer(tester);
          expect(
            find.byKey(const ValueKey('paywall-checking-account')),
            findsNothing,
          );
          expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);
          expect(
            find.text(l10n(tester).paywallPlusTitle),
            plan == 'old Plus' ? findsOne : findsNothing,
          );
          expect(const PremiumService().isPremium, isTrue);
          expect(tester.takeException(), isNull);
        } finally {
          await finish(tester);
        }
      });
    }
  }

  testWidgets('the link from the mail is a sign-in too', (tester) async {
    await start(tester);
    try {
      server.rows['user-c'] = [_plans['lifetime']!];
      server.held['user-c'] = Completer<void>();
      await openPlans(tester);
      await tester.runAsync(() async {
        fixture.verifyUserId = 'user-c';
        await fixture.service.openEmailLink(
          const AuthLink(tokenHash: 'fixture-hash', type: 'signup'),
          replacing: fixture.service.currentUser?.id,
        );
      });
      await until(tester, () => server.asked.isNotEmpty);
      expect(fixture.service.currentUser?.id, 'user-c');
      expect(find.byKey(const ValueKey('paywall-checking-account')), findsOne);
      expectNoOffer(tester);
      server.held['user-c']!.complete();
      await until(tester, () => check.current == EntitlementCheckPhase.settled);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);
    } finally {
      await finish(tester);
    }
  });

  testWidgets('offline: a right this phone knows stays, nothing unknown is '
      'claimed, and the person is told', (tester) async {
    await start(tester);
    try {
      server.offline = true;
      await openPlans(tester);

      // Account A: this phone already holds a lifetime right for it.
      await tester.runAsync(() async {
        ScopeService.setCurrentUserId('user-a');
        await HiveService.writeEntitlement({
          'isPremium': true,
          'subscriptionTier': 'pro',
          'subscriptionProductId': 'com.mustafakaankocak.lifeos.pro.lifetime',
          'premiumTransactionId': 'transaction-user-a',
          'premiumExpiresAt': '2125-01-01T00:00:00.000',
          'premiumVerified': true,
        });
        ScopeService.setCurrentUserId(null);
        await fixture.authAs('user-a');
      });
      await untilAnswered(tester);
      expect(check.current, EntitlementCheckPhase.failed);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);
      expectNoOffer(tester);
      expect(const PremiumService().isPremium, isTrue);

      // Account B: nothing known here. Not claimed, said, and nothing is
      // offered to someone who may hold a right already.
      await tester.runAsync(() => fixture.authAs('user-b'));
      await untilAnswered(tester);
      expect(check.current, EntitlementCheckPhase.failed);
      expect(const PremiumService().isPremium, isFalse);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsNothing);
      expect(find.byKey(const ValueKey('paywall-check-failed')), findsOne);
      expect(find.text(l10n(tester).pw2CheckFailed), findsOne);
      expectNoOffer(tester);

      // Back online, the person asks again: B has a yearly plan.
      server.offline = false;
      server.rows['user-b'] = [_plans['yearly']!];
      // The button's own handler, on the real event loop where the SDK runs.
      final retry = tester.widget<TextButton>(
        find.byKey(const ValueKey('paywall-check-retry')),
      );
      await tester.runAsync(() async => retry.onPressed!());
      await tester.pump();
      await untilAnswered(tester);
      expect(check.current, EntitlementCheckPhase.settled);
      expect(find.byKey(const ValueKey('paywall-check-failed')), findsNothing);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);
      expectNoOffer(tester);
    } finally {
      await finish(tester);
    }
  });

  testWidgets('an answer that arrives after an account switch never lands on '
      'the other account', (tester) async {
    await start(tester);
    try {
      server.rows['user-a'] = [_plans['lifetime']!];
      server.held['user-a'] = Completer<void>();
      await openPlans(tester);
      await tester.runAsync(() => fixture.authAs('user-a'));
      await untilAsked(tester, 1);
      expect(find.byKey(const ValueKey('paywall-checking-account')), findsOne);

      // B signs in before A's answer; B has nothing.
      await tester.runAsync(() => fixture.authAs('user-b'));
      await untilSettledFor(tester, 'user-b');
      expect(check.current, EntitlementCheckPhase.settled);
      expectOffer(tester);

      server.held['user-a']!.complete();
      await settle(tester);
      await settle(tester);
      expect(ScopeService.currentUserId(), 'user-b');
      expect(const PremiumService().isPremium, isFalse);
      expect(check.current, EntitlementCheckPhase.settled);
      expectOffer(tester);
      expect(
        HiveService.readEntitlementForScope('user-a'),
        isNull,
        reason: 'the answer for A came while B was signed in',
      );
    } finally {
      await finish(tester);
    }
  });

  testWidgets('A, then B, then A again: each answer lands on its own account '
      'and only the last one decides', (tester) async {
    await start(tester);
    try {
      server.rows['user-a'] = [_plans['lifetime']!];
      server.rows['user-b'] = [_plans['old Pro']!];
      server.held['user-a'] = Completer<void>();
      server.held['user-b'] = Completer<void>();
      await openPlans(tester);
      await tester.runAsync(() => fixture.authAs('user-a'));
      await untilAsked(tester, 1);
      await tester.runAsync(() => fixture.authAs('user-b'));
      await untilAsked(tester, 2);
      // The first read of A is still open when A comes back.
      final firstA = server.held['user-a']!;
      // The second read of A is answered at once. (A completer finished here
      // would belong to the test's own clock and reach the server only at a
      // later pump.)
      server.held.remove('user-a');
      await tester.runAsync(() => fixture.authAs('user-a'));
      await untilSettledFor(tester, 'user-a');
      expect(server.asked, ['user-a', 'user-b', 'user-a']);
      expect(check.current, EntitlementCheckPhase.settled);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);

      // The late answers of the first A and of B change nothing.
      firstA.complete();
      server.held['user-b']!.complete();
      await settle(tester);
      await settle(tester);
      expect(ScopeService.currentUserId(), 'user-a');
      expect(check.current, EntitlementCheckPhase.settled);
      expect(HiveService.readEntitlementForScope('user-b'), isNull);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);
      expectNoOffer(tester);
    } finally {
      await finish(tester);
    }
  });

  testWidgets('until the app has moved its storage to the new account, '
      'neither the right of the account before nor an offer is shown', (
    tester,
  ) async {
    await start(tester);
    final events = StreamController<AuthUser?>();
    final read = Completer<bool>();
    EntitlementSignInCheck? original;
    final late = EntitlementSignInCheck(
      premium: _Held(read.future),
      networkReady: () async {},
    )..listen(events.stream, initialUserId: 'user-a');
    try {
      // A holds a lifetime right on this phone and is signed in.
      await tester.runAsync(() async {
        // start() signed the fixture out; its stream has settled.
        await pumpEventQueue();
        ScopeService.setCurrentUserId('user-a');
        await HiveService.writeEntitlement({
          'isPremium': true,
          'subscriptionTier': 'pro',
          'subscriptionProductId': 'com.mustafakaankocak.lifeos.pro.lifetime',
          'premiumTransactionId': 'transaction-user-a',
          'premiumExpiresAt': '2125-01-01T00:00:00.000',
          'premiumVerified': true,
        });
      });
      original = check;
      check = late;
      await openPlans(tester);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);

      // B signs in; an erasure under way holds the move of the storage.
      events.add(const AuthUser(id: 'user-b', email: 'b@example.test'));
      await settle(tester);
      expect(ScopeService.currentUserId(), 'user-a');
      expect(late.current, EntitlementCheckPhase.checking);
      expect(find.byKey(const ValueKey('paywall-checking-account')), findsOne);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsNothing);
      expectNoOffer(tester);

      // The storage moves; B's answer comes: B holds nothing.
      ScopeService.setCurrentUserId('user-b');
      await settle(tester);
      expect(find.byKey(const ValueKey('paywall-checking-account')), findsOne);
      read.complete(true);
      await settle(tester);
      expect(late.current, EntitlementCheckPhase.settled);
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsNothing);
      expectOffer(tester);
    } finally {
      if (!read.isCompleted) read.complete(false);
      original?.dispose();
      await tester.runAsync(events.close);
      await finish(tester);
    }
  });

  testWidgets('signing out leaves no right behind for the next person', (
    tester,
  ) async {
    await start(tester);
    try {
      server.rows['user-a'] = [_plans['lifetime']!];
      server.held['user-a'] = Completer<void>();
      await openPlans(tester);
      await tester.runAsync(() => fixture.authAs('user-a'));
      await untilAsked(tester, 1);
      // Signed out while the answer is still open.
      await tester.runAsync(() => fixture.service.signOut());
      await untilSettledFor(tester, null);
      expect(check.current, EntitlementCheckPhase.settled);
      expect(check.phaseFor('user-a'), EntitlementCheckPhase.settled);
      expectOffer(tester);
      server.held['user-a']!.complete();
      await settle(tester);
      expect(const PremiumService().isPremium, isFalse);
      expectOffer(tester);

      // A signs in, the right comes; A signs out: the guest has none.
      server.held.remove('user-a');
      await tester.runAsync(() => fixture.authAs('user-a'));
      await untilSettledFor(tester, 'user-a');
      expect(find.byKey(const ValueKey('paywall-subscribed')), findsOne);
      await tester.runAsync(() => fixture.service.signOut());
      await untilSettledFor(tester, null);
      expect(ScopeService.currentUserId(), isNull);
      expect(const PremiumService().isPremium, isFalse);
      expectOffer(tester);

      // The next person signs in: no row, nothing of A.
      await tester.runAsync(() => fixture.authAs('user-b'));
      await untilSettledFor(tester, 'user-b');
      expect(const PremiumService().isPremium, isFalse);
      expectOffer(tester);
    } finally {
      await finish(tester);
    }
  });

  testWidgets('a refreshed token of the same account asks nothing', (
    tester,
  ) async {
    await start(tester);
    try {
      await openPlans(tester);
      await tester.runAsync(() => fixture.authAs('user-a'));
      await untilSettledFor(tester, 'user-a');
      expect(server.asked, ['user-a']);
      await tester.runAsync(() async {
        await fixture.client.auth.refreshSession();
        await pumpEventQueue();
      });
      await settle(tester);
      expect(server.asked, ['user-a']);
      expect(check.current, EntitlementCheckPhase.settled);
      expectOffer(tester);
    } finally {
      await finish(tester);
    }
  });

  test('a network the start keeps closed fails the check, which runs again '
      'by itself when the network opens', () async {
    final events = StreamController<AuthUser?>();
    final gate = Completer<void>();
    var reads = 0;
    final late = EntitlementSignInCheck(
      premium: _Counted(() => ++reads),
      networkReady: () => gate.future,
      networkWait: const Duration(milliseconds: 50),
    )..listen(events.stream);
    addTearDown(() async {
      late.dispose();
      await events.close();
      ScopeService.setCurrentUserId(null);
    });
    ScopeService.setCurrentUserId('user-a');
    events.add(const AuthUser(id: 'user-a', email: 'a@example.test'));
    await pumpEventQueue();
    expect(late.current, EntitlementCheckPhase.checking);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(late.current, EntitlementCheckPhase.failed);
    expect(reads, 0);
    gate.complete();
    await pumpEventQueue();
    expect(reads, 1);
    expect(late.current, EntitlementCheckPhase.settled);
  });

  test('the app starts the check with its own auth stream', () {
    final app = File('lib/app/app.dart').readAsStringSync();
    expect(
      app,
      contains(
        'ref\n'
        '        .read(entitlementSignInCheckProvider)\n'
        '        .listen(\n'
        '          authService.onAuthStateChange,\n'
        '          initialUserId: authService.currentUser?.id,\n'
        '        );',
      ),
    );
  });
}
