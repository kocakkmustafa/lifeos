// L2-080 — a study session saved by the released app (every switch off) is
// corrected, deleted and brought back by its own id, over the REAL start of
// the write gate and the production service, and by taps on the real screens.
// Invented values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/education/domain/saved_study_change.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/presentation/screens/education_history_screen.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  var told = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    told = 0;
    await h.setUp();
    RecordErasureHook.locker = recordEraseLocker;
  });
  tearDown(() async {
    RecordErasureHook.locker = null;
    await h.tearDown();
  });

  SavedStudyChange change() => SavedStudyChange(h.db, changed: () => told++);

  Future<void> study(int minutes, {String course = 'Algebra', DateTime? on}) =>
      StudyLogService(h.db).logStudy(
        minutes: minutes,
        courseName: course,
        createCourseIfMissing: true,
        note: 'chapter $minutes',
        date: on,
      );

  /// A course the person made on its own screen.
  Future<void> ownCourse() => CoursesRepository(
    h.db,
  ).upsertCourse(name: 'Algebra', type: 'school', startDate: '2026-12-01');

  Future<List<StudyDailyLogData>> sessions() async {
    final now = DateTime.now();
    final all = await StudyLogService(
      h.db,
    ).logsBetween(DateTime(now.year, now.month, now.day - 40), now);
    return [...all]
      ..sort((a, b) => a.minutesStudied.compareTo(b.minutesStudied));
  }

  Future<List<(int, String, String?)>> rows() async => [
    for (final l in await sessions()) (l.minutesStudied, l.date, l.note),
  ];

  /// The course is marked deleted, its sessions stand (an older app).
  Future<void> courseGone() => h.db
      .update(h.db.courses)
      .write(CoursesCompanion(deletedAt: Value(DateTime.now().toUtc())));

  Future<List<String>> courses() async => [
    for (final c in await CoursesRepository(h.db).getCourses()) c.name,
  ];

  for (final user in [null, 'user-a']) {
    group(user == null ? 'guest' : 'account', () {
      setUp(() => ScopeService.setCurrentUserId(user));

      test('corrected in place and taken back', () async {
        await ownCourse();
        await study(45);
        await study(60);
        final before = await rows();
        final id = (await sessions()).first.id;
        final r = await change().correct(id, 30);
        expect(r.change, RecordChange.done);
        expect(await rows(), [
          (30, before.first.$2, 'chapter 45'),
          before.last,
        ]);
        expect((await sessions()).first.id, id);
        expect(await r.undo!(), RecordChange.done);
        expect(await rows(), before);
        expect(told, 2);
      });

      test('a course made beside one spelled differently comes back', () async {
        await study(30, course: 'Kağıt');
        await study(45, course: 'Kâğıt');
        final id = (await sessions()).last.id;
        final r = await change().delete(id);
        expect(await courses(), ['Kağıt']);
        expect(await r.undo!(), RecordChange.done);
        expect(await courses(), unorderedEquals(['Kağıt', 'Kâğıt']));
      });

      test('deleted and brought back, a course of the person stays', () async {
        await ownCourse();
        await study(45);
        final before = await rows();
        final id = (await sessions()).single.id;
        final r = await change().delete(id);
        expect(r.change, RecordChange.done);
        expect(await rows(), isEmpty);
        expect(await courses(), ['Algebra']);
        expect((await change().delete(id)).change, RecordChange.notDone);
        expect(await r.undo!(), RecordChange.done);
        expect(await rows(), before);
      });

      test('a course made with the session goes and comes with it', () async {
        await study(45);
        final before = await rows();
        final r = await change().delete((await sessions()).single.id);
        expect(await rows(), isEmpty);
        expect(await courses(), isEmpty);
        expect(await r.undo!(), RecordChange.done);
        expect(await rows(), before);
        expect(await courses(), ['Algebra']);
      });

      test('that course stays while another session stands on it', () async {
        await study(45);
        await study(60);
        await change().delete((await sessions()).first.id);
        expect([for (final r in await rows()) r.$1], [60]);
        expect(await courses(), ['Algebra']);
      });

      test('the last session takes the course, its first one gone', () async {
        await study(45);
        await study(60);
        await change().delete((await sessions()).first.id);
        final before = await rows();
        final r = await change().delete((await sessions()).single.id);
        expect(r.change, RecordChange.done);
        expect(await rows(), isEmpty);
        expect(await courses(), isEmpty);
        expect(await r.undo!(), RecordChange.done);
        expect(await rows(), before);
        expect(await courses(), ['Algebra']);
      });
    });
  }

  test('no part of a minute, nothing below one, no more than a day', () async {
    await study(45);
    final before = await rows();
    final id = (await sessions()).single.id;
    for (final bad in [0.0, -5.0, 30.5, 1441.0, double.nan, double.infinity]) {
      expect((await change().correct(id, bad)).change, RecordChange.notDone);
    }
    expect(await rows(), before);
    expect((await change().correct(id, 1440)).change, RecordChange.done);
  });

  test('an undo after a later change takes nothing back', () async {
    await study(45);
    final id = (await sessions()).single.id;
    final r = await change().correct(id, 30);
    await change().correct(id, 20);
    expect(await r.undo!(), RecordChange.changedSince);
    expect((await rows()).single.$1, 20);
  });

  test('no session comes back under a course deleted meanwhile', () async {
    await ownCourse();
    await study(45);
    final r = await change().delete((await sessions()).single.id);
    final repo = CoursesRepository(h.db);
    await repo.softDeleteCourse((await repo.getCourses()).single.id);
    expect(await r.undo!(), RecordChange.changedSince);
    expect(await rows(), isEmpty);
  });

  test('a session whose course was gone before comes back', () async {
    await ownCourse();
    await study(45);
    await courseGone();
    final before = await rows();
    final r = await change().delete((await sessions()).single.id);
    expect(r.change, RecordChange.done);
    expect(await r.undo!(), RecordChange.done);
    expect(await rows(), before);
  });

  test('work on the course meanwhile does not hold the session', () async {
    await study(45);
    await study(60);
    final r = await change().delete((await sessions()).first.id);
    await study(20);
    expect(await r.undo!(), RecordChange.done);
    expect([for (final r in await rows()) r.$1], [20, 45, 60]);
  });

  test('a course of the name made since: not two of one name', () async {
    await study(45, course: 'İngilizce');
    final r = await change().delete((await sessions()).single.id);
    expect(await courses(), isEmpty);
    await study(20, course: 'ingilizce');
    expect(await r.undo!(), RecordChange.changedSince);
    expect(await courses(), ['ingilizce']);
    expect([for (final r in await rows()) r.$1], [20]);
  });

  test('of another account neither session nor undo is touched', () async {
    await study(45);
    final id = (await sessions()).single.id;
    final mine = change();
    ScopeService.setCurrentUserId('user-b');
    expect((await mine.delete(id)).change, RecordChange.notDone);
    expect((await change().delete(id)).change, RecordChange.notDone);
    expect((await change().correct(id, 5)).change, RecordChange.notDone);
    ScopeService.setCurrentUserId('user-a');
    expect((await rows()).single.$1, 45);
    final r = await change().delete(id);
    ScopeService.setCurrentUserId('user-b');
    expect(await r.undo!(), RecordChange.notDone);
    ScopeService.setCurrentUserId('user-a');
    expect(await rows(), isEmpty);
  });

  group('from its list', () {
    final en = AppLocalizationsEn();
    Finder key(String k) => find.byKey(Key(k));

    Future<void> settle(WidgetTester t) async {
      // The stores answer outside the clock of the test.
      for (var i = 0; i < 12; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> open(
      WidgetTester t,
      Widget screen, {
      double width = 420,
      double scale = 1,
    }) async {
      t.view.physicalSize = Size(width, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(h.db)],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: screen,
          ),
        ),
      );
      await settle(t);
    }

    Future<void> press(WidgetTester t, Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await settle(t);
    }

    Future<void> leave(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    }

    Finder yesterday(WidgetTester t) => find
        .text(
          LifeStrings.of(
            t.element(find.byType(EducationHistoryScreen)),
          ).eduHistoryYesterday,
        )
        .last;
    DateTime dayBefore() {
      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day - 1);
    }

    for (final (name, screen) in [
      ('education', const EducationScreen()),
      ('focus timer', const PomodoroScreen()),
    ]) {
      testWidgets('$name: corrected, deleted after a yes, taken back', (
        t,
      ) async {
        await t.runAsync(() async {
          await ownCourse();
          await study(45);
        });
        await open(t, screen);
        await press(t, find.widgetWithText(LifeRow, '45 min').first);
        await press(t, key('saved_record_correct'));
        await t.enterText(key('saved_record_value'), '31');
        await press(t, key('saved_record_save'));
        expect((await t.runAsync(rows))!.single.$1, 31);
        expect(find.text('45 min'), findsNothing);
        await press(t, find.widgetWithText(LifeRow, '31 min').first);
        await press(t, key('saved_record_delete'));
        await press(t, key('saved_record_delete_yes'));
        expect(await t.runAsync(rows), isEmpty);
        expect(find.text('31 min'), findsNothing);
        await press(t, find.text(en.stripUndo));
        expect(find.text('31 min'), findsWidgets);
        await leave(t);
      });
    }

    testWidgets('history: of a day with two sessions the chosen one goes', (
      t,
    ) async {
      await t.runAsync(() async {
        await ownCourse();
        await study(45, on: dayBefore());
        await study(60, on: dayBefore());
      });
      await open(t, const EducationHistoryScreen());
      await press(t, yesterday(t));
      await press(t, find.text('45 min').last);
      await press(t, key('saved_record_delete'));
      await press(t, key('saved_record_delete_yes'));
      expect([for (final r in (await t.runAsync(rows))!) r.$1], [60]);
      await leave(t);
    });

    testWidgets('history: two quick taps open one list; no course, no '
        'correction', (t) async {
      await t.runAsync(() async {
        await ownCourse();
        await study(45, on: dayBefore());
        await study(60, on: dayBefore());
        await courseGone();
      });
      await open(t, const EducationHistoryScreen());
      final row = yesterday(t);
      await t.ensureVisible(row);
      await t.tap(row);
      await t.tap(row);
      await settle(t);
      expect(find.byType(BottomSheet), findsOneWidget);
      await press(t, find.text('45 min').last);
      expect(key('saved_record_delete'), findsOneWidget);
      expect(key('saved_record_correct'), findsNothing);
      await leave(t);
    });

    testWidgets('history: small phone, large letters', (t) async {
      await t.runAsync(() async {
        await study(45, on: dayBefore());
        await study(
          60,
          on: dayBefore(),
          course: 'A long name of a course ' * 3,
        );
      });
      await open(t, const EducationHistoryScreen(), width: 320, scale: 2);
      await press(t, yesterday(t));
      expect(find.text('45 min'), findsWidgets);
      expect(t.takeException(), isNull);
      await leave(t);
    });
  });
}
