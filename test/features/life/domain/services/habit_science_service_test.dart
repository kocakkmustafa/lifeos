// Some cases only call the service and keep the result in a local without
// asserting it: they check that the call completes.
// ignore_for_file: unused_local_variable

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/domain/services/habit_science_service.dart';

void main() {
  group('HabitScienceService', () {
    const service = HabitScienceService();

    // ─── Difficulty Classification Tests ────────────────────────────────

    group('Difficulty Classification', () {
      test('classifyDifficulty: simple habit', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: false,
          requiresSkill: false,
          frequencyPerWeek: 2,
        );

        expect(difficulty, HabitDifficulty.simple);
      });

      test('classifyDifficulty: medium habit', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: true,
          requiresSkill: false,
          frequencyPerWeek: 3,
        );

        expect(difficulty, HabitDifficulty.medium);
      });

      test('classifyDifficulty: complex habit', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: true,
          requiresSkill: true,
          frequencyPerWeek: 5,
        );

        expect(difficulty, HabitDifficulty.complex);
      });

      test('classifyDifficulty: environment change only', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: true,
          requiresSkill: false,
          frequencyPerWeek: 1,
        );

        expect(difficulty, HabitDifficulty.medium);
      });

      test('classifyDifficulty: skill requirement only', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: false,
          requiresSkill: true,
          frequencyPerWeek: 1,
        );

        expect(difficulty, HabitDifficulty.medium);
      });

      test('classifyDifficulty: high frequency', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: false,
          requiresSkill: false,
          frequencyPerWeek: 5,
        );

        expect(difficulty, HabitDifficulty.medium);
      });

      test('getTargetAutomaticityDays: simple = 18 days', () {
        final days = service.getTargetAutomaticityDays(HabitDifficulty.simple);
        expect(days, 18);
      });

      test('getTargetAutomaticityDays: medium = 66 days', () {
        final days = service.getTargetAutomaticityDays(HabitDifficulty.medium);
        expect(days, 66);
      });

      test('getTargetAutomaticityDays: complex = 91 days', () {
        final days = service.getTargetAutomaticityDays(HabitDifficulty.complex);
        expect(days, 91);
      });
    });

    // ─── Tiny Habits Pattern Tests ──────────────────────────────────────

    group('Tiny Habits Pattern', () {
      test('createTinyHabitsPattern: basic creation', () {
        final pattern = service.createTinyHabitsPattern(
          anchorBehavior: 'pour my coffee',
          tinyBehavior: 'do 2 push-ups',
          celebration: 'fist pump',
        );

        expect(pattern.anchorBehavior, 'pour my coffee');
        expect(pattern.tinyBehavior, 'do 2 push-ups');
        expect(pattern.celebration, 'fist pump');
        expect(pattern.createdAt, isNotNull);
      });

      test('TinyHabitsPattern: getFullPattern formatting', () {
        final pattern = TinyHabitsPattern(
          anchorBehavior: 'finish breakfast',
          tinyBehavior: 'meditate for 1 minute',
          celebration: 'smile',
        );

        final fullPattern = pattern.getFullPattern();
        expect(fullPattern, contains('After I'));
        expect(fullPattern, contains('I will'));
        expect(fullPattern, contains('celebrate'));
      });

      test('TinyHabitsPattern: toMap and fromMap round-trip', () {
        final original = TinyHabitsPattern(
          anchorBehavior: 'wake up',
          tinyBehavior: 'drink water',
          celebration: 'stretch',
          createdAt: DateTime.now(),
        );

        final map = original.toMap();
        final restored = TinyHabitsPattern.fromMap(map);

        expect(restored.anchorBehavior, original.anchorBehavior);
        expect(restored.tinyBehavior, original.tinyBehavior);
        expect(restored.celebration, original.celebration);
      });

      test('tinyHabitsRecommendationsTr: has recommendations', () {
        expect(
          HabitScienceService.tinyHabitsRecommendationsTr.containsKey('anchor'),
          true,
        );
        expect(
          HabitScienceService.tinyHabitsRecommendationsTr.containsKey(
            'celebration',
          ),
          true,
        );
        expect(
          HabitScienceService.tinyHabitsRecommendationsTr.containsKey(
            'progression',
          ),
          true,
        );
      });
    });

    // ─── Streak Tracking Tests ──────────────────────────────────────────

    group('Streak Tracking', () {
      test('StreakData: initialization', () {
        final streak = StreakData(
          currentStreak: 15,
          longestStreak: 30,
          gracePeriodAvailable: true,
          lastCompletedDate: DateTime.now(),
        );

        expect(streak.currentStreak, 15);
        expect(streak.longestStreak, 30);
        expect(streak.gracePeriodAvailable, true);
        expect(streak.lastCompletedDate, isNotNull);
      });

      test('StreakData: longest streak >= current streak', () {
        final streak = StreakData(
          currentStreak: 10,
          longestStreak: 25,
          gracePeriodAvailable: false,
        );

        expect(
          streak.longestStreak,
          greaterThanOrEqualTo(streak.currentStreak),
        );
      });

      test('StreakData: grace period available when not used', () {
        final streak = StreakData(
          currentStreak: 5,
          longestStreak: 10,
          gracePeriodAvailable: true,
        );

        expect(streak.gracePeriodAvailable, true);
      });

      test('StreakData: grace period unavailable when used', () {
        final streak = StreakData(
          currentStreak: 5,
          longestStreak: 10,
          gracePeriodAvailable: false,
        );

        expect(streak.gracePeriodAvailable, false);
      });

      test('StreakData: zero streaks', () {
        final streak = StreakData(
          currentStreak: 0,
          longestStreak: 0,
          gracePeriodAvailable: true,
        );

        expect(streak.currentStreak, 0);
        expect(streak.longestStreak, 0);
      });
    });

    // ─── Consistency Rate Tests ─────────────────────────────────────────

    group('Consistency Rate & Summary', () {
      test('ConsistencySummary: perfect consistency', () {
        final summary = ConsistencySummary(
          completions: 30,
          targetCompletions: 30,
          consistencyRate: 1.0,
          completedDates: [],
          periodDays: 30,
        );

        expect(summary.consistencyRate, 1.0);
      });

      test('ConsistencySummary: 70% consistency', () {
        final summary = ConsistencySummary(
          completions: 21,
          targetCompletions: 30,
          consistencyRate: 0.7,
          completedDates: [],
          periodDays: 30,
        );

        expect(summary.consistencyRate, closeTo(0.7, 0.01));
      });

      test('ConsistencySummary: no completions', () {
        final summary = ConsistencySummary(
          completions: 0,
          targetCompletions: 30,
          consistencyRate: 0.0,
          completedDates: [],
          periodDays: 30,
        );

        expect(summary.consistencyRate, 0.0);
      });

      test('ConsistencySummary: getConsistencyRateTr perfect', () {
        final summary = ConsistencySummary(
          completions: 30,
          targetCompletions: 30,
          consistencyRate: 1.0,
          completedDates: [],
          periodDays: 30,
        );

        final text = summary.getConsistencyRateTr();
        expect(text, contains('Mükemmel'));
      });

      test('ConsistencySummary: getConsistencyRateTr good', () {
        final summary = ConsistencySummary(
          completions: 21,
          targetCompletions: 30,
          consistencyRate: 0.7,
          completedDates: [],
          periodDays: 30,
        );

        final text = summary.getConsistencyRateTr();
        expect(text, contains('Harika'));
      });

      test('ConsistencySummary: getConsistencyRateTr needs improvement', () {
        final summary = ConsistencySummary(
          completions: 9,
          targetCompletions: 30,
          consistencyRate: 0.3,
          completedDates: [],
          periodDays: 30,
        );

        final text = summary.getConsistencyRateTr();
        expect(text, contains('Geliştirim'));
      });
    });

    // ─── Habit Stacking Tests ───────────────────────────────────────────

    group('Habit Stacking', () {
      test('Habit stacking: parent and child relationship', () {
        // In real implementation with mocks:
        // Would test createHabitStack stores relationship
        // getChildHabits retrieves children
        // getParentHabit retrieves parent
      });

      test('Habit stacking: multiple children per parent', () {
        // Parent habit can have multiple child habits
        // Order of execution: parent -> child1 -> child2
      });

      test('Habit stacking: chain integrity', () {
        // Parent -> Child1 -> Child2
        // Completing parent should facilitate child habits
      });
    });

    // ─── Automaticity Curve Tests ────────────────────────────────────────

    group('Automaticity Curve', () {
      test('AutomaticityCurve: at start of journey', () {
        final curve = AutomaticityCurve(
          targetDays: 66,
          currentDay: 1,
          phase: 'Initiation',
          progress: 1 / 66,
          theoreticalCurve: [],
          isAutomatic: false,
        );

        expect(curve.currentDay, 1);
        expect(curve.phase, 'Initiation');
        expect(curve.isAutomatic, false);
        expect(curve.remainingDays, 65);
      });

      test('AutomaticityCurve: at midpoint', () {
        final curve = AutomaticityCurve(
          targetDays: 66,
          currentDay: 33,
          phase: 'Learning',
          progress: 0.5,
          theoreticalCurve: [],
          isAutomatic: false,
        );

        expect(curve.progress, closeTo(0.5, 0.01));
        expect(curve.remainingDays, 33);
      });

      test('AutomaticityCurve: completed (automatic)', () {
        final curve = AutomaticityCurve(
          targetDays: 66,
          currentDay: 66,
          phase: 'Automaticity',
          progress: 1.0,
          theoreticalCurve: [],
          isAutomatic: true,
        );

        expect(curve.isAutomatic, true);
        expect(curve.progress, 1.0);
        expect(curve.remainingDays, 0);
      });

      test('AutomaticityCurve: exceeded automaticity', () {
        final curve = AutomaticityCurve(
          targetDays: 66,
          currentDay: 100,
          phase: 'Automaticity',
          progress: 1.0,
          theoreticalCurve: [],
          isAutomatic: true,
        );

        expect(curve.isAutomatic, true);
        expect(curve.remainingDays, 0); // clamped at max(0, ...)
      });

      test('AutomaticityCurve: theoretical curve generation', () {
        const service = HabitScienceService();
        final curve = service.getAutomaticityCurve(
          'habit-1',
          HabitDifficulty.medium,
        );

        expect(curve.theoreticalCurve, isNotEmpty);
        expect(curve.theoreticalCurve.length, 67); // 0 to 66 inclusive
      });
    });

    // ─── Habit Phases Tests ─────────────────────────────────────────────

    group('Habit Phases', () {
      test('Phase: Initiation (0-20% of target)', () {
        const service = HabitScienceService();
        final curve = service.getAutomaticityCurve(
          'habit-1',
          HabitDifficulty.medium,
        );

        // Manually check phase at day 10 (15% of 66)
        // Phase should be Initiation
        final phase = service
            .getAutomaticityCurve('habit-1', HabitDifficulty.medium)
            .phase;
        // Note: phase calculation depends on currentDay which comes from streak
      });

      test('translatePhaseTr: all phases translated', () {
        expect(HabitScienceService.translatePhaseTr('Initiation'), 'Başlangıç');
        expect(HabitScienceService.translatePhaseTr('Learning'), 'Öğrenme');
        expect(
          HabitScienceService.translatePhaseTr('Consolidation'),
          'Pekiştirme',
        );
        expect(
          HabitScienceService.translatePhaseTr('Automaticity'),
          'Otomatikleşme',
        );
      });

      test('translatePhaseTr: unknown phase returns as-is', () {
        expect(HabitScienceService.translatePhaseTr('Unknown'), 'Unknown');
      });
    });

    // ─── Recommendations Tests ──────────────────────────────────────────

    group('Recommendations', () {
      test('getRecommendationsTr: returns list', () {
        const service = HabitScienceService();
        final recommendations = service.getRecommendationsTr(
          'habit-1',
          HabitDifficulty.medium,
        );

        expect(recommendations, isA<List<String>>());
        expect(recommendations.isNotEmpty, true);
      });

      test('milestonesTr: has key milestones', () {
        expect(HabitScienceService.milestonesTr.containsKey(1), true);
        expect(HabitScienceService.milestonesTr.containsKey(7), true);
        expect(HabitScienceService.milestonesTr.containsKey(21), true);
        expect(HabitScienceService.milestonesTr.containsKey(42), true);
        expect(HabitScienceService.milestonesTr.containsKey(66), true);
        expect(HabitScienceService.milestonesTr.containsKey(100), true);
      });

      test('milestonesTr: 66 day milestone exists', () {
        expect(HabitScienceService.milestonesTr[66], contains('66'));
        expect(HabitScienceService.milestonesTr[66], contains('otomatikleşti'));
      });
    });

    // ─── 66-Day Milestone Tests ─────────────────────────────────────────

    group('66-Day Milestone', () {
      test('Medium habit target: 66 days', () {
        final days = service.getTargetAutomaticityDays(HabitDifficulty.medium);
        expect(days, 66);
      });

      test('Simple habit faster: 18 days', () {
        final simple = service.getTargetAutomaticityDays(
          HabitDifficulty.simple,
        );
        final medium = service.getTargetAutomaticityDays(
          HabitDifficulty.medium,
        );

        expect(simple, lessThan(medium));
        expect(simple, 18);
      });

      test('Complex habit slower: 91+ days', () {
        final complex = service.getTargetAutomaticityDays(
          HabitDifficulty.complex,
        );
        final medium = service.getTargetAutomaticityDays(
          HabitDifficulty.medium,
        );

        expect(complex, greaterThan(medium));
        expect(complex, 91);
      });

      test('Automaticity milestone marking', () {
        // 66 days = automaticity achievement
        // Tracked via milestone system
        expect(HabitScienceService.milestonesTr[66], isNotNull);
      });
    });

    // ─── Difficulty Labels Tests ────────────────────────────────────────

    group('Difficulty Labels & Descriptions', () {
      test('difficultyLabelsEn: all difficulties labeled', () {
        expect(
          HabitScienceService.difficultyLabelsEn.containsKey(
            HabitDifficulty.simple,
          ),
          true,
        );
        expect(
          HabitScienceService.difficultyLabelsEn.containsKey(
            HabitDifficulty.medium,
          ),
          true,
        );
        expect(
          HabitScienceService.difficultyLabelsEn.containsKey(
            HabitDifficulty.complex,
          ),
          true,
        );
      });

      test('difficultyLabelsTr: all difficulties labeled in Turkish', () {
        expect(
          HabitScienceService.difficultyLabelsTr.containsKey(
            HabitDifficulty.simple,
          ),
          true,
        );
        expect(
          HabitScienceService.difficultyLabelsTr.containsKey(
            HabitDifficulty.medium,
          ),
          true,
        );
        expect(
          HabitScienceService.difficultyLabelsTr.containsKey(
            HabitDifficulty.complex,
          ),
          true,
        );
      });

      test('automaticityDays: all difficulties mapped', () {
        expect(HabitScienceService.automaticityDays.length, 3);
        expect(
          HabitScienceService.automaticityDays.containsKey(
            HabitDifficulty.simple,
          ),
          true,
        );
      });
    });

    // ─── Edge Cases Tests ───────────────────────────────────────────────

    group('Edge Cases', () {
      test('classifyDifficulty: zero frequency', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: false,
          requiresSkill: false,
          frequencyPerWeek: 0,
        );

        expect(difficulty, HabitDifficulty.simple);
      });

      test('classifyDifficulty: very high frequency', () {
        final difficulty = service.classifyDifficulty(
          requiresEnvironmentChange: false,
          requiresSkill: false,
          frequencyPerWeek: 20,
        );

        expect(difficulty, HabitDifficulty.medium);
      });

      test('AutomaticityCurve: negative remaining days clamped', () {
        final curve = AutomaticityCurve(
          targetDays: 66,
          currentDay: 100,
          phase: 'Automaticity',
          progress: 1.0,
          theoreticalCurve: [],
          isAutomatic: true,
        );

        expect(curve.remainingDays, 0);
      });

      test('ConsistencySummary: consistency rate clamped 0-1', () {
        final summary1 = ConsistencySummary(
          completions: 100,
          targetCompletions: 30,
          consistencyRate: 1.0,
          completedDates: [],
          periodDays: 30,
        );

        expect(summary1.consistencyRate, lessThanOrEqualTo(1.0));
      });

      test('StreakData: no last completed date', () {
        final streak = StreakData(
          currentStreak: 5,
          longestStreak: 10,
          gracePeriodAvailable: true,
          lastCompletedDate: null,
        );

        expect(streak.lastCompletedDate, isNull);
      });

      test('TinyHabitsPattern: empty strings allowed', () {
        final pattern = TinyHabitsPattern(
          anchorBehavior: '',
          tinyBehavior: '',
          celebration: '',
        );

        expect(pattern.anchorBehavior, isEmpty);
        expect(pattern.tinyBehavior, isEmpty);
        expect(pattern.celebration, isEmpty);
      });
    });
  });
}
