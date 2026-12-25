// L2-088: the end of the first setup marks the start screen of a new person.
// The mark is asked once, after the setup has written its end, with the
// setup state read BEFORE that end (so a first setup is not taken for a
// finished one); a failing mark never stops the way to /home.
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
import 'package:lifeos/features/home/start_screen_choice.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeSeeder implements OnboardingV2Seeder {
  @override
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) async => 'fake-routine-id';

  @override
  Future<void> logFirstWater({required int cups}) async {}
}

Widget _harness(OnboardingRepository repo, StartNewPersonMark mark) {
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
      startNewPersonMarkProvider.overrideWithValue(mark),
    ],
    child: MaterialApp.router(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

Future<void> _finishEarly(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 1900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(find.textContaining('teşhis ya da tedavi sunmaz'));
  await tester.pump();
  await tester.tap(find.widgetWithText(FilledButton, 'Başla'));
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump(const Duration(milliseconds: 120));
  tester
      .widgetList<TextButton>(find.widgetWithText(TextButton, 'Şimdilik geç'))
      .last
      .onPressed!();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;
  late OnboardingRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = OnboardingRepository(db);
  });

  tearDown(() => db.close());

  testWidgets('a first setup asks the mark once, after its end is written, '
      'as not finished before and without water of the setup', (tester) async {
    final calls = <({bool finished, bool water, OnboardingExitMode mode})>[];
    await tester.pumpWidget(
      _harness(repo, ({
        required bool setupFinished,
        required bool setupLoggedWater,
      }) async {
        calls.add((
          finished: setupFinished,
          water: setupLoggedWater,
          mode: (await repo.getState()).exitMode,
        ));
      }),
    );
    await _finishEarly(tester);
    expect(find.text('HOME-STUB'), findsOneWidget);
    expect(calls, hasLength(1));
    expect(calls.single.finished, isFalse);
    expect(calls.single.water, isFalse);
    expect(calls.single.mode, OnboardingExitMode.completed);
  });

  testWidgets('a failing mark still leads to /home', (tester) async {
    await tester.pumpWidget(
      _harness(
        repo,
        ({required bool setupFinished, required bool setupLoggedWater}) async =>
            throw StateError('prefs closed'),
      ),
    );
    await _finishEarly(tester);
    expect(find.text('HOME-STUB'), findsOneWidget);
    expect((await repo.getState()).exitMode, OnboardingExitMode.completed);
  });
}
