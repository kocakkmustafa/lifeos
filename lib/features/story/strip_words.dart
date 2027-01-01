/// The one place that gives the confirm strip its words, for every story
/// kind: the word of a kind, a field, an option, a unit, a problem and a
/// saved record the item meets, plus the title and the honest notes a kind's
/// card carries. The strip never shows an internal id, an option key or a
/// translation key: what has no word here reads as a neutral word, and the
/// guard test (`test/features/story/strip_words_guard_test.dart`) turns red
/// for every kind, field, option, unit or problem of the live list without
/// its own words.
library;

import 'package:intl/intl.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/domain/sources/source_types.dart' show SourceRecordRef;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart'
    show formatMoney, showValue;
import 'package:lifeos/features/story/kinds/kind_problem_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Units written as their international symbol in every language (the
/// number is formatted for the language). Any other unit of a kind has its
/// own words below; a unit the person typed (a tracker's own unit) is their
/// own word and stays as written.
const stripSymbolUnits = {'ml', 'kg', 'cm', 'kcal', 'g', 'km', 'mmHg'};

/// Kinds whose writer makes no second record beside a saved one: the strip
/// offers keep or replace, never "keep both" (a second write is refused).
const _oneRecordKinds = {
  budgetKind,
  financeGoalKind,
  subscriptionKind,
  portfolioKind,
  assetKindId,
};

class StripWords {
  StripWords(this.l, this.locale);

  final AppLocalizations l;

  /// Language tag for numbers and days.
  final String locale;

  // ── Kind ────────────────────────────────────────────────────────────────

  /// The word of [kindId]; null when the strip has none (the card then says
  /// [AppLocalizations.stripKindOther], never the id).
  String? kind(String kindId) => switch (kindId) {
    ExpenseKind.kindId => l.stripKindExpense,
    MeasureKind.kindId => l.stripKindMeasure,
    assetKindId => l.stripKindAsset,
    TrackerKind.kindId => l.stripKindTracker,
    CategoryKind.kindId => l.stripKindCategory,
    PlanKind.kindId => l.stripKindPlan,
    financeRuleKind => l.stripKindFinanceRule,
    budgetKind => l.stripKindBudget,
    financeGoalKind => l.stripKindFinanceGoal,
    subscriptionKind => l.stripKindSubscription,
    portfolioKind => l.stripKindPortfolio,
    StudyKind.kindId => l.stripKindStudy,
    WorkoutKind.kindId => l.stripKindWorkout,
    MealKind.kindId => l.stripKindMeal,
    BodyKind.kindId => l.stripKindBody,
    VitalsKind.kindId => l.stripKindVitals,
    TaskKind.kindId => l.stripKindTask,
    RoutineKind.kindId => l.stripKindRoutine,
    LifePlanKind.kindId => l.stripKindLifePlan,
    LifePlanProgressKind.kindId => l.stripKindLifePlanProgress,
    HabitCheckKind.kindId => l.stripKindHabitCheck,
    JournalEntryKind.kindId => l.stripKindJournal,
    PersonKind.kindId => l.stripKindPerson,
    _ => null,
  };

  // ── Field ───────────────────────────────────────────────────────────────

  /// The word of field [key] of [kindId]; null when the strip has none.
  String? field(String kindId, String key) =>
      switch ((kindId, key)) {
        (assetKindId, 'kind') => l.stripFieldThingKind,
        (assetKindId, 'day') => l.stripFieldBoughtOn,
        (StudyKind.kindId, 'course') => l.stripFieldCourse,
        (financeRuleKind, 'pattern') => l.stripFieldPattern,
        (subscriptionKind, 'next') => l.stripFieldNextCharge,
        (portfolioKind, 'amount') => l.stripFieldAmountTold,
        (LifePlanProgressKind.kindId, 'plan') => l.stripFieldPlan,
        (RoutineKind.kindId, 'frequency') => l.stripFieldCadence,
        (PersonKind.kindId, 'name') => l.stripFieldPersonName,
        (PersonKind.kindId, 'card') => l.stripFieldPersonCard,
        _ => null,
      } ??
      switch (key) {
        'amount' => l.stripFieldAmount,
        'day' => l.stripFieldDay,
        'time' => l.stripFieldTime,
        'value' => l.stripFieldValue,
        'note' => l.stripFieldNote,
        'currency' => l.stripCurrency,
        'entity' => l.stripFieldEntity,
        'name' => l.stripFieldName,
        'title' => l.stripFieldTitle,
        'category' => l.stripFieldCategory,
        'period' => l.stripFieldPeriod,
        'type' || 'kind' => l.stripFieldType,
        'quantity' => l.stripFieldQuantity,
        'role' => l.stripFieldRole,
        'thing' => l.stripFieldThing,
        'warranty' => l.stripFieldWarranty,
        'reminder' => l.stripFieldReminder,
        'due' => l.stripFieldDue,
        'km' => l.stripFieldKm,
        'cadence' => l.stripFieldCadence,
        'target' => l.stripFieldTarget,
        'unit' => l.stripFieldUnit,
        'minutes' => l.stripFieldMinutes,
        'foods' => l.stripFieldFoods,
        'kcal' => l.stripFieldCalories,
        'grams' => l.stripFieldGrams,
        'meal' => l.stripFieldMeal,
        'metric' => l.stripFieldMetric,
        'lower' => l.stripFieldLower,
        'upper' => l.stripFieldUpper,
        'activity' => l.stripFieldActivity,
        'state' => l.stripFieldState,
        'closes' => l.stripFieldCloses,
        'routine' => l.stripFieldRoutine,
        'days' => l.stripFieldDays,
        'horizon' => l.stripFieldHorizon,
        'plan' => l.stripFieldPlan,
        'percent' => l.stripFieldPercent,
        'text' => l.stripFieldText,
        'preview' => l.stripFieldPreview,
        'pattern' => l.stripFieldPattern,
        'next' => l.stripFieldNextCharge,
        'course' => l.stripFieldCourse,
        _ => null,
      };

  /// [field] or the neutral word: never the key.
  String fieldOrOther(String kindId, String key) =>
      field(kindId, key) ?? l.stripFieldOther;

  // ── Option ──────────────────────────────────────────────────────────────

  /// The words of [option] of field [key] of [kindId] with [spec]; null when
  /// the strip has none. The person's own names (a thing, an entity of a
  /// name clash) come first.
  String? option(String kindId, String key, FieldSpec? spec, String option) {
    if (spec is EntitySpec) {
      final v = spec.valueOf(option);
      if (v is EntityRef) return entityName(v, spec.candidates);
      // L2-083: the person kind's "none of them" is a new person.
      if (v is NoEntity) return _none(kindId);
    }
    if (spec is ChoiceSpec) {
      final own = spec.names[option];
      if (own != null && own.trim().isNotEmpty) return own;
    }
    return _optionKey(option) ??
        switch ((kindId, key, option)) {
          (PlanKind.kindId, _, 'daily') ||
          (subscriptionKind, _, 'daily') ||
          (budgetKind, _, 'day') => l.categoriesCadenceDaily,
          (PlanKind.kindId, _, 'weekly') ||
          (subscriptionKind, _, 'weekly') ||
          (budgetKind, _, 'week') => l.categoriesCadenceWeekly,
          (PlanKind.kindId, _, 'monthly') ||
          (subscriptionKind, _, 'monthly') ||
          (budgetKind, _, 'month') => l.categoriesCadenceMonthly,
          (PlanKind.kindId, _, 'yearly') ||
          (subscriptionKind, _, 'yearly') ||
          (budgetKind, _, 'year') => l.categoriesCadenceYearly,
          (subscriptionKind, _, 'biweekly') => l.onboardingFinancePayBiweekly,
          (subscriptionKind, _, 'quarterly') => l.stripPeriodQuarterly,
          (portfolioKind, 'type', 'stock') => l.stripPortfolioTypeStock,
          (portfolioKind, 'type', 'crypto') => l.stripPortfolioTypeCrypto,
          (portfolioKind, 'type', 'gold') => l.stripPortfolioTypeGold,
          (portfolioKind, 'role', 'unit') => l.stripPortfolioRoleUnit,
          (portfolioKind, 'role', 'total') => l.stripPortfolioRoleTotal,
          (portfolioKind, 'role', 'value') => l.stripPortfolioRoleValue,
          (assetKindId, 'kind', 'vehicle') => l.assetsKindVehicle,
          (assetKindId, 'kind', 'appliance') => l.assetsKindAppliance,
          (assetKindId, 'kind', 'electronics') => l.assetsKindElectronics,
          (assetKindId, 'reminder', 'oil_change') =>
            l.assetsReminderKindOilChange,
          (assetKindId, 'reminder', 'inspection') =>
            l.assetsReminderKindInspection,
          (assetKindId, 'reminder', 'tire_seasonal') =>
            l.assetsReminderKindTireSeasonal,
          (assetKindId, 'reminder', 'battery_12v') =>
            l.assetsReminderKindBattery12v,
          (assetKindId, 'reminder', 'brake_fluid') =>
            l.assetsReminderKindBrakeFluid,
          (assetKindId, 'reminder', 'service') => l.assetsReminderKindService,
          (
            LifePlanKind.kindId || LifePlanProgressKind.kindId,
            'type',
            'project',
          ) =>
            l.yasamStringsProjectScreenTitle,
          (
            LifePlanKind.kindId || LifePlanProgressKind.kindId,
            'type',
            'vision',
          ) =>
            l.lifePillVision,
          (
            LifePlanKind.kindId || LifePlanProgressKind.kindId,
            'type',
            'education',
          ) =>
            l.education,
          (
            LifePlanKind.kindId || LifePlanProgressKind.kindId,
            'horizon',
            final h,
          ) =>
            _years(h),
          _ => null,
        };
  }

  /// The word of "none" of an entity field: "a new person" for a person.
  String _none(String kindId) =>
      kindId == PersonKind.kindId ? l.stripPersonNew : l.stripEntityNone;

  /// The person's own name of [e]; when another of [among] has the same
  /// name, the word of its kind follows, so the two read apart.
  String entityName(EntityRef e, List<EntityRef> among) {
    final same = among.where(
      (o) =>
          o != e &&
          o.label.trim().toLowerCase() == e.label.trim().toLowerCase(),
    );
    if (same.isEmpty) return e.label;
    final kind = switch (e.kind) {
      EntityKind.person => l.stripEntityKindPerson,
      EntityKind.account => l.stripEntityKindAccount,
      EntityKind.place => l.stripEntityKindPlace,
      EntityKind.thing => l.stripEntityKindThing,
    };
    // Same name and same kind: told apart by their place in the list.
    final twins = [
      for (final o in among)
        if (o.kind == e.kind &&
            o.label.trim().toLowerCase() == e.label.trim().toLowerCase())
          o,
    ];
    if (twins.length > 1 && twins.contains(e)) {
      final n = NumberFormat.decimalPattern(
        locale,
      ).format(twins.indexOf(e) + 1);
      return '${e.label} · $kind $n';
    }
    return '${e.label} · $kind';
  }

  String? _years(String horizon) {
    final m = RegExp(r'^(\d{1,2})Y$').firstMatch(horizon);
    return m == null ? null : l.stripHorizonYears(int.parse(m.group(1)!));
  }

  /// Options that are translation keys of the kinds themselves.
  String? _optionKey(String option) => switch (option) {
    'storyWorkoutCardio' => l.storyWorkoutCardio,
    'storyWorkoutStretch' => l.storyWorkoutStretch,
    'storyWorkoutStrength' => l.storyWorkoutStrength,
    'storyWorkoutOther' => l.storyWorkoutOther,
    'storyMealBreakfast' => l.storyMealBreakfast,
    'storyMealLunch' => l.storyMealLunch,
    'storyMealDinner' => l.storyMealDinner,
    'storyMealSnack' => l.storyMealSnack,
    'storyBodyWeight' => l.storyBodyWeight,
    'storyBodyFat' => l.storyBodyFat,
    'storyBodyWaist' => l.storyBodyWaist,
    'storyBodyHips' => l.storyBodyHips,
    'storyBodyChest' => l.storyBodyChest,
    'storyBodyNeck' => l.storyBodyNeck,
    'storyVitalsPulse' => l.storyVitalsPulse,
    'storyVitalsRestingPulse' => l.storyVitalsRestingPulse,
    'storyVitalsPressure' => l.storyVitalsPressure,
    'storyStudyTypeCourse' => l.storyStudyTypeCourse,
    'storyStudyTypeBook' => l.storyStudyTypeBook,
    'storyTaskStateOpen' => l.storyTaskStateOpen,
    'storyTaskStateDone' => l.storyTaskStateDone,
    'storyRoutineStateDone' => l.storyRoutineStateDone,
    'storyRoutineStateSkipped' => l.storyRoutineStateSkipped,
    'storyRoutineFreqDaily' => l.storyRoutineFreqDaily,
    'storyRoutineFreqWeekdays' => l.storyRoutineFreqWeekdays,
    'storyRoutineFreqDays' => l.storyRoutineFreqDays,
    _ => null,
  };

  // ── Unit and value ──────────────────────────────────────────────────────

  /// [q] with its number formatted for the language and its unit in words.
  String quantity(Quantity q) {
    final n = NumberFormat.decimalPattern(locale).format(q.value);
    return _unitWords(q, n) ?? (q.unit.isEmpty ? n : '$n ${q.unit}');
  }

  /// True when [unit] has its own words here; a symbol of
  /// [stripSymbolUnits] and a unit the person typed stay as written.
  bool hasUnitWords(String unit) => _unitWords(Quantity(2, unit), '2') != null;

  String? _unitWords(Quantity q, String n) => switch (q.unit) {
    'min' => l.stripUnitMinutes(n),
    'h' => l.stripUnitHours(n),
    'steps' => l.stripUnitSteps(q.value),
    'count' => l.stripUnitCups(q.value),
    'score' => l.stripUnitMood(n),
    'bpm' => l.stripUnitBpm(n),
    'percent' || '%' => l.stripUnitPercent(n),
    'unit' => l.stripUnitShares(q.value),
    'gram' => '$n g',
    _ => null,
  };

  /// The shown value of [f] of [kindId]; null = not said (asked).
  String? value(String kindId, SourcedField f) {
    final v = f.value;
    if (v == null) return null;
    final spec = f.spec;
    switch (v) {
      case EntityRef e:
        return spec is EntitySpec ? entityName(e, spec.candidates) : e.label;
      case NoEntity _:
        return _none(kindId);
      case Money m:
        return formatMoney(m, locale);
      case Quantity q:
        return quantity(q);
      case String s when spec is ChoiceSpec:
        return option(kindId, f.key, spec, s) ?? l.stripValueUnreadable;
      case String s when s.trim().isEmpty:
        return null;
    }
    return showValue(f, locale);
  }

  // ── Problem ─────────────────────────────────────────────────────────────

  /// The sentence of problem [p] of [kindId]; [proposal] and
  /// [profileCurrency] give the words some sentences name. Always words.
  String problem(
    String kindId,
    FieldProblem p, {
    Proposal? proposal,
    String? profileCurrency,
  }) {
    final own = kindProblemText(l, kindId, p);
    if (own != null) return own;
    final f = fieldOrOther(kindId, p.key);
    return switch ((kindId, p.key, p.code)) {
          (_, 'amount', 'currency') when kindId == portfolioKind =>
            profileCurrency == null
                ? l.stripCurrencyUnclear
                : l.storyPortfolioOtherCurrency(profileCurrency),
          (_, 'amount', 'currency') => l.stripCurrencyUnclear,
          (_, 'entity', 'choose') => l.stripEntityChoose,
          (assetKindId, 'thing', 'asked') => l.storyAssetChooseThing,
          (assetKindId, 'thing', 'none') => l.storyAssetNoThing,
          (financeRuleKind, 'pattern', 'too_general') =>
            l.storyFinanceRuleTooGeneral,
          (financeRuleKind, 'pattern', 'conflict') =>
            l.storyFinanceRuleConflict,
          (financeRuleKind, 'pattern', 'exists') => l.storyFinanceRuleExists,
          (financeRuleKind, 'preview', 'missing') =>
            l.storyFinanceRuleNoPreview,
          (financeRuleKind, 'preview', 'no_source') =>
            l.storyFinanceRuleNoMovements,
          (budgetKind, 'period', 'unsupported') => l.storyBudgetMonthOnly,
          (_, _, 'moodRange') => l.stripProblemMoodRange,
          (_, 'lower', 'order') => l.stripProblemPressureOrder,
          _ => null,
        } ??
        switch (p.code) {
          'asked' => l.stripProblemAsked(f),
          'notADay' => l.stripProblemNotADay(f),
          'future' => l.stripProblemFuture(f),
          'past' => l.stripProblemPast(f),
          'tooLong' => l.stripProblemTooLong(f),
          'notPositive' => l.stripProblemNotPositive(f),
          'range' => l.stripProblemRange(f),
          'unit' => l.stripProblemUnit(f),
          'choice' || 'unknown' || 'choose' => l.stripProblemChoose(f),
          'no_source' || 'source' => l.stripProblemNoSource(f),
          'notATime' => l.storyRoutineTimeNotATime,
          _ => l.stripCheckField(f),
        };
  }

  // ── Title and notes of a card ───────────────────────────────────────────

  /// The one line under the kind's word that says what is saved, from the
  /// shown fields; null while the words for it are not all there.
  String? title(Proposal p) {
    String? s(String k) => switch (p.field(k)?.value) {
      final String v when v.trim().isNotEmpty => v.trim(),
      _ => null,
    };
    String? money(String k) => switch (p.field(k)?.value) {
      final Money m => formatMoney(m, locale),
      _ => null,
    };
    switch (p.kindId) {
      case financeRuleKind:
        final (pat, cat) = (s('pattern'), s('category'));
        return pat == null || cat == null
            ? null
            : l.storyFinanceRuleTitle(pat, cat);
      case budgetKind:
        final (cat, amount) = (s('category'), money('amount'));
        return cat == null || amount == null || s('period') != budgetMonth
            ? null
            : l.storyBudgetTitle(cat, amount);
      case financeGoalKind:
        final (name, amount) = (s('name'), money('amount'));
        return name == null || amount == null
            ? null
            : l.storyFinanceGoalTitle(name, amount);
      case subscriptionKind:
        final (name, amount, period) = (
          s('name'),
          money('amount'),
          s('period'),
        );
        final word = period == null
            ? null
            : option(subscriptionKind, 'period', null, period);
        return name == null || amount == null || word == null
            ? null
            : l.storySubscriptionTitle(name, amount, word);
      case portfolioKind:
        final name = s('name');
        final q = p.field('quantity')?.value;
        return name == null || q is! Quantity
            ? null
            : l.storyPortfolioTitle(name, quantity(q));
      case assetKindId when p is AssetProposal:
        return _assetTitle(p);
      case MeasureKind.kindId when p is MeasureProposal:
        return switch (p.type) {
          MeasureType.water => l.captureTypeWater,
          MeasureType.sleep => l.captureTypeSleep,
          MeasureType.caffeine => l.captureTypeCaffeine,
          MeasureType.steps => l.captureTypeSteps,
          MeasureType.mood => l.captureTypeMood,
          MeasureType.workout => l.captureTypeWorkout,
        };
    }
    return null;
  }

  /// The person's own name of the thing [p] goes to; null when not chosen.
  String? thingName(AssetProposal p) {
    final f = p.field('thing');
    final id = p.thingId;
    if (f == null || id == null) return null;
    final spec = f.spec;
    return spec is ChoiceSpec
        ? (spec.names[id] ?? spec.names[assetOptionOf(id)])
        : null;
  }

  String? _assetTitle(AssetProposal p) {
    String? day(String? key) {
      if (key == null) return null;
      return showValue(
        SourcedField(key: 'day', spec: const DaySpec(), value: key),
        locale,
      );
    }

    switch (p.act) {
      case AssetAct.thing:
        final n = p.name;
        return n == null || n.trim().isEmpty ? null : l.storyAssetThingTitle(n);
      case AssetAct.warranty:
        final (n, d) = (thingName(p), day(p.warrantyUntil));
        return n == null || d == null ? null : l.storyAssetWarrantyTitle(n, d);
      case AssetAct.reminder:
        final n = thingName(p);
        final km = p.dueKm;
        final due =
            day(p.dueDay) ?? (km == null ? null : quantity(Quantity(km, 'km')));
        final what = p.reminderKind == null
            ? null
            : option(assetKindId, 'reminder', null, p.reminderKind!);
        if (n == null || due == null) return null;
        final title = l.storyAssetReminderTitle(n, due);
        return what == null ? title : '$title · $what';
    }
  }

  /// The honest notes of a card: what a save does and does not do, and the
  /// numbers of a rule's preview of exactly the shown words.
  List<String> notes(Proposal p) => switch (p) {
    FinanceRuleProposal r => [
      if (r.previewCurrent) ...[
        l.storyFinanceRulePreview(r.preview!.matching, r.preview!.alreadyThere),
        if (r.preview!.reviewIds.isNotEmpty)
          l.storyFinanceRuleReview(r.preview!.reviewIds.length),
      ],
      l.storyFinanceRuleNewOnly,
    ],
    _ when p.kindId == budgetKind => [l.storyBudgetLimitOnly],
    _ when p.kindId == financeGoalKind => [l.storyFinanceGoalApart],
    _ when p.kindId == subscriptionKind => [
      l.storySubscriptionRenewal,
      if (p.field('next') case final f? when f.value == null)
        l.storySubscriptionNoDay,
    ],
    _ when p.kindId == portfolioKind && p.field('amount')?.value is Money => [
      l.storyPortfolioToldValue,
    ],
    _ => const [],
  };

  // ── A saved record the item meets ───────────────────────────────────────

  /// The line over the keep / replace choice. A kind whose summary is not the
  /// person's own words or numbers says it in its own sentence.
  String existing(Proposal p, ExistingRecord e) {
    String name(String key) => switch (p.field(key)?.value) {
      final String v when v.trim().isNotEmpty => v.trim(),
      _ => '',
    };
    final kept = _keptCurrency(p, e);
    return switch (p.kindId) {
      financeGoalKind when kept != null => l.storyFinanceGoalCurrencyKept(kept),
      subscriptionKind when kept != null => l.storySubscriptionCurrencyKept(
        kept,
      ),
      budgetKind => l.storyBudgetExists(name('category')),
      financeGoalKind => l.storyFinanceGoalExists(name('name')),
      subscriptionKind => l.storySubscriptionExists(name('name')),
      portfolioKind => l.storyPortfolioExists(name('name')),
      assetKindId when p is AssetProposal && p.act == AssetAct.reminder =>
        l.storyAssetOneReminder(thingName(p) ?? ''),
      assetKindId when p is AssetProposal => l.storyAssetThingExists(
        p.name ?? '',
      ),
      // The stored summary of a movement or a measure is no sentence: the
      // amount or the measure in the app's words (the day is the card's).
      ExpenseKind.kindId when p is ExpenseProposal && p.money != null =>
        l.stripAlreadySaved(formatMoney(p.money!, locale)),
      BodyKind.kindId when e is BodyRecord => l.stripAlreadySaved(
        quantity(Quantity(e.entry.value, e.entry.unit)),
      ),
      MeasureKind.kindId when e is SavedMoodRecord => l.stripAlreadySaved(
        quantity(Quantity(e.mood.value.toDouble(), MeasureType.mood.unit)),
      ),
      // A task's title and a routine's name are the person's own words.
      TaskKind.kindId || RoutineKind.kindId when e.summary.trim().isNotEmpty =>
        l.stripAlreadySaved(e.summary.trim()),
      _ => l.stripAlreadySavedThatDay,
    };
  }

  /// Where a source item came from, in words: the place the reader named,
  /// the health store or app it was read or exported from (its own name), or
  /// what kind of file it was; never the source's id.
  String sourceName(SourceRecordRef r) {
    final origin = r.origin?.trim();
    if (origin != null && origin.isNotEmpty) return origin;
    return switch (r.sourceId) {
      // A health record often names no app or device (a night never does).
      'healthkit' => 'Apple Health',
      'health_connect' => 'Health Connect',
      'file:loop' => l.importFormatLoopHabits,
      'file:daylio' => l.importFormatDaylio,
      'file:fuelio' => l.importFormatFuelio,
      'file:dayone' => 'Day One',
      'file:mindsera' => 'Mindsera',
      'file:monarch' => 'Monarch',
      'file:stoic' => 'stoic.',
      'file:streaks' => 'Streaks',
      'file:bank_csv' || 'file:bank_pdf' => l.stripSourceBank,
      _ => l.stripSourceFile,
    };
  }

  /// False when the kind's writer refuses a second record beside a saved one.
  /// [p]: a day has one mood.
  bool offersKeepBoth(String kindId, [Proposal? p]) =>
      !_oneRecordKinds.contains(kindId) &&
      !(p is MeasureProposal && p.type == MeasureType.mood);

  /// False when a replace would write only part of what the card shows: a
  /// thing of the same name takes only a warranty date, so it is not offered
  /// (kept or left, never half replaced).
  bool offersReplace(Proposal p, [ExistingRecord? e]) =>
      !(p is AssetProposal && p.act == AssetAct.thing) &&
      (e == null || _keptCurrency(p, e) == null);

  /// The currency [e] is kept in when [p] says another one: its writer
  /// refuses that replace, so it is said before, not offered.
  String? _keptCurrency(Proposal p, ExistingRecord e) {
    final kept = e.currency;
    final told = p.field('amount')?.value;
    if (kept == null || told is! Money || told.currency == kept) return null;
    return kept;
  }

  /// The sentence of a writer's refusal [code] of [p]; null = the strip's
  /// general refusal line. [existing] is the saved record a replace met.
  String? refusal(
    Proposal p,
    String? code, {
    ExistingRecord? existing,
    String? profileCurrency,
  }) {
    String name(String key) => switch (p.field(key)?.value) {
      final String v when v.trim().isNotEmpty => v.trim(),
      _ => '',
    };
    final kept = existing?.currency;
    return switch ((p.kindId, code)) {
      (_, 'exists') when _oneRecordKinds.contains(p.kindId) =>
        // The saved one could not be found again: no choice to offer.
        existing != null
            ? this.existing(p, existing)
            : l.stripAlreadySavedThatDay,
      (_, kHealthValueNotAllowed) => l.healthConsentRefused,
      (financeRuleKind, 'exists') => l.storyFinanceRuleExists,
      (financeGoalKind, 'currency') when kept != null =>
        l.storyFinanceGoalCurrencyKept(kept),
      (subscriptionKind, 'currency') when kept != null =>
        l.storySubscriptionCurrencyKept(kept),
      (portfolioKind, 'currency') when profileCurrency != null =>
        l.storyPortfolioOtherCurrency(profileCurrency),
      (portfolioKind, 'type') => l.storyPortfolioTypeKept(name('name')),
      (_, 'currency') => l.stripCurrencyKept,
      (assetKindId, 'thing') => l.storyAssetNoThing,
      _ => null,
    };
  }
}
