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
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_egitim_b.dart';

void main() {
  Future<LifeStrings> pump(
    WidgetTester tester,
    Widget screen, {
    String language = 'en',
    double width = 800,
    double scale = 1,
    Future<Map<String, int>> Function()? heatmap,
    WeeklyReviewStats? review,
  }) async {
    tester.view.physicalSize = Size(width, 1800);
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
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return LifeStrings(language == 'tr');
  }

  for (final language in ['en', 'tr']) {
    testWidgets(
      '$language history error is not empty and retry reloads only heatmap',
      (tester) async {
        final pending = Completer<Map<String, int>>();
        var reads = 0;
        final s = await pump(
          tester,
          const EducationHistoryScreen(),
          language: language,
          heatmap: () => ++reads == 1
              ? pending.future
              : Future.value({StudyLogService.dayKey(DateTime.now()): 51}),
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text(s.eduHistoryEmpty), findsNothing);
        pending.completeError(StateError('history failed'));
        await tester.pumpAndSettle();
        expect(find.text(s.eduLoadError), findsOneWidget);
        expect(find.text(s.eduHistoryEmpty), findsNothing);
        await tester.tap(find.text(s.eduRetry));
        await tester.pumpAndSettle();
        expect(reads, 2);
        expect(
          find.text(s.eduHistoryRecentWeeks.toUpperCase()),
          findsOneWidget,
        );
        expect(find.text(s.eduDuration(51)), findsWidgets);
        // Sohbet çalışma kaydı yazar ve bu ekran onu okur.
        expect(find.text(s.studyChatAdd), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    for (final planned in [0, 120]) {
      testWidgets(
        '$language review planned $planned preserves null-target truth',
        (tester) async {
          final s = await pump(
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
          final done = s.eduDuration(60);
          if (planned == 0) {
            // Hedef yok: yüzde, konu çubuğu ve durum etiketi YOK.
            expect(find.text(s.eduReviewNoPlan(done)), findsOneWidget);
            expect(
              find.text(s.eduSubjectOf(done, s.eduDuration(0))),
              findsNothing,
            );
            expect(find.text(s.eduSubjectReached), findsNothing);
            expect(find.text(s.eduSubjectLow), findsNothing);
            expect(find.text(s.eduSubjectOnTrack), findsNothing);
          } else {
            expect(find.text('%50'), findsOneWidget);
            expect(
              find.text(s.eduReviewVsPlan(done, s.eduDuration(120))),
              findsOneWidget,
            );
            expect(
              find.text(s.eduSubjectOf(done, s.eduDuration(120))),
              findsOneWidget,
            );
            expect(find.text(s.eduSubjectOnTrack), findsOneWidget);
          }
          expect(find.text('F'), findsNothing);
          expect(find.text(s.studyChatAdd), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('review low completion shows text + arrow, not color alone', (
    tester,
  ) async {
    final s = await pump(
      tester,
      const WeeklyReviewScreen(),
      review: const WeeklyReviewStats(
        totalMinutes: 10,
        plannedMinutes: 100,
        subjects: [
          WeeklySubjectProgress(
            name: 'Low',
            actualMinutes: 10,
            plannedMinutes: 100,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(s.eduSubjectLow), findsOneWidget);
    expect(s.eduSubjectLow.startsWith('↓'), isTrue);
  });

  testWidgets('review with no data at all is neutral', (tester) async {
    final s = await pump(
      tester,
      const WeeklyReviewScreen(),
      review: const WeeklyReviewStats(
        totalMinutes: 0,
        plannedMinutes: 0,
        subjects: [],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(s.eduReviewEmpty), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'successful empty history stays empty; cached empty refresh becomes loading',
    (tester) async {
      final next = Completer<Map<String, int>>();
      var reads = 0;
      final s = await pump(
        tester,
        const EducationHistoryScreen(),
        heatmap: () => ++reads == 1 ? Future.value({}) : next.future,
      );
      await tester.pumpAndSettle();
      expect(find.text(s.eduHistoryEmpty), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(EducationHistoryScreen)),
      );
      container.invalidate(studyHeatmapProvider);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(s.eduHistoryEmpty), findsNothing);
      next.complete({StudyLogService.dayKey(DateTime.now()): 51});
      await tester.pumpAndSettle();
      expect(find.text(s.eduHistoryRecentWeeks.toUpperCase()), findsOneWidget);
    },
  );

  for (final language in ['en', 'tr']) {
    testWidgets('$language history at 320 width, 2x text', (tester) async {
      await pump(
        tester,
        const EducationHistoryScreen(),
        language: language,
        width: 320,
        scale: 2,
        heatmap: () async => {StudyLogService.dayKey(DateTime.now()): 135},
      );
      await tester.pumpAndSettle();
      final ex = tester.takeException();
      if (ex != null) debugPrint(ex.toString());
      expect(ex, isNull);
    });

    testWidgets('$language review at 320 width, 2x text', (tester) async {
      await pump(
        tester,
        const WeeklyReviewScreen(),
        language: language,
        width: 320,
        scale: 2,
        review: const WeeklyReviewStats(
          totalMinutes: 135,
          plannedMinutes: 300,
          subjects: [
            WeeklySubjectProgress(
              name: 'A very long subject name for layout',
              actualMinutes: 135,
              plannedMinutes: 300,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LifeChatLink), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
