// L2-180: the purchase screen follows the consumer-information rules:
// price from the store, period, automatic renewal, end of a trial, the way to
// cancel and the immediate start are all readable BEFORE the purchase button,
// in every product language, also with very large text on a small screen.
// A subscriber never sees an offer, also while the store answer is open or
// the store cannot be reached.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _storePrice = r'$9.99';

const _monthly = SubscriptionProduct(
  id: 'lifeos.premium.monthly',
  tier: SubscriptionTier.pro,
  period: SubscriptionPeriod.monthly,
  title: 'LifeOS Premium',
  description: '',
  price: _storePrice,
  currencyCode: 'USD',
  rawPrice: 9.99,
);

class _TierService extends PremiumService {
  const _TierService(this.tier);
  final PremiumTier tier;

  @override
  PremiumTier get currentTier => tier;
}

/// Product list answers: [products] (default one monthly), an error, or never.
Widget _harness({
  PremiumTier tier = PremiumTier.free,
  Locale locale = const Locale('en'),
  double textScale = 1.0,
  Future<List<SubscriptionProduct>> Function()? store,
}) {
  return ProviderScope(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => true),
      subscriptionProductsProvider.overrideWith(
        (ref) => (store ?? () async => const [_monthly])(),
      ),
      premiumServiceProvider.overrideWithValue(_TierService(tier)),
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
      home: const PaywallScreen(),
    ),
  );
}

void _tall(WidgetTester tester, {Size size = const Size(900, 9000)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _button = ValueKey('premium-purchase-button');
const _termKeys = [
  'paywall-term-price-period',
  'paywall-term-renewal',
  'paywall-term-trial-end',
  'paywall-term-cancel',
  'paywall-term-immediate-start',
];

/// Every product language (es, pt, zh are generated aliases of es-419, pt-BR
/// and zh-Hans).
const _locales = [
  Locale('ar'),
  Locale('de'),
  Locale('en'),
  Locale.fromSubtags(languageCode: 'es', countryCode: '419'),
  Locale('fr'),
  Locale('hi'),
  Locale('id'),
  Locale('it'),
  Locale('ja'),
  Locale('ko'),
  Locale('pl'),
  Locale.fromSubtags(languageCode: 'pt', countryCode: 'BR'),
  Locale('tr'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
];

/// The [free, premium] cell texts of one comparison row.
List<String> _cells(WidgetTester tester, String label) {
  final row = find
      .ancestor(of: find.text(label), matching: find.byType(Row))
      .first;
  final texts = find
      .descendant(of: row, matching: find.byType(Text))
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .whereType<String>()
      .toList();
  expect(texts.first, label);
  return texts.sublist(1);
}

void main() {
  /// The term's text per language, from the generated localizations.
  Map<String, String> termTexts(AppLocalizations l) => {
    'paywall-term-price-period': l.pw2TermsPricePeriod(_storePrice),
    'paywall-term-renewal': l.pw2TermsRenewal,
    'paywall-term-trial-end': l.pw2TermsTrialEnd,
    'paywall-term-cancel': l.pw2TermsCancel,
    'paywall-term-immediate-start': l.pw2TermsImmediateStart,
  };

  group('every point is above the purchase button, in 14 languages', () {
    for (final key in _termKeys) {
      testWidgets(key, (tester) async {
        for (final locale in _locales) {
          _tall(tester);
          await tester.pumpWidget(_harness(locale: locale));
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(PaywallScreen)),
          )!;
          final expected = termTexts(l10n)[key]!;
          final term = find.byKey(ValueKey(key));
          expect(term, findsOneWidget, reason: '$locale $key');
          expect(
            (tester.widget<Text>(term).data ?? ''),
            expected,
            reason: '$locale $key',
          );
          expect(expected.trim(), isNotEmpty, reason: '$locale $key');
          // Above the purchase button, not below it.
          expect(
            tester.getBottomLeft(term).dy,
            lessThanOrEqualTo(tester.getTopLeft(find.byKey(_button)).dy),
            reason: '$locale $key is below the button',
          );
        }
      });
    }
  });

  testWidgets('the price is the store text, nothing is fixed in the app', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _harness(
        store: () async => const [
          SubscriptionProduct(
            id: 'lifeos.premium.monthly',
            tier: SubscriptionTier.pro,
            period: SubscriptionPeriod.monthly,
            title: 'LifeOS Premium',
            description: '',
            price: '₺123,45',
            currencyCode: 'TRY',
            rawPrice: 123.45,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('₺123,45 per month'), findsOneWidget);
    expect(find.textContaining(r'$9.99'), findsNothing);
  });

  testWidgets('free, store not reachable: terms stay, no price is invented', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _harness(store: () async => throw StateError('offline')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('paywall-term-price-period')),
      findsNothing,
    );
    for (final k in _termKeys.skip(1)) {
      expect(find.byKey(ValueKey(k)), findsOneWidget, reason: k);
    }
    expect(tester.widget<FilledButton>(find.byKey(_button)).onPressed, isNull);
  });

  testWidgets('expired subscription: the offer is shown again', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_harness(tier: PremiumTier.expired));
    await tester.pumpAndSettle();
    expect(find.byKey(_button), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(_button)).onPressed,
      isNotNull,
    );
    expect(find.text('$_storePrice per month'), findsOneWidget);
    expect(find.byKey(const ValueKey('paywall-subscribed')), findsNothing);
  });

  testWidgets('free: the doctor report is Premium only, export is free', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(PaywallScreen)),
    )!;
    // The paywall names the doctor report with the very words of the row,
    // marked "not in Free, in Premium"; the export row is free in both.
    expect(_cells(tester, l10n.settingsRowDoctorReportTitle), ['–', '✓']);
    expect(_cells(tester, l10n.pw2RowExport), ['✓', '✓']);
  });

  group('a subscriber never sees an offer', () {
    // trial: a store trial arrives as an active entitlement, same as paid.
    const subscribers = {
      'subscriber (Premium)': PremiumTier.pro,
      'trial (active entitlement)': PremiumTier.pro,
      'Plus holder (off sale)': PremiumTier.plus,
    };
    final stores = <String, Future<List<SubscriptionProduct>> Function()>{
      'store answers': () async => const [_monthly],
      'store answer still open': () =>
          Completer<List<SubscriptionProduct>>().future,
      'store offline': () async => throw StateError('offline'),
      'store list empty': () async => const [],
    };
    for (final who in subscribers.entries) {
      for (final st in stores.entries) {
        testWidgets('${who.key}, ${st.key}', (tester) async {
          _tall(tester);
          await tester.pumpWidget(_harness(tier: who.value, store: st.value));
          await tester.pump(const Duration(milliseconds: 50));
          await tester.pump(const Duration(milliseconds: 50));
          final l10n = AppLocalizations.of(
            tester.element(find.byType(PaywallScreen)),
          )!;
          expect(find.byKey(_button), findsNothing);
          expect(find.text(l10n.pw2GoPro), findsNothing);
          expect(
            find.byKey(const ValueKey('paywall-purchase-terms')),
            findsNothing,
          );
          expect(find.textContaining(_storePrice), findsNothing);
          // L2-181: Plus is not Premium; its holder reads what Plus includes.
          expect(
            find.text(
              who.value == PremiumTier.plus
                  ? l10n.paywallPlusTitle
                  : l10n.pw2AlreadyPremium,
            ),
            findsOneWidget,
          );
        });
      }
    }
  });

  group('very large text on a small screen', () {
    for (final locale in const [
      Locale('en'),
      Locale('de'),
      Locale('tr'),
      Locale('ar'),
    ]) {
      testWidgets(
        '$locale: all points readable by scrolling, button after them',
        (tester) async {
          _tall(tester, size: const Size(320, 568));
          await tester.pumpWidget(_harness(locale: locale, textScale: 2.0));
          await tester.pumpAndSettle();
          final list = find.byType(Scrollable).first;
          // Scroll down to the button; every point must have been built above it
          // (not clipped, no overflow error).
          final seen = <String>{};
          for (final k in _termKeys) {
            await tester.scrollUntilVisible(
              find.byKey(ValueKey(k)),
              200,
              scrollable: list,
            );
            expect(find.byKey(ValueKey(k)), findsOneWidget, reason: k);
            seen.add(k);
          }
          await tester.scrollUntilVisible(
            find.byKey(_button),
            200,
            scrollable: list,
          );
          expect(find.byKey(_button), findsOneWidget);
          expect(seen, _termKeys.toSet());
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
