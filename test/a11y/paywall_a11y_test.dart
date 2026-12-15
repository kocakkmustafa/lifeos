// LIFE-019a: paywall ekranı açık/koyu temada erişilebilirlik kılavuzları ve
// 2x metin ölçeğinde taşma yok. Ağ yok; ürünler sahte.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

const _boyut = Size(390, 844);

SubscriptionProduct _urun(SubscriptionPeriod period, String fiyat, double ham) {
  return SubscriptionProduct(
    id: 'lifeos.premium.${period.name}',
    tier: SubscriptionTier.pro,
    period: period,
    title: 'LifeOS Premium',
    description: '',
    price: fiyat,
    currencyCode: 'USD',
    rawPrice: ham,
  );
}

Future<void> _pompala(WidgetTester t, {required bool koyu, double olcek = 1}) {
  t.view.physicalSize = _boyut;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  return t
      .pumpWidget(
        ProviderScope(
          overrides: [
            aiAvailableProvider.overrideWith((ref) async => true),
            subscriptionProductsProvider.overrideWith(
              (ref) async => [
                _urun(SubscriptionPeriod.monthly, r'$9.99', 9.99),
                _urun(SubscriptionPeriod.yearly, r'$79.99', 79.99),
              ],
            ),
          ],
          child: MaterialApp(
            theme: buildAppTheme(
              brightness: koyu ? Brightness.dark : Brightness.light,
            ),
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(olcek)),
              child: child!,
            ),
            home: const PaywallScreen(),
          ),
        ),
      )
      .then((_) => t.pumpAndSettle())
      .then((_) async {
        // Testler yükleme/hata durumunda değil, ürünleri gösteren gerçek
        // paywall üstünde koşsun. 2x'te ürün satırı ekran dışında kalabilir:
        // oraya kaydırılır (taşma o bölümde de denetlenir).
        if (olcek != 1) {
          await t.scrollUntilVisible(
            find.textContaining('9.99'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
        }
        expect(find.textContaining('9.99'), findsWidgets);
      });
}

void main() {
  for (final koyu in [false, true]) {
    group('Paywall (${koyu ? 'koyu' : 'açık'})', () {
      final kilavuzlar = <String, AccessibilityGuideline Function()>{
        'Android dokunma hedefi': () => androidTapTargetGuideline,
        'iOS dokunma hedefi': () => iOSTapTargetGuideline,
        'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
        'metin karşıtlığı': () => textContrastGuideline,
      };
      for (final k in kilavuzlar.entries) {
        testWidgets(k.key, (t) async {
          final h = t.ensureSemantics();
          try {
            await _pompala(t, koyu: koyu);
            await expectLater(t, meetsGuideline(k.value()));
          } finally {
            h.dispose();
          }
        });
      }
      testWidgets('2x metin ölçeği: taşma yok', (t) async {
        await _pompala(t, koyu: koyu, olcek: 2);
        // Tembel liste: alttaki seçici, satın alma düğmesi ve yasal alt bilgi
        // de yerleşsin diye sona kadar adım adım kaydırılır.
        final liste = find.byType(Scrollable).first;
        for (var i = 0; i < 60; i++) {
          final p = t.state<ScrollableState>(liste).position;
          if (p.pixels >= p.maxScrollExtent) break;
          await t.drag(liste, const Offset(0, -300));
          await t.pump();
        }
        final son = t.state<ScrollableState>(liste).position;
        expect(son.pixels, son.maxScrollExtent);
        expect(t.takeException(), isNull);
      });
    });
  }
}
