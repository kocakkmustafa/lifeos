// L2-094 — a course deleted from the search: its sessions and its weekly plan
// go with it and come back with the undo; and a session whose course is gone
// all the same (an older app, another device) has one name on every screen,
// never an id, and is found, opened and deleted by the search. Over the REAL
// start of the write gate, the app's index and the real screens. Invented
// values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/presentation/screens/education_history_screen.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/features/education/presentation/screens/weekly_review_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/screens/education_analytics_screen.dart';
import 'package:lifeos/features/search/records/search_part_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  var speaks = 'en';
  late ProviderContainer container;

  setUp(() async {
    speaks = 'en';
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    await h.setUp();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        searchLanguageProvider.overrideWith((_) => speaks),
      ],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
  });
  tearDown(() async {
    container.dispose();
    await h.tearDown();
  });

  String owner() => RecordErasureHook.currentOwnerRef();
  CoursesRepository repo() => CoursesRepository(h.db);
  StudyLogService logs() => StudyLogService(h.db);

  Future<String> course(String name) =>
      repo().upsertCourse(name: name, type: 'school', startDate: '2026-12-01');

  /// Two sessions of today and a weekly plan on a new course [name].
  Future<String> studied(String name) async {
    final id = await course(name);
    await logs().logStudy(minutes: 45, courseId: id, note: 'chapter one');
    await logs().logStudy(minutes: 60, courseId: id);
    await StudyPlanService(h.db).saveWeeklyPlan({id: 120});
    return id;
  }

  /// The course is marked deleted and its sessions are not, as an older app
  /// left them.
  Future<void> leaveAlone(String id) =>
      (h.db.update(h.db.courses)..where((t) => t.id.equals(id))).write(
        CoursesCompanion(deletedAt: Value(DateTime.now().toUtc())),
      );

  Future<Set<Object>> all() async => {
    ...await h.db.select(h.db.courses).get(),
    ...await h.db.select(h.db.studyDailyLogs).get(),
    ...await h.db.select(h.db.studyPrograms).get(),
  };
  Future<List<StudyDailyLogData>> today() =>
      logs().logsBetween(DateTime.now(), DateTime.now());

  Future<List<String>> find_(String text) => container
      .read(searchIndexProvider)
      .search(
        SearchQuery(text: text),
        owner: owner(),
        enabledMask: SearchSensitive.all,
      );
  Future<SearchHit> open(String ref) async => (await container
      .read(searchIndexProvider)
      .open(ref, owner: owner(), enabledMask: SearchSensitive.all))!;
  FoundRecordDelete deletes() => container.read(foundRecordDeleteProvider);

  for (final user in [null, 'user-a']) {
    group(user == null ? 'guest' : 'account', () {
      setUp(() => ScopeService.setCurrentUserId(user));

      test('a course deleted from the search takes its sessions and its '
          'plan, says so before, and the undo brings all of it back', () async {
        final id = await studied('Algebra');
        final other = await course('Physics');
        await logs().logStudy(minutes: 20, courseId: other);
        final before = await all();
        final hit = await open('table:courses:$id');
        expect(FoundRecordDelete.takesMore(hit), isTrue);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect([for (final l in await today()) l.minutesStudied], [20]);
        expect(await StudyPlanService(h.db).loadWeeklyPlan(), isEmpty);
        expect(await logs().minutesByCourse(DateTime.now(), DateTime.now()), {
          'Physics': 20,
        });
        expect(await find_('algebra'), isEmpty);
        expect(await find_('chapter'), isEmpty);

        expect(deletes().undoable(hit), isTrue);
        expect(await deletes().undo(hit, owner: owner()), isTrue);
        expect(await all(), before);
        expect(await find_('chapter'), hasLength(1));
      });

      test('a session whose course is gone is found by the app\'s word in '
          'the person\'s language, opened, deleted, brought back', () async {
        final id = await studied('Algebra');
        await leaveAlone(id);
        final sessions = {
          for (final l in await today()) 'table:study_daily_logs:${l.id}',
        };
        expect((await find_('study')).toSet(), sessions);
        speaks = 'tr';
        container.invalidate(searchLanguageProvider);
        expect((await find_('ders çalışma')).toSet(), sessions);

        for (final ref in sessions) {
          final hit = await open(ref);
          final shown = searchPartsText(
            lookupAppLocalizations(const Locale('en')),
            'en',
            hit.parts,
          );
          expect(shown, contains('Study'));
          expect(shown, isNot(contains(id)));
          expect(await deletes().offered(hit), isTrue);
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
          );
          expect(await deletes().undo(hit, owner: owner()), isTrue);
          expect(
            await deletes().delete(await open(ref), owner: owner()),
            FoundDeleteResult.deleted,
          );
        }
        expect(await today(), isEmpty);
      });
    });
  }

  test('a course of that name made since: the undo makes no second', () async {
    ScopeService.setCurrentUserId('user-a');
    final id = await studied('Algebra');
    final hit = await open('table:courses:$id');
    await deletes().delete(hit, owner: owner());
    await course('algebra ');
    expect(await deletes().undo(hit, owner: owner()), isFalse);
    expect(await repo().getCourses(), hasLength(1));
    expect(await today(), isEmpty);
  });

  test('two courses of one name stood before: the undo brings back the one '
      'deleted', () async {
    ScopeService.setCurrentUserId('user-a');
    final id = await studied('Algebra');
    await course('algebra');
    final before = await all();
    final hit = await open('table:courses:$id');
    await deletes().delete(hit, owner: owner());
    expect(await deletes().undo(hit, owner: owner()), isTrue);
    expect(await all(), before);
  });

  for (final which in ['first', 'last']) {
    test('the $which session takes its course, a second of the name stood '
        'before: the undo brings both back', () async {
      ScopeService.setCurrentUserId('user-a');
      await logs().logStudy(
        minutes: 45,
        courseName: 'Algebra',
        createCourseIfMissing: true,
      );
      final made = (await today()).single;
      if (which == 'last') {
        await logs().logStudy(minutes: 30, courseId: made.courseId);
      }
      await course('algebra ');
      Future<void> gone(String id) async => expect(
        await deletes().delete(
          await open('table:study_daily_logs:$id'),
          owner: owner(),
        ),
        FoundDeleteResult.deleted,
      );
      var last = made;
      if (which == 'last') {
        last = (await today()).firstWhere((l) => l.id != made.id);
        await gone(made.id);
      }
      final before = await all();
      final hit = await open('table:study_daily_logs:${last.id}');
      await gone(last.id);
      expect(await repo().getCourses(), hasLength(1));
      expect(await deletes().undo(hit, owner: owner()), isTrue);
      expect(await all(), before);
      expect(await repo().getCourses(), hasLength(2));
    });
  }

  test('two courses of one name stood before, a third is made since: the undo '
      'makes no third', () async {
    ScopeService.setCurrentUserId('user-a');
    final id = await studied('Algebra');
    await course('algebra');
    final hit = await open('table:courses:$id');
    await deletes().delete(hit, owner: owner());
    final third = await course(' ALGEBRA');
    expect(await deletes().undo(hit, owner: owner()), isFalse);
    expect(await repo().getCourses(), hasLength(2));
    expect(await today(), isEmpty);
    // Gone again: the way is free.
    expect(deletes().undoable(hit), isTrue);
    await repo().softDeleteCourse(third);
    expect(await deletes().undo(hit, owner: owner()), isTrue);
    expect(await repo().getCourses(), hasLength(2));
  });

  test('a session took its course, a second of the name stood before, a third '
      'is made since: the undo makes no third', () async {
    ScopeService.setCurrentUserId('user-a');
    await logs().logStudy(
      minutes: 45,
      courseName: 'Algebra',
      createCourseIfMissing: true,
    );
    final log = (await today()).single;
    await course('algebra ');
    final hit = await open('table:study_daily_logs:${log.id}');
    await deletes().delete(hit, owner: owner());
    expect(await repo().getCourses(), hasLength(1));
    final third = await course('ALGEBRA');
    expect(await deletes().undo(hit, owner: owner()), isFalse);
    expect(await repo().getCourses(), hasLength(2));
    expect(await today(), isEmpty);
    await repo().softDeleteCourse(third);
    expect(await deletes().undo(hit, owner: owner()), isTrue);
    expect(await repo().getCourses(), hasLength(2));
  });

  test('two undos at the same time run once', () async {
    ScopeService.setCurrentUserId('user-a');
    final id = await studied('Algebra');
    final before = await all();
    final hit = await open('table:courses:$id');
    await deletes().delete(hit, owner: owner());
    Future<int> undone() async => [
      for (final j in await h.db.select(h.db.writeJournals).get())
        if (j.undoOf != null) j,
    ].length;
    expect(await undone(), 0);
    final answers = await Future.wait([
      deletes().undo(hit, owner: owner()),
      deletes().undo(hit, owner: owner()),
    ]);
    expect(answers, unorderedEquals([true, false]));
    expect(await undone(), 1);
    expect(await all(), before);
    expect(deletes().undoable(hit), isFalse);
  });

  group('an undo that can never run is not offered again', () {
    Future<SearchHit> deleted(String ref) async {
      final hit = await open(ref);
      expect(
        await deletes().delete(hit, owner: owner()),
        FoundDeleteResult.deleted,
      );
      expect(deletes().undoable(hit), isTrue);
      return hit;
    }

    setUp(() => ScopeService.setCurrentUserId('user-a'));

    test('its course was deleted since', () async {
      final id = await studied('Algebra');
      final log = (await today()).first;
      final hit = await deleted('table:study_daily_logs:${log.id}');
      await repo().softDeleteCourse(id);
      expect(await deletes().undo(hit, owner: owner()), isFalse);
      expect(deletes().undoable(hit), isFalse);
    });

    test('the record was written anew since', () async {
      final id = await studied('Algebra');
      final log = (await today()).first;
      final hit = await deleted('table:study_daily_logs:${log.id}');
      await (h.db.update(h.db.studyDailyLogs)
            ..where((t) => t.id.equals(log.id)))
          .write(const StudyDailyLogsCompanion(minutesStudied: Value(99)));
      expect(await deletes().undo(hit, owner: owner()), isFalse);
      expect(deletes().undoable(hit), isFalse);
      expect(await repo().getCourse(id), isNotNull);
    });

    test('another account is in front; back in the first it is offered '
        'again', () async {
      final id = await studied('Algebra');
      final hit = await deleted('table:courses:$id');
      final first = owner();
      ScopeService.setCurrentUserId('user-b');
      expect(await deletes().undo(hit, owner: first), isFalse);
      expect(deletes().undoable(hit), isFalse);
      ScopeService.setCurrentUserId('user-a');
      expect(deletes().undoable(hit), isTrue);
      expect(await deletes().undo(hit, owner: first), isTrue);
    });
  });

  test('a refused undo is offered again and runs once', () async {
    ScopeService.setCurrentUserId('user-a');
    await logs().logStudy(
      minutes: 45,
      courseName: 'Algebra',
      createCourseIfMissing: true,
    );
    final log = (await today()).single;
    final before = await all();
    final hit = await open('table:study_daily_logs:${log.id}');
    await deletes().delete(hit, owner: owner());
    final since = await course('algebra');
    expect(await deletes().undo(hit, owner: owner()), isFalse);
    expect(deletes().undoable(hit), isTrue);
    expect(await today(), isEmpty);
    // Another owner's turn: nothing runs, the offer stays for the first.
    final first = owner();
    ScopeService.setCurrentUserId('user-b');
    expect(await deletes().undo(hit, owner: first), isFalse);
    ScopeService.setCurrentUserId('user-a');
    await repo().softDeleteCourse(since);
    expect(await deletes().undo(hit, owner: owner()), isTrue);
    expect((await all()).containsAll(before), isTrue);
    expect(deletes().undoable(hit), isFalse);
    expect(await deletes().undo(hit, owner: owner()), isFalse);
  });

  test('the weekly review does not count the goal of a course that is '
      'gone', () async {
    ScopeService.setCurrentUserId('user-a');
    await leaveAlone(await studied('Algebra'));
    final week = await container.read(weeklyReviewStatsProvider.future);
    expect(week.totalMinutes, 105);
    expect(week.plannedMinutes, 0);
    expect(week.completion, isNull);
    expect([for (final s in week.subjects) s.name], ['']);
  });

  group('on the screens', () {
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 12; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    for (final (language, word) in [('en', 'Study'), ('tr', 'Ders çalışma')]) {
      for (final (name, screen) in [
        ('education', const EducationScreen()),
        ('focus timer', const PomodoroScreen()),
        ('weekly review', const WeeklyReviewScreen()),
        ('analytics', const EducationAnalyticsScreen()),
        ('history', const EducationHistoryScreen()),
      ]) {
        testWidgets('$language $name: a session whose course is gone has the '
            'app\'s word for a name, no id', (t) async {
          final id = (await t.runAsync(() async {
            final id = await studied('Algebra');
            await leaveAlone(id);
            return id;
          }))!;
          t.view.physicalSize = const Size(420, 3200);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          await t.pumpWidget(
            ProviderScope(
              overrides: [appDatabaseProvider.overrideWithValue(h.db)],
              child: MaterialApp(
                locale: Locale(language),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: screen,
              ),
            ),
          );
          await settle(t);
          if (name == 'history') {
            final s = LifeStrings.of(
              t.element(find.byType(EducationHistoryScreen)),
            );
            final row = find.widgetWithText(LifeRow, s.eduHistoryToday).last;
            await t.ensureVisible(row);
            await t.tap(row);
            await settle(t);
          }
          expect(find.text(word), findsWidgets);
          expect(find.textContaining(id), findsNothing);
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 5));
        });
      }
    }
  });
}
