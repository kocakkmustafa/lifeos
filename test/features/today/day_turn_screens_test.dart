// The screens of Today, water, diet and workout stand on the day of the app:
// they turn at midnight and when the app comes back, also when the clock was
// set back, and no entry changes its day.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/screens/diet_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/hydration_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/workout_program_screen.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../helpers/day_turn.dart';
import '../ui04/ui04_harness.dart' show MemoryEntries;

final _late = DateTime(2026, 11, 18, 23, 50);

final _turns = <String, (DateTime, void Function(DayTurn, DateTime))>{
  'midnight while open': (
    DateTime(2026, 11, 19, 0, 0, 1),
    (d, at) => d.midnight(at),
  ),
  'back from the background': (
    DateTime(2026, 11, 19, 8),
    (d, at) => d.comeBack(at),
  ),
  'clock set back': (DateTime(2026, 11, 17, 9), (d, at) => d.comeBack(at)),
};

DailyEntry _entry(DateTime at, String type, double value, [Object? meta]) =>
    DailyEntry(
      date: at,
      trackerType: type,
      value: value,
      unit: '',
      meta: meta as Map<String, dynamic>?,
    );

Future<void> _pump(
  WidgetTester t,
  Widget screen,
  DayTurn day,
  MemoryEntries repo,
) async {
  t.view.physicalSize = const Size(402, 3000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => screen)],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        ...day.overrides,
        dailyEntryRepositoryProvider.overrideWithValue(repo),
        workoutPlanProvider.overrideWithValue(
          const WorkoutPlanToday(
            programName: 'Program',
            exercises: [
              PlanExercise(
                id: 'a',
                name: 'Squat',
                targetSets: 3,
                targetReps: 5,
              ),
            ],
          ),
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
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _settle(t);
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

String _shown(WidgetTester t) => t
    .widgetList<RichText>(find.byType(RichText))
    .map((r) => r.text.toPlainText())
    .join(' | ');

void main() {
  setUpAll(() {
    Hive.init(Directory.systemTemp.createTempSync('day_turn_').path);
  });

  for (final MapEntry(key: name, value: (at, turn)) in _turns.entries) {
    group(name, () {
      late MemoryEntries repo;
      late DayTurn day;
      setUp(() {
        day = DayTurn(_late);
        repo = MemoryEntries();
      });

      testWidgets('Today: header and water', (t) async {
        repo.records.add(_entry(_late, TrackerTypes.hydrationMl, 1750));
        await _pump(t, const TodayScreen(), day, repo);
        expect(_shown(t), contains('18 KASIM'));
        expect(_shown(t), contains('1.750'));

        turn(day, at);
        await _settle(t);
        expect(_shown(t), contains('${at.day} KASIM'));
        expect(_shown(t), isNot(contains('18 KASIM')));
        expect(_shown(t), isNot(contains('1.750')));
      });

      testWidgets('water: the glass of the new day is shown, the old one '
          'stays on its day', (t) async {
        repo.records.add(_entry(_late, TrackerTypes.hydrationMl, 1750));
        await _pump(t, const HydrationFrontScreen(), day, repo);
        expect(_shown(t), contains('1.750'));

        turn(day, at);
        await _settle(t);
        expect(_shown(t), isNot(contains('1.750 /')));
        final c = ProviderScope.containerOf(
          t.element(find.byType(HydrationFrontScreen)),
        );
        await c
            .read(
              healthEntriesProvider(
                DateTime(at.year, at.month, at.day),
              ).notifier,
            )
            .addEntry(_entry(day.now, TrackerTypes.hydrationMl, 330));
        await _settle(t);
        expect(_shown(t), contains('330'));
        expect(repo.records.map((e) => e.dateBucket), [
          DateTime(2026, 11, 18),
          DateTime(at.year, at.month, at.day),
        ]);
      });

      testWidgets('diet: the calories of the old day are gone', (t) async {
        repo.records.add(_entry(_late, TrackerTypes.dietKcal, 640));
        await _pump(t, const DietFrontScreen(), day, repo);
        expect(_shown(t), contains('640 / '));
        turn(day, at);
        await _settle(t);
        expect(_shown(t), isNot(contains('640 / ')));
      });

      testWidgets('workout: the sets of the old day are gone', (t) async {
        await _pump(t, const WorkoutProgramScreen(), day, repo);
        final before = _shown(t);
        final c = ProviderScope.containerOf(
          t.element(find.byType(WorkoutProgramScreen)),
        );
        final plan = c.read(workoutPlanProvider);
        expect(plan.exercises, isNotEmpty);
        await c
            .read(healthEntriesProvider(DateTime(2026, 11, 18)).notifier)
            .addEntry(
              _entry(_late, TrackerTypes.workoutSetDone, 1, <String, dynamic>{
                'exerciseId': plan.exercises.first.id,
                'setIndex': 0,
              }),
            );
        await _settle(t);
        expect(_shown(t), isNot(before));
        turn(day, at);
        await _settle(t);
        expect(_shown(t), before);
        expect(repo.records.single.dateBucket, DateTime(2026, 11, 18));
      });
    });
  }
}
