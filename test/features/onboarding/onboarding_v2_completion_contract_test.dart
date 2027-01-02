// P0 SÖZLEŞMESİ: onboarding bitişi KALICI olmalı.
//
// 2026-07-25 canlı simülatör turunda bulundu: bitiş yalnız Hive'a yazılıyordu,
// açılıştaki `OnboardingRepository.normalize()` Hive'ı Drift'ten yeniden
// kurduğu için kullanıcı HER soğuk açılışta 1/7 anket ekranına geri atılıyordu.
//
// Bu test ekran↔repository sözleşmesini kilitler: onboarding'i bitiren HER
// yol Drift'e "completed" yazmalı. Mekanizmanın Drift tarafı ayrıca
// `test/data/repositories/onboarding_persistence_regression_test.dart`'ta.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/onboarding_providers.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/domain/onboarding/onboarding_state.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSeeder implements OnboardingV2Seeder {
  @override
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) async => 'fake-routine-id';

  @override
  Future<void> logFirstWater({required int cups}) async {}
}

/// Gerçek `_complete()` yolu `context.go('/home')` çağırıyor → GoRouter şart.
Widget _harness(OnboardingRepository repo) {
  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingV2Screen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => const Scaffold(body: Text('HOME-STUB')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      onboardingV2SeederProvider.overrideWithValue(_FakeSeeder()),
      onboardingRepositoryProvider.overrideWithValue(repo),
      subscriptionProductsProvider.overrideWith(
        (ref) async => const <SubscriptionProduct>[],
      ),
    ],
    child: MaterialApp.router(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

void main() {
  late AppDatabase db;
  late OnboardingRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = OnboardingRepository(db);
  });

  tearDown(() => db.close());

  testWidgets('REGRESYON: "Şimdilik geç" ile bitirmek Drift\'e completed yazar '
      '(soğuk açılışta ankete dönüş yok)', (tester) async {
    tester.view.physicalSize = const Size(900, 1900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(repo));
    await tester.pump(const Duration(milliseconds: 50));

    // Başlangıç: hiç tamamlanmamış.
    expect((await repo.getState()).exitMode, OnboardingExitMode.none);

    // 1/7 → onay + Başla
    await tester.tap(find.textContaining('teşhis ya da tedavi sunmaz'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Başla'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 120));

    // 2/7 → "Şimdilik geç" (varsayılan seed + tamamla).
    // PageView komşu sayfaları mount tuttuğu için hit-test kaprisli;
    // mevcut V2 testiyle aynı teknik: butonun callback'i doğrudan invoke
    // edilir (en son mount edilen = ileri gidilen sayfa).
    expect(
      find.text('Şu an en çok neyi düzeltmek istiyorsun?'),
      findsOneWidget,
    );
    tester
        .widgetList<TextButton>(find.widgetWithText(TextButton, 'Şimdilik geç'))
        .last
        .onPressed!();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Home'a gitti VE bitiş Drift'e yazıldı.
    expect(find.text('HOME-STUB'), findsOneWidget);

    final state = await repo.getState();
    expect(
      state.exitMode,
      OnboardingExitMode.completed,
      reason:
          'bitiş Drift\'e yazılmazsa boot normalize() Hive bayrağını '
          'false\'a çeker ve kullanıcı ankete geri atılır',
    );
    expect(state.completedAt, isNotNull);

    // Soğuk açılış simülasyonu: normalize() geri almamalı.
    await repo.normalize();
    expect((await repo.getState()).exitMode, OnboardingExitMode.completed);
  });
}
