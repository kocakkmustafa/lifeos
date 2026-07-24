// Paywall dürüstlük katmanı (v2 LOOP 10.3 + 10.7) — render sözleşmesi.
//
// Bu satırlar ürünler (fiyatlar) yüklenemese bile GÖRÜNMELİ: gizlilik
// vaadi ve "ücretsiz katman kaldırılmaz" ilkesi mağaza durumundan bağımsız
// tek doğrudur. Bu yüzden test kasıtlı olarak BOŞ ürün listesiyle (mağaza
// başarısız senaryosu) çalışır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness() {
  return ProviderScope(
    overrides: [
      subscriptionProductsProvider.overrideWith(
        (ref) async => const <SubscriptionProduct>[],
      ),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PaywallScreen(),
    ),
  );
}

void main() {
  testWidgets(
      '10.3 gizlilik cümlesi + 10.7 fiyat ilkesi mağaza durumundan '
      'bağımsız render edilir', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.pump(const Duration(milliseconds: 50));

    // 10.3 gizlilik cümle #5 — yükseltmeyle değişmeyen tek şey.
    expect(
      find.text(
          'Yükselttiğinizde de değişmeyen tek şey: verileriniz hâlâ '
          'telefonunuzda — sen senkronu açmadıkça hiçbir şey cihazdan '
          'çıkmaz.'),
      findsOneWidget,
    );
    // 10.7 TR fiyat ilkesi — KURUCU-ONAYLI GENİŞ vaat (2026-07-24):
    // "bugün ücretsiz olan, ücretsiz kalır" — K17 fiyat çalışması serbest
    // katmanı DARALTAMAZ. Bu test o vaadin metnini kilitler.
    expect(
      find.text('Ücretsiz katman asla kaldırılmaz — bugün '
          'ücretsiz olan, ücretsiz kalır.'),
      findsOneWidget,
    );
  });
}
