// L2-180: the export row in Settings really exports for everyone: no paywall
// on any way to it, for free, trial, subscriber, expired and offline users.
// The doctor report stays Premium and names itself on the paywall.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/provider_credential_test_fakes.dart';

class _TierService extends PremiumService {
  const _TierService(this.tier);
  final PremiumTier tier;

  @override
  PremiumTier get currentTier => tier;
}

Future<AppLocalizations> _pump(
  WidgetTester tester, {
  required PremiumTier tier,
  bool storeOffline = false,
}) async {
  tester.view.physicalSize = const Size(900, 7000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/settings/export',
        builder: (_, _) => const Scaffold(body: Text('ROUTE export')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        aiAvailableProvider.overrideWith((ref) async => false),
        providerCredentialServiceProvider.overrideWithValue(
          CredentialFixture.onlineAccepted().service,
        ),
        premiumServiceProvider.overrideWithValue(_TierService(tier)),
        subscriptionProductsProvider.overrideWith(
          (ref) async => storeOffline ? throw StateError('offline') : const [],
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;
}

void main() {
  const cases = {
    'free': (PremiumTier.free, false, false),
    'trial (active entitlement)': (PremiumTier.pro, false, true),
    'subscriber': (PremiumTier.pro, false, true),
    'expired': (PremiumTier.expired, false, false),
    'offline, free': (PremiumTier.free, true, false),
    'offline, subscriber': (PremiumTier.pro, true, true),
  };

  for (final c in cases.entries) {
    final (tier, offline, hasReport) = c.value;
    testWidgets('${c.key}: export row opens the export, no paywall', (
      tester,
    ) async {
      final l10n = await _pump(tester, tier: tier, storeOffline: offline);
      await tester.tap(find.text(l10n.settingsRowExportTitle));
      await tester.pumpAndSettle();
      expect(find.text('ROUTE export'), findsOneWidget);
      expect(find.byType(PaywallScreen), findsNothing);
    });

    testWidgets(
      '${c.key}: doctor report ${hasReport ? 'opens' : 'asks for Premium'}',
      (tester) async {
        final l10n = await _pump(tester, tier: tier, storeOffline: offline);
        await tester.tap(find.text(l10n.settingsRowDoctorReportTitle));
        await tester.pumpAndSettle();
        if (hasReport) {
          expect(find.byType(PaywallScreen), findsNothing);
        } else {
          expect(find.byType(PaywallScreen), findsOneWidget);
          // The paywall names the report exactly: the context label is the
          // row's own title, and the comparison lists it as Premium.
          expect(
            find.text(l10n.settingsRowDoctorReportTitle.toUpperCase()),
            findsOneWidget,
          );
          expect(find.text(l10n.settingsRowDoctorReportTitle), findsOneWidget);
        }
      },
    );
  }

  test('the doctor report is Premium; free and expired do not have it', () {
    expect(
      const _TierService(
        PremiumTier.free,
      ).hasAccess(PremiumFeature.doctorReport),
      isFalse,
    );
    expect(
      const _TierService(
        PremiumTier.expired,
      ).hasAccess(PremiumFeature.doctorReport),
      isFalse,
    );
    for (final t in [PremiumTier.plus, PremiumTier.pro]) {
      expect(
        _TierService(t).hasAccess(PremiumFeature.doctorReport),
        isTrue,
        reason: '$t',
      );
    }
  });
}
