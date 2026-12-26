// L2-181: a refused restore says why, a Plus holder is not told "Premium" and
// has a way on, and the first start offers nothing to someone with a right.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/entitlement_sign_in_check.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/purchase_verification.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/features/paywall/entitlement_repair_banner.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/paywall/restore_refusal_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _monthly = SubscriptionProduct(
  id: 'lifeos.premium.monthly',
  tier: SubscriptionTier.pro,
  period: SubscriptionPeriod.monthly,
  title: 'LifeOS Premium',
  description: '',
  price: r'$9.99',
  currencyCode: 'USD',
  rawPrice: 9.99,
);

class _Tier extends PremiumService {
  const _Tier(this.tier, {this.repair = false, this.confirmed = false});
  final PremiumTier tier;
  final bool repair;
  final bool confirmed;

  @override
  bool get isEntitlementVerified => confirmed;

  @override
  PremiumTier get currentTier => tier;

  @override
  bool get needsEntitlementRepair => repair;

  @override
  Future<void> reconcileFromServer() async {}
}

/// A server read that answers when the test says so.
class _Held extends PremiumService {
  const _Held(this.answer);
  final Future<bool> answer;

  @override
  Future<bool> readAfterSignIn() => answer;
}

class _Repairable extends _Tier {
  _Repairable() : super(PremiumTier.pro);
  bool open = true;

  @override
  bool get needsEntitlementRepair => open;
}

/// Tells [refused] while the restore runs, as the real event queue does.
class _Store extends Fake implements SubscriptionService {
  _Store(this.refusals, this.refused, {this.fails = false, this.held});
  final Future<void>? held;
  final bool fails;
  final RestoreRefusals refusals;
  final List<RestoreRefusal> refused;

  @override
  Future<void> restorePurchases() async {
    refusals.restoreStarted();
    refused.forEach(refusals.add);
    if (held != null) await held;
    if (fails) throw StateError('store');
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late RestoreRefusals refusals;
  setUp(() => refusals = RestoreRefusals());

  Widget app(
    Widget home, {
    PremiumService premium = const _Tier(PremiumTier.free),
    List<RestoreRefusal> refused = const [],
    bool fails = false,
    Future<void>? held,
    bool productsFail = false,
    Locale locale = const Locale('en'),
    double textScale = 1,
    EntitlementSignInCheck? check,
  }) => ProviderScope(
    overrides: [
      if (check != null)
        entitlementSignInCheckProvider.overrideWithValue(check),
      aiAvailableProvider.overrideWith((ref) async => false),
      subscriptionProductsProvider.overrideWith(
        (ref) async => productsFail ? const [] : [_monthly],
      ),
      premiumServiceProvider.overrideWithValue(premium),
      restoreRefusalsProvider.overrideWithValue(refusals),
      subscriptionServiceProvider.overrideWithValue(
        _Store(refusals, refused, fails: fails, held: held),
      ),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  );

  void view(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<AppLocalizations> open(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;
  }

  const shown = ValueKey('paywall-restore-refusal');

  for (final refusal in RestoreRefusal.values) {
    testWidgets('paywall tells a refused restore: ${refusal.name}', (
      tester,
    ) async {
      view(tester, const Size(900, 4000));
      final l = await open(
        tester,
        app(const PaywallScreen(), refused: [refusal]),
      );
      await tester.tap(find.text(l.restorePurchases));
      await tester.pumpAndSettle();
      expect(find.byKey(shown), findsOneWidget);
      expect(find.text(restoreRefusalText(l, refusal)), findsOneWidget);
      expect(find.text(l.restoreCompleted), findsNothing);
      expect(find.byKey(const ValueKey('premium-purchase-button')), findsOne);
    });
  }

  for (final (name, refused, fails, key) in [
    ('a failed', <RestoreRefusal>[], true, 'paywall-restore-error'),
    (
      'a refused',
      [RestoreRefusal.otherAccount],
      false,
      'paywall-restore-refusal',
    ),
  ]) {
    for (final locale in const [Locale('en'), Locale('tr'), Locale('ar')]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$name restore is told on the screen of a phone, from the '
            'top and from further down: $locale, text $scale', (tester) async {
          view(tester, const Size(360, 780));
          final l = await open(
            tester,
            app(
              const PaywallScreen(),
              refused: refused,
              fails: fails,
              locale: locale,
              textScale: scale,
            ),
          );
          final answer = find.byKey(ValueKey(key));
          await tester.tap(find.text(l.restorePurchases));
          await tester.pumpAndSettle();
          expect(answer.hitTestable(), findsOneWidget);

          await tester.drag(find.byType(ListView), const Offset(0, -1500));
          await tester.pumpAndSettle();
          expect(answer.hitTestable(), findsNothing);
          await tester.tap(find.text(l.restorePurchases));
          await tester.pumpAndSettle();
          expect(answer.hitTestable(), findsOneWidget);
          final top = tester.getTopLeft(answer).dy;
          expect(
            top,
            greaterThanOrEqualTo(tester.getTopLeft(find.byType(ListView)).dy),
          );
          expect(tester.getBottomLeft(answer).dy, lessThanOrEqualTo(780));
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final fails in [true, false]) {
    testWidgets('an account change while Restore runs: the next account reads '
        'nothing of it (fails: $fails)', (tester) async {
      view(tester, const Size(900, 4000));
      addTearDown(() => ScopeService.setCurrentUserId(null));
      ScopeService.setCurrentUserId('user-a');
      final held = Completer<void>();
      final l = await open(
        tester,
        app(const PaywallScreen(), fails: fails, held: held.future),
      );
      await tester.tap(find.text(l.restorePurchases));
      await tester.pump();
      ScopeService.setCurrentUserId('user-b');
      held.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('paywall-restore-error')), findsNothing);
      expect(find.text(l.restoreCompleted), findsNothing);
      // The button works again.
      final button = find.ancestor(
        of: find.text(l.restorePurchases),
        matching: find.byType(TextButton),
      );
      expect(tester.widget<TextButton>(button).onPressed, isNotNull);
    });
  }

  testWidgets('trying the prices again while Restore runs keeps its answer', (
    tester,
  ) async {
    view(tester, const Size(900, 4000));
    final held = Completer<void>();
    final l = await open(
      tester,
      app(const PaywallScreen(), held: held.future, productsFail: true),
    );
    await tester.tap(find.text(l.restorePurchases));
    await tester.pump();
    await tester.tap(find.text(l.retry));
    await tester.pump();
    refusals.add(RestoreRefusal.otherAccount);
    held.complete();
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedOtherAccount), findsOneWidget);
    expect(find.text(l.restoreCompleted), findsNothing);
  });

  testWidgets('a late refusal is brought into view, without motion when '
      'motion is reduced; a purchase takes it away', (tester) async {
    view(tester, const Size(360, 780));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final l = await open(tester, app(const PaywallScreen()));
    await tester.tap(find.text(l.restorePurchases));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    refusals.add(RestoreRefusal.notConfirmed);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(shown).hitTestable(), findsOneWidget);

    final buy = find.byKey(const ValueKey('premium-purchase-button'));
    await tester.pump(const Duration(seconds: 5)); // the snack bar goes
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      buy,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(buy);
    await tester.pumpAndSettle();
    expect(buy.hitTestable(), findsOneWidget);
    await tester.tap(buy);
    await tester.pumpAndSettle();
    refusals.add(RestoreRefusal.notConfirmed);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.byKey(shown), findsNothing);
  });

  testWidgets('the most useful reason stays; a new restore starts clean', (
    tester,
  ) async {
    view(tester, const Size(900, 4000));
    final refused = [RestoreRefusal.otherAccount, RestoreRefusal.unreachable];
    final l = await open(tester, app(const PaywallScreen(), refused: refused));
    await tester.tap(find.text(l.restorePurchases));
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedOtherAccount), findsOneWidget);
    expect(find.text(l.restoreRefusedUnreachable), findsNothing);

    refused.clear();
    await tester.tap(find.text(l.restorePurchases));
    await tester.pumpAndSettle();
    expect(find.byKey(shown), findsNothing);
    expect(find.text(l.restoreCompleted), findsOneWidget);

    // The store delivers the purchase after the call returned.
    refusals.add(RestoreRefusal.notConfirmed);
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedNotConfirmed), findsOneWidget);
  });

  testWidgets('Plus and an unconfirmed right read the reason too', (
    tester,
  ) async {
    view(tester, const Size(900, 4000));
    for (final premium in const [
      _Tier(PremiumTier.plus, confirmed: true),
      _Tier(PremiumTier.pro),
    ]) {
      await tester.pumpWidget(const SizedBox());
      final l = await open(
        tester,
        app(
          const PaywallScreen(),
          premium: premium,
          refused: [RestoreRefusal.unreachable],
        ),
      );
      await tester.tap(find.text(l.restorePurchases));
      await tester.pumpAndSettle();
      expect(find.text(l.restoreRefusedUnreachable), findsOneWidget);
      expect(find.text(l.restoreCompleted), findsNothing);
    }
  });

  testWidgets('the paywall is silent without a restore or with a right', (
    tester,
  ) async {
    view(tester, const Size(900, 4000));
    await open(tester, app(const PaywallScreen()));
    refusals.add(RestoreRefusal.otherAccount);
    await tester.pumpAndSettle();
    expect(find.byKey(shown), findsNothing);

    await tester.pumpWidget(const SizedBox());
    final l = await open(
      tester,
      app(
        const PaywallScreen(),
        premium: const _Tier(PremiumTier.pro, confirmed: true),
        refused: [RestoreRefusal.otherAccount],
      ),
    );
    await tester.tap(find.text(l.restorePurchases));
    await tester.pumpAndSettle();
    expect(find.byKey(shown), findsNothing);
    // The tap is still answered.
    expect(find.text(l.restoreCompleted), findsOneWidget);
  });

  testWidgets('the repair banner tells the reason and stays', (tester) async {
    final l = await open(
      tester,
      app(
        const Scaffold(body: EntitlementRepairBanner()),
        premium: const _Tier(PremiumTier.pro, repair: true),
        // The most useful reason is told, not the first one.
        refused: [RestoreRefusal.unreachable, RestoreRefusal.otherAccount],
      ),
    );
    refusals.add(RestoreRefusal.signIn);
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedSignIn), findsNothing);
    await tester.tap(find.text(l.entitlementRepairAction));
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedOtherAccount), findsOneWidget);
    expect(find.text(l.restoreRefusedUnreachable), findsNothing);
    expect(find.text(l.entitlementRepairTitle), findsOneWidget);
  });

  testWidgets('a repair that worked tells no refusal', (tester) async {
    final premium = _Repairable();
    final l = await open(
      tester,
      app(
        const Scaffold(body: EntitlementRepairBanner()),
        premium: premium,
        refused: [RestoreRefusal.otherAccount],
      ),
    );
    refusals.stream.listen((_) => premium.open = false);
    await tester.tap(find.text(l.entitlementRepairAction));
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedOtherAccount), findsNothing);
  });

  testWidgets('the banner tells a late refusal of its own restore only', (
    tester,
  ) async {
    const premium = _Tier(PremiumTier.pro, repair: true);
    const home = Scaffold(body: EntitlementRepairBanner());
    final l = await open(tester, app(home, premium: premium));
    await tester.tap(find.text(l.entitlementRepairAction));
    await tester.pumpAndSettle();
    refusals.add(RestoreRefusal.otherAccount);
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedOtherAccount), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open(tester, app(home, premium: premium));
    await tester.tap(find.text(l.entitlementRepairAction));
    await tester.pumpAndSettle();
    // The purchase screen starts its own restore above this one.
    refusals.restoreStarted();
    refusals.add(RestoreRefusal.otherAccount);
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedOtherAccount), findsNothing);
  });

  testWidgets('a repair that failed tells the error once', (tester) async {
    final l = await open(
      tester,
      app(
        const Scaffold(body: EntitlementRepairBanner()),
        premium: const _Tier(PremiumTier.pro, repair: true),
        refused: [RestoreRefusal.unreachable],
        fails: true,
      ),
    );
    await tester.tap(find.text(l.entitlementRepairAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    refusals.add(RestoreRefusal.otherAccount);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(l.genericError), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(l.restoreRefusedOtherAccount), findsNothing);
  });

  testWidgets('Plus: what it includes, a way on, no second plan', (
    tester,
  ) async {
    view(tester, const Size(900, 4000));
    final l = await open(
      tester,
      app(const PaywallScreen(), premium: const _Tier(PremiumTier.plus)),
    );
    expect(find.text(l.paywallPlusTitle), findsOneWidget);
    expect(find.text(l.paywallPlusOther), findsOneWidget);
    for (final row in [
      l.pw2RowTrackers,
      l.pw2RowMonthly,
      l.settingsRowDoctorReportTitle,
    ]) {
      expect(find.text('✓ $row'), findsOneWidget);
    }
    // Not part of Plus, and no AI promise while the provider is off.
    expect(find.textContaining(l.pw2RowAnalytics), findsNothing);
    expect(find.textContaining(l.pw2RowAiJournal), findsNothing);
    expect(find.text(l.pw2AlreadyPremium), findsNothing);
    expect(
      find.byKey(const ValueKey('paywall-manage-subscription')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('premium-purchase-button')), findsNothing);
    expect(find.textContaining(_monthly.price), findsNothing);
  });

  testWidgets('Premium keeps its own text and has no Plus block', (
    tester,
  ) async {
    view(tester, const Size(900, 4000));
    final l = await open(
      tester,
      app(const PaywallScreen(), premium: const _Tier(PremiumTier.pro)),
    );
    expect(find.text(l.pw2AlreadyPremium), findsOneWidget);
    expect(find.text(l.paywallPlusTitle), findsNothing);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the new texts fit a small phone at double size: $locale', (
      tester,
    ) async {
      view(tester, const Size(320, 6000));
      final l = await open(
        tester,
        app(
          const PaywallScreen(),
          locale: locale,
          textScale: 2,
          premium: const _Tier(PremiumTier.plus),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(l.paywallPlusOther), findsOneWidget);
      expect(find.text(l.paywallManageSubscription), findsOneWidget);
      // Four different, filled reasons in every language.
      final reasons = {
        for (final refusal in RestoreRefusal.values)
          restoreRefusalText(l, refusal),
      };
      expect(reasons, hasLength(RestoreRefusal.values.length));
      expect(reasons.any((text) => text.trim().isEmpty), isFalse);
    });
  }

  group('first start, step 7', () {
    Future<AppLocalizations> lastStep(
      WidgetTester tester,
      PremiumTier tier, {
      EntitlementSignInCheck? check,
    }) async {
      view(tester, const Size(900, 1900));
      await tester.pumpWidget(
        app(const OnboardingV2Screen(), premium: _Tier(tier), check: check),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final pages = tester.widget<PageView>(find.byType(PageView));
      pages.controller!.jumpToPage(
        pages.childrenDelegate.estimatedChildCount! - 1,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 600));
      return AppLocalizations.of(
        tester.element(find.byType(OnboardingV2Screen)),
      )!;
    }

    for (final tier in [PremiumTier.plus, PremiumTier.pro]) {
      testWidgets('${tier.name} sees no offer and one way on', (tester) async {
        final l = await lastStep(tester, tier);
        expect(find.byKey(const ValueKey('onb2-has-right')), findsOneWidget);
        expect(
          find.text(
            tier == PremiumTier.plus ? l.onb2PlusActive : l.pw2AlreadyPremium,
          ),
          findsOneWidget,
        );
        expect(find.text(l.onb2PaywallTitle), findsNothing);
        expect(find.text(l.onb2TryPro), findsNothing);
        expect(find.text(l.onb2ContinueFree), findsNothing);
        expect(find.textContaining(_monthly.price), findsNothing);
        expect(find.text(l.onb2Start).hitTestable(), findsOneWidget);
      });
    }

    // L2-181 r3: just signed in, the server's answer is still open.
    testWidgets('no price and no purchase while the account is checked', (
      tester,
    ) async {
      final events = StreamController<AuthUser?>();
      final read = Completer<bool>();
      final check = EntitlementSignInCheck(
        premium: _Held(read.future),
        networkReady: () async {},
      )..listen(events.stream);
      addTearDown(() async {
        if (!read.isCompleted) read.complete(true);
        check.dispose();
        await events.close();
        ScopeService.setCurrentUserId(null);
      });
      ScopeService.setCurrentUserId('user-a');
      events.add(const AuthUser(id: 'user-a', email: 'a@example.test'));
      await tester.pump();
      expect(check.current, EntitlementCheckPhase.checking);
      final l = await lastStep(tester, PremiumTier.free, check: check);
      expect(find.byKey(const ValueKey('onb2-checking-account')), findsOne);
      expect(find.text(l.pw2CheckingAccount), findsOne);
      expect(find.text(l.onb2TryPro), findsNothing);
      expect(find.textContaining(_monthly.price), findsNothing);
      expect(find.text(l.onb2Start).hitTestable(), findsOneWidget);

      read.complete(true);
      await tester.pump();
      await tester.pump();
      expect(check.current, EntitlementCheckPhase.settled);
      expect(find.byKey(const ValueKey('onb2-checking-account')), findsNothing);
      expect(find.text(l.onb2TryPro), findsOneWidget);
    });

    testWidgets('a read that failed is said, with a retry, and offers '
        'nothing', (tester) async {
      final events = StreamController<AuthUser?>();
      final check = EntitlementSignInCheck(
        premium: _Held(Future<bool>.value(false)),
        networkReady: () async {},
      )..listen(events.stream);
      addTearDown(() async {
        check.dispose();
        await events.close();
        ScopeService.setCurrentUserId(null);
      });
      ScopeService.setCurrentUserId('user-a');
      events.add(const AuthUser(id: 'user-a', email: 'a@example.test'));
      await tester.pump();
      await tester.pump();
      expect(check.current, EntitlementCheckPhase.failed);
      final l = await lastStep(tester, PremiumTier.free, check: check);
      expect(find.byKey(const ValueKey('onb2-check-failed')), findsOne);
      expect(find.text(l.pw2CheckFailed), findsOne);
      expect(find.byKey(const ValueKey('onb2-check-retry')), findsOne);
      expect(find.text(l.onb2TryPro), findsNothing);
      expect(find.textContaining(_monthly.price), findsNothing);
      expect(find.text(l.onb2Start).hitTestable(), findsOneWidget);
    });

    testWidgets('a right this phone knows for the account just signed in '
        'is shown while its answer is open', (tester) async {
      final events = StreamController<AuthUser?>();
      final read = Completer<bool>();
      final check = EntitlementSignInCheck(
        premium: _Held(read.future),
        networkReady: () async {},
      )..listen(events.stream);
      addTearDown(() async {
        if (!read.isCompleted) read.complete(true);
        check.dispose();
        await events.close();
        ScopeService.setCurrentUserId(null);
      });
      ScopeService.setCurrentUserId('user-b');
      events.add(const AuthUser(id: 'user-b', email: 'b@example.test'));
      await tester.pump();
      expect(check.current, EntitlementCheckPhase.checking);
      final l = await lastStep(tester, PremiumTier.pro, check: check);
      expect(find.byKey(const ValueKey('onb2-has-right')), findsOne);
      expect(find.byKey(const ValueKey('onb2-checking-account')), findsNothing);
      expect(find.text(l.onb2TryPro), findsNothing);
    });

    testWidgets('while the account is checked, not even a right of the '
        'storage is shown', (tester) async {
      final events = StreamController<AuthUser?>();
      final read = Completer<bool>();
      final check = EntitlementSignInCheck(
        premium: _Held(read.future),
        networkReady: () async {},
      )..listen(events.stream, initialUserId: 'user-a');
      addTearDown(() async {
        if (!read.isCompleted) read.complete(true);
        check.dispose();
        await events.close();
        ScopeService.setCurrentUserId(null);
      });
      ScopeService.setCurrentUserId('user-a');
      events.add(const AuthUser(id: 'user-b', email: 'b@example.test'));
      await tester.pump();
      final l = await lastStep(tester, PremiumTier.pro, check: check);
      expect(find.byKey(const ValueKey('onb2-checking-account')), findsOne);
      expect(find.byKey(const ValueKey('onb2-has-right')), findsNothing);
      expect(find.text(l.onb2TryPro), findsNothing);
    });

    for (final tier in [PremiumTier.free, PremiumTier.expired]) {
      testWidgets('${tier.name} still sees both plans', (tester) async {
        final l = await lastStep(tester, tier);
        expect(find.text(l.onb2PaywallTitle), findsOneWidget);
        expect(find.text(l.onb2TryPro), findsOneWidget);
        expect(find.byKey(const ValueKey('onb2-has-right')), findsNothing);
      });
    }
  });
}
