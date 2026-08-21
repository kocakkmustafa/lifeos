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
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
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
      await HiveService.initForTesting(tempDir!.path,
          cipher: HiveAesCipher(testKey));
      ScopeService.setCurrentUserId('user-banner-1');
      await body();
    });
  }

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.deleteFromDisk();
    final dir = tempDir;
    if (dir != null && dir.existsSync()) await dir.delete(recursive: true);
    tempDir = null;
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: EntitlementRepairBanner()),
      ),
    ));
    await tester.pump();
  }

  /// The banner's identity in the tree, read from the shipped strings rather
  /// than restated here — a copy edit must not silently disarm this gate.
  Finder bannerAction() => find.text(
      lookupAppLocalizations(const Locale('en')).entitlementRepairAction);

  testWidgets('nothing is shown to a free user', (tester) async {
    await withHive(tester, () async {});
    await pump(tester);
    expect(bannerAction(), findsNothing);
  });

  testWidgets('nothing is shown for a server-confirmed entitlement',
      (tester) async {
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

  testWidgets('nothing is shown while a fresh grant is still in flight',
      (tester) async {
    await withHive(tester, () async {
      await const PremiumService().activatePremium(
        transactionId: 'tx-fresh',
        expiresAt: DateTime.now().add(const Duration(days: 31)),
        verified: false,
      );
    });
    await pump(tester);
    expect(bannerAction(), findsNothing,
        reason: 'someone who paid five seconds ago is being told their '
            'subscription could not be confirmed');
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
          DateTime.now().subtract(const Duration(days: 3)));
    });

    await pump(tester);

    expect(bannerAction(), findsOneWidget,
        reason: 'the unattributed buyer is still told nothing — they will '
            'discover the problem only when they reinstall and have nothing');
    // Still premium: this is a prompt, not a gate (founder decision).
    expect(premium.isPremium, isTrue);
  });

  test('the banner is mounted in a screen the user can reach', () {
    // Anchored on the TYPE NAME and the import path, both of which the
    // compiler enforces, rather than on formatting: `const
    // EntitlementRepairBanner()` may be wrapped across lines, given a key, or
    // moved inside another widget, and all of those are still a mount.
    final settings =
        File('lib/features/settings/settings_screen.dart').readAsStringSync();
    expect(settings.contains('entitlement_repair_banner.dart'), isTrue,
        reason: 'settings_screen no longer imports the banner — the only '
            'consumer of isEntitlementVerified is unreachable again, and '
            'nothing else in the build would notice');
    expect(settings.contains('EntitlementRepairBanner('), isTrue,
        reason: 'the banner is imported but never constructed');
  });
}
