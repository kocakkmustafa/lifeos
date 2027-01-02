// L2-103 — the sick day on the real Today screen, over the real stores: the
// mark hides nothing the app shows, asks, and only the tap moves what is
// ticked. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../features/ui04/ui04_harness.dart' show MemoryEntries;
import '../../helpers/day_turn.dart';
import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  setUp(() async {
    await h.setUp();
    final r = RoutineRepository(h.db);
    for (final (name, module) in [('Run', 'health'), ('Read', 'education')]) {
      await r.createCustom(name: name, moduleType: module, frequency: 'daily');
    }
  });
  tearDown(h.tearDown);

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('mark, untick one, put off: only the ticked one is skipped', (
    t,
  ) async {
    t.view.physicalSize = const Size(402, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final now = DateTime.now();
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const TodayScreen())],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          ...DayTurn(now).overrides,
          dailyEntryRepositoryProvider.overrideWithValue(MemoryEntries()),
          workoutPlanProvider.overrideWithValue(
            const WorkoutPlanToday(programName: 'Program', exercises: []),
          ),
          hydrationGoalMlProvider.overrideWith((ref) => 2500),
          aiSleepMinutesProvider.overrideWith((ref) async => const {}),
          authUserProvider.overrideWith((ref) => Stream.value(null)),
          healthPlatformServiceProvider.overrideWithValue(
            HealthPlatformServiceStub(),
          ),
        ],
        child: MaterialApp.router(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await settle(t);
    Future<Map<String, bool>> skipped() async => (await t.runAsync(() async {
      final r = RoutineRepository(h.db);
      return {
        for (final x in await r.listActive())
          x.name: (await r.logsForRoutine(x.id)).any((l) => l.skipped),
      };
    }))!;
    Future<void> tap(Finder f) async {
      await t.runAsync(() async {
        await t.tap(f);
        await Future<void>.delayed(const Duration(milliseconds: 150));
      });
      await settle(t);
    }

    // The routines as the screen shows them without a mark.
    expect(find.text('Run'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    await tap(find.byKey(const Key('sick_day_mark')));
    expect(find.byKey(const Key('sick_day_card')), findsOneWidget);
    // Still there beside the question: the mark holds nothing back.
    expect(find.text('Run'), findsNWidgets(2));
    expect(find.text('Read'), findsNWidgets(2));
    expect(await skipped(), {'Run': false, 'Read': false});

    await tap(find.widgetWithText(CheckboxListTile, 'Read'));
    expect(await skipped(), {'Run': false, 'Read': false});
    await tap(find.byKey(const Key('sick_day_put_off')));
    expect(await skipped(), {'Run': true, 'Read': false});
    expect(find.text('Put off today: 1'), findsOneWidget);
    expect(find.byKey(const Key('sick_day_put_off')), findsNothing);
  });
}
