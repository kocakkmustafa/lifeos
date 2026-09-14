import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/screens/course_form_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = CoursesRepository(db);
  });
  tearDown(() async => db.close());

  Widget app(String locale, CourseFormScreen screen) => ProviderScope(
    overrides: [coursesRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );

  Future<void> pump(
    WidgetTester tester,
    String locale,
    CourseFormScreen screen,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(locale, screen));
    await tester.pumpAndSettle();
  }

  void expectTitle(WidgetTester tester, String title) {
    expect(tester.widget<LifeTopBar>(find.byType(LifeTopBar)).leftLabel, title);
    expect(find.text(title), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  for (final locale in ['en', 'tr']) {
    final bookTitle = locale == 'en' ? 'Edit book' : 'Kitabı düzenle';
    final courseTitle = locale == 'en' ? 'Edit course' : 'Kursu düzenle';
    final bookChip = locale == 'en' ? 'Book' : 'Kitap';

    testWidgets('loaded book edit uses book title $locale', (tester) async {
      final id = await repo.upsertCourse(
        name: 'Reading fixture',
        type: 'book',
        startDate: '2026-09-01',
      );
      await pump(
        tester,
        locale,
        CourseFormScreen(courseId: id, initialType: 'online'),
      );
      expect(find.text('Reading fixture'), findsOneWidget);
      expectTitle(tester, bookTitle);
    });

    for (final type in ['school', 'online', 'self_study']) {
      testWidgets('loaded $type edit keeps course title $locale', (
        tester,
      ) async {
        final id = await repo.upsertCourse(
          name: 'Course fixture',
          type: type,
          startDate: '2026-09-01',
        );
        await pump(
          tester,
          locale,
          CourseFormScreen(courseId: id, initialType: 'book'),
        );
        expectTitle(tester, courseTitle);
      });
    }

    testWidgets('edit title follows selected type without saving $locale', (
      tester,
    ) async {
      final id = await repo.upsertCourse(
        name: 'Course fixture',
        type: 'online',
        startDate: '2026-09-01',
      );
      await pump(tester, locale, CourseFormScreen(courseId: id));
      expectTitle(tester, courseTitle);

      await tester.tap(find.widgetWithText(ChoiceChip, bookChip));
      await tester.pump();
      expectTitle(tester, bookTitle);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Online'));
      await tester.pump();
      expectTitle(tester, courseTitle);
      expect((await repo.getCourse(id))!.type, 'online');
    });

    testWidgets('missing record does not infer book from initialType $locale', (
      tester,
    ) async {
      await pump(
        tester,
        locale,
        const CourseFormScreen(courseId: 'missing', initialType: 'book'),
      );
      expectTitle(tester, courseTitle);
    });

    testWidgets('loading record keeps generic edit title $locale', (
      tester,
    ) async {
      final pending = Completer<CourseData?>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            coursesRepositoryProvider.overrideWithValue(repo),
            courseDetailProvider(
              'pending',
            ).overrideWith((ref) => pending.future),
          ],
          child: MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CourseFormScreen(
              courseId: 'pending',
              initialType: 'book',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expectTitle(tester, courseTitle);
      pending.complete(null);
      await tester.pumpAndSettle();
    });

    testWidgets(
      'new book flow keeps initialType title after chip change $locale',
      (tester) async {
        await pump(tester, locale, const CourseFormScreen(initialType: 'book'));
        final addTitle = locale == 'en' ? 'Add book' : 'Kitap ekle';
        expectTitle(tester, addTitle);
        await tester.tap(find.widgetWithText(ChoiceChip, 'Online'));
        await tester.pump();
        expectTitle(tester, addTitle);
      },
    );

    testWidgets(
      'new course flow keeps generic title after chip change $locale',
      (tester) async {
        await pump(tester, locale, const CourseFormScreen());
        final addTitle = locale == 'en' ? 'Add course' : 'Kurs ekle';
        expectTitle(tester, addTitle);
        await tester.tap(find.widgetWithText(ChoiceChip, bookChip));
        await tester.pump();
        expectTitle(tester, addTitle);
      },
    );
  }
}
