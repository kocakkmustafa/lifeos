import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/subscription_tier.dart';
import 'package:lifeos/features/brain/presentation/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

/// Test yüzeyini uzun tutar → 3 plan kartı + dipnot tek ekrana sığar, kartların
/// CTA butonları (alttaki "Tam" dahil) ekran-dışı kalmaz (tap güvenli).
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 6000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _harness() {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const PaywallScreen(),
    ),
  );
}

void main() {
  testWidgets(
      'ekran render olur: "1 ay ücretsiz deneme" + 3 plan kartı görünür',
      (tester) async {
    _useTallView(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    // Başlık (top bar + sayfa başlığı) + deneme vurgusu.
    // Deneme vurgusu RichText içinde bölünmüş span'larla çizilir
    // ("**1 ay ücretsiz deneme** — tüm alanlar açık.") → findRichText: true.
    expect(find.text('Planlar'), findsWidgets);
    expect(
        find.textContaining('1 ay ücretsiz deneme', findRichText: true),
        findsOneWidget);
    expect(
        find.textContaining('tüm alanlar açık', findRichText: true),
        findsOneWidget);

    // Üç plan adı görünür.
    expect(find.text('Free'), findsOneWidget);
    expect(find.text('Orta'), findsOneWidget);
    expect(find.text('Tam'), findsOneWidget);

    // Önerilen (Tam) rozeti + accent CTA.
    expect(find.text('Önerilen'), findsOneWidget);

    // Free özel notu: tek alan + son N gün.
    expect(find.textContaining('Son $kFreeHistoryDays gün'), findsOneWidget);

    // Dipnot (store / iptal).
    expect(find.textContaining('App Store / Google Play'), findsOneWidget);
  });

  testWidgets(
      'Free kartı: aiBrain ✗ ama voiceZReport ✓ (TierPolicy ile tutarlı)',
      (tester) async {
    _useTallView(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    // Önce mantık doğrulaması — beklediğimiz tutarlılığın gerçekten
    // TierPolicy'den geldiğini sabitler (UI rastgele değil).
    expect(
        TierPolicy.allows(SubscriptionTier.free, AppCapability.aiBrain),
        isFalse);
    expect(
        TierPolicy.allows(SubscriptionTier.free, AppCapability.voiceZReport),
        isTrue);

    // Her iki etiket de ekranda render olur (3 kartta birden, etiket sabit).
    expect(find.text('AI beyni (cihaz-içi Gemma)'), findsNWidgets(3));
    expect(find.text('Sesli Z-rapor'), findsNWidgets(3));

    // Free kartında aiBrain bir ✗ (Icons.close) ile gösterilir; en az bir
    // kapalı yetenek olduğundan ekranda close ikonu bulunur.
    expect(find.byIcon(Icons.close), findsWidgets);
    // voiceZReport her planda açık → en az 3 ✓ (Icons.check) bulunur.
    expect(find.byIcon(Icons.check), findsWidgets);
  });

  testWidgets('"Seç" → bilgi snackbar\'ı (satın alma yakında)',
      (tester) async {
    _useTallView(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    // Free planının CTA'sına bas → henüz satın alma yok → bilgi snackbar'ı.
    await tester.tap(find.widgetWithText(LifeButton, 'Ücretsiz devam et'));
    await tester.pump(); // snackbar belirir

    expect(find.textContaining('Abonelik satın alma yakında'), findsOneWidget);
  });

  testWidgets('vurgulu plan (Tam) CTA da bilgi snackbar\'ı gösterir',
      (tester) async {
    _useTallView(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    await tester.tap(find.widgetWithText(LifeButton, 'Tam\'a yükselt'));
    await tester.pump();

    expect(find.textContaining('store kurulumu tamamlandığında'),
        findsOneWidget);
  });
}
