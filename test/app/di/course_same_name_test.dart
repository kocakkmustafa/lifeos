// L2-094 — two courses of one name can be told apart: each has its own hit in
// the record search, a session hit names its course, and the weekly review and
// the analytics keep one line per course. Over the real start of the write
// gate and the app's index. Invented values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/search/records/search_part_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    await h.setUp();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        searchLanguageProvider.overrideWith((_) => 'en'),
      ],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
  });
  tearDown(() async {
    container.dispose();
    await h.tearDown();
  });

  StudyLogService logs() => StudyLogService(h.db);

  /// A course with one session of today per entry of [sessions] and a weekly
  /// goal of [goal] minutes.
  Future<String> course(
    String name, {
    List<int> sessions = const [],
    int? goal,
  }) async {
    final id = await CoursesRepository(
      h.db,
    ).upsertCourse(name: name, type: 'school', startDate: '2026-12-01');
    for (final minutes in sessions) {
      await logs().logStudy(minutes: minutes, courseId: id);
    }
    if (goal != null) {
      final plans = StudyPlanService(h.db);
      await plans.saveWeeklyPlan({...await plans.loadWeeklyPlan(), id: goal});
    }
    return id;
  }

  /// What the hit of [ref] says on the screen.
  Future<String> said(String ref) async {
    final hit = await container
        .read(searchIndexProvider)
        .open(
          ref,
          owner: RecordErasureHook.currentOwnerRef(),
          enabledMask: SearchSensitive.all,
        );
    return searchPartsText(
      lookupAppLocalizations(const Locale('en')),
      'en',
      hit!.parts,
    );
  }

  Future<List<(String, int, int)>> review() async {
    container.invalidate(coursesListProvider);
    container.invalidate(weeklyStudyPlanProvider);
    container.invalidate(weeklyReviewStatsProvider);
    final week = await container.read(weeklyReviewStatsProvider.future);
    return [
      for (final s in week.subjects)
        (s.name, s.actualMinutes, s.plannedMinutes),
    ];
  }

  Future<List<(String, int)>> analytics() async {
    container.invalidate(educationRangeStatsProvider);
    final held = container.listen(educationRangeStatsProvider, (_, _) {});
    addTearDown(held.close);
    final stats = await container.read(educationRangeStatsProvider.future);
    return [for (final c in stats.byCourse) (c.name, c.minutes)];
  }

  test('each course of one name has a hit of its own', () async {
    final first = await course('Algebra', sessions: [45, 60]);
    final second = await course('algebra ', sessions: [20]);
    expect(await said('table:courses:$first'), 'Algebra · 105 min');
    expect(await said('table:courses:$second'), 'algebra · 20 min');
  });

  test('a course alone under its name says its name only', () async {
    final id = await course('Algebra', sessions: [45]);
    await course('Physics', sessions: [20]);
    expect(await said('table:courses:$id'), 'Algebra');
  });

  test('a session hit names its course', () async {
    await course('Algebra', sessions: [45]);
    final log = (await logs().logsBetween(
      DateTime.now(),
      DateTime.now(),
    )).single;
    expect(
      await said('table:study_daily_logs:${log.id}'),
      'Algebra · Study · 45 min',
    );
  });

  test(
    'a session of a course that is gone names no course and no id',
    () async {
      final id = await course('Algebra', sessions: [45]);
      final log = (await logs().logsBetween(
        DateTime.now(),
        DateTime.now(),
      )).single;
      await (h.db.update(h.db.courses)..where((t) => t.id.equals(id))).write(
        CoursesCompanion(deletedAt: Value(DateTime.now().toUtc())),
      );
      expect(await said('table:study_daily_logs:${log.id}'), 'Study · 45 min');
    },
  );

  test('the weekly review and the analytics keep one line per course, each '
      'with its own time and goal', () async {
    await course('Algebra', sessions: [45, 60], goal: 120);
    await course('Algebra', sessions: [20], goal: 30);
    await course('Algebra', goal: 90);

    expect(await review(), [
      ('Algebra', 105, 120),
      ('Algebra', 20, 30),
      ('Algebra', 0, 90),
    ]);
    expect(await analytics(), [('Algebra', 105), ('Algebra', 20)]);
  });
}
