// v2 kapı-3 regresyon kilidi — "kayıt sonrası ekran tazelenmiyor".
//
// Denetim bulgusu: `/health/bloodwork/entry`'e PUSH ile gidilip dönüldüğünde
// `bloodworkEntriesProvider` (autoDispose DEĞİL) hiç tazelenmiyordu — ekran
// yığında canlı kaldığı için yeni kaydı kendiliğinden görmüyordu. Fix:
// `context.push(...)` artık `await`lenir, dönüşte `ref.invalidate(...)`
// çağrılır. Bu test tam o push→dön akışını kurar ve provider'ın gerçekten
// İKİNCİ kez hesaplandığını kilitler.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  testWidgets(
      'giriş ekranından dönünce bloodworkEntriesProvider yeniden hesaplanır',
      (tester) async {
    var buildCount = 0;

    final router = GoRouter(
      initialLocation: '/health/bloodwork',
      routes: [
        GoRoute(
          path: '/health/bloodwork',
          builder: (_, _) => const BloodworkScreen(),
        ),
        GoRoute(
          path: '/health/bloodwork/entry',
          // Gerçek giriş ekranının yerine geçen minimal stub — bu test
          // yalnız "dönüşte invalidate" sözleşmesini kilitler, giriş
          // formunun kendi davranışını değil.
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => context.pop(),
                child: const Text('stub-geri'),
              ),
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bloodworkEntriesProvider.overrideWith((ref) async {
            buildCount++;
            return const <Map<String, dynamic>>[];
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

    expect(buildCount, 1,
        reason: 'BloodworkScreen ilk açılışta provider\'ı bir kez okur');

    await tester.tap(find.byType(FloatingActionButton));
    // Route geçişi: ilk pump animasyonu başlatır, sonrakiler tamamlar.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('stub-geri'), findsOneWidget);

    await tester.tap(find.text('stub-geri'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400)); // pop + invalidate

    expect(buildCount, 2,
        reason: 'dönüşte ref.invalidate(bloodworkEntriesProvider) '
            'çağrılmazsa liste yığında canlı kalan ekranda bayat kalır');
  });
}
