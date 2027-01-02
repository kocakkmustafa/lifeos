import 'package:lifeos/core/decisions/afford_check.dart' show AffordFigure;
import 'package:lifeos/core/decisions/decision_period.dart';
import 'package:lifeos/core/decisions/weekly_support.dart';
import 'package:lifeos/core/search/period_answer.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/sourced_answer.dart';

/// L2-224a — a personal experiment of one person: the person picks a thing
/// they record (the condition, say a workout) and a thing they measure (the
/// outcome, say sleep), and gives consent. From the day they started, the
/// app puts the outcome of the days that hold a record of the condition
/// beside the outcome of the days that do not, from their own records only.
/// Every number is computed here from the records it names ([proveAnswer]).
/// The app says no cause, no "better" or "worse", no medical step, takes no
/// action; the person reads and decides. Nothing leaves the phone.

/// What a person may compare: the app's closed metric names. Money and
/// anything the person wrote are never part of an experiment.
final List<String> kExperimentMetrics = [
  for (final g in kWeeklyGoals)
    if (g != kMoneyOutGoal && g != kMoneyInGoal) g,
];

/// The most full days an experiment looks back from yesterday.
const int kExperimentMaxDays = 56;

/// Metrics whose entries of one day add up (three glasses of water): one
/// side says the average of the days' totals. Of any other (sleep, mood,
/// weight) it says the average of the entries.
const Set<String> kExperimentDayTotals = {
  'water',
  'caffeine',
  'workout',
  'screen_time',
  'meditation',
  'reading',
};

/// One side of an experiment: the number said and what it was computed from.
class ExperimentSide {
  const ExperimentSide({required this.value, required this.figure});

  final num value;

  /// The proved figure behind [value] (the sum of the entries for
  /// [kExperimentDayTotals], else their average), with its records.
  final AffordFigure figure;
}

/// What the person chose and agreed to. Only names of
/// [kExperimentMetrics], two different ones, and a start day.
class ExperimentPlan {
  const ExperimentPlan({
    required this.condition,
    required this.outcome,
    required this.startDay,
  });

  final String condition;
  final String outcome;

  /// `YYYYMMDD` of the day the person started (and agreed).
  final int startDay;

  Map<String, Object> toStored() => {
    'condition': condition,
    'outcome': outcome,
    'start': startDay,
    'consent': true,
  };

  /// The plan of a stored value, or null: none, no consent, a name outside
  /// the closed list, the same name twice or no valid day.
  static ExperimentPlan? fromStored(Object? raw) {
    if (raw is! Map) return null;
    final condition = raw['condition'];
    final outcome = raw['outcome'];
    final start = raw['start'];
    if (raw['consent'] != true ||
        condition is! String ||
        outcome is! String ||
        condition == outcome ||
        !kExperimentMetrics.contains(condition) ||
        !kExperimentMetrics.contains(outcome) ||
        start is! int ||
        !_validDay(start)) {
      return null;
    }
    return ExperimentPlan(
      condition: condition,
      outcome: outcome,
      startDay: start,
    );
  }

  static bool _validDay(int d) {
    final date = DateTime(d ~/ 10000, d ~/ 100 % 100, d % 100);
    return d >= 20000101 && periodDayKey(date) == d;
  }
}

class ExperimentView {
  const ExperimentView({
    required this.fromDay,
    required this.toDay,
    this.withCondition,
    this.withoutCondition,
    this.whole = true,
  });

  /// False when the records of these days cannot be read whole (a list that
  /// may be cut, a record that cannot be opened, the area off, the condition
  /// or the outcome in two units): nothing is said.
  final bool whole;

  /// `YYYYMMDD` of the first and the last full day looked at; [fromDay] is
  /// after [toDay] when no full day has passed since the start.
  final int fromDay;
  final int toDay;

  /// The average of the outcome on the days with a record of the
  /// condition, proved from its records; null when there is none to show.
  final ExperimentSide? withCondition;

  /// The same for the days without.
  final ExperimentSide? withoutCondition;

  bool get started => fromDay <= toDay;
}

/// The view of [plan] for [owner] and the areas on in [enabledMask]: the
/// full days from the start (at most [kExperimentMaxDays] back) to the day
/// before [now]. Not [ExperimentView.whole] (no figure) when the records
/// cannot be read whole, the health area is off, or a record of the
/// condition or the outcome is left out of its proved figure.
Future<ExperimentView> buildExperiment(
  SearchIndex index, {
  required ExperimentPlan plan,
  required String owner,
  required int enabledMask,
  required DateTime now,
}) async {
  final local = now.toLocal();
  final yesterday = DateTime(local.year, local.month, local.day - 1);
  final earliest = DateTime(
    yesterday.year,
    yesterday.month,
    yesterday.day - (kExperimentMaxDays - 1),
  );
  final to = periodDayKey(yesterday);
  final from = plan.startDay > periodDayKey(earliest)
      ? plan.startDay
      : periodDayKey(earliest);
  final empty = ExperimentView(fromDay: from, toDay: to);
  final notWhole = ExperimentView(fromDay: from, toDay: to, whole: false);
  if (from > to) return empty;
  final period = await readDecisionPeriod(
    index,
    areaKey: 'health',
    fromDay: from,
    toDay: to,
    owner: owner,
    enabledMask: enabledMask,
    now: now,
  );
  if (!period.whole) return notWhole;
  final menu = period.menu;
  if (menu == null) return empty;
  final opened = period.opened;

  PeriodMenuEntry? entryOf(String metric, AnswerOp op) {
    for (final e in menu.entries) {
      if (e.kind == 'measurement' &&
          e.names['metric'] == metric &&
          e.figure.op == op) {
        return e;
      }
    }
    return null;
  }

  // The days of the condition come from the records its proved count names;
  // when that count leaves out one of its records (another unit, no plain
  // number) a day could stand on the wrong side: nothing is said.
  final condition = entryOf(plan.condition, AnswerOp.count);
  final conditionRefs = condition?.proved.refs ?? const <String>[];
  if (!period.covers((o) => isMetricRecord(o, plan.condition), conditionRefs)) {
    return notWhole;
  }
  final outcome = entryOf(plan.outcome, AnswerOp.average);
  final outcomeRefs = outcome?.proved.refs ?? const <String>[];
  if (!period.covers((o) => isMetricRecord(o, plan.outcome), outcomeRefs)) {
    return notWhole;
  }
  if (outcome == null) return empty;

  final dayOf = {for (final o in opened) o.hit.ref: o.hit.day};
  final conditionDays = {
    for (final ref in condition?.proved.refs ?? const <String>[]) dayOf[ref],
  };
  final withRefs = <String>[];
  final withoutRefs = <String>[];
  for (final ref in outcome.proved.refs) {
    (conditionDays.contains(dayOf[ref]) ? withRefs : withoutRefs).add(ref);
  }

  final dayTotals = kExperimentDayTotals.contains(plan.outcome);
  final op = dayTotals ? AnswerOp.sum : AnswerOp.average;
  ExperimentSide? average(List<String> refs) {
    if (refs.isEmpty) return null;
    final proved = proveAnswer(
      AnswerDraft(
        refs: refs,
        figures: [AnswerFigure(op: op, field: 'value', refs: refs)],
      ),
      opened,
    );
    if (proved == null) return null;
    final figure = proved.figures.single;
    final days = {for (final ref in refs) dayOf[ref]}.length;
    return ExperimentSide(
      value: dayTotals ? figure.value / days : figure.value,
      figure: AffordFigure(proved: figure, sources: proved.sources),
    );
  }

  final withFigure = average(withRefs);
  final withoutFigure = average(withoutRefs);
  // Records that cannot be proved are never said as none.
  if ((withRefs.isNotEmpty && withFigure == null) ||
      (withoutRefs.isNotEmpty && withoutFigure == null)) {
    return notWhole;
  }
  return ExperimentView(
    fromDay: from,
    toDay: to,
    withCondition: withFigure,
    withoutCondition: withoutFigure,
  );
}
