// v2 kapı-3 regresyon kilidi — "kayıt sonrası ekran tazelenmiyor".
//
// Denetim bulgusu: `todayTransactionsProvider` (finans hub'ının "bugün"
// zaman çizelgesi) FutureProvider.autoDispose olsa da, quick-entry ekranı
// hub'ın ÜSTÜNE push edildiği için hub yığında canlı kalır — autoDispose
// hiç tetiklenmez. Kayıt sonrası `ref.invalidate(todayTransactionsProvider)`
// çağrılmazsa hub bayat veriyle kalır (kullanıcı kaydı görmez).
//
// Bu test, provider'ı halâ İZLEYEN bir dinleyiciyi (hub'ın yığında canlı
// kalmasının Riverpod karşılığı) `container.listen` ile simüle eder, sonra
// gerçek `FinanceQuickEntryScreen`'de "İşlemi kaydet"e dokunup provider'ın
// İKİNCİ kez hesaplandığını kilitler. Hive/Drift'e dokunulmaz —
// `financeEntryServiceProvider` no-op bir `FinanceEntryService` ile
// override edilir (depolama davranışı `finance_entry_service_test.dart`'ta
// ayrı doğrulanır; burada yalnız invalidate sözleşmesi test edilir).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'kayıt başarılı olunca todayTransactionsProvider, hâlâ izlenen bir '
    'dinleyici için yeniden hesaplanır',
    (tester) async {
      // Varsayılan 800x600 test yüzeyinde tuş takımı görünür alana sığmıyor
      // ve '7' hiç inşa edilmiyordu — diğer ekran testleriyle aynı boyut.
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var buildCount = 0;

      // Ekranın kendi navigasyon kuyruğu (context.canPop()/pop()/go()) gerçek
      // bir GoRouter bekler — yalnızca çökmeyi önlemek için minimal 2 route.
      final router = GoRouter(
        initialLocation: '/finance/quick-entry',
        routes: [
          GoRoute(path: '/finance', builder: (_, _) => const SizedBox.shrink()),
          GoRoute(
            path: '/finance/quick-entry',
            builder: (_, _) => const FinanceQuickEntryScreen(),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currencySymbolProvider.overrideWith((_) async => r'$'),
            financeEntryServiceProvider.overrideWithValue(
              FinanceEntryService((_) async {}, (_) async {}),
            ),
            todayTransactionsProvider.overrideWith((ref) async {
              buildCount++;
              return const <FinanceTransactionData>[];
            }),
          ],
          child: MaterialApp.router(
            locale: const Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      final container = ProviderScope.containerOf(
        tester.element(find.byType(FinanceQuickEntryScreen)),
        listen: false,
      );

      // Finans hub'ının yığında canlı kalıp provider'ı izlemeye devam etmesini
      // simüle eder — gerçek ekranın da (FinanceScreen) yaptığı şey budur.
      final sub = container.listen(todayTransactionsProvider, (_, _) {});
      addTearDown(sub.close);
      await tester.pump();

      expect(
        buildCount,
        1,
        reason: 'ilk izleme ile provider bir kez hesaplanır',
      );

      // Tutarı sıfırdan bir değere çıkar (0 <= amount kaydı engeller).
      await tester.tap(find.text('7').first);
      await tester.pump();

      await tester.tap(find.text('İşlemi kaydet'));
      // `_save()` async: record() (iki iç await) + invalidate tamamlanana
      // kadar birden çok pump gerekir. pumpAndSettle KULLANILMAZ — ekranın
      // sürekli tekrar eden imleç animasyonu (_BlinkingCursor) hiç yerleşmez.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(
        buildCount,
        2,
        reason:
            'kayıt sonrası ref.invalidate(todayTransactionsProvider) '
            'çağrılmazsa yığındaki finans hub\'ı bayat veriyle kalır',
      );
    },
  );
}
