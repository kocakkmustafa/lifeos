library;

import 'package:flutter/widgets.dart';

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

part 'template_l10n_en_habit.dart';
part 'template_l10n_en_finance.dart';
part 'template_l10n_en_supplement.dart';
part 'template_l10n_en_workout.dart';
part 'template_l10n_en_nutrition.dart';
part 'template_l10n_en_mindfulness.dart';
part 'template_l10n_en_misc.dart';
part 'template_l10n_en_study.dart';
part 'template_locales.g.dart';

/// Render-time localization layer for the preset-template catalogue.
///
/// The catalogue ([PresetTemplate] instances in `data/*.dart`) is authored as
/// `const` data with Turkish strings and therefore has no [BuildContext] at
/// construction time. Rather than thread l10n through ~3000 catalogue strings
/// (which would also make the ARB files unwieldy), this resolver maps a
/// `(localeTag, "<id>.<field>")` pair to a localized string at render time.
///
/// Contract:
///  * Turkish uses the authored raw [fallback].
///  * The twelve additional variants use their generated catalogue maps.
///  * Missing fields use the existing English title/content layers, then raw
///    fallback. Translation completeness is checked before map generation.
///
/// This makes localization additive and incremental: new languages/fields can
/// be filled in over time without touching the catalogue or the render sites.
///
/// Field keys:
///  * `<id>.title`, `<id>.subtitle`, `<id>.duration`
///  * `<id>.description`, `<id>.rationale`
///  * `<id>.item.<index>.name|detail|note`
///  * `<id>.citation.<index>.finding`
///  * `<id>.evidence.caveat`, `<id>.evidence.safety`
///
/// Approved variants: tr, en, es-419, pt-BR, de, fr, ja, ar, it, ko, id,
/// pl, hi and zh-Hans. The existing
/// English map/parts and raw Turkish catalogue remain the source layers.
/// Generated copy does not establish clinical, legal or native-render approval.
class TemplateL10n {
  const TemplateL10n._();

  /// Resolve a single catalogue field for the active locale.
  static String resolve(
    BuildContext context,
    String id,
    String field,
    String fallback,
  ) {
    return resolveForLocale(
      Localizations.localeOf(context),
      id,
      field,
      fallback,
    );
  }

  /// Context-free lookup using the same locale contract as the UI wrapper.
  static String resolveForLocale(
    Locale locale,
    String id,
    String field,
    String fallback,
  ) {
    final tag = AppLocale.tagOf(locale);
    if (tag == 'tr') return fallback;
    final key = '$id.$field';
    return _catalogLocales[tag]?[key] ??
        _byLang['en']?[key] ??
        _enContent[key] ??
        fallback;
  }

  /// Convenience: localized title.
  static String title(BuildContext context, PresetTemplate t) =>
      resolve(context, t.id, 'title', t.title);

  /// Convenience: localized subtitle.
  static String subtitle(BuildContext context, PresetTemplate t) =>
      resolve(context, t.id, 'subtitle', t.subtitle);

  /// Convenience: localized duration (nullable passthrough).
  static String? duration(BuildContext context, PresetTemplate t) =>
      t.duration == null
      ? null
      : resolve(context, t.id, 'duration', t.duration!);

  /// Localized [TemplateDomain] label.
  static String domainLabel(BuildContext context, TemplateDomain domain) =>
      domainLabelForLocale(Localizations.localeOf(context), domain);

  static String domainLabelForLocale(Locale locale, TemplateDomain domain) =>
      _enumText(
        locale,
        '@enum.domain.${domain.name}',
        _domainEn['en']?[domain] ?? domain.label,
        domain.label,
      );

  /// Localized [TemplateDifficulty] label.
  static String difficultyLabel(BuildContext context, TemplateDifficulty d) =>
      difficultyLabelForLocale(Localizations.localeOf(context), d);

  static String difficultyLabelForLocale(Locale locale, TemplateDifficulty d) =>
      _enumText(
        locale,
        '@enum.difficulty.${d.name}',
        _difficultyEn['en']?[d] ?? d.label,
        d.label,
      );

  /// Localized [EvidenceLevel] label.
  static String evidenceLevelLabel(BuildContext context, EvidenceLevel level) =>
      evidenceLevelLabelForLocale(Localizations.localeOf(context), level);

  static String evidenceLevelLabelForLocale(
    Locale locale,
    EvidenceLevel level,
  ) => _enumText(
    locale,
    '@enum.evidence.${level.name}',
    _evidenceLevelEn['en']?[level] ?? level.label,
    level.label,
  );

  /// Localized [EvidenceLevel] one-line description.
  static String evidenceLevelDescription(
    BuildContext context,
    EvidenceLevel level,
  ) =>
      evidenceLevelDescriptionForLocale(Localizations.localeOf(context), level);

  static String evidenceLevelDescriptionForLocale(
    Locale locale,
    EvidenceLevel level,
  ) => _enumText(
    locale,
    '@enum.evidenceDescription.${level.name}',
    _evidenceLevelDescEn['en']?[level] ?? level.description,
    level.description,
  );

  static String _enumText(
    Locale locale,
    String key,
    String english,
    String raw,
  ) {
    final tag = AppLocale.tagOf(locale);
    if (tag == 'tr') return raw;
    return _catalogLocales[tag]?[key] ?? english;
  }

  // Existing English enum copy remains unchanged.
  static const Map<String, Map<TemplateDomain, String>> _domainEn = {
    'en': {
      TemplateDomain.workout: 'Workout',
      TemplateDomain.cardio: 'Cardio & Running',
      TemplateDomain.nutrition: 'Nutrition',
      TemplateDomain.supplement: 'Medication & Supplements',
      TemplateDomain.habit: 'Habit',
      TemplateDomain.meditation: 'Meditation',
      TemplateDomain.breathing: 'Breathing',
      TemplateDomain.study: 'Study Technique',
      TemplateDomain.pomodoro: 'Pomodoro Variant',
      TemplateDomain.goal: 'Goal Framework',
      TemplateDomain.budget: 'Budgeting System',
      TemplateDomain.investment: 'Investment Strategy',
      TemplateDomain.debt: 'Debt Payoff',
      TemplateDomain.vehicle: 'Vehicle Maintenance',
      TemplateDomain.gratitude: 'Gratitude & Journal',
    },
  };

  static const Map<String, Map<TemplateDifficulty, String>> _difficultyEn = {
    'en': {
      TemplateDifficulty.beginner: 'Beginner',
      TemplateDifficulty.intermediate: 'Intermediate',
      TemplateDifficulty.advanced: 'Advanced',
      TemplateDifficulty.expert: 'Expert',
    },
  };

  static const Map<String, Map<EvidenceLevel, String>> _evidenceLevelEn = {
    'en': {
      EvidenceLevel.metaAnalysis: 'Meta-Analysis',
      EvidenceLevel.systematicReview: 'Systematic Review',
      EvidenceLevel.rct: 'RCT',
      EvidenceLevel.cohort: 'Observational',
      EvidenceLevel.expertConsensus: 'Expert Consensus',
      EvidenceLevel.preliminary: 'Preliminary / Mechanistic',
    },
  };

  static const Map<String, Map<EvidenceLevel, String>> _evidenceLevelDescEn = {
    'en': {
      EvidenceLevel.metaAnalysis:
          'Strongest evidence — statistical synthesis of many studies',
      EvidenceLevel.systematicReview:
          'Strong evidence — methodical review of the literature',
      EvidenceLevel.rct: 'Randomized controlled trial — strong for causation',
      EvidenceLevel.cohort:
          'Cohort / correlational — association exists, causation limited',
      EvidenceLevel.expertConsensus: 'Guideline or authority opinion',
      EvidenceLevel.preliminary:
          'Limited, indirect or mechanistic evidence — approach with caution',
    },
  };

  // ── Catalogue string overrides ───────────────────────────────────────
  // Existing English title/subtitle/duration fallback layer.
  // The six translated variants live in the generated _catalogLocales map.
  static const Map<String, Map<String, String>> _byLang = {'en': _en};

  static const Map<String, String> _en = {
    // ── Budget systems ──
    'budget_50_30_20.title': '50/30/20 Rule',
    'budget_50_30_20.subtitle': 'Senator Elizabeth Warren · the classic',
    'budget_50_30_20.duration': 'Monthly',
    'zero_based.title': 'Zero-Based Budget',
    'zero_based.subtitle': 'YNAB · every dollar has a job',
    'zero_based.duration': 'Monthly',
    'envelope.title': 'Envelope Method',
    'envelope.subtitle': 'Classic cash discipline',
    'envelope.duration': 'Monthly',
    'pay_yourself_first.title': 'Pay Yourself First',
    'pay_yourself_first.subtitle': 'David Bach · automatic saving',
    'pay_yourself_first.duration': 'Ongoing',
    'savings_reminder.title': 'Goal-Specific Savings Reminder',
    'savings_reminder.subtitle': "Weekly · remember what you're saving for",
    'savings_reminder.duration': 'Weekly',
    'self_spending_rule.title': 'Your Own Spending-Brake Rule',
    'self_spending_rule.subtitle': 'A rule you write yourself · d=0.57',
    'self_spending_rule.duration': 'Ongoing',
    'earmark_partition.title': 'Label and Partition Your Savings',
    'earmark_partition.subtitle': 'Name it + split it · ~72% increase',
    'earmark_partition.duration': 'Ongoing',
    'shopping_list_first.title': 'List First, Then Shop',
    'shopping_list_first.subtitle': 'Reduce impulse purchases',
    'shopping_list_first.duration': 'Every shopping trip',
    'subscription_audit.title': 'Monthly Subscription Audit',
    'subscription_audit.subtitle': "Cancel what you don't use",
    'subscription_audit.duration': 'Monthly',
    'expense_journal.title': 'Manual Expense Journal',
    'expense_journal.subtitle': 'Manual logging · awareness',
    'expense_journal.duration': 'Daily',

    // ── Investment strategies ──
    'dca.title': 'Dollar Cost Averaging (DCA)',
    'dca.subtitle': 'Bogleheads · spread over time',
    'dca.duration': 'Ongoing (long term)',
    'three_fund.title': 'Three-Fund Portfolio',
    'three_fund.subtitle': 'Bogleheads · full diversification with 3 funds',
    'three_fund.duration': 'Long term',
    '60_40.title': '60/40 Classic Portfolio',
    '60_40.subtitle': 'Modern Portfolio Theory · balanced',
    '60_40.duration': 'Long term',
    'all_weather.title': 'All Weather (Ray Dalio)',
    'all_weather.subtitle': 'Bridgewater · for every market',
    'all_weather.duration': 'Long term',

    // ── Debt payoff ──
    'snowball.title': 'Snowball',
    'snowball.subtitle': 'Dave Ramsey · psychological wins',
    'snowball.duration': '6-36 months',
    'avalanche.title': 'Avalanche',
    'avalanche.subtitle': 'Mathematically optimal',
    'avalanche.duration': '12-48 months',
    'consolidation.title': 'Debt Consolidation',
    'consolidation.subtitle': 'A single low-interest loan',
    'consolidation.duration': '12-60 months',

    // ── FIRE / financial independence ──
    'fire_25x.title': 'FIRE 25× Rule',
    'fire_25x.subtitle': 'Trinity Study · 4% withdrawal',
    'fire_25x.duration': '15-25 years',
    'lean_fire.title': 'Lean FIRE',
    'lean_fire.subtitle': 'Minimalism · less required',
    'lean_fire.duration': '10-15 years',
    'coast_fire.title': 'Coast FIRE',
    'coast_fire.subtitle': '"Enough invested," then coast',
    'coast_fire.duration': '5-10 years of heavy investing',
    'barista_fire.title': 'Barista FIRE',
    'barista_fire.subtitle': 'Semi-retired · part-time work',
    'barista_fire.duration': '10-15 years',

    // ── Habits ──
    'atomic_habits.title': 'Atomic Habits — Core 4',
    'atomic_habits.subtitle': 'James Clear · 1% daily improvement',
    'atomic_habits.duration': '90 days',
    'miracle_morning.title': 'Miracle Morning (SAVERS)',
    'miracle_morning.subtitle': 'Hal Elrod · 60-minute morning routine',
    'miracle_morning.duration': '30-day challenge',
    '75_hard.title': '75 Hard Challenge',
    '75_hard.subtitle': 'Andy Frisella · mental toughness',
    '75_hard.duration': '75 days (no breaks)',
    'tiny_habits.title': 'Tiny Habits (BJ Fogg)',
    'tiny_habits.subtitle': 'Stanford behavior lab — tiny steps',
    'tiny_habits.duration': 'Ongoing',
    'deep_work.title': 'Deep Work Routine — Cal Newport',
    'deep_work.subtitle': 'Time blocks for cognitive output',
    'deep_work.duration': 'Workdays',
    'morning_routine_60.title': 'Morning Routine — 60-min minimal',
    'morning_routine_60.subtitle': 'Practical · sustainable',
    'morning_routine_60.duration': 'Ongoing',
    'evening_routine_45.title': 'Evening Routine — Sleep Prep',
    'evening_routine_45.subtitle': 'Matt Walker sleep hygiene',
    'evening_routine_45.duration': 'Ongoing',
    'digital_detox.title': 'Digital Detox — 7 Days',
    'digital_detox.subtitle': 'Break social-media addiction',
    'digital_detox.duration': '7-day challenge',
    'consistent_sleep_schedule.title': 'Consistent Sleep Schedule',
    'consistent_sleep_schedule.subtitle':
        'Same bed/wake time · the #1 rule of sleep',
    'consistent_sleep_schedule.duration': 'Ongoing',
    'morning_sunlight.title': 'Morning Sunlight',
    'morning_sunlight.subtitle':
        '10-30 min outside on waking · circadian reset',
    'morning_sunlight.duration': '10-30 min/morning',
    'luteal_hrv_rest.title': 'HRV-Guided Rest in the Luteal Phase',
    'luteal_hrv_rest.subtitle': 'Cycle-aware recovery · wearable',
    'luteal_hrv_rest.duration': 'Across the cycle',
    'alcohol_free_days.title': 'Alcohol-Free Days',
    'alcohol_free_days.subtitle': '2-3 clean days a week · cutting back',
    'alcohol_free_days.duration': 'Ongoing',
    'dry_january.title': 'Temporary Abstinence (Dry January)',
    'dry_january.subtitle': '28+ alcohol-free days · biological reset',
    'dry_january.duration': '28 days',
    'audit_self_check.title': 'AUDIT Self-Assessment',
    'audit_self_check.subtitle': 'Catch risky use early',
    'audit_self_check.duration': 'Every 3 months',
    'sleep_alcohol_link.title': 'Track the Sleep-Alcohol Link',
    'sleep_alcohol_link.subtitle': 'REM suppression · personal threshold',
    'sleep_alcohol_link.duration': 'Ongoing',
    'urge_surfing.title': 'Urge Surfing — Craving Awareness',
    'urge_surfing.subtitle': 'Watch the urge like a wave',
    'urge_surfing.duration': 'As needed',
    'sitting_breaks.title': 'Movement Break Every 30 Minutes',
    'sitting_breaks.subtitle': 'Every 30 min seated · walk 2-5 min',
    'sitting_breaks.duration': 'Throughout the workday',
    'sit_stand_desk.title': 'Height-Adjustable Desk',
    'sit_stand_desk.subtitle': 'Reduce sitting time · pain',
    'sit_stand_desk.duration': 'Ongoing',
    'ergonomic_setup.title': 'Ergonomic Workstation',
    'ergonomic_setup.subtitle': 'Monitor · elbow · wrist · chair',
    'ergonomic_setup.duration': 'Set up once + maintain',
    'period_heat_therapy.title': 'Local Heat for Period Pain',
    'period_heat_therapy.subtitle': 'Dysmenorrhea · as effective as ibuprofen',
    'period_heat_therapy.duration': 'Period days',
    'perimenopause_cbti.title': 'CBT-I for Perimenopausal Sleep',
    'perimenopause_cbti.subtitle': 'Sleep restriction + stimulus control',
    'perimenopause_cbti.duration': '6-8 weeks',

    // ── Breathing ──
    'box_breathing.title': 'Box Breathing (4-4-4-4)',
    'box_breathing.subtitle': 'Navy SEAL · anxiety control',
    'box_breathing.duration': '5-10 min',
    '4_7_8_breathing.title': '4-7-8 Breathing (Dr. Weil)',
    '4_7_8_breathing.subtitle': 'Sleep starter · 60 seconds',
    '4_7_8_breathing.duration': '60 seconds',
    'wim_hof.title': 'Wim Hof Method',
    'wim_hof.subtitle': 'Hyperventilation + breath holds',
    'wim_hof.duration': '10-15 min',
    'physiological_sigh.title': 'Physiological Sigh',
    'physiological_sigh.subtitle': 'Huberman · lower stress in 30 seconds',
    'physiological_sigh.duration': '30 seconds',
    'coherent_breathing.title': 'Coherent Breathing (5.5/5.5)',
    'coherent_breathing.subtitle': 'Raise HRV · meditation prep',
    'coherent_breathing.duration': '5-20 min',

    // ── Meditation ──
    'mindfulness_10day.title': '10-Day Mindfulness',
    'mindfulness_10day.subtitle': 'Headspace-style starter',
    'mindfulness_10day.duration': '10 days × 10 min',
    'vipassana.title': 'Vipassana — Traditional',
    'vipassana.subtitle': 'S.N. Goenka · 45 min × twice daily',
    'vipassana.duration': 'Ongoing (45 min × 2)',
    'loving_kindness.title': 'Loving-Kindness (Metta)',
    'loving_kindness.subtitle': 'Empathy + self-compassion',
    'loving_kindness.duration': '15-20 min',
    'body_scan.title': 'Body Scan',
    'body_scan.subtitle': 'Yoga Nidra · deep relaxation',
    'body_scan.duration': '20-45 min',
    'morning_meditation_10.title': 'Morning Meditation — 10 min',
    'morning_meditation_10.subtitle': 'To set up the day',
    'morning_meditation_10.duration': '10 min',

    // ── Gratitude / journaling ──
    'gratitude_3.title': '3 Gratitudes Practice',
    'gratitude_3.subtitle': 'Classic · 5 minutes · evidence-based',
    'gratitude_3.duration': '5 min/night',
    'morning_pages.title': 'Morning Pages — Julia Cameron',
    'morning_pages.subtitle': 'Stream of consciousness · 3 handwritten pages',
    'morning_pages.duration': '20-30 min',
    'stoic_evening.title': 'Stoic Evening Reflection',
    'stoic_evening.subtitle': 'Marcus Aurelius · 3 questions',
    'stoic_evening.duration': '10 min/evening',

    // ── Vehicle maintenance ──
    'service_generic.title': 'Standard Service Schedule',
    'service_generic.subtitle': '10K · 20K · 40K · 60K km',
    'service_generic.duration': 'Annual schedule',
    'service_gasoline.title': 'Gasoline Vehicle',
    'service_gasoline.subtitle': 'Detailed gasoline-engine maintenance',
    'service_gasoline.duration': 'Annual schedule',
    'service_diesel.title': 'Diesel Vehicle',
    'service_diesel.subtitle': 'Watch DPF, EGR, common rail',
    'service_diesel.duration': 'Annual schedule',
    'service_ev.title': 'Hybrid / Electric',
    'service_ev.subtitle': 'Battery-focused maintenance',
    'service_ev.duration': 'Annual schedule',
    'winter_prep.title': 'Winter Prep (Oct-Nov)',
    'winter_prep.subtitle': 'Checks before it freezes',
    'winter_prep.duration': 'Seasonal',
    'summer_prep.title': 'Summer Prep (Mar-Apr)',
    'summer_prep.subtitle': 'Before holiday road trips',
    'summer_prep.duration': 'Seasonal',

    // ── Goal frameworks ──
    'smart_goal.title': 'SMART Goal',
    'smart_goal.subtitle': 'Classic · 5 criteria',
    'smart_goal.duration': 'Per goal',
    'okr.title': 'OKR (Objectives & Key Results)',
    'okr.subtitle': 'Google · John Doerr · 3-month cycle',
    'okr.duration': '3 months',
    'bhag.title': 'BHAG — Big Hairy Audacious Goal',
    'bhag.subtitle': 'Jim Collins · 10-year vision',
    'bhag.duration': '10-30 years',
    'whole_life.title': 'Whole Life Goals — 8 Areas',
    'whole_life.subtitle': 'A balanced-life framework',
    'whole_life.duration': 'Yearly',

    // ── Nutrition ──
    'cutting_diet.title': 'Cut — Fat Loss Plan',
    'cutting_diet.subtitle': '-500 kcal/day deficit · 2g/kg protein',
    'cutting_diet.duration': '8-16 weeks',
    'bulking_diet.title': 'Lean Bulk — Muscle Building',
    'bulking_diet.subtitle': '+250 kcal/day surplus · 1.8g/kg protein',
    'bulking_diet.duration': '12-20 weeks',
    'maintain_diet.title': 'Maintenance — Hold Your Shape',
    'maintain_diet.subtitle': 'TDEE balanced · performance + health',
    'maintain_diet.duration': 'Ongoing',
    'mediterranean.title': 'Mediterranean Diet',
    'mediterranean.subtitle': 'Clinically backed · heart + longevity',
    'mediterranean.duration': 'Lifestyle',
    'keto.title': 'Ketogenic Diet',
    'keto.subtitle': '<50g carbs · ketosis · fast loss',
    'keto.duration': '8-24 weeks',
    'intermittent_fasting.title': 'Intermittent Fasting (16/8)',
    'intermittent_fasting.subtitle': '16h fast · 8h eating window',
    'intermittent_fasting.duration': 'Lifestyle',
    'plant_based.title': 'Plant-Based',
    'plant_based.subtitle': 'Vegan/vegetarian · ethics + health',
    'plant_based.duration': 'Lifestyle',
    'carnivore.title': 'Carnivore Diet',
    'carnivore.subtitle': 'Animal foods only · elimination protocol',
    'carnivore.duration': '30-90 days (protocol)',
    'carb_cycling.title': 'Carb Cycling',
    'carb_cycling.subtitle': 'High on training days, low on off days',
    'carb_cycling.duration': '8-16 weeks',
    'plant_variety_30.title': '30 Different Plants a Week',
    'plant_variety_30.subtitle': 'Microbiome diversity',
    'plant_variety_30.duration': 'Weekly',
    'fermented_foods.title': 'Variety of Fermented Foods',
    'fermented_foods.subtitle': 'Yogurt/kefir/kimchi · live cultures',
    'fermented_foods.duration': 'Daily',
    'period_omega3.title': 'Omega-3 for Dysmenorrhea',
    'period_omega3.subtitle': 'Anti-inflammatory · 2-3 months',
    'period_omega3.duration': '2-3 months (ongoing)',

    // ── Pomodoro variants ──
    'classic_pomodoro.title': 'Classic Pomodoro (25/5)',
    'classic_pomodoro.subtitle': 'Francesco Cirillo · the 1992 original',
    'classic_pomodoro.duration': '2-4 hours of work',
    '52_17.title': 'The 52/17 Method',
    '52_17.subtitle': 'DeskTime research · peak efficiency',
    '52_17.duration': '2-4 hours',
    '90min_ultradian.title': '90-min Ultradian Rhythm',
    '90min_ultradian.subtitle': "The brain's natural cycle · Tony Schwartz",
    '90min_ultradian.duration': '4-8 hours',
    'flowmodoro.title': 'Flowmodoro — Flow-Protected',
    'flowmodoro.subtitle': 'Mihaly Csikszentmihalyi · flexible',
    'flowmodoro.duration': 'Flexible (depends on flow length)',
    'animedoro.title': 'Animedoro — Reward-Based',
    'animedoro.subtitle': 'A motivation protocol for students',
    'animedoro.duration': '3-5 hours',

    // ── Study techniques ──
    'spaced_repetition.title': 'Spaced Repetition',
    'spaced_repetition.subtitle': 'Anki/SuperMemo algorithm',
    'spaced_repetition.duration': 'Ongoing practice',
    'active_recall.title': 'Active Recall — Brain Dump',
    'active_recall.subtitle': 'Active retrieval instead of passive reading',
    'active_recall.duration': 'Every study session',
    'feynman.title': 'Feynman Technique',
    'feynman.subtitle': 'Nobel laureate · teach to learn',
    'feynman.duration': '30-60 min/topic',
    'interleaving.title': 'Interleaving — Mixed Practice',
    'interleaving.subtitle': 'Mix it up instead of block study',
    'interleaving.duration': 'Multi-subject days',
    'exam_prep_30.title': 'Exam Prep — 30 Days',
    'exam_prep_30.subtitle': 'A systematic strategy',
    'exam_prep_30.duration': '30 days',

    // ── Supplement stacks ──
    'foundational.title': 'Foundational Stack — For Most People',
    'foundational.subtitle': 'D3 · Magnesium · Omega-3 — a starting point',
    'foundational.duration': 'Ongoing',
    'morning_stack.title': 'Morning Stack — Energy + Focus',
    'morning_stack.subtitle': '1 hour after waking',
    'morning_stack.duration': 'Ongoing',
    'evening_stack.title': 'Evening Stack — Sleep + Recovery',
    'evening_stack.subtitle': '30-60 min before bed',
    'evening_stack.duration': 'Ongoing',
    'pre_workout.title': 'Pre-Workout — Performance',
    'pre_workout.subtitle': '30-45 min before',
    'pre_workout.duration': 'Training days',
    'longevity.title': 'Longevity Stack',
    'longevity.subtitle': 'Bryan Johnson + Huberman + Sinclair',
    'longevity.duration': 'Ongoing',
    'sleep.title': 'Sleep Optimization Stack',
    'sleep.subtitle': 'Boost deep sleep + REM',
    'sleep.duration': 'As needed',
    'immunity.title': 'Immunity Stack',
    'immunity.subtitle': 'Cold + viral protection',
    'immunity.duration': 'Seasonal',
    'vegan.title': 'Essential Vegan/Vegetarian Stack',
    'vegan.subtitle': 'Deficiency prevention — critical',
    'vegan.duration': 'Ongoing',
    'pms_calcium.title': 'Calcium for PMS',
    'pms_calcium.subtitle': 'Luteal phase · symptom reduction',
    'pms_calcium.duration': 'At least 3 cycles',
    'menstrual_iron.title': 'Menstrual Iron Tracking',
    'menstrual_iron.subtitle': 'Watch ferritin · energy & performance',
    'menstrual_iron.duration': 'Annual check',
    'prebiotic_fiber.title': 'Prebiotic Fiber (Inulin/FOS/GOS)',
    'prebiotic_fiber.subtitle': 'Feed the beneficial bacteria',
    'prebiotic_fiber.duration': 'Ongoing',
    'probiotic_gut_brain.title': 'Probiotic — Gut-Brain Axis',
    'probiotic_gut_brain.subtitle': 'Mood · not a substitute for treatment',
    'probiotic_gut_brain.duration': '4-8 weeks',
    'period_ginger.title': 'Ginger for Dysmenorrhea',
    'period_ginger.subtitle': 'First 3-4 days · 750-2000 mg',
    'period_ginger.duration': 'First 3-4 days of the period',
    'period_zinc.title': 'Zinc for Dysmenorrhea',
    'period_zinc.subtitle': 'Secondary option · ≥8 weeks',
    'period_zinc.duration': '≥8 weeks',
    'vitamin_d3.title': 'Vitamin D (D3) — Targeted',
    'vitamin_d3.subtitle': 'Test first, correct if deficient',
    'vitamin_d3.duration': 'If deficient, with follow-up',
    'magnesium.title': 'Magnesium Supplement',
    'magnesium.subtitle': 'Constipation/sleep · mixed-moderate evidence',
    'magnesium.duration': 'Per indication',
    'omega3.title': 'Omega-3 (EPA+DHA)',
    'omega3.subtitle': 'Strong for triglycerides · mixed overall CV',
    'omega3.duration': 'Ongoing',

    // ── Workout programs ──
    'stronglifts_5x5.title': 'StrongLifts 5×5',
    'stronglifts_5x5.subtitle': 'Beginner strength program — 3 days/week',
    'stronglifts_5x5.duration': '12 weeks',
    'ppl_3day.title': 'Push / Pull / Legs (3 Days)',
    'ppl_3day.subtitle': 'Intermediate — muscle-group split',
    'ppl_3day.duration': '8-12 weeks',
    'ppl_6day.title': 'PPL 6 Days — Hypertrophy',
    'ppl_6day.subtitle': 'Advanced — maximum muscle growth',
    'ppl_6day.duration': '12-16 weeks',
    'upper_lower.title': 'Upper / Lower (4 Days)',
    'upper_lower.subtitle': 'Strength + hypertrophy balanced',
    'upper_lower.duration': '12 weeks',
    'full_body_3x.title': 'Full Body (3 Days)',
    'full_body_3x.subtitle': 'Optimal for the time-constrained',
    'full_body_3x.duration': '8-12 weeks',
    'bodyweight_beginner.title': 'Bodyweight Beginner',
    'bodyweight_beginner.subtitle': 'No gym — start at home',
    'bodyweight_beginner.duration': '6 weeks',
    'couch_to_5k.title': 'Couch → 5K Run (C25K)',
    'couch_to_5k.subtitle': 'NHS · sedentary to runner',
    'couch_to_5k.duration': '9 weeks',
    'interval_runner.title': 'Interval Training (HIIT)',
    'interval_runner.subtitle': 'Speed + VO2max — 4 weeks',
    'interval_runner.duration': '4-8 weeks',
    'zone2_cardio.title': 'Sustainable Aerobic (Zone 2)',
    'zone2_cardio.subtitle': 'Conversational pace · endurance base',
    'zone2_cardio.duration': '180-240 min/week',
    'mict_cardio.title': 'Moderate-Intensity Continuous Cardio (MICT)',
    'mict_cardio.subtitle': 'HIIT alternative · heart-friendly',
    'mict_cardio.duration': '3-5 × 30-60 min/week',
    'daily_steps.title': 'Daily Step Goal',
    'daily_steps.subtitle': '7,000-10,000 steps · mortality reduction',
    'daily_steps.duration': 'Every day',
    'perimenopause_resistance.title': 'Resistance Training in Perimenopause',
    'perimenopause_resistance.subtitle': 'Muscle + bone protection · 2-3×/week',
    'perimenopause_resistance.duration': '2-3 × ≥48 weeks',
    'cycle_phase_strength.title': 'Cycle-Phase Strength (Exploratory)',
    'cycle_phase_strength.subtitle': 'Debated · optional, a helper tool',
    'cycle_phase_strength.duration': 'Across the cycle (experimental)',
    'pms_aerobic.title': 'Aerobic Exercise for PMS',
    'pms_aerobic.subtitle': '3-5 days a week · 30 min',
    'pms_aerobic.duration': 'Ongoing (3-5×/week)',
  };

  // ── English content layer ────────────────────────────────────────────
  // Long-form catalogue strings (description, rationale, per-item name/detail/
  // note, citation findings, evidence caveat/safety) in natural English.
  // Citation `source` (author/year/journal) is intentionally kept verbatim and
  // is NOT keyed here. Missing translated fields fall back to this layer.
  // Populated domain-by-domain; each domain is analyze-verified.
  static const Map<String, String> _enContent = {
    ..._enContentHabit,
    ..._enContentFinance,
    ..._enContentSupplement,
    ..._enContentWorkout,
    ..._enContentNutrition,
    ..._enContentMindfulness,
    ..._enContentMisc,
    ..._enContentStudy,
  };
}
