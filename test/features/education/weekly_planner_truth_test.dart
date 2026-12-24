// LIFE-UI-06 — Haftalık plan artık SALT OKUR (form ve Kaydet kalktı). Bu test
// okuma doğruluğunu korur: yüklenirken sahte boş/sıfır yok, hata yalnız
// başarısız okumayı yeniden dener, yalnız aktif ve planlı kurslar gösterilir,
// büyük yazıda taşma yok, bağlantı "Sohbette sor" der (vaat yok).
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/screens/weekly_planning_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;
  final now = DateTime(2026, 9, 8);
  final course = CourseData(
    ownerRef: 'guest',
    id: 'planner-course',
    name: 'QA weekly study course with a long visible title',
    type: 'online',
    startDate: '2026-01-01',
    progressPct: 0,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    repo = CoursesRepository(db);
  });
  tearDown(() async => db.close());

  Future<LifeStrings> pumpPlanner(
    WidgetTester tester, {
    Future<List<CourseData>> Function()? courses,
    Future<Map<String, int>> Function()? plan,
    String language = 'en',
    double width = 800,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        if (courses != null)
          coursesListProvider.overrideWith((ref) => courses()),
        if (plan != null) weeklyStudyPlanProvider.overrideWith((ref) => plan()),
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
          home: const WeeklyPlanningScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return LifeStrings(language == 'tr');
  }

  void expectUnknown(LifeStrings s) {
    expect(find.text(s.eduPlanEmpty), findsNothing);
    expect(find.text(s.eduPlanHeroLabel.toUpperCase()), findsNothing);
  }

  testWidgets('courses pending is not empty or zero', (tester) async {
    final pending = Completer<List<CourseData>>();
    final s = await pumpPlanner(
      tester,
      courses: () => pending.future,
      plan: () async => {course.id: 120},
    );
    expectUnknown(s);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete([course]);
    await tester.pumpAndSettle();
    expect(find.text(s.eduDuration(120)), findsWidgets);
    expect(find.text(course.name), findsOneWidget);
  });

  testWidgets('saved plan pending is not empty or zero', (tester) async {
    final pending = Completer<Map<String, int>>();
    final s = await pumpPlanner(
      tester,
      courses: () async => [course],
      plan: () => pending.future,
    );
    expectUnknown(s);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete({course.id: 120});
    await tester.pumpAndSettle();
    expect(find.text(course.name), findsOneWidget);
  });

  for (final failingRead in ['courses', 'plan', 'both']) {
    testWidgets('$failingRead failure retries only failed reads', (
      tester,
    ) async {
      var courseReads = 0;
      var planReads = 0;
      final s = await pumpPlanner(
        tester,
        courses: () async {
          courseReads++;
          if (courseReads == 1 && failingRead != 'plan') {
            throw StateError('courses failed');
          }
          return [course];
        },
        plan: () async {
          planReads++;
          if (planReads == 1 && failingRead != 'courses') {
            throw StateError('plan failed');
          }
          return {course.id: 120};
        },
      );
      expect(find.text(s.eduLoadError), findsOneWidget);
      expectUnknown(s);
      await tester.tap(find.text(s.eduRetry));
      await tester.pumpAndSettle();
      expect(courseReads, failingRead == 'plan' ? 1 : 2);
      expect(planReads, failingRead == 'courses' ? 1 : 2);
      expect(find.text(course.name), findsOneWidget);
      expect(find.text(s.eduLoadError), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('no plan shows neutral empty text, no promise', (tester) async {
    final s = await pumpPlanner(
      tester,
      courses: () async => [course],
      plan: () async => {},
    );
    expect(find.text(s.eduPlanEmpty), findsOneWidget);
    expect(find.text(course.name), findsNothing);
    expect(find.text(s.chatAsk), findsOneWidget);
    expect(find.text(s.studyChatAdd), findsNothing);
    expect(find.text(s.chatAdd), findsNothing);
    expect(find.text(s.chatFix), findsNothing);
  });

  testWidgets('zero-minute and deleted-course entries are not shown', (
    tester,
  ) async {
    final active = await repo.upsertCourse(
      name: 'Active',
      type: 'online',
      startDate: '2026-01-01',
    );
    final zero = await repo.upsertCourse(
      name: 'Zero',
      type: 'online',
      startDate: '2026-01-01',
    );
    final deleted = await repo.upsertCourse(
      name: 'Deleted',
      type: 'online',
      startDate: '2026-01-01',
    );
    await StudyPlanService(db).saveWeeklyPlan({active: 150, deleted: 300});
    await repo.softDeleteCourse(deleted);
    final s = await pumpPlanner(tester);
    await tester.pumpAndSettle();
    expect(zero, isNotEmpty);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Zero'), findsNothing);
    expect(find.text('Deleted'), findsNothing);
    // Toplam yalnız görünen kursların toplamıdır (2 sa 30 dk).
    expect(find.text(s.eduDuration(150)), findsWidgets);
    expect(find.text(s.eduDuration(450)), findsNothing);
  });

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$language planner width $width scale $scale', (
          tester,
        ) async {
          final s = await pumpPlanner(
            tester,
            language: language,
            width: width,
            scale: scale,
            courses: () async => [course],
            plan: () async => {course.id: 125},
          );
          expect(find.text(s.eduPlanTitle), findsOneWidget);
          expect(find.text(course.name), findsOneWidget);
          expect(find.byType(LifeChatLink), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
