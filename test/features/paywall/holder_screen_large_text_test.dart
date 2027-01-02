// L2-181: whoever already has a plan reads the whole screen at the largest
// text size, in Turkish and in Arabic. The same screen is looked at with the
// phone's own fonts by integration_test/manage_holder_test.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../../integration_test/helpers/nothing_cut.dart';

class _Holder extends PremiumService {
  const _Holder(this.tier);
  final PremiumTier tier;

  @override
  PremiumTier get currentTier => tier;

  @override
  bool get isEntitlementVerified => true;
}

void main() {
  for (final language in ['tr', 'ar']) {
    for (final tier in [PremiumTier.plus, PremiumTier.pro]) {
      testWidgets('nothing is cut: $language, ${tier.name}', (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              aiAvailableProvider.overrideWith((ref) async => false),
              subscriptionProductsProvider.overrideWith(
                (ref) async => const [],
              ),
              premiumServiceProvider.overrideWithValue(_Holder(tier)),
            ],
            child: MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(3.12)),
                child: child!,
              ),
              home: const PaywallScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final scroll = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        final cut = <String>{};
        for (var at = 0.0; ; at += 300) {
          scroll.jumpTo(at.clamp(0, scroll.maxScrollExtent));
          await tester.pumpAndSettle();
          cut.addAll(cutTexts(tester, find.byType(Scaffold), words: false));
          if (at >= scroll.maxScrollExtent) break;
        }
        expect(cut, isEmpty);
      });
    }
  }
}
