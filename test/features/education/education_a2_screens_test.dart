// LIFE-UI-06 (A2) — Eğitim analizi ve rutin şablonu ekranları.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/presentation/screens/routine_template_editor_screen.dart';
import 'package:lifeos/features/education/screens/education_analytics_screen.dart';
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
    Widget screen,
    List<Override> overrides, {
    String language = 'tr',
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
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
    await tester.pumpAndSettle();
    return LifeStrings(language == 'tr');
  }

  const stats = StudyRangeStats(
    totalMinutes: 600,
    activeDays: 8,
    streakDays: 3,
    byCourse: [(name: 'Flutter', minutes: 400), (name: 'Okuma', minutes: 200)],
  );
  final weekday = [10.0, 0.0, 45.0, 20.0, 0.0, 0.0, 5.0];

  for (final scale in [1.0, 2.0]) {
    testWidgets('analytics shows hero, chart, derived insight, scale $scale', (
      tester,
    ) async {
      final s = await pump(
        tester,
        const EducationAnalyticsScreen(),
        [
          educationRangeStatsProvider.overrideWith((_) async => stats),
          educationWeekdayAverageProvider.overrideWith((_) async => weekday),
        ],
        width: 320,
        scale: scale,
      );
      expect(find.textContaining('PREM'), findsOneWidget);
      expect(find.text(s.eduDuration(600)), findsOneWidget);
      expect(find.byType(LifeColumnChart), findsOneWidget);
      // İçgörü yalnız hesaplanan en yüksek günden türer: Çarşamba, 45 dk.
      expect(find.textContaining('45'), findsWidgets);
      expect(find.byType(LifeInsightCard), findsOneWidget);
      expect(find.text(s.studyChatAdd), findsOneWidget);
      expect(find.textContaining('%67'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('analytics with all-zero weekday averages hides the insight', (
    tester,
  ) async {
    await pump(tester, const EducationAnalyticsScreen(), [
      educationRangeStatsProvider.overrideWith((_) async => stats),
      educationWeekdayAverageProvider.overrideWith(
        (_) async => List<double>.filled(7, 0),
      ),
    ]);
    expect(find.byType(LifeInsightCard), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('analytics empty is neutral', (tester) async {
    final s = await pump(tester, const EducationAnalyticsScreen(), [
      educationRangeStatsProvider.overrideWith(
        (_) async => const StudyRangeStats(
          totalMinutes: 0,
          activeDays: 0,
          streakDays: 0,
          byCourse: [],
        ),
      ),
    ]);
    expect(find.text(s.eduAnalyticsEmpty), findsOneWidget);
    expect(find.byType(LifeColumnChart), findsNothing);
  });

  testWidgets('routine screen is read-only, no form, honest chat label', (
    tester,
  ) async {
    final s = await pump(tester, const RoutineTemplateEditorScreen(), [
      activeRoutineTemplateProvider.overrideWith(
        (_) async => const WeeklyRoutineTemplate(
          id: 't',
          name: 'n',
          days: {
            1: [
              RoutineBlock(
                trackerId: '',
                title: 'Sabah çalışma',
                startTime: '09:00',
                endTime: '10:00',
              ),
            ],
          },
        ),
      ),
    ]);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.text(s.chatAsk), findsOneWidget);
    expect(find.text(s.chatAdd), findsNothing);
    expect(find.text(s.studyChatAdd), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('routine screen without a template is neutral', (tester) async {
    final s = await pump(tester, const RoutineTemplateEditorScreen(), [
      activeRoutineTemplateProvider.overrideWith((_) async => null),
    ], scale: 2);
    expect(find.text(s.eduRoutineNone), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
