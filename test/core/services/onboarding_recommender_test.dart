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
      final tight = rec.recommend(focus: OnboardingFocus.mind, minutesPerDay: 5);
      expect(tight.templateIds, contains('physiological_sigh'));
      final ample = rec.recommend(focus: OnboardingFocus.mind, minutesPerDay: 15);
      expect(ample.templateIds, contains('morning_meditation_10'));
    });

    test('prefersStructure=false drops the guided program', () {
      final r = rec.recommend(
          focus: OnboardingFocus.newHabit, prefersStructure: false);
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
}
