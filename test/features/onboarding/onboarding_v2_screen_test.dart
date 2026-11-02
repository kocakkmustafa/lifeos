import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

/// Seed çağrılarını kaydeden fake — DB'siz.
class _FakeSeeder implements OnboardingV2Seeder {
  OnboardingIntent? seededIntent;
  String? seededName;
  int waterCups = 0;

  @override
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) async {
    seededIntent = intent;
    seededName = localizedName;
    return 'fake-routine-id';
  }

  @override
  Future<void> logFirstWater({required int cups}) async {
    waterCups = cups;
  }
}

Widget _harness(_FakeSeeder seeder, {bool aiAvailable = false}) {
  return ProviderScope(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => aiAvailable),
      onboardingV2SeederProvider.overrideWithValue(seeder),
      subscriptionProductsProvider.overrideWith(
        (ref) async => const <SubscriptionProduct>[],
      ),
    ],
    child: const MaterialApp(
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: OnboardingV2Screen(),
    ),
  );
}

/// PageView geçişlerinde komşu sayfalar mount kaldığından hit-test
/// kaprisli; görünür akışı başlıklarla doğrulayıp butonu doğrudan invoke
/// ediyoruz (en son mount edilen = ileri gidilen sayfanın butonu).
Future<void> _tapNext(WidgetTester tester) async {
  final btns = tester
      .widgetList<FilledButton>(find.byKey(const ValueKey('onb2-next')))
      .toList();
  expect(btns, isNotEmpty);
  final enabled = btns.lastWhere((b) => b.onPressed != null);
  enabled.onPressed!();
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump(const Duration(milliseconds: 120));
}

void main() {
  testWidgets('AI sağlayıcısı canlıyken AI vaadi ve kanıt satırı görünür', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_harness(_FakeSeeder(), aiAvailable: true));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Hayatının tamamını gören bir AI.'), findsOneWidget);
    expect(find.text('Onayınla AI'), findsOneWidget);
  });

  testWidgets('ekran 1: vaat + disclaimer onayı olmadan Başla kilitli', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(_FakeSeeder()));
    await tester.pump(const Duration(milliseconds: 50));

    // Denetim 2026-08-13: hero'daki "tek AI" MUTLAK tekellik iddiasıydı.
    // Rakip taraması "derin birleştiren ürün BULUNAMADI" diyor — bu kanıt
    // yokluğu, yokluk kanıtı değil; ekibin kendi notu da "boşluk ölçülmüş,
    // İDDİA DEĞİL" (DEFTER L-118). Store metninde zaten yasak olan
    // karşılaştırmalı üstünlük dili uygulama içinde duruyordu.
    // Owner rule 2026-10-23: until the AI provider is live, no AI promise.
    expect(find.text('Hayatının tamamı, tek bir yerde.'), findsOneWidget);
    expect(find.text('Hayatının tamamını gören bir AI.'), findsNothing);
    expect(
      find.textContaining('tek AI'),
      findsNothing,
      reason: 'Kanıtlanamaz tekellik iddiası geri gelmemeli',
    );
    // Local logging and optional sync are distinct; no universal no-network
    // or all-stores cipher promise appears in the onboarding proof rows.
    expect(
      find.text('"Yerel kayıt. Elle girişler çevrimdışı çalışır."'),
      findsOneWidget,
    );
    // 3 gizlilik kanıtı
    expect(find.text('Yerel kayıtlar'), findsOneWidget);
    expect(find.text('Hesapsız'), findsOneWidget);
    // AI proof row only once online AI is live (see the aiAvailable test).
    expect(find.text('Onayınla AI'), findsNothing);
    expect(find.text('Cihaz-içi AI'), findsNothing);

    // 10.4 aha-moment kartı — dürüstlük sözleşmesi: örnek içgörü metni HER
    // ZAMAN "ÖRNEK İÇGÖRÜ" etiketiyle BİRLİKTE render edilir (_AhaExampleCard
    // ikisini aynı AiCard çağrısında verir — etiketsiz render kod yolu yok).
    expect(find.text('ÖRNEK İÇGÖRÜ'), findsOneWidget);
    expect(
      find.text(
        'Uykun 6 saatin altına düştüğü haftalarda '
        'harcamaların %23 artıyor.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('LifeOS senin kaydettiğin verilerde ilişkiler arar'),
      findsOneWidget,
    );

    // Onay yokken Başla disabled
    final startBtn = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Başla'),
    );
    expect(startBtn.onPressed, isNull);

    // Disclaimer satırına dokun → onay → buton aktif
    await tester.tap(find.textContaining('teşhis ya da tedavi sunmaz'));
    await tester.pump();
    final startBtn2 = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Başla'),
    );
    expect(startBtn2.onPressed, isNotNull);
  });

  testWidgets(
    'niyet seç → uyku bağlamı → SAHİCİ seed (fake seeder çağrılır) → su logu',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final seeder = _FakeSeeder();
      await tester.pumpWidget(_harness(seeder));
      await tester.pump(const Duration(milliseconds: 50));

      // 1 → 2
      await tester.tap(find.textContaining('teşhis ya da tedavi sunmaz'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Başla'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 120));

      // 2: niyet — uyku
      expect(
        find.text('Şu an en çok neyi düzeltmek istiyorsun?'),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('onb2-intent-sleep')),
      );
      await tester.tap(find.byKey(const ValueKey('onb2-intent-sleep')));
      await tester.pump();
      // Seçim gerçekten oturdu mu — Devam aktifleşmiş olmalı.
      await _tapNext(tester);

      // 3: uyku bağlamı görünür → Devam → seed
      expect(find.text('Birkaç hafif soru.'), findsOneWidget);
      await _tapNext(tester);

      // 4: twin kuruluyor — fake seeder GERÇEKTEN çağrıldı
      expect(seeder.seededIntent, OnboardingIntent.sleep);
      expect(find.text('İkinci benliğin kuruluyor.'), findsOneWidget);
      expect(find.text('Akşam sarma rutini'), findsOneWidget);
      tester
          .widgetList<FilledButton>(find.widgetWithText(FilledButton, 'Hazır'))
          .lastWhere((b) => b.onPressed != null)
          .onPressed!();
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 120));

      // 5: ilk log — 2 bardak doldur → Devam → logFirstWater(2)
      expect(find.text('Bugün için tek dokunuş.'), findsOneWidget);
      final cups = find.byIcon(Icons.local_drink_outlined);
      // 2. bardak — GestureDetector'ı doğrudan invoke (hit-test kaprissiz).
      tester
          .widget<GestureDetector>(
            find
                .ancestor(
                  of: cups.at(1),
                  matching: find.byType(GestureDetector),
                )
                .first,
          )
          .onTap!();
      await tester.pump();
      await _tapNext(tester);
      expect(seeder.waterCups, 2);

      // 6: bildirim pre-prompt göründü
      expect(find.text('Akşam rutinini hatırlatalım mı?'), findsOneWidget);
      // 10.3 izin mikro-kopyası — bildirim izni ekranında kısa dürüst teyit.
      expect(
        find.text(
          'Hatırlatmalar cihazında planlanır — onlara dair hiçbir şey cihazdan çıkmaz.',
        ),
        findsOneWidget,
      );
    },
  );
}
