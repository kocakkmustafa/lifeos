/// L2-085 — the fields a rule learned from a correction may hold, per story
/// kind, and the ONE check that both the question ([CorrectionLearning.offer])
/// and every save of a rule use. A field missing here, a value of the wrong
/// form, or a choice the kind does not offer is never learned: what has no
/// words for the person is never asked about. The guard
/// `test/application/story/correction_fields_guard_test.dart` turns red for
/// a listed kind or a field of it that is not decided here, and for a value
/// of a learnable field without words in any language of the app.
library;

import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// How the value of a learnable field reads for the person.
sealed class RuleField {
  const RuleField();
}

/// An amount with its currency.
final class RuleMoney extends RuleField {
  const RuleMoney();
}

/// A number with its unit.
final class RuleQuantity extends RuleField {
  const RuleQuantity();
}

/// One of the kind's own options; each has its words in every language.
final class RuleChoice extends RuleField {
  const RuleChoice(this.options);
  final List<String> options;
}

/// A link to one of the owner's own records (a person, an account, a
/// thing): read by its name in the owner's directory at the time it is shown.
final class RuleLink extends RuleField {
  const RuleLink(this.kind);

  /// The kind of record linked.
  final EntityKind kind;
}

/// Free text, a day, a time: never learned (a date learned "always" would
/// move every later record to it; free text is the person's own words).
final class RuleNever extends RuleField {
  const RuleNever();
}

const _never = RuleNever();
const _money = RuleMoney();
const _qty = RuleQuantity();

/// Every story kind of the app, each field decided. A kind or a field not
/// here learns nothing.
final Map<String, Map<String, RuleField>> correctionFields = {
  'expense': {
    'amount': _money,
    'day': _never,
    // The record holds the linked entity as an object of its own
    // candidates, which a rule cannot keep.
    'entity': _never,
    'note': _never,
  },
  'measure': {'value': _qty, 'day': _never},
  assetKindId: {
    'day': _never,
    'due': _never,
    'kind': const RuleChoice(assetClasses),
    'km': _qty,
    'name': _never,
    'reminder': const RuleChoice(assetReminderKinds),
    'thing': const RuleLink(EntityKind.thing),
    'warranty': _never,
  },
  'tracker': {'title': _never, 'unit': _never, 'target': _qty},
  'category': {'title': _never},
  'tracker_plan': {
    'title': _never,
    'category': _never,
    'cadence': const RuleChoice(planCadences),
  },
  financeRuleKind: {'pattern': _never, 'category': _never},
  budgetKind: {
    'amount': _money,
    'category': _never,
    'period': const RuleChoice(budgetPeriods),
  },
  financeGoalKind: {'amount': _money, 'name': _never},
  subscriptionKind: {
    'amount': _money,
    'name': _never,
    'next': _never,
    'period': const RuleChoice(subscriptionPeriods),
  },
  portfolioKind: {
    'amount': _money,
    'name': _never,
    'quantity': _qty,
    'role': const RuleChoice(portfolioRoles),
    'type': const RuleChoice(portfolioTypes),
  },
  'study': {
    'course': _never,
    'day': _never,
    'minutes': _qty,
    'type': const RuleChoice(['storyStudyTypeCourse', 'storyStudyTypeBook']),
  },
  'workout': {
    'activity': _never,
    'category': RuleChoice(WorkoutCategory.options),
    'day': _never,
    'minutes': _qty,
  },
  'meal': {
    'day': _never,
    'foods': _never,
    'grams': _qty,
    'kcal': _qty,
    'meal': RuleChoice(MealTime.options),
  },
  'body': {
    'day': _never,
    'metric': RuleChoice(BodyMetric.options),
    'value': _qty,
  },
  'vitals': {
    'day': _never,
    'metric': RuleChoice(VitalsMetric.pulseOptions),
    'value': _qty,
    'upper': _qty,
    'lower': _qty,
  },
  'task': {
    'closes': _never,
    'day': _never,
    'state': const RuleChoice(['storyTaskStateOpen', 'storyTaskStateDone']),
    'title': _never,
  },
  'routine': {
    'day': _never,
    'days': _never,
    'frequency': const RuleChoice([
      'storyRoutineFreqDaily',
      'storyRoutineFreqWeekdays',
      'storyRoutineFreqDays',
    ]),
    'minutes': _qty,
    'name': _never,
    'routine': _never,
    'state': const RuleChoice([
      'storyRoutineStateDone',
      'storyRoutineStateSkipped',
    ]),
    'time': _never,
  },
  LifePlanKind.kindId: {
    'day': _never,
    'horizon': const RuleChoice(lifePlanHorizons),
    'title': _never,
    'type': const RuleChoice(lifePlanTypes),
  },
  LifePlanProgressKind.kindId: {'day': _never, 'percent': _qty, 'plan': _never},
  'habit_check': {
    'day': _never,
    'routine': _never,
    'state': const RuleChoice([
      'storyRoutineStateDone',
      'storyRoutineStateSkipped',
    ]),
  },
  'journal_entry': {'day': _never, 'text': _never},
  // L2-083: the name is the person's own words (never learned); the card is
  // a link to one of the owner's own people cards, set only when that card
  // is among the cards of this owner offered for the name (another
  // account's card is never one of them).
  PersonKind.kindId: {
    'name': _never,
    'card': const RuleLink(EntityKind.person),
  },
};

/// How [field] of [kindId] reads; [RuleNever] for anything not decided.
RuleField correctionFieldOf(String kindId, String field) =>
    correctionFields[kindId]?[field] ?? _never;

/// The ONE check of a rule's value: [value] for field [field] of [kindId]
/// can be kept by a rule and read back to the person in words. The question,
/// the preview, the save and the use of a rule all ask it (through
/// [ruleValueFits] where the record's field is at hand).
bool ruleValueKeepable(String kindId, String field, Object? value) {
  if (correctionAreaOf(kindId) == null || !storableRuleValue(value)) {
    return false;
  }
  return switch (correctionFieldOf(kindId, field)) {
    RuleMoney() => value is Money,
    RuleQuantity() => value is Quantity,
    RuleChoice(:final options) => value is String && options.contains(value),
    RuleLink(:final kind) => linkOf(kind, value) != null,
    RuleNever() => false,
  };
}

/// [ruleValueKeepable] for the field [f] of a record: its form must be the
/// one the table decides (a quantity field holds a quantity, and so on).
bool ruleValueFits(String kindId, SourcedField f, Object? value) =>
    ruleValueKeepable(kindId, f.key, value) &&
    switch (correctionFieldOf(kindId, f.key)) {
      RuleMoney() => f.spec is MoneySpec,
      RuleQuantity() => f.spec is QuantitySpec,
      RuleChoice() => f.spec is ChoiceSpec && f.spec is! EntitySpec,
      RuleLink() => f.spec is ChoiceSpec,
      RuleNever() => false,
    };

/// The record a link value names: (kind, id); null when it names none.
/// The field holds the linked record's own id as it is (a thing made from a
/// story has an id like 'asset:story:...'; nothing is cut from it).
(EntityKind, String)? linkOf(EntityKind kind, Object? value) =>
    value is String && value.isNotEmpty && value != noEntityOption
    ? (kind, value)
    : null;
