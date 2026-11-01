// DÜRÜSTLÜK SÖZLEŞMESİ — hızlı işlem girişi ekranı.
//
// 2026-07-25 canlı UI turunda bulundu: ekran tasarım mock'undan devralınan
// SAHTE verilerle açılıyordu — tutar ₺342,50 ön-dolu, "Açıklama: Migros ·
// Akmerkez", "Hesap: Garanti · Bonus", sahte saat ve ölü bir açılır-ok.
// Üstelik bir AI kartı "Konum + tutar + saat → Migros pattern'iyle eşleşti"
// diyordu: uygulamada ne konum izni ne de böyle bir çıkarım var (yanlış
// yetenek iddiası + "veriler cihazda kalır" anlatısıyla çelişki), ve
// `_save()` bu alanların hiçbirini yazmıyordu.
//
// Kural: EKRANDA GÖRÜNEN = KAYDEDİLEN. Bu test o kuralı kilitler.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness() => ProviderScope(
  overrides: [currencySymbolProvider.overrideWith((_) async => r'$')],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: FinanceQuickEntryScreen(),
  ),
);

void main() {
  testWidgets('REGRESYON: uydurma marka/hesap/konum metni RENDER EDİLMEZ', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.pump(const Duration(milliseconds: 50));

    for (final fake in ['Migros', 'Akmerkez', 'Garanti', 'Bonus', '18:42']) {
      expect(
        find.textContaining(fake),
        findsNothing,
        reason: '"$fake" tasarım mock kalıntısı — canlı ekranda olamaz',
      );
    }

    // Konum-tabanlı kategorilendirme iddiası: yetenek de izin de yok.
    expect(find.textContaining('Konum'), findsNothing);
  });

  testWidgets('REGRESYON: tutar SIFIRDAN başlar (ön-dolu ₺342,50 yok)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.textContaining('342'),
      findsNothing,
      reason: 'dokunmadan kaydedince yapılmamış harcama yazılıyordu',
    );
    expect(find.text('0'), findsWidgets);
  });
}
