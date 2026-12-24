import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/onboarding_recommender.dart';

void main() {
  const rec = OnboardingRecommender();

  group('OnboardingRecommender', () {
    test('sleep focus → sleep program + sleep templates', () {
      final r = rec.recommend(focus: OnboardingFocus.sleep, minutesPerDay: 25);
      expect(r.programId, 'seed.sleep-reset-7');
      expect(r.templateIds, contains('consistent_sleep_schedule'));
      expect(r.templateIds, contains('morning_sunlight'));
      expect(r.templateIds, contains('evening_routine_45')); // minutes >= 20
      expect(r.rationale, contains('Windred'));
    });

    test('low time budget trims optional templates', () {
      final r = rec.recommend(focus: OnboardingFocus.sleep, minutesPerDay: 5);
      expect(r.templateIds, isNot(contains('evening_routine_45')));
      expect(r.templateIds, contains('consistent_sleep_schedule'));
    });

    test('mind focus swaps to physiological sigh when time is tight', () {
      final tight = rec.recommend(
        focus: OnboardingFocus.mind,
        minutesPerDay: 5,
      );
      expect(tight.templateIds, contains('physiological_sigh'));
      final ample = rec.recommend(
        focus: OnboardingFocus.mind,
        minutesPerDay: 15,
      );
      expect(ample.templateIds, contains('morning_meditation_10'));
    });

    test('prefersStructure=false drops the guided program', () {
      final r = rec.recommend(
        focus: OnboardingFocus.newHabit,
        prefersStructure: false,
      );
      expect(r.programId, isNull);
      expect(r.templateIds, contains('tiny_habits'));
    });

    test('every focus returns a non-empty, explained recommendation', () {
      for (final f in OnboardingFocus.values) {
        final r = rec.recommend(focus: f);
        expect(r.templateIds, isNotEmpty, reason: '$f returned no templates');
        expect(r.rationale.trim(), isNotEmpty, reason: '$f has no rationale');
      }
    });

    test('recommended ids look like real template/program ids', () {
      // Guard against typos: ids are kebab/snake, no spaces, non-empty.
      final idPattern = RegExp(r'^[a-z0-9_.\-]+$');
      for (final f in OnboardingFocus.values) {
        final r = rec.recommend(focus: f);
        if (r.programId != null) {
          expect(r.programId, matches(idPattern));
          expect(r.programId, startsWith('seed.'));
        }
        for (final id in r.templateIds) {
          expect(id, matches(idPattern), reason: '"$id" is not a valid id');
        }
      }
    });
  });

  group('focusFromOnboarding', () {
    test('no active modules → newHabit', () {
      expect(
        focusFromOnboarding(activeModules: const {}),
        OnboardingFocus.newHabit,
      );
    });

    test('health + sleep deficit → sleep (strongest signal)', () {
      expect(
        focusFromOnboarding(
          activeModules: const {'health'},
          sleepHoursPerNight: 5.5,
        ),
        OnboardingFocus.sleep,
      );
    });

    test('sleep deficit outranks a body-composition goal', () {
      expect(
        focusFromOnboarding(
          activeModules: const {'health'},
          healthGoalType: 'bulk',
          sleepHoursPerNight: 6.0,
        ),
        OnboardingFocus.sleep,
      );
    });

    test('health + body-composition goal → fitness', () {
      for (final g in const ['cut', 'bulk', 'recomposition']) {
        expect(
          focusFromOnboarding(
            activeModules: const {'health'},
            healthGoalType: g,
            sleepHoursPerNight: 8.0,
          ),
          OnboardingFocus.fitness,
          reason: 'goal "$g" should map to fitness',
        );
      }
    });

    test('generic health (no deficit, maintain) → fitness', () {
      expect(
        focusFromOnboarding(
          activeModules: const {'health'},
          healthGoalType: 'maintain',
          sleepHoursPerNight: 8.0,
        ),
        OnboardingFocus.fitness,
      );
    });

    test('health outranks education when both active', () {
      expect(
        focusFromOnboarding(activeModules: const {'health', 'education'}),
        OnboardingFocus.fitness,
      );
    });

    test('education only → learning', () {
      expect(
        focusFromOnboarding(activeModules: const {'education'}),
        OnboardingFocus.learning,
      );
    });

    test('life only → mind', () {
      expect(
        focusFromOnboarding(activeModules: const {'life'}),
        OnboardingFocus.mind,
      );
    });

    test('finance only (no matching focus) → newHabit fallback', () {
      expect(
        focusFromOnboarding(activeModules: const {'finance'}),
        OnboardingFocus.newHabit,
      );
    });

    test('a derived focus always yields a non-empty recommendation', () {
      const r = OnboardingRecommender();
      final focus = focusFromOnboarding(
        activeModules: const {'health'},
        sleepHoursPerNight: 5.0,
      );
      expect(r.recommend(focus: focus).templateIds, isNotEmpty);
    });
  });
}
