// LIFE-168 · K7 uyumu: paywall'un SÖYLEDİĞİ koddaki gerçek kapıyla uyuşur ve
// zaten-abone kullanıcı satın alma başlatamaz.
//
// Kural: kapısız özellik "yalnız Premium" (free sütununda tire) yazılmaz.
// Kod kanıtı: dışa aktarma satırları `your_data_screen.dart` ve
// `/settings/export*` rotalarında kapısızdır; brain içgörü rotası kapısızdır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _CountingSubscription extends Fake implements SubscriptionService {
  int purchaseCalls = 0;
  int restoreCalls = 0;

  @override
  Future<PurchaseResult> purchase(SubscriptionProduct product) async {
    purchaseCalls++;
    return const PurchaseCancelled();
  }

  @override
  Future<void> restorePurchases() async {
    restoreCalls++;
  }
}

SubscriptionProduct _product() => const SubscriptionProduct(
  id: 'lifeos.premium.monthly',
  tier: SubscriptionTier.pro,
  period: SubscriptionPeriod.monthly,
  title: 'LifeOS Premium',
  description: '',
  price: r'$9.99',
  currencyCode: 'USD',
  rawPrice: 9.99,
);

Widget _harness({
  required _CountingSubscription service,
  required bool entitled,
  bool aiAvailable = true,
}) {
  return ProviderScope(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => aiAvailable),
      subscriptionProductsProvider.overrideWith((ref) async => [_product()]),
      subscriptionServiceProvider.overrideWithValue(service),
      isPremiumProvider.overrideWithValue(entitled),
    ],
    child: const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PaywallScreen(),
    ),
  );
}

/// Tablo satırının [free, premium] hücre metinleri.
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
  void bigView(WidgetTester tester) {
    tester.view.physicalSize = const Size(900, 5000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'comparison table matches real gates (export free, ungated free)',
    (tester) async {
      bigView(tester);
      await tester.pumpWidget(
        _harness(service: _CountingSubscription(), entitled: false),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PaywallScreen)),
      )!;

      // K7: kullanıcının kendi verisi ücret duvarına girmez.
      expect(_cells(tester, l10n.pw2RowExport), ['✓', '✓']);
      // Kapısız olduğu kodda kanıtlı satırlar.
      expect(_cells(tester, l10n.pw2RowDomains), ['✓', '✓']);
      expect(_cells(tester, l10n.pw2RowQuickAdd), ['✓', '✓']);
      expect(_cells(tester, l10n.pw2RowWeekly), ['✓', '✓']);
      expect(_cells(tester, l10n.pw2RowHealth), ['✓', '✓']);
      expect(_cells(tester, l10n.pw2RowCross), ['✓', '✓']);
      // Gerçekten kapılı satırlar değişmez.
      expect(_cells(tester, l10n.pw2RowTrackers), ['5', '∞']);
      expect(_cells(tester, l10n.pw2RowMonthly), ['–', '✓']);
      expect(_cells(tester, l10n.pw2RowAnalytics), ['–', '✓']);
      expect(_cells(tester, l10n.pw2RowAiJournal), ['–', '✓']);
      expect(_cells(tester, l10n.pw2RowVoiceZ), ['–', '✓']);
    },
  );

  testWidgets(
    'entitled user: purchase button disabled, purchase never called',
    (tester) async {
      bigView(tester);
      final service = _CountingSubscription();
      await tester.pumpWidget(_harness(service: service, entitled: true));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(PaywallScreen)),
      )!;
      final button = find.byKey(const ValueKey('premium-purchase-button'));
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(
        find.descendant(
          of: button,
          matching: find.text(l10n.pw2AlreadyPremium),
        ),
        findsOneWidget,
      );
      await tester.tap(button, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(service.purchaseCalls, 0);

      // Geri yükleme düğmesi kalır ve çalışır.
      await tester.tap(find.text(l10n.restorePurchases));
      await tester.pumpAndSettle();
      expect(service.restoreCalls, 1);
      expect(service.purchaseCalls, 0);
    },
  );

  testWidgets('non-entitled user: old flow, purchase called once', (
    tester,
  ) async {
    bigView(tester);
    final service = _CountingSubscription();
    await tester.pumpWidget(_harness(service: service, entitled: false));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(PaywallScreen)),
    )!;
    final button = find.byKey(const ValueKey('premium-purchase-button'));
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    expect(
      find.descendant(of: button, matching: find.text(l10n.pw2GoPro)),
      findsOneWidget,
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(service.purchaseCalls, 1);
  });
}
