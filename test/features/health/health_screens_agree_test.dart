// L2-103 — one source decides whether a health score may be shown, and every
// screen shows the same number: the score screen and the health analysis over
// the same records (none, one meal, one strength session, a full week), the
// real providers, invented values. No score out of nothing, out of one meal or
// one session, or against a target nobody set; and the time asleep of the time
// in bed is not called sleep.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/education/education_compute_service.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/health_screen.dart'
    show healthDimensionLabel;
import 'package:lifeos/features/health/presentation/screens/health_analytics_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/features/health/screens/health_score_detail_screen.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/lifecenter/presentation/screens/lifecenter_screen.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

class _Records implements HealthRepositoryV2 {
  _Records({
    this.workouts = const [],
    this.meals = const [],
    this.biometrics = const {},
  });
  final List<WorkoutRecord> workouts;
  final List<NutritionRecord> meals;
  final Map<String, List<double>> biometrics;

  @override
  Future<List<WorkoutRecord>> getWorkouts(DateTime from, DateTime to) async =>
      workouts;
  @override
  Future<List<CardioRecord>> getCardioSessions(DateTime a, DateTime b) async =>
      const [];
  @override
  Future<List<NutritionRecord>> getNutritionRecords(DateTime date) async => [
    for (final m in meals)
      if (DateUtils.isSameDay(m.date, date)) m,
  ];
  @override
  Future<List<BiometricReading>> getBiometrics(
    String key,
    DateTime from,
    DateTime to,
  ) async => [
    for (final v in biometrics[key] ?? const <double>[])
      BiometricReading(
        timestamp: DateTime.now(),
        metricKey: key,
        value: v,
        unit: '',
      ),
  ];
  @override
  Future<List<BloodTestRecord>> getBloodTests() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DateTime _ago(int days) => DateTime.now().subtract(Duration(days: days));

WorkoutRecord _workout(
  int daysAgo, {
  WorkoutType type = WorkoutType.strength,
}) => WorkoutRecord(date: _ago(daysAgo), type: type, durationMinutes: 40);

NutritionRecord _meal(int daysAgo) => NutritionRecord(
  date: _ago(daysAgo),
  mealType: MealType.lunch,
  calories: 600,
  proteinG: 30,
  carbsG: 60,
  fatG: 20,
);

final _none = _Records();
final _oneMeal = _Records(meals: [_meal(0)]);
final _oneSession = _Records(workouts: [_workout(1)]);
final _twoOnOneDay = _Records(
  workouts: [
    _workout(1),
    _workout(1, type: WorkoutType.flexibility),
  ],
);
// Three short sessions, a meal each day, six hours of sleep a night: scores
// low enough for the analysis to speak of them.
final _week = _Records(
  workouts: [
    for (final d in [1, 3, 5]) _workout(d, type: WorkoutType.flexibility),
    _workout(2),
    _workout(4),
  ],
  meals: [for (var d = 0; d < 7; d++) _meal(d)],
  biometrics: {
    'sleep_duration_hours': [6, 6, 6, 6, 6, 6, 6],
  },
);
final _lowWeek = _Records(
  workouts: [
    for (final d in [1, 2, 3, 4, 5])
      WorkoutRecord(
        date: _ago(d),
        type: WorkoutType.flexibility,
        durationMinutes: 5,
      ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = lookupAppLocalizations(const Locale('en'));
  setUp(() => Intl.defaultLocale = 'en');
  tearDown(() => Intl.defaultLocale = null);

  Future<List<String>> show(
    WidgetTester t,
    Widget screen,
    _Records records,
  ) async {
    t.view.physicalSize = const Size(420, 3600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          healthRepoV2Provider.overrideWithValue(records),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull);
    // An empty screen counts only when its records were really read.
    final read = ProviderScope.containerOf(t.element(find.byWidget(screen)));
    if (screen is! DietDetailScreen) {
      final uhi = read.read(uhiV2Provider);
      expect((uhi.hasValue, uhi.hasError), (true, false));
    }
    if (screen is HealthAnalyticsScreen) {
      final insights = read.read(healthInsightsProvider);
      expect((insights.hasValue, insights.hasError), (true, false));
    }
    final texts = [
      for (final w in t.widgetList<Text>(find.byType(Text)))
        w.data ?? w.textSpan?.toPlainText() ?? '',
    ];
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(db.close);
    return texts;
  }

  /// The numbers of the score screen, by the name of the dimension.
  Future<Map<String, String>> scores(WidgetTester t, _Records r) async {
    final texts = await show(t, const HealthScoreDetailScreen(), r);
    return {
      for (final d in HealthDimension.values)
        if (texts.indexOf(healthDimensionLabel(en, d)) case final i when i >= 0)
          healthDimensionLabel(en, d): texts[i + 1],
    };
  }

  Future<List<String>> analysis(WidgetTester t, _Records r) async => [
    for (final x in await show(t, const HealthAnalyticsScreen(), r))
      if (x.contains('/100')) x,
  ];

  for (final (name, records) in [
    ('no record', _none),
    ('one meal', _oneMeal),
    ('one strength session', _oneSession),
    ('two sessions of one day', _twoOnOneDay),
  ]) {
    testWidgets('$name: no screen gives a score', (t) async {
      expect(await scores(t, records), isEmpty);
      expect(await analysis(t, records), isEmpty);
    });
  }

  testWidgets('a full week: the analysis names only scores of the score '
      'screen, with the same number', (t) async {
    for (final records in [_week, _lowWeek]) {
      final shown = await scores(t, records);
      expect(shown, contains(en.healthDimFitness));
      expect(shown, isNot(contains(en.healthDimNutrition)));
      for (final said in await analysis(t, records)) {
        expect([
          for (final v in shown.values)
            en.healthInsightDimensionScoreReason(int.parse(v)),
        ], contains(said));
      }
    }
    // The comparison above is not empty.
    expect(await analysis(t, _lowWeek), isNotEmpty);
  });

  testWidgets('what was not scored is not called free of problems', (t) async {
    // Seven short nights: the analysis has something to say, not of training.
    final texts = await show(
      t,
      const HealthAnalyticsScreen(),
      _Records(
        biometrics: {
          'sleep_duration_hours': [5, 5, 5, 5, 5, 5, 5],
        },
      ),
    );
    expect(texts, isNot(contains(en.healthAnalyticsNoPerformanceIssues)));
    expect(texts, isNot(contains(en.healthAnalyticsNoDeficiencies)));
    expect(texts, contains(en.lifeTrendNotEnoughData));
  });

  testWidgets('only a part of the section was scored: not called free of '
      'problems', (t) async {
    // Five days of an hour's training and short nights, no strength session.
    final texts = await show(
      t,
      const HealthAnalyticsScreen(),
      _Records(
        workouts: [
          for (final d in [1, 2, 3, 4, 5])
            WorkoutRecord(
              date: _ago(d),
              type: WorkoutType.cardio,
              durationMinutes: 60,
            ),
        ],
        biometrics: {
          'sleep_duration_hours': [5, 5, 5, 5, 5, 5, 5],
        },
      ),
    );
    expect(texts, isNot(contains(en.healthAnalyticsNoPerformanceIssues)));
    expect(texts, contains(en.lifeTrendNotEnoughData));
  });

  testWidgets('a meal is not held against a target nobody set', (t) async {
    final texts = (await show(
      t,
      const DietDetailScreen(),
      _oneMeal,
    )).join('\n');
    expect(texts, contains('600'));
    expect(texts, contains('30 g'));
    for (final target in ['2200', '2,200', '160', '250', '75']) {
      expect(texts, isNot(contains(target)));
    }
  });

  testWidgets('three hours asleep of three hours ten: the area says '
      'efficiency; an area without a record has no number', (t) async {
    final date = DateTime(2026, 12, 20);
    final result = AlignmentComputeService.computeAlignment(
      date: date,
      eduSummary: const EducationSummary(),
      health: const HealthAggregates(sleepTstMinutes: 180, sleepSePct: 94.7),
      finSummary: const FinanceSummary(),
      lifeCenterEntriesCount: 0,
    );
    t.view.physicalSize = const Size(420, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          lifeCenterDateProvider.overrideWith((ref) => date),
          alignmentScoreProvider(date).overrideWithValue(result),
          lifeCenterEntriesProvider(date).overrideWith(
            (ref) => LifeCenterEntriesNotifier(
              ref.watch(lifeCenterRepoProvider),
              date,
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LifeCenterScreen(),
        ),
      ),
    );
    await t.pump();
    expect(find.text(en.lifeCenterScoreSleep), findsNothing);
    expect(
      find.text(
        '${en.lifeCenterScoreSleep} · ${en.saglikStringsSleepEfficiency}',
      ),
      findsOneWidget,
    );
    expect(find.text('95%'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
    expect(find.text('—'), findsNWidgets(4));
    expect(find.byType(LifeBar), findsNWidgets(2));
  });
}
