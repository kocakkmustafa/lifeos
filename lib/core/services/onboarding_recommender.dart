/// Maps onboarding answers to a science-backed starter recommendation:
/// an optional guided seed-program + a short list of routine template ids.
///
/// Deliberately PURE Dart (no Flutter / Riverpod / DB imports) so it is fast
/// to unit-test and has zero UI coupling — the caller resolves the returned
/// ids via `TemplateRegistry` / `ProgramsRepository`. Every id returned here
/// is a real, shipped `PresetTemplate.id` or seed-program id.
///
/// Closes the Day-1 retention gap vs. Fabulous/Finch: instead of dropping a
/// new user into an empty app, the 5-step onboarding answers route them to a
/// tailored, evidence-graded starter set.
library;

/// The user's primary focus, derived from the onboarding "north star" step.
enum OnboardingFocus { sleep, fitness, mind, learning, nutrition, newHabit }

/// Derives the best-fit [OnboardingFocus] from the user's ACTUAL onboarding
/// answers — the modules they activated, plus (when still available) their
/// health goal + typical sleep — so `/recommend` opens pre-tuned instead of
/// asking the focus question a second time.
///
/// Pure: plain values only (no Riverpod / DB), so the caller projects
/// `OnboardingState.moduleStatuses` → an active-module [Set] and reads the
/// health answers best-effort. Degrades gracefully: the health specifics are
/// null after an app restart (the notifier resets), and the mapping falls back
/// to a sensible module-based default. The user can always override the chip.
///
/// Priority: a health user with a clear deficit/goal wins (sleep deficit →
/// sleep, body-composition goal → fitness), then generic health → fitness,
/// then education → learning, then life → mind, else newHabit.
OnboardingFocus focusFromOnboarding({
  required Set<String> activeModules,
  String? healthGoalType,
  double? sleepHoursPerNight,
}) {
  final health = activeModules.contains('health');
  if (health && sleepHoursPerNight != null && sleepHoursPerNight < 7) {
    return OnboardingFocus.sleep;
  }
  if (health &&
      healthGoalType != null &&
      const {'cut', 'bulk', 'recomposition'}.contains(healthGoalType)) {
    return OnboardingFocus.fitness;
  }
  if (health) return OnboardingFocus.fitness;
  if (activeModules.contains('education')) return OnboardingFocus.learning;
  if (activeModules.contains('life')) return OnboardingFocus.mind;
  return OnboardingFocus.newHabit;
}

/// A starter recommendation: a program to enroll in (optional) + routines to
/// add, with a science-grounded explanation of "why these".
class OnboardingRecommendation {
  /// Seed program id to enroll in, or null for loose routines only.
  final String? programId;

  /// Routine template ids to create (`PresetTemplate.id` values).
  final List<String> templateIds;

  /// One-paragraph, evidence-grounded Turkish explanation.
  final String rationale;

  const OnboardingRecommendation({
    required this.templateIds,
    required this.rationale,
    this.programId,
  });
}

/// Rule-based starter recommender. Intentionally transparent (not AI) so the
/// mapping is auditable and the cited rationale always matches the library's
/// evidence cards. A future Gemini-backed variant can implement the same
/// shape behind a provider, exactly like [AiRoutineSuggester].
class OnboardingRecommender {
  const OnboardingRecommender();

  OnboardingRecommendation recommend({
    required OnboardingFocus focus,
    int minutesPerDay = 15,
    bool prefersStructure = true,
  }) {
    switch (focus) {
      case OnboardingFocus.sleep:
        return OnboardingRecommendation(
          programId: prefersStructure ? 'seed.sleep-reset-7' : null,
          templateIds: [
            'consistent_sleep_schedule',
            'morning_sunlight',
            if (minutesPerDay >= 20) 'evening_routine_45',
          ],
          rationale:
              'Uykuda en güçlü kaldıraç düzenliliktir (Windred 2023): sabit '
              'uyku takvimi + sabah ışığı sirkadiyen ritmi sabitler.'
              '${prefersStructure ? ' 7 günlük Uyku Reset programı bu temeli adım adım kurar.' : ''}',
        );
      case OnboardingFocus.fitness:
        return OnboardingRecommendation(
          templateIds: [
            if (minutesPerDay >= 40) 'full_body_3x' else 'daily_steps',
            'zone2_cardio',
          ],
          rationale:
              'Az zamanın varsa adım hedefi en yüksek getirili başlangıçtır '
              '(Paluch 2022, ~%40-53 mortalite azaltımı); daha fazla zamanın '
              'varsa haftada 3 gün full-body kuvvet (ACSM) + sürdürülebilir '
              'aerobik temel kurar.',
        );
      case OnboardingFocus.mind:
        return OnboardingRecommendation(
          programId: prefersStructure ? 'seed.morning-reset-21' : null,
          templateIds: [
            if (minutesPerDay >= 10)
              'morning_meditation_10'
            else
              'physiological_sigh',
            'gratitude_3',
          ],
          rationale:
              'Farkındalık meditasyonu stres/anksiyeteyi azaltır (Goyal 2014); '
              'kısıtlı zamanda 30 saniyelik fizyolojik iç çekme en hızlı '
              'sakinleştiricidir (Balban 2023). Şükran pratiği ruh halini '
              'destekler.',
        );
      case OnboardingFocus.learning:
        return OnboardingRecommendation(
          templateIds: [
            'spaced_repetition',
            'active_recall',
            if (minutesPerDay >= 25) 'classic_pomodoro',
          ],
          rationale:
              'Öğrenmede kanıtı en güçlü iki teknik aralıklı tekrar ve aktif '
              'geri çağırmadır (Dunlosky 2013; Adesope 2017 g=0.61). Bunlarla '
              'başla; pasif okuma ve fosforlu kalemi bırak.',
        );
      case OnboardingFocus.nutrition:
        return const OnboardingRecommendation(
          templateIds: ['mediterranean', 'daily_steps'],
          rationale:
              'Beslenmede en güçlü kanıt Akdeniz örüntüsündedir (Hareer 2024); '
              'günlük adım hedefiyle birleştiğinde kardiyometabolik fayda '
              'belirginleşir.',
        );
      case OnboardingFocus.newHabit:
        return OnboardingRecommendation(
          programId: prefersStructure ? 'seed.habit-formation-66' : null,
          templateIds: const ['tiny_habits', 'atomic_habits'],
          rationale:
              'Yeni alışkanlık kurarken minik adımlar + tetikleyici eşleştirme '
              'en güvenilir yoldur (Fogg davranış modeli; Keller 2021).'
              '${prefersStructure ? ' 66 günlük program otomatikleşmeye kadar eşlik eder.' : ''}',
        );
    }
  }
}
