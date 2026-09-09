import 'dart:io';
// DEFTER L-014 sözleşmesi: su verisinin GÖRÜNÜR ve ULAŞILABİLİR yüzeyi.
//
// 2026-07-25 canlı UI turu: `/today/health/hydration` route tanımlıydı ama
// hiçbir nav kaynağı yoktu (orphan) → onboarding'in ilk su logu da, L3
// hızlı-girişinin "su 500" kaydı da kullanıcıya HİÇBİR yerde görünmüyordu.
// Today su kartı hem o veriyi gösterir hem ekranın giriş kapısıdır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/features/today/widgets/hydration_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness(HydrationFrontVM vm, DateTime date) => ProviderScope(
  overrides: [
    todayDateProvider.overrideWith((ref) => date),
    hydrationFrontVMProvider(date).overrideWithValue(vm),
  ],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: HydrationCard()),
  ),
);

void main() {
  final date = DateTime(2026, 7, 25);

  testWidgets('dar modüler kartta ayrıntı oku sayı satırına düşmez', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(176, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _harness(
        const HydrationFrontVM(
          totalMl: 750,
          targetMl: 2500,
          progress: .3,
          entries: [],
        ),
        date,
      ),
    );
    await tester.pump();
    expect(
      tester.getRect(find.byIcon(Icons.chevron_right)).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('750')).top),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('girilen su GÖRÜNÜR (onboarding/L3 kaydı artık kaybolmaz)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const HydrationFrontVM(
          totalMl: 750,
          targetMl: 2500,
          progress: 0.3,
          entries: [],
        ),
        date,
      ),
    );
    await tester.pump();

    expect(find.text('750'), findsOneWidget);
    expect(find.textContaining('2500'), findsOneWidget);
  });

  testWidgets('veri yokken uydurma yok — dürüstçe 0 gösterir', (tester) async {
    await tester.pumpWidget(
      _harness(
        const HydrationFrontVM(
          totalMl: 0,
          targetMl: 2500,
          progress: 0,
          entries: [],
        ),
        date,
      ),
    );
    await tester.pump();

    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('hedef aşılınca ilerleme çubuğu taşmaz (utandırma yok)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const HydrationFrontVM(
          totalMl: 4000,
          targetMl: 2500,
          progress: 1.6,
          entries: [],
        ),
        date,
      ),
    );
    await tester.pump();

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 1.0);
  });

  // KAPI ZAYIFLIĞI DÜZELTMESİ (2026-07-25): `honesty_check.sh`'ın rota
  // erişilebilirlik ratchet'ı bu kartı korumaya YETMİYOR — ratchet
  // `/today/health/hydration`'a giden bir `push` arıyor, o çağrı da bu
  // widget'ın İÇİNDE. Kart Today'den kaldırılsa bile dosya durduğu için
  // ratchet yeşil kalıyordu (yanlış güvence; kapıyı bozarak test ettim).
  // Bu test kartın GERÇEKTEN Today'de mount edildiğini kilitler.
  test('Today ekranı su kartını GERÇEKTEN mount eder', () {
    final today = File(
      'lib/features/today/today_screen.dart',
    ).readAsLinesSync().where((l) => !l.trimLeft().startsWith('//')).join('\n');
    final panel = File(
      'lib/features/today/widgets/today_domain_panel.dart',
    ).readAsStringSync();
    expect(today.contains('TodayDomainPanel('), isTrue);
    expect(
      panel.contains('HydrationCard()'),
      isTrue,
      reason:
          'kart kaldırılırsa su verisi yine görünmez olur ve '
          'hidrasyon ekranı tekrar orphan\'a düşer (DEFTER L-014)',
    );
  });
}
