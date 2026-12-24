import 'package:lifeos/core/decisions/afford_check.dart' show AffordFigure;
import 'package:lifeos/core/search/period_answer.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;

/// L2-224d — weekly support for the goals the person chose: for each, the
/// last two full weeks side by side, from their own records only. Every
/// number is computed here from the records it names ([buildPeriodMenu],
/// which proves each figure through [proveAnswer]). The app says no target,
/// no "better" or "worse", no medical or financial step; the person reads
/// and decides. A week whose records cannot be read whole (the list may be
/// cut, a record cannot be opened, the area is off) gives no figure.

/// What a person may choose to watch: the app's closed metric names and the
/// two directions of money. Nothing the person wrote becomes a goal.
const List<String> kWeeklyGoals = [
  'sleep',
  'water',
  'steps',
  'workout',
  'weight',
  'mood',
  'energy',
  'caffeine',
  'screen_time',
  'meditation',
  'reading',
  kMoneyOutGoal,
  kMoneyInGoal,
];
const String kMoneyOutGoal = 'money_out';
const String kMoneyInGoal = 'money_in';

/// One figure of a goal in one week.
class WeeklyFigure {
  const WeeklyFigure({required this.figure});

  /// The proved figure (an average, a count or a sum of money) with its
  /// sources one by one.
  final AffordFigure figure;
  ProvedFigure get proved => figure.proved;
}

/// One full week (Monday to Sunday) of one goal.
class WeeklyGoalWeek {
  const WeeklyGoalWeek({
    required this.fromDay,
    required this.toDay,
    required this.figures,
  });

  /// `YYYYMMDD` of its Monday and its Sunday.
  final int fromDay;
  final int toDay;

  /// Empty when the week holds nothing of this goal that can be proved.
  final List<WeeklyFigure> figures;
}

class WeeklyGoalView {
  const WeeklyGoalView({required this.goal, required this.weeks});

  final String goal;

  /// The week before last, then last week.
  final List<WeeklyGoalWeek> weeks;
}

/// Monday and Sunday of the two full weeks before the week of [now],
/// oldest first.
List<(DateTime, DateTime)> weeklyWindows(DateTime now) {
  final local = now.toLocal();
  final monday = DateTime(
    local.year,
    local.month,
    local.day - (local.weekday - 1),
  );
  return [
    for (final back in const [14, 7])
      (
        DateTime(monday.year, monday.month, monday.day - back),
        DateTime(monday.year, monday.month, monday.day - back + 6),
      ),
  ];
}

/// The figures of [goals] (names of [kWeeklyGoals]; others are skipped) for
/// the two full weeks before [now] of [owner], for the areas on in
/// [enabledMask].
Future<List<WeeklyGoalView>> buildWeeklySupport(
  SearchIndex index, {
  required List<String> goals,
  required String owner,
  required int enabledMask,
  required DateTime now,
}) async {
  final chosen = [
    for (final g in kWeeklyGoals)
      if (goals.contains(g)) g,
  ];
  if (chosen.isEmpty) return const [];
  final needHealth = chosen.any((g) => g != kMoneyOutGoal && g != kMoneyInGoal);
  final needMoney = chosen.any((g) => g == kMoneyOutGoal || g == kMoneyInGoal);
  final perWeek = <(int, int), Map<String, List<WeeklyFigure>>>{};
  for (final (monday, sunday) in weeklyWindows(now)) {
    final from = periodDayKey(monday);
    final to = periodDayKey(sunday);
    final found = <String, List<WeeklyFigure>>{};
    for (final (area, need) in [
      ('health', needHealth),
      ('finance', needMoney),
    ]) {
      if (!need) continue;
      final menu = await buildPeriodMenu(
        index,
        areaKey: area,
        fromDay: from,
        toDay: to,
        owner: owner,
        enabledMask: enabledMask,
        now: now,
      );
      if (menu == null) continue;
      final opened = await index.openAll(
        menu.refs,
        owner: owner,
        enabledMask: enabledMask,
      );
      if (opened == null) continue;
      final hitOf = {for (final o in opened) o.hit.ref: o.hit};
      for (final entry in menu.entries) {
        final goal = _goalOf(entry);
        if (goal == null || !chosen.contains(goal)) continue;
        final sources = [for (final ref in entry.proved.refs) ?hitOf[ref]];
        if (sources.length != entry.proved.refs.length) continue;
        (found[goal] ??= []).add(
          WeeklyFigure(
            figure: AffordFigure(proved: entry.proved, sources: sources),
          ),
        );
      }
    }
    perWeek[(from, to)] = found;
  }
  return [
    for (final goal in chosen)
      WeeklyGoalView(
        goal: goal,
        weeks: [
          for (final MapEntry(key: (from, to), :value) in perWeek.entries)
            WeeklyGoalWeek(
              fromDay: from,
              toDay: to,
              figures: value[goal] ?? const [],
            ),
        ],
      ),
  ];
}

/// The goal a menu figure speaks of, or null when it is none the person may
/// watch: for a metric its average (one unit only, as the menu offers it),
/// for money its sum in each currency the app knows.
String? _goalOf(PeriodMenuEntry entry) {
  final op = entry.figure.op;
  if (entry.figure.field == kMoneyField) {
    if (op != AnswerOp.sum) return null;
    final currency = entry.proved.currency;
    if (currency == null || currencyMinorUnitExponent(currency) == null) {
      return null;
    }
    return switch (entry.names['direction']) {
      'out' => kMoneyOutGoal,
      'in' => kMoneyInGoal,
      _ => null,
    };
  }
  if (entry.kind != 'measurement' || op != AnswerOp.average) return null;
  final metric = entry.names['metric'];
  return kWeeklyGoals.contains(metric) ? metric : null;
}
