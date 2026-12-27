import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/education_routes.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

import '../../helpers/day_turn.dart';

class _EducationParse extends AiParseService {
  const _EducationParse(this.named);
  final bool named;
  @override
  Future<AiParseResult> parse(AiInput input) async => AiParseResult(
    confidence: .9,
    actions: [
      AiAction(
        type: 'education_log',
        date: StudyLogService.dayKey(DateTime.now()),
        data: {'minutes_studied': 51, if (named) 'course_name': 'AI Reading'},
      ),
    ],
  );
}

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

void main() {
  for (final success in [true, false]) {
    testWidgets(
      'journal real apply success $success refreshes persisted education only after save',
      (tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        await db.customStatement('PRAGMA foreign_keys = ON');
        addTearDown(db.close);
        final container = ProviderContainer(
          overrides: [
            // The listeners below outlive the tree: no real midnight timer.
            ...DayTurn(DateTime.now()).overrides,
            appDatabaseProvider.overrideWithValue(db),
            aiParseServiceProvider.overrideWithValue(_EducationParse(success)),
            premiumServiceProvider.overrideWithValue(const _Premium()),
            // This file tests the AI journey itself, so the provider is live
            // (entry gating by availability is covered in ai_availability_test).
            aiAvailableProvider.overrideWith((ref) async => true),
          ],
        );
        addTearDown(container.dispose);
        final listeners = [
          container.listen(todayStudyLogsProvider, (_, _) {}),
          container.listen(studyHeatmapProvider, (_, _) {}),
          container.listen(educationRangeStatsProvider, (_, _) {}),
          container.listen(weeklyReviewStatsProvider, (_, _) {}),
          container.listen(coursesListProvider, (_, _) {}),
        ];
        addTearDown(() {
          for (final listener in listeners) {
            listener.close();
          }
        });
        expect(await container.read(todayStudyLogsProvider.future), isEmpty);
        expect(await container.read(studyHeatmapProvider.future), isEmpty);
        expect(
          (await container.read(
            educationRangeStatsProvider.future,
          )).totalMinutes,
          0,
        );
        expect(
          (await container.read(weeklyReviewStatsProvider.future)).totalMinutes,
          0,
        );
        expect(await container.read(coursesListProvider.future), isEmpty);
        tester.view.physicalSize = const Size(800, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final router = GoRouter(
          initialLocation: '/education',
          routes: [
            ...educationRoutes,
            GoRoute(
              path: '/ai-journal',
              builder: (_, _) => const AiJournalEntryScreen(),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: buildAppTheme(),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final state = tester.state(find.byType(EducationScreen));
        final labels = AppLocalizations.of(
          tester.element(find.byType(EducationScreen)),
        )!;
        router.push('/ai-journal');
        await tester.pumpAndSettle();
        const input = 'I studied AI Reading for 51 minutes.';
        await tester.enterText(find.byType(TextField), input);
        await tester.tap(find.text(labels.aiJournalSubmitButton));
        await tester.pumpAndSettle();
        expect(
          await db.select(db.studyDailyLogs).get(),
          isEmpty,
          reason:
              'Even high model confidence must not write before user review.',
        );
        if (!success) {
          // L2-061: the model named no course; nothing to confirm, so the
          // row cannot be approved and nothing is written.
          expect(find.text(labels.aiConfirmApplyActions(1)), findsNothing);
          final apply = find.widgetWithText(
            ElevatedButton,
            labels.aiConfirmApplyActions(0),
          );
          expect(tester.widget<ElevatedButton>(apply).onPressed, isNull);
          expect(
            find.text(labels.aiSourceNotInText(labels.aiSourceFieldType)),
            findsOneWidget,
          );
          await tester.tap(find.text(labels.aiConfirmCancel));
          await tester.pumpAndSettle();
        } else {
          await tester.tap(find.text(labels.aiConfirmApplyActions(1)));
          await tester.pumpAndSettle();
        }
        if (success) {
          expect(
            find.text('✅ ${labels.aiJournalStatusApplied(1)}'),
            findsOneWidget,
          );
          await tester.pump(const Duration(seconds: 2));
          await tester.pumpAndSettle();
          expect(router.routeInformationProvider.value.uri.path, '/education');
          expect(tester.state(find.byType(EducationScreen)), same(state));
          final stored = await db.select(db.studyDailyLogs).get();
          final courses = await db.select(db.courses).get();
          expect(stored.length, 1);
          expect(
            (stored.single.courseId, stored.single.minutesStudied),
            (courses.single.id, 51),
          );
          expect(
            (await container.read(
              todayStudyLogsProvider.future,
            )).single.minutesStudied,
            51,
          );
          expect(
            (await container.read(studyHeatmapProvider.future)).values.single,
            51,
          );
          expect(
            (await container.read(
              educationRangeStatsProvider.future,
            )).totalMinutes,
            51,
          );
          expect(
            (await container.read(coursesListProvider.future)).single.name,
            'AI Reading',
          );
          final review = await container.read(weeklyReviewStatsProvider.future);
          expect(review.totalMinutes, 51);
          expect(review.completion, isNull);
          // Gümüş Erik hub: kahraman (hafta toplamı) + bugünün satırı.
          expect(find.text('51 min'), findsNWidgets(2));
          expect(find.text('Today total 51 min'), findsOneWidget);
          expect(find.text('AI Reading'), findsOneWidget);
        } else {
          expect(find.text(labels.aiJournalStatusCancelled), findsOneWidget);
          await tester.pump(const Duration(seconds: 3));
          expect(
            GoRouterState.of(
              tester.element(find.byType(AiJournalEntryScreen)),
            ).uri.path,
            '/ai-journal',
          );
          expect(
            tester.widget<TextField>(find.byType(TextField)).controller!.text,
            input,
          );
          expect(await db.select(db.studyDailyLogs).get(), isEmpty);
          expect(await db.select(db.courses).get(), isEmpty);
          expect(await container.read(todayStudyLogsProvider.future), isEmpty);
          expect(
            (await container.read(
              weeklyReviewStatsProvider.future,
            )).totalMinutes,
            0,
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
