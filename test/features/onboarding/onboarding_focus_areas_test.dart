// LIFE-P0-04b: onboarding'de atlanabilir "Bugün odak alanları" seçimi.
// Atla = hiçbir şey yazılmaz (boş); Devam = seçim saklanır; seçim zorunlu değil.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/onboarding_providers.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/features/today/domain/today_focus_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_today_focus_store.dart';

class _FakeSeeder implements OnboardingV2Seeder {
  @override
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) async => 'fake-routine-id';

  @override
  Future<void> logFirstWater({required int cups}) async {}
}

Widget _harness(InMemoryTodayFocusStore focus, OnboardingRepository repo) {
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
      todayFocusStoreProvider.overrideWithValue(focus),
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

Future<void> _toIntentStep(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 1900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _startAndAccept(WidgetTester tester) async {
  await tester.tap(find.textContaining('teşhis ya da tedavi sunmaz'));
  await tester.pump();
  await tester.tap(find.widgetWithText(FilledButton, 'Başla'));
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump(const Duration(milliseconds: 120));
}

Future<void> _chip(WidgetTester tester, String key) async {
  // PageView komşu sayfaları mount tuttuğundan hit-test kaprisli: callback.
  final chip = tester.widget<FilterChip>(find.byKey(ValueKey(key)));
  chip.onSelected!(!chip.selected);
  await tester.pump();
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
  testWidgets('seçim yapmadan Devam: odak yazılmaz (boş = genel sıralama)', (
    tester,
  ) async {
    await _toIntentStep(tester);
    final focus = InMemoryTodayFocusStore();
    await tester.pumpWidget(_harness(focus, repo));
    await tester.pump(const Duration(milliseconds: 50));
    await _startAndAccept(tester);

    tester
        .widget<GestureDetector>(
          find
              .descendant(
                of: find.byKey(const ValueKey('onb2-intent-balance')),
                matching: find.byType(GestureDetector),
              )
              .first,
        )
        .onTap!();
    await tester.pump();
    tester
        .widgetList<FilledButton>(find.byKey(const ValueKey('onb2-next')))
        .lastWhere((b) => b.onPressed != null)
        .onPressed!();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 120));

    expect(focus.writes, 0);
    expect(focus.current, isEmpty);
  });

  testWidgets('seçim + Devam: seçim saklanır', (tester) async {
    await _toIntentStep(tester);
    final focus = InMemoryTodayFocusStore();
    await tester.pumpWidget(_harness(focus, repo));
    await tester.pump(const Duration(milliseconds: 50));
    await _startAndAccept(tester);

    await _chip(tester, 'today-focus-bill');
    await _chip(tester, 'today-focus-warranty');
    tester
        .widget<GestureDetector>(
          find
              .descendant(
                of: find.byKey(const ValueKey('onb2-intent-balance')),
                matching: find.byType(GestureDetector),
              )
              .first,
        )
        .onTap!();
    await tester.pump();
    tester
        .widgetList<FilledButton>(find.byKey(const ValueKey('onb2-next')))
        .lastWhere((b) => b.onPressed != null)
        .onPressed!();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 120));

    expect(focus.current, {TodayFocusArea.bills, TodayFocusArea.warranties});
  });

  testWidgets('"Şimdilik geç" seçili olsa da odak yazmaz; akış biter', (
    tester,
  ) async {
    await _toIntentStep(tester);
    final focus = InMemoryTodayFocusStore();
    await tester.pumpWidget(_harness(focus, repo));
    await tester.pump(const Duration(milliseconds: 50));
    await _startAndAccept(tester);

    await _chip(tester, 'today-focus-appointment');
    await tester.pump();
    tester
        .widgetList<TextButton>(find.widgetWithText(TextButton, 'Şimdilik geç'))
        .last
        .onPressed!();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('HOME-STUB'), findsOneWidget);
    expect(focus.writes, 0);
    expect(focus.current, isEmpty);
  });

  testWidgets('seç -> Devam -> geri -> kaldır -> Devam: saklı küme boşalır', (
    tester,
  ) async {
    await _toIntentStep(tester);
    final focus = InMemoryTodayFocusStore();
    await tester.pumpWidget(_harness(focus, repo));
    await tester.pump(const Duration(milliseconds: 50));
    await _startAndAccept(tester);

    Future<void> next() async {
      tester
          .widgetList<FilledButton>(find.byKey(const ValueKey('onb2-next')))
          .lastWhere((b) => b.onPressed != null)
          .onPressed!();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 120));
    }

    await _chip(tester, 'today-focus-bill');
    tester
        .widget<GestureDetector>(
          find
              .descendant(
                of: find.byKey(const ValueKey('onb2-intent-balance')),
                matching: find.byType(GestureDetector),
              )
              .first,
        )
        .onTap!();
    await tester.pump();
    await next();
    expect(focus.current, {TodayFocusArea.bills});

    // Geri (ekran 1'e) -> çipi kaldır -> Devam.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 120));
    await _chip(tester, 'today-focus-bill');
    await next();
    expect(focus.current, isEmpty);
    expect(focus.writes, 2);
  });
}
