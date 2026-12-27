import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _RecordingStudyLogService extends StudyLogService {
  _RecordingStudyLogService(super.db, {this.reject = false});
  final bool reject;
  final attempts = <String?>[];

  @override
  Future<bool> logStudy({
    required int minutes,
    String? courseId,
    String? courseName,
    bool createCourseIfMissing = false,
    DateTime? date,
    bool completed = true,
    String? note,
  }) {
    attempts.add(courseId);
    if (reject) throw StateError('deliberate storage rejection');
    return super.logStudy(
      minutes: minutes,
      courseId: courseId,
      courseName: courseName,
      createCourseIfMissing: createCourseIfMissing,
      date: date,
      completed: completed,
    );
  }
}

String _warning(String language, int count) => language == 'en'
    ? '$count completed focus ${count == 1 ? 'block' : 'blocks'} could not be saved.'
    : '$count tamamlanan odak bloğu kaydedilemedi.';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await tester.pump();
}

Future<void> _pick(WidgetTester tester, String name) async {
  await _tap(tester, find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

void _expectFullText(WidgetTester tester, Finder finder) {
  final widget = tester.widget<Text>(finder);
  expect(widget.maxLines, isNull);
  expect(widget.overflow, isNull);
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
    textHeightBehavior: paragraph.textHeightBehavior,
  )..layout(maxWidth: paragraph.size.width);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(paragraph.size.height + .1, greaterThanOrEqualTo(painter.height));
  for (final line in painter.computeLineMetrics()) {
    expect(line.width, lessThanOrEqualTo(paragraph.size.width + .1));
  }
  painter.dispose();
}

// Gümüş Erik metinleri (LifeStrings, ARB dışı).
LifeStrings _ls(AppLocalizations l) => LifeStrings(l.localeName == 'tr');
String _err(AppLocalizations l) => _ls(l).eduLoadError;
String _retry(AppLocalizations l) => _ls(l).eduRetry;
String _noCourses(AppLocalizations l) => _ls(l).eduFocusNoCourses;
String _dur(AppLocalizations l, int minutes) => _ls(l).eduDuration(minutes);

void main() {
  late AppDatabase db;
  late CoursesRepository repo;
  late StudyLogService logs;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    repo = CoursesRepository(db);
    logs = StudyLogService(db);
  });
  tearDown(() => db.close());

  Future<String> course(String name) => repo.upsertCourse(
    name: name,
    type: 'self_study',
    startDate: '2026-01-01',
  );

  Future<List<StudyDailyLogData>> todayRows() {
    final now = DateTime.now();
    return logs.logsBetween(now, now);
  }

  Future<({ProviderContainer container, AppLocalizations l10n})> pump(
    WidgetTester tester, {
    String language = 'en',
    double width = 800,
    double scale = 1,
    bool settle = true,
    Future<List<StudyDailyLogData>> Function()? today,
    Future<List<CourseData>> Function()? courses,
    StudyLogService? service,
  }) async {
    tester.view.physicalSize = Size(width, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        if (today != null) todayStudyLogsProvider.overrideWith((_) => today()),
        if (courses != null) coursesListProvider.overrideWith((_) => courses()),
        if (service != null) studyLogServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const PomodoroScreen(),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }
    return (
      container: container,
      l10n: AppLocalizations.of(tester.element(find.byType(PomodoroScreen)))!,
    );
  }

  for (final language in ['en', 'tr']) {
    testWidgets('$language log error is not empty and retry reads only logs', (
      tester,
    ) async {
      final id = await course('Known Subject');
      await logs.logStudy(minutes: 51, courseId: id);
      final rows = await todayRows();
      final catalog = await repo.getCourses();
      final pending = Completer<List<StudyDailyLogData>>();
      var logReads = 0;
      var courseReads = 0;
      final h = await pump(
        tester,
        language: language,
        settle: false,
        today: () => ++logReads == 1 ? pending.future : Future.value(rows),
        courses: () async {
          courseReads++;
          return catalog;
        },
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(h.l10n.educationPomodoroSessionsEmpty), findsNothing);
      expect(
        find.textContaining(h.l10n.educationPomodoroTodayTotalFocus),
        findsNothing,
      );
      pending.completeError(StateError('logs unavailable'));
      await tester.pumpAndSettle();
      expect(find.text(_err(h.l10n)), findsOneWidget);
      expect(find.text(h.l10n.educationPomodoroSessionsEmpty), findsNothing);
      await _tap(tester, find.text(_retry(h.l10n)));
      await tester.pumpAndSettle();
      expect((logReads, courseReads), (2, 1));
      expect(find.text(_dur(h.l10n, 51)), findsWidgets);
      expect(find.text('Known Subject'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$language unknown course names do not become orphan IDs', (
      tester,
    ) async {
      final id = await course('Known Subject');
      await logs.logStudy(minutes: 51, courseId: id);
      final rows = await todayRows();
      final catalog = await repo.getCourses();
      final pending = Completer<List<CourseData>>();
      var logReads = 0;
      var courseReads = 0;
      final h = await pump(
        tester,
        language: language,
        settle: false,
        today: () async {
          logReads++;
          return rows;
        },
        courses: () =>
            ++courseReads == 1 ? pending.future : Future.value(catalog),
      );
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      expect(find.text(id), findsNothing);
      expect(
        find.textContaining(h.l10n.educationPomodoroTodayTotalFocus),
        findsNothing,
      );
      expect(find.text(_noCourses(h.l10n)), findsNothing);
      pending.completeError(StateError('courses unavailable'));
      await tester.pumpAndSettle();
      expect(find.text(_err(h.l10n)), findsNWidgets(2));
      expect(find.text(h.l10n.educationPomodoroSessionsEmpty), findsNothing);
      await _tap(tester, find.text(_retry(h.l10n)).last);
      await tester.pumpAndSettle();
      expect((logReads, courseReads), (1, 2));
      expect(find.text(id), findsNothing);
      expect(find.text('Known Subject'), findsWidgets);
      expect(find.text(_dur(h.l10n, 51)), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$language confirmed empty does not survive a pending refresh',
      (tester) async {
        final id = await course('Refresh Subject');
        await logs.logStudy(minutes: 51, courseId: id);
        final rows = await todayRows();
        final pending = Completer<List<StudyDailyLogData>>();
        var reads = 0;
        final h = await pump(
          tester,
          language: language,
          today: () => ++reads == 1 ? Future.value([]) : pending.future,
        );
        final state = tester.state(find.byType(PomodoroScreen));
        expect(
          find.text(h.l10n.educationPomodoroSessionsEmpty),
          findsOneWidget,
        );
        h.container.invalidate(todayStudyLogsProvider);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text(h.l10n.educationPomodoroSessionsEmpty), findsNothing);
        expect(
          find.textContaining(h.l10n.educationPomodoroTodayTotalFocus),
          findsNothing,
        );
        pending.complete(rows);
        await tester.pumpAndSettle();
        expect(reads, 2);
        expect(tester.state(find.byType(PomodoroScreen)), same(state));
        expect(find.text(_dur(h.l10n, 51)), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('$language known total refresh error recovers to actual 73', (
      tester,
    ) async {
      final id = await course('Refresh Subject');
      await logs.logStudy(minutes: 51, courseId: id);
      final first = await todayRows();
      await logs.logStudy(minutes: 22, courseId: id);
      final updated = await todayRows();
      final pending = Completer<List<StudyDailyLogData>>();
      var reads = 0;
      final h = await pump(
        tester,
        language: language,
        today: () => switch (++reads) {
          1 => Future.value(first),
          2 => pending.future,
          _ => Future.value(updated),
        },
      );
      expect(
        find.textContaining(h.l10n.educationPomodoroTodayTotalFocus),
        findsOneWidget,
      );
      h.container.invalidate(todayStudyLogsProvider);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        find.textContaining(h.l10n.educationPomodoroTodayTotalFocus),
        findsNothing,
      );
      pending.completeError(StateError('refresh failed'));
      await tester.pumpAndSettle();
      expect(find.text(_err(h.l10n)), findsOneWidget);
      expect(find.text(h.l10n.educationPomodoroSessionsEmpty), findsNothing);
      await _tap(tester, find.text(_retry(h.l10n)));
      await tester.pumpAndSettle();
      expect(reads, 3);
      expect(find.textContaining(_dur(h.l10n, 73)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$language course refresh hides stale names until retry succeeds',
      (tester) async {
        final id = await course('Before Name');
        await logs.logStudy(minutes: 51, courseId: id);
        final first = await repo.getCourses();
        await repo.upsertCourse(
          id: id,
          name: 'After Name',
          type: 'self_study',
          startDate: '2026-01-01',
        );
        final updated = await repo.getCourses();
        final pending = Completer<List<CourseData>>();
        var reads = 0;
        final h = await pump(
          tester,
          language: language,
          courses: () => switch (++reads) {
            1 => Future.value(first),
            2 => pending.future,
            _ => Future.value(updated),
          },
        );
        expect(find.text('Before Name'), findsWidgets);
        final state = tester.state(find.byType(PomodoroScreen));
        h.container.invalidate(coursesListProvider);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
        expect(find.text('Before Name'), findsNothing);
        expect(find.text(id), findsNothing);
        expect(
          find.textContaining(h.l10n.educationPomodoroTodayTotalFocus),
          findsNothing,
        );
        pending.completeError(StateError('catalog refresh failed'));
        await tester.pumpAndSettle();
        expect(find.text(_err(h.l10n)), findsNWidgets(2));
        await _tap(tester, find.text(_retry(h.l10n)).first);
        await tester.pumpAndSettle();
        expect(reads, 3);
        expect(tester.state(find.byType(PomodoroScreen)), same(state));
        expect(find.text('After Name'), findsWidgets);
        expect(find.text('Before Name'), findsNothing);
        expect(find.text(_dur(h.l10n, 51)), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('$language true empty history is independent of failed names', (
      tester,
    ) async {
      final h = await pump(
        tester,
        language: language,
        courses: () => Future.error(StateError('catalog failed')),
      );
      expect(find.text(h.l10n.educationPomodoroSessionsEmpty), findsOneWidget);
      expect(find.text(_err(h.l10n)), findsOneWidget);
      expect(find.text(_retry(h.l10n)), findsOneWidget);
      expect(find.text(_noCourses(h.l10n)), findsNothing);
      expect(
        find.textContaining(h.l10n.educationPomodoroTodayTotalFocus),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$language confirmed orphan history shows the word for it and its minutes, no id',
      (tester) async {
        final id = await course('Deleted History Subject');
        await logs.logStudy(minutes: 51, courseId: id);
        // Its course marked deleted without it, as an older app did.
        await (db.update(db.courses)..where((t) => t.id.equals(id))).write(
          CoursesCompanion(deletedAt: Value(DateTime.now().toUtc())),
        );
        final h = await pump(tester, language: language);
        expect(find.text(id), findsNothing);
        expect(find.text(h.l10n.searchWordStudy), findsOneWidget);
        expect(find.text(_dur(h.l10n, 51)), findsWidgets);
        expect(find.text(_noCourses(h.l10n)), findsOneWidget);
        expect(find.text(h.l10n.educationPomodoroSessionsEmpty), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$language deleted target is not reassigned before explicit selection',
      (tester) async {
        final a = await course('A Selected');
        final b = await course('B Available');
        final service = _RecordingStudyLogService(db);
        final h = await pump(tester, language: language, service: service);
        final state = tester.state(find.byType(PomodoroScreen));
        await _pick(tester, 'A Selected');
        await _tap(tester, find.text(h.l10n.educationPomodoroResume));
        await repo.softDeleteCourse(a);
        h.container.invalidate(coursesListProvider);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.state(find.byType(PomodoroScreen)), same(state));
        expect(
          tester
              .widget<DropdownButtonFormField<String>>(
                find.byType(DropdownButtonFormField<String>),
              )
              .initialValue,
          isNull,
        );
        await tester.pump(const Duration(minutes: 25));
        await tester.pumpAndSettle();
        expect(service.attempts, [a]);
        expect(await db.select(db.studyDailyLogs).get(), isEmpty);
        expect(find.text(_warning(language, 1)), findsOneWidget);
        await _tap(tester, find.text(h.l10n.educationPomodoroPause));
        await _tap(tester, find.text(h.l10n.educationPomodoroReset));
        await _pick(tester, 'B Available');
        await _tap(tester, find.text(h.l10n.educationPomodoroResume));
        await tester.pump(const Duration(minutes: 25));
        await tester.pumpAndSettle();
        expect(service.attempts, [a, b]);
        final written = await db.select(db.studyDailyLogs).get();
        expect(written.length, 1);
        expect(
          (written.single.courseId, written.single.minutesStudied),
          (b, 25),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$language remove all then add B still retains deleted target A',
      (tester) async {
        final a = await course('A Selected');
        final service = _RecordingStudyLogService(db);
        final h = await pump(tester, language: language, service: service);
        await _tap(tester, find.text(h.l10n.educationPomodoroResume));
        await repo.softDeleteCourse(a);
        h.container.invalidate(coursesListProvider);
        await tester.pumpAndSettle();
        expect(find.text(_noCourses(h.l10n)), findsOneWidget);
        await course('B Added Later');
        h.container.invalidate(coursesListProvider);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester
              .widget<DropdownButtonFormField<String>>(
                find.byType(DropdownButtonFormField<String>),
              )
              .initialValue,
          isNull,
        );
        await tester.pump(const Duration(minutes: 25));
        await tester.pumpAndSettle();
        expect(service.attempts, [a]);
        expect(await db.select(db.studyDailyLogs).get(), isEmpty);
        expect(find.text(_warning(language, 1)), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$language first course remains preselected but paused timer writes nothing',
      (tester) async {
        final a = await course('A First');
        await course('B Second');
        final service = _RecordingStudyLogService(db);
        final h = await pump(tester, language: language, service: service);
        expect(
          tester
              .widget<DropdownButtonFormField<String>>(
                find.byType(DropdownButtonFormField<String>),
              )
              .initialValue,
          a,
        );
        h.container.invalidate(coursesListProvider);
        h.container.invalidate(todayStudyLogsProvider);
        await tester.pumpAndSettle();
        await _pick(tester, 'B Second');
        await tester.pump(const Duration(minutes: 25));
        await tester.pumpAndSettle();
        expect(service.attempts, isEmpty);
        expect(await db.select(db.studyDailyLogs).get(), isEmpty);
        expect(tester.takeException(), isNull);
      },
    );

    for (final reason in ['no-course', 'storage-error']) {
      testWidgets('$language $reason warning does not invent a failure cause', (
        tester,
      ) async {
        if (reason == 'storage-error') await course('Selected Subject');
        final service = _RecordingStudyLogService(
          db,
          reject: reason == 'storage-error',
        );
        final h = await pump(tester, language: language, service: service);
        await _tap(tester, find.text(h.l10n.educationPomodoroResume));
        await tester.pump(const Duration(minutes: 25));
        await tester.pumpAndSettle();
        expect(find.text(_warning(language, 1)), findsOneWidget);
        expect(await db.select(db.studyDailyLogs).get(), isEmpty);
        expect(tester.takeException(), isNull);
      });
    }

    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          '$language width $width scale $scale full history remains readable',
          (tester) async {
            final a = await course('Reading and language practice');
            final b = await course('Mathematics and revision');
            await logs.logStudy(minutes: 51, courseId: a);
            await logs.logStudy(minutes: 73, courseId: b);
            final h = await pump(
              tester,
              language: language,
              width: width,
              scale: scale,
            );
            final totalLabel = find.textContaining(
              h.l10n.educationPomodoroTodayTotalFocus,
            );
            await tester.scrollUntilVisible(
              totalLabel,
              180,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            // Etiket ve süre tek metindir: "Bugünkü odak: 2 sa 4 dk".
            final total = find.textContaining(_dur(h.l10n, 124));
            expect(total, findsOneWidget);
            _expectFullText(tester, totalLabel);
            _expectFullText(tester, total);
            expect(tester.getRect(totalLabel).left, greaterThanOrEqualTo(20));
            expect(
              tester.getRect(totalLabel).right,
              lessThanOrEqualTo(width - 20 + .1),
            );
            expect(
              tester.getRect(total).right,
              lessThanOrEqualTo(width - 20 + .1),
            );
            expect(tester.takeException(), isNull);
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, 1500),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
