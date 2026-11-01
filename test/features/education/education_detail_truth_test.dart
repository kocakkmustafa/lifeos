import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/presentation/screens/education_history_screen.dart';
import 'package:lifeos/features/education/presentation/screens/weekly_review_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

void main() {
  Future<AppLocalizations> pump(
    WidgetTester tester,
    Widget screen, {
    String language = 'en',
    Future<Map<String, int>> Function()? heatmap,
    WeeklyReviewStats? review,
  }) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (heatmap != null)
            studyHeatmapProvider.overrideWith((_) => heatmap()),
          if (review != null)
            weeklyReviewStatsProvider.overrideWith((_) async => review),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return AppLocalizations.of(tester.element(find.byWidget(screen)))!;
  }

  for (final language in ['en', 'tr']) {
    testWidgets(
      '$language history error is not empty and retry reloads only heatmap',
      (tester) async {
        final pending = Completer<Map<String, int>>();
        var reads = 0;
        final l10n = await pump(
          tester,
          const EducationHistoryScreen(),
          language: language,
          heatmap: () => ++reads == 1
              ? pending.future
              : Future.value({StudyLogService.dayKey(DateTime.now()): 51}),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text(l10n.educationHistoryEmpty), findsNothing);
        pending.completeError(StateError('history failed'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.genericError), findsOneWidget);
        expect(find.text(l10n.educationHistoryEmpty), findsNothing);
        await tester.tap(find.text(l10n.retry));
        await tester.pumpAndSettle();
        expect(reads, 2);
        expect(find.text(l10n.educationHistoryRecentWeeks), findsOneWidget);
        expect(
          find.text(l10n.educationPomodoroDurationMinutes(51)),
          findsOneWidget,
        );
      },
    );

    for (final planned in [0, 120]) {
      testWidgets(
        '$language review planned $planned preserves null-target truth',
        (tester) async {
          final l10n = await pump(
            tester,
            const WeeklyReviewScreen(),
            language: language,
            review: WeeklyReviewStats(
              totalMinutes: 60,
              plannedMinutes: planned,
              subjects: [
                WeeklySubjectProgress(
                  name: 'QA Reading',
                  actualMinutes: 60,
                  plannedMinutes: planned,
                ),
              ],
            ),
          );
          await tester.pumpAndSettle();
          if (planned == 0) {
            expect(find.text(l10n.educationEmptyPlan), findsOneWidget);
            expect(
              find.text(l10n.educationWeeklyReviewGoalsCompleted(0)),
              findsNothing,
            );
            expect(find.text(l10n.unitMinutesRange('60', '0')), findsNothing);
            expect(find.byType(LinearProgressIndicator), findsNothing);
            expect(
              find.text(l10n.educationPomodoroDurationMinutes(60)),
              findsOneWidget,
            );
            expect(find.text('F'), findsNothing);
            expect(find.text('—'), findsNothing);
          } else {
            expect(
              find.text(l10n.educationWeeklyReviewGoalsCompleted(50)),
              findsOneWidget,
            );
            expect(find.text('F'), findsOneWidget);
            expect(
              tester
                  .widget<LinearProgressIndicator>(
                    find.byType(LinearProgressIndicator),
                  )
                  .value,
              .5,
            );
            expect(
              find.text(l10n.unitMinutesRange('60', '120')),
              findsOneWidget,
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'successful empty history stays empty; cached empty refresh becomes loading',
    (tester) async {
      final next = Completer<Map<String, int>>();
      var reads = 0;
      final l10n = await pump(
        tester,
        const EducationHistoryScreen(),
        heatmap: () => ++reads == 1 ? Future.value({}) : next.future,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.educationHistoryEmpty), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(EducationHistoryScreen)),
      );
      container.invalidate(studyHeatmapProvider);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(l10n.educationHistoryEmpty), findsNothing);
      next.complete({StudyLogService.dayKey(DateTime.now()): 51});
      await tester.pumpAndSettle();
      expect(find.text(l10n.educationHistoryRecentWeeks), findsOneWidget);
    },
  );
}
