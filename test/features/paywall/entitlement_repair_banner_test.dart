// LIFEOS-P0-05 — the review's finding (a) was that `isEntitlementVerified` had
// ZERO production consumers, so the field asserted an invariant the app did not
// keep. The fix is only real if a user can actually SEE it, which makes two
// separate things worth pinning:
//
//   1. the banner's own behaviour — it appears exactly when an entitlement has
//      gone unconfirmed past the grace window, and never otherwise;
//   2. that it is MOUNTED. A widget nobody renders reproduces the original
//      finding one level up, and analyze/typecheck cannot see the difference
//      (DEFTER: a router that is never mounted still compiles).
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/paywall/entitlement_repair_banner.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  Directory? tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 29 + 5) % 256);

  // Hive setup runs through tester.runAsync, NOT in a plain setUp.
  //
  // testWidgets executes its body under a fake clock, so a real file-I/O await
  // never completes there — the test does not fail, it hangs forever, which is
  // exactly how this file behaved before. Only runAsync gives it the real
  // event loop back. (The sibling suites get away with plain setUp because
  // they use test(), which is not fake-clocked.)
  Future<void> withHive(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    await tester.runAsync(() async {
      tempDir = await Directory.systemTemp.createTemp('lifeos_repair_banner_');
      await HiveService.initForTesting(
        tempDir!.path,
        cipher: HiveAesCipher(testKey),
      );
      ScopeService.setCurrentUserId('user-banner-1');
      await body();
    });
  }

  tearDown(() async {
    HiveService.debugClearOnDataChangedForTesting();
    ScopeService.setCurrentUserId(null);
    await Hive.deleteFromDisk();
    final dir = tempDir;
    if (dir != null && dir.existsSync()) await dir.delete(recursive: true);
    tempDir = null;
  });

  /// Mirrors the one wiring line app.dart owns: HiveService's change notifier
  /// drives appRefreshProvider. Without it the banner cannot know the
  /// entitlement changed, so a test that skipped this would "pass" on a build
  /// where the banner is permanently stale.
  ///
  /// The container is owned here rather than created by ProviderScope because
  /// the callback outlives the widget — set-once and static — and a ref
  /// captured from a builder becomes a ref to an unmounted widget in the next
  /// test.
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, {SubscriptionService? store}) async {
    container = ProviderContainer(
      overrides: [
        if (store != null) subscriptionServiceProvider.overrideWithValue(store),
      ],
    );
    HiveService.setOnDataChanged(
      () => container.read(appRefreshProvider.notifier).bump(),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: EntitlementRepairBanner()),
        ),
      ),
    );
    await tester.pump();
  }

  /// The banner's identity in the tree, read from the shipped strings rather
  /// than restated here — a copy edit must not silently disarm this gate.
  Finder bannerAction() => find.text(
    lookupAppLocalizations(const Locale('en')).entitlementRepairAction,
  );

  testWidgets('nothing is shown to a free user', (tester) async {
    await withHive(tester, () async {});
    await pump(tester);
    expect(bannerAction(), findsNothing);
  });

  testWidgets('nothing is shown for a server-confirmed entitlement', (
    tester,
  ) async {
    await withHive(tester, () async {
      await const PremiumService().activatePremium(
        transactionId: 'tx-ok',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: true,
      );
    });
    await pump(tester);
    expect(bannerAction(), findsNothing);
  });

  testWidgets('nothing is shown while a fresh grant is still in flight', (
    tester,
  ) async {
    await withHive(tester, () async {
      await const PremiumService().activatePremium(
        transactionId: 'tx-fresh',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
    });
    await pump(tester);
    expect(
      bannerAction(),
      findsNothing,
      reason:
          'someone who paid five seconds ago is being told their '
          'subscription could not be confirmed',
    );
  });

  testWidgets('an entitlement unconfirmed past the grace window is offered a '
      'repair', (tester) async {
    const premium = PremiumService();
    await withHive(tester, () async {
      await premium.activatePremium(
        transactionId: 'tx-stuck',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
      await premium.debugSetUnverifiedSince(
        DateTime.now().subtract(const Duration(days: 3)),
      );
    });

    await pump(tester);

    expect(
      bannerAction(),
      findsOneWidget,
      reason:
          'the unattributed buyer is still told nothing — they will '
          'discover the problem only when they reinstall and have nothing',
    );
    // Still premium: this is a prompt, not a gate (founder decision).
    expect(premium.isPremium, isTrue);
  });

  testWidgets('a repair that succeeds in the background clears the banner', (
    tester,
  ) async {
    // Pins reactivity, which the R2 review found was asserted in a comment and
    // false in the code: premiumServiceProvider is a plain Provider returning
    // a const service, so watching it alone never rebuilds. Only the setState
    // in _repair's finally was hiding the banner — meaning a reconcile from
    // the app-resume path would leave a stale "we couldn't confirm your
    // subscription" on screen for as long as Settings stayed open.
    //
    // Split in two on purpose. This half asserts the WIDGET reacts to
    // appRefreshProvider; the next asserts the WRITE raises it. Testing them
    // together through Hive's post-frame notifier made the failure ambiguous
    // between "not reactive" and "not notified", which is the whole question.
    const premium = PremiumService();
    await withHive(tester, () async {
      await premium.activatePremium(
        transactionId: 'tx-bg',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
      await premium.debugSetUnverifiedSince(
        DateTime.now().subtract(const Duration(days: 3)),
      );
    });
    await pump(tester);
    expect(bannerAction(), findsOneWidget);

    // What the resume path does: a webhook-confirmed grant written straight to
    // storage, no widget involved.
    await tester.runAsync(() async {
      await premium.activatePremium(
        transactionId: 'tx-bg',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: true,
      );
    });
    container.read(appRefreshProvider.notifier).bump();
    await tester.pump();

    expect(
      bannerAction(),
      findsNothing,
      reason:
          'the entitlement was confirmed but the banner is still telling '
          'the user it could not be — it is not watching appRefreshProvider',
    );
  });

  testWidgets(
    'unavailable store shows a retryable error without revoking access',
    (tester) async {
      const premium = PremiumService();
      await withHive(tester, () async {
        await premium.activatePremium(
          transactionId: 'tx-unavailable-store',
          expiresAt: DateTime.now().add(const Duration(days: 31)),
          verified: false,
        );
        await premium.debugSetUnverifiedSince(
          DateTime.now().subtract(const Duration(days: 3)),
        );
      });
      SubscriptionService.debugStoreSupportedOverride = true;
      addTearDown(() => SubscriptionService.debugStoreSupportedOverride = null);
      final store = SubscriptionService.testStore(
        purchaseStream: const Stream.empty(),
        isAvailable: () async => false,
        queryProductDetails: (_) async => throw StateError('not reached'),
        buyNonConsumable: (_) async => throw StateError('not reached'),
        restorePurchases: () async => throw StateError('not reached'),
      );
      addTearDown(store.dispose);
      await pump(tester, store: store);
      await tester.tap(bannerAction());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text(lookupAppLocalizations(const Locale('en')).genericError),
        findsOneWidget,
      );
      expect(bannerAction(), findsOneWidget);
      expect(premium.isPremium, isTrue);
      expect(premium.isEntitlementVerified, isFalse);
    },
  );

  // Pinned after all, and not by me: the R2 reviewer disagreed with my "cannot
  // be tested here" and supplied the technique. Skip the widget harness
  // entirely — a plain test() with a manually driven frame flushes
  // addPostFrameCallback with no fake clock and no runAsync in the way.
  //
  // Worth keeping the lesson attached: I concluded "the harness cannot observe
  // this" from two failures inside testWidgets and stopped. The harness was
  // the wrong tool, not an obstacle.
  group('an entitlement change raises the app-wide refresh signal', () {
    late Directory dir;
    final key = List<int>.generate(32, (i) => (i * 31 + 11) % 256);

    Future<void> flushFrame(TestWidgetsFlutterBinding b) async {
      b.handleBeginFrame(Duration.zero);
      b.handleDrawFrame();
    }

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lifeos_notify_');
      await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
      ScopeService.setCurrentUserId('user-notify');
      HiveService.debugClearOnDataChangedForTesting();
    });

    tearDown(() async {
      HiveService.debugClearOnDataChangedForTesting();
      ScopeService.setCurrentUserId(null);
      await Hive.deleteFromDisk();
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    test('writeEntitlement notifies', () async {
      final b = TestWidgetsFlutterBinding.ensureInitialized();
      var n = 0;
      HiveService.setOnDataChanged(() => n++);

      await HiveService.writeEntitlement({'isPremium': true});
      await flushFrame(b);

      expect(
        n,
        greaterThan(0),
        reason:
            'an entitlement change raised no signal, so nothing showing '
            'entitlement state can update itself — the repair banner would '
            'sit there stale after the server confirmed the subscription',
      );
    });

    test('plain writeAppMeta does NOT notify (control)', () async {
      // The reason writeEntitlement needs its own call: this is the write it
      // is built on, and it is deliberately silent — deviceId and migration
      // bookkeeping share that map and must not churn the UI.
      final b = TestWidgetsFlutterBinding.ensureInitialized();
      var n = 0;
      HiveService.setOnDataChanged(() => n++);

      await HiveService.writeAppMeta({'deviceId': 'x'});
      await flushFrame(b);

      expect(n, 0);
    });
  });

  test('the banner is mounted in a screen the user can reach', () {
    // Anchored on the TYPE NAME and the import path, both of which the
    // compiler enforces, rather than on formatting: `const
    // EntitlementRepairBanner()` may be wrapped across lines, given a key, or
    // moved inside another widget, and all of those are still a mount.
    final settings = File(
      'lib/features/settings/settings_screen.dart',
    ).readAsStringSync();
    expect(
      settings.contains('entitlement_repair_banner.dart'),
      isTrue,
      reason:
          'settings_screen no longer imports the banner — the only '
          'consumer of isEntitlementVerified is unreachable again, and '
          'nothing else in the build would notice',
    );
    expect(
      settings.contains('EntitlementRepairBanner('),
      isTrue,
      reason: 'the banner is imported but never constructed',
    );
  });
}
