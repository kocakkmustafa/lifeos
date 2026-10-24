// "Verileriniz Hakkında" güven sayfası (v2 L1.8) — render sözleşmesi.
//
// Sayfadaki beyanlar kod gerçeğiyle birebir olmalı (beyan=kod). Bu test,
// sayfanın hero + 4 bölüm + 2 gerçek link satırıyla kurulduğunu kilitler;
// kapsam değişikliği (ör. sync kapsamı) bu metinleri de değiştirmek zorunda.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/settings/your_data_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  testWidgets('your-data page renders hero, sections and real link rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: YourDataScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Hero — onboarding vaadiyle aynı cümle (tek ağız).
    expect(
      find.text('Yerel kayıt. Elle girişler çevrimdışı çalışır.'),
      findsOneWidget,
    );
    // 4 bölüm başlığı.
    expect(find.text('NEREDE DURUYOR'), findsOneWidget);
    expect(find.text('AI NE GÖRÜYOR'), findsOneWidget);
    expect(find.text('NE SENKRONLANIR — YALNIZ SEN AÇARSAN'), findsOneWidget);
    expect(find.text('KENDİN DOĞRULA'), findsOneWidget);
    // Sync is opt-in and limited; this is not a complete-device backup.
    expect(
      find.textContaining('sen etkinleştirene kadar kapalıdır'),
      findsOneWidget,
    );
    expect(
      find.textContaining('tüm alanların eksiksiz yedeği değildir'),
      findsOneWidget,
    );
    expect(find.textContaining('asla çıkmaz'), findsNothing);
    // "Kilitlenme yok" anlatısı (v2 L6 WP3 — import/export kod gerçeği).
    expect(find.textContaining('istediğin an dışa aktar'), findsOneWidget);
    // Gerçek link satırları (ölü buton değil — InkWell onTap dolu).
    expect(find.text('Verini yedekle'), findsOneWidget);
    expect(find.text('Dışa aktar'), findsOneWidget);
    expect(find.text('Veri içe aktar'), findsOneWidget);
    expect(find.text('Gizlilik politikası'), findsOneWidget);
  });
}
