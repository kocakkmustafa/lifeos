import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/widgets/course_row.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

void textFits(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
    locale: paragraph.locale,
    textHeightBehavior: paragraph.textHeightBehavior,
  )..layout(maxWidth: paragraph.size.width);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(paragraph.size.height + .1, greaterThanOrEqualTo(painter.height));
  for (final line in painter.computeLineMetrics()) {
    expect(line.width, lessThanOrEqualTo(paragraph.size.width + .1));
  }
  painter.dispose();
}

void main() {
  final now = DateTime.now();
  final book = CourseData(
    id: 'qa-book',
    name: 'QA Reading',
    type: 'book',
    platform: 'QA Press',
    startDate: StudyLogService.dayKey(now),
    progressPct: 51,
    createdAt: now,
    updatedAt: now,
  );

  Future<AppLocalizations> pumpEducation(
    WidgetTester tester, {
    required String language,
    required double width,
    required double scale,
    required Future<Map<String, int>> Function() heatmap,
    required Future<List<CourseData>> Function() courses,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          todayStudyLogsProvider.overrideWith((_) async => <StudyDailyLogData>[]),
          studyHeatmapProvider.overrideWith((_) => heatmap()),
          coursesListProvider.overrideWith((_) => courses()),
        ],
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
          home: const EducationScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final labels = AppLocalizations.of(
      tester.element(find.byType(EducationScreen)),
    )!;
    expect(labels.localeName, language);
    return labels;
  }

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          '$language full hub width $width scale $scale: all heatmap states',
          (tester) async {
            final requests = List.generate(
              3,
              (_) => Completer<Map<String, int>>(),
            );
            var heatmapReads = 0;
            var courseReads = 0;
            final labels = await pumpEducation(
              tester,
              language: language,
              width: width,
              scale: scale,
              heatmap: () => requests[heatmapReads++].future,
              courses: () async {
                courseReads++;
                return [book];
              },
            );
            final zero = labels.unitHoursMinutesShort('0', '0');
            final weekdays = [
              labels.monthlyWeekdayMon,
              labels.monthlyWeekdayTue,
              labels.monthlyWeekdayWed,
              labels.monthlyWeekdayThu,
              labels.monthlyWeekdayFri,
              labels.monthlyWeekdaySat,
              labels.monthlyWeekdaySun,
            ];
            void expectUnknown() {
              expect(find.text(zero), findsNothing);
              expect(find.text('—'), findsNothing);
              for (final day in weekdays) {
                expect(find.text(day), findsNothing);
              }
            }

            expect(find.byType(CircularProgressIndicator), findsOneWidget);
            expectUnknown();
            expect(tester.takeException(), isNull);

            final books = find.descendant(
              of: find.byType(PillNav),
              matching: find.text(labels.educationPillBooks),
            );
            await tester.ensureVisible(books);
            await tester.pump();
            await tester.tap(books);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 100));
            expect(find.byType(CourseRow), findsOneWidget);
            expect(find.text('QA Reading'), findsOneWidget);
            expect(courseReads, 1);
            expectUnknown();

            requests[0].completeError(StateError('heatmap unavailable'));
            await tester.pumpAndSettle();
            expect(find.text(labels.genericError), findsOneWidget);
            expectUnknown();
            expect(find.text('QA Reading'), findsOneWidget);
            await tester.ensureVisible(find.text(labels.retry));
            await tester.pump();
            await tester.tap(find.text(labels.retry));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 100));
            expect(heatmapReads, 2);
            expect(find.byType(CircularProgressIndicator), findsOneWidget);
            expect(courseReads, 1);
            expectUnknown();

            requests[1].complete(<String, int>{});
            await tester.pumpAndSettle();
            expect(find.text(zero), findsOneWidget);
            expect(find.text('—'), findsNWidgets(7));
            for (final day in weekdays) {
              expect(find.text(day), findsOneWidget);
            }
            textFits(tester, find.text(zero));
            expect(tester.takeException(), isNull);

            final container = ProviderScope.containerOf(
              tester.element(find.byType(EducationScreen)),
              listen: false,
            );
            container.invalidate(studyHeatmapProvider);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 100));
            expect(find.byType(CircularProgressIndicator), findsOneWidget);
            expectUnknown();
            final previousSunday = DateTime(
              now.year,
              now.month,
              now.day - now.weekday,
            );
            requests[2].complete({
              StudyLogService.dayKey(now): 180,
              StudyLogService.dayKey(previousSunday): 999,
            });
            await tester.pumpAndSettle();
            final total = labels.unitHoursMinutesShort('3', '0');
            expect(find.text(total), findsOneWidget);
            expect(find.text(zero), findsNothing);
            expect(find.text('180'), findsOneWidget);
            expect(find.text('—'), findsNWidgets(6));
            expect(find.text(labels.educationHeroStudyLabel), findsOneWidget);
            for (final day in weekdays) {
              expect(find.text(day), findsOneWidget);
            }
            expect(tester.widget<Text>(find.text(total)).style!.fontSize, 32);
            expect(tester.widget<Text>(find.text(total)).textScaler, isNull);
            expect(
              tester
                  .widget<Text>(find.text(labels.educationHeroStudyLabel))
                  .style!
                  .fontSize,
              18,
            );
            textFits(tester, find.text(total));
            textFits(tester, find.text(labels.educationHeroStudyLabel));

            final chipLabel = find.text(labels.educationAddTaskTemplateChip);
            await tester.scrollUntilVisible(
              chipLabel,
              160,
              scrollable: find
                  .descendant(
                    of: find.byType(ListView),
                    matching: find.byType(Scrollable),
                  )
                  .first,
              maxScrolls: 20,
            );
            await tester.pump();
            textFits(tester, chipLabel);
            final chip = find.ancestor(
              of: chipLabel,
              matching: find.byType(ChipAtom),
            );
            expect(
              tester.getRect(chip).right,
              lessThanOrEqualTo(width - 20 + .1),
            );
            expect(find.byType(CourseRow), findsOneWidget);
            expect(find.byType(ListView), findsOneWidget);
            expect(
              tester.widget<PillNav>(find.byType(PillNav)).selectedIndex,
              2,
            );
            expect(courseReads, 1);
            expect(heatmapReads, 3);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('wide hero keeps the original baseline Row and typography', (
    tester,
  ) async {
    final labels = await pumpEducation(
      tester,
      language: 'en',
      width: 800,
      scale: 1,
      heatmap: () async => {StudyLogService.dayKey(now): 180},
      courses: () async => [book],
    );
    await tester.pumpAndSettle();
    final total = find.text(labels.unitHoursMinutesShort('3', '0'));
    final row = tester.widget<Row>(
      find.ancestor(of: total, matching: find.byType(Row)).first,
    );
    expect(row.crossAxisAlignment, CrossAxisAlignment.baseline);
    expect(row.textBaseline, TextBaseline.alphabetic);
    final gap = row.children.whereType<SizedBox>().single;
    expect(gap.width, 10);
    expect(tester.widget<Text>(total).style!.fontSize, 32);
    expect(tester.takeException(), isNull);
  });
}
