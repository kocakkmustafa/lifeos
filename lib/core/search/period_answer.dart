import 'dart:convert';

import 'package:meta/meta.dart';

import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart'
    show currencyMinorUnitExponent;

/// L2-101 — the AI part of the week and month summary. The model never sees
/// a record, a value or a word the person wrote: it is shown a menu of
/// figures (a kind, a calculation, the names of its unit or currency) and
/// answers only which of them to say. Every figure is computed here from the
/// records it names, through [proveAnswer], before the menu is built and
/// again after the answer comes back; the words around a number are the
/// app's own. What cannot be proved is not said: a pick outside the menu, an
/// answer that is not the asked form, a record that changed, moved or went
/// in between, or a list that may be cut, and the AI part is silent.
///
/// Only areas a record carries by its structure ([SearchAreas.bits]) can be
/// summed up this way; an area the search cannot tell from the structure
/// (and so a record of an unknown area) is never given to another one.

/// The most records of one area a summary looks at (a month of many
/// entries a day); a period with more is not summed up (the list could be
/// cut, and a figure over a part is not said).
const int kPeriodAnswerMaxRecords = 1000;

/// The most figures the model may choose from, and the most it may pick.
const int kPeriodMenuMaxEntries = 24;
const int kPeriodMaxPicks = 3;

/// Metrics the app names in its own words; a measurement of any other
/// metric (one the person named, or one with no plain number) is not said.
const Set<String> kPeriodMetrics = {
  'water',
  'sleep',
  'steps',
  'mood',
  'workout',
  'weight',
  'caffeine',
  'screen_time',
  'meditation',
  'reading',
  'gratitude',
  'energy',
};

/// The names the day entries of the chat and the screens carry for a metric
/// of [kPeriodMetrics].
const Map<String, String> _metricOfEntry = {
  'water_ml': 'water',
  'sleep_hours': 'sleep',
  'caffeine_count': 'caffeine',
  'workout_minutes': 'workout',
};

/// The metric of [kPeriodMetrics] a record's `metric` stands for; any other
/// name as it is.
Object? periodMetricOf(Object? stored) => _metricOfEntry[stored] ?? stored;

const Map<String, String> _txTypeOfDirection = {
  'out': 'expense',
  'in': 'income',
};
final RegExp _plainName = RegExp(r'^[A-Za-z][A-Za-z_]{0,31}$');

/// The group of a record in the menu: what it counts in the app's closed
/// words (a known metric with its unit, or money of a known currency in one
/// direction), the name of its label and the one number field a figure
/// reads. Null keeps the record out of every figure.
({String key, String label, Map<String, String> names, String field})? _groupOf(
  OpenedRecord o,
) {
  final p = o.payload;
  if (p == null) return null;
  switch (o.hit.kind) {
    case 'measurement':
      final metric = periodMetricOf(p['metric']);
      final unit = p['unit'];
      if (metric is! String || !kPeriodMetrics.contains(metric)) return null;
      if (unit != null && (unit is! String || !_plainName.hasMatch(unit))) {
        return null;
      }
      if (p['metricKind'] != null || p['currency'] != null) return null;
      final names = {'metric': metric, 'unit': ?unit as String?};
      return (
        key: jsonEncode(['measurement', names]),
        label: 'measurement:$metric',
        names: names,
        field: 'value',
      );
    case 'movement':
      final direction = p['direction'];
      final currency = p['currency'];
      final txType = p['txType'];
      if (direction is! String || !_txTypeOfDirection.containsKey(direction)) {
        return null;
      }
      if (currency is! String ||
          !_plainName.hasMatch(currency) ||
          currencyMinorUnitExponent(currency) == null) {
        return null;
      }
      if (txType != null && txType != _txTypeOfDirection[direction]) {
        return null;
      }
      final names = {'direction': direction, 'currency': currency};
      return (
        key: jsonEncode(['movement', names]),
        label: 'movement:$direction',
        names: names,
        field: kMoneyField,
      );
    default:
      return null;
  }
}

/// One figure the model may pick.
class PeriodMenuEntry {
  const PeriodMenuEntry({
    required this.id,
    required this.kind,
    required this.group,
    required this.names,
    required this.figure,
    required this.proved,
  });

  /// `f0`, `f1`, ... in the order of the menu.
  final String id;
  final String kind;

  /// The group its records belong to; each of them must still belong to it
  /// when the pick is proved again.
  final String group;

  /// The names its records share (metric and unit, or direction and
  /// currency), from the app's closed lists.
  final Map<String, String> names;
  final AnswerFigure figure;

  /// The figure as computed from the records when the menu was built.
  final ProvedFigure proved;
}

/// What a summary may say about one area and one period, for one owner and
/// the areas on when it was built.
class PeriodMenu {
  const PeriodMenu({
    required this.areaKey,
    required this.owner,
    required this.enabledMask,
    required this.fromDay,
    required this.toDay,
    required this.entries,
    required this.refs,
  });

  final String areaKey;
  final String owner;
  final int enabledMask;
  final int fromDay;
  final int toDay;
  final List<PeriodMenuEntry> entries;

  /// Every record the menu was built from, in the order of the search.
  final List<String> refs;

  PeriodMenuEntry? entry(String id) {
    for (final e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }
}

/// One line of the AI part: a figure the model picked, proved again.
class PeriodLine {
  const PeriodLine({required this.entry, required this.answer});

  final PeriodMenuEntry entry;

  /// The proof: one figure and its sources one by one.
  final ProvedAnswer answer;
  ProvedFigure get figure => answer.figures.single;
}

/// `YYYYMMDD` of [day].
int periodDayKey(DateTime day) => day.year * 10000 + day.month * 100 + day.day;

/// The records of [areaKey] (by their structure) in the days
/// [fromDay]..[toDay] of [owner], opened for the areas on now. Null when the
/// area is off or unknown, nothing is found, the list may be cut, or a
/// record cannot be opened.
Future<(List<String>, List<OpenedRecord>)?> _openPeriod(
  SearchIndex index, {
  required String areaKey,
  required int fromDay,
  required int toDay,
  required String owner,
  required int enabledMask,
  required DateTime now,
  required int maxRecords,
  required int plannerRows,
}) async {
  final bit = SearchAreas.bits[areaKey];
  if (bit == null || enabledMask & bit == 0 || owner.isEmpty) return null;
  if (fromDay > toDay) return null;
  // The area filter runs after the planner, which gives at most
  // [plannerRows] rows of the period: when it may have cut them, records of
  // the area could be missing from what is found.
  final every = await searchRecords(
    index,
    raw: '',
    now: now,
    owner: owner,
    enabledMask: enabledMask,
    filters: RecordSearchFilters(fromDay: fromDay, toDay: toDay),
    limit: plannerRows,
  );
  if (every.length >= plannerRows) return null;
  final hits = await searchRecords(
    index,
    raw: '',
    now: now,
    owner: owner,
    enabledMask: enabledMask,
    // The area filter keeps only records whose structure names the area:
    // free words that may touch every area do not make a record one of it.
    filters: RecordSearchFilters(areas: bit, fromDay: fromDay, toDay: toDay),
    limit: maxRecords,
  );
  if (hits.length >= maxRecords) return null;
  final refs = [
    for (final hit in hits)
      if (!hit.ref.startsWith(kMemoryRefPrefix) &&
          hit.day >= fromDay &&
          hit.day <= toDay)
        hit.ref,
  ];
  if (refs.isEmpty) return null;
  final opened = await index.openAll(
    refs,
    owner: owner,
    enabledMask: enabledMask,
  );
  if (opened == null || opened.length != refs.length) return null;
  return (refs, opened);
}

/// L2-224: whether the days [fromDay]..[toDay] surely hold no record of
/// [areaKey] for [owner]: the area is on and an uncut search found none.
/// False whenever that is not known (the area off, a list that may be cut).
Future<bool> periodSurelyEmpty(
  SearchIndex index, {
  required String areaKey,
  required int fromDay,
  required int toDay,
  required String owner,
  required int enabledMask,
  required DateTime now,
}) async {
  final bit = SearchAreas.bits[areaKey];
  if (bit == null || enabledMask & bit == 0 || owner.isEmpty) return false;
  if (fromDay > toDay) return false;
  final every = await searchRecords(
    index,
    raw: '',
    now: now,
    owner: owner,
    enabledMask: enabledMask,
    filters: RecordSearchFilters(fromDay: fromDay, toDay: toDay),
    limit: kSearchMaxLimit,
  );
  if (every.length >= kSearchMaxLimit) return false;
  final hits = await searchRecords(
    index,
    raw: '',
    now: now,
    owner: owner,
    enabledMask: enabledMask,
    filters: RecordSearchFilters(areas: bit, fromDay: fromDay, toDay: toDay),
    limit: kSearchMaxLimit,
  );
  return hits.length < kSearchMaxLimit &&
      !hits.any(
        (hit) =>
            !hit.ref.startsWith(kMemoryRefPrefix) &&
            hit.day >= fromDay &&
            hit.day <= toDay,
      );
}

/// The menu of [areaKey] for the days [fromDay]..[toDay] (both included):
/// per kind and per group of records that share their unit, currency and
/// direction, the count and, for a number every record of it carries, the
/// sum of money or the average, minimum and maximum of anything else. Each
/// entry is proved before it is offered; null when there is nothing to say.
/// At most [maxEntries] entries: the model's menu keeps
/// [kPeriodMenuMaxEntries]; a screen that computes all itself passes more.
/// With [keepEmpty], records read whole that make no figure give an empty
/// menu instead of null.
Future<PeriodMenu?> buildPeriodMenu(
  SearchIndex index, {
  required String areaKey,
  required int fromDay,
  required int toDay,
  required String owner,
  required int enabledMask,
  required DateTime now,
  @visibleForTesting int maxRecords = kPeriodAnswerMaxRecords,
  @visibleForTesting int plannerRows = kSearchMaxLimit,
  int maxEntries = kPeriodMenuMaxEntries,
  bool keepEmpty = false,
}) async {
  final found = await _openPeriod(
    index,
    areaKey: areaKey,
    fromDay: fromDay,
    toDay: toDay,
    owner: owner,
    enabledMask: enabledMask,
    now: now,
    maxRecords: maxRecords,
    plannerRows: plannerRows,
  );
  if (found == null) return null;
  final (refs, opened) = found;

  // Groups in the order their first record was found.
  final groups = <String, List<OpenedRecord>>{};
  final info =
      <String, ({String label, Map<String, String> names, String field})>{};
  for (final o in opened) {
    final g = _groupOf(o);
    if (g == null) continue;
    (groups[g.key] ??= []).add(o);
    info[g.key] = (label: g.label, names: g.names, field: g.field);
  }
  // Two groups under one label (weight in kg and in lb, expenses in two
  // currencies) would read the same: only a sum of money, which shows its
  // currency, is said for them.
  final perLabel = <String, int>{};
  for (final i in info.values) {
    perLabel[i.label] = (perLabel[i.label] ?? 0) + 1;
  }

  final entries = <PeriodMenuEntry>[];
  void offer(String key, AnswerFigure figure) {
    if (entries.length >= maxEntries) return;
    final proved = proveAnswer(
      AnswerDraft(refs: figure.refs, figures: [figure]),
      opened,
    );
    if (proved == null) return;
    entries.add(
      PeriodMenuEntry(
        id: 'f${entries.length}',
        kind: groups[key]!.first.hit.kind,
        group: key,
        names: info[key]!.names,
        figure: figure,
        proved: proved.figures.single,
      ),
    );
  }

  for (final MapEntry(:key, :value) in groups.entries) {
    final groupRefs = [for (final o in value) o.hit.ref];
    final field = info[key]!.field;
    final alone = perLabel[info[key]!.label] == 1;
    final numbers = value.every((o) => o.payload![field] is num);
    if (field == kMoneyField) {
      if (alone) offer(key, AnswerFigure(op: AnswerOp.count, refs: groupRefs));
      if (numbers) {
        offer(
          key,
          AnswerFigure(op: AnswerOp.sum, field: field, refs: groupRefs),
        );
      }
      continue;
    }
    if (!alone) continue;
    offer(key, AnswerFigure(op: AnswerOp.count, refs: groupRefs));
    if (!numbers) continue;
    for (final op in const [AnswerOp.average, AnswerOp.min, AnswerOp.max]) {
      offer(key, AnswerFigure(op: op, field: field, refs: groupRefs));
    }
  }
  if (entries.isEmpty && !keepEmpty) return null;
  return PeriodMenu(
    areaKey: areaKey,
    owner: owner,
    enabledMask: enabledMask,
    fromDay: fromDay,
    toDay: toDay,
    entries: entries,
    refs: refs,
  );
}

/// The text the model is shown (and the person sees before it is sent):
/// the menu without a value, a record or a word the person wrote.
String periodMenuPrompt(PeriodMenu menu, {required String period}) {
  final b = StringBuffer()
    ..writeln(
      'Pick at most $kPeriodMaxPicks figures that best sum up this '
      '$period of the ${menu.areaKey} records. You do not see the values '
      'and must not state any; the app computes and words them.',
    )
    ..writeln('Answer with JSON only: {"pick": ["f0", ...]}')
    ..writeln('Figures:');
  for (final e in menu.entries) {
    final named = [
      for (final MapEntry(:key, :value) in e.names.entries) '$key=$value',
    ];
    b.writeln(
      '${e.id}: kind=${e.kind} ${named.join(' ')} '
              'op=${e.figure.op.name}'
              '${e.figure.field == null ? '' : ' field=${e.figure.field}'}'
          .replaceAll(RegExp(' +'), ' '),
    );
  }
  return b.toString().trimRight();
}

final RegExp _fence = RegExp(r'^```(?:json)?\s*([\s\S]*?)\s*```$');

/// The ids the model picked, or null when its answer is not exactly the
/// asked form: one JSON object with one list of 1 to [kPeriodMaxPicks]
/// distinct ids of the menu.
List<String>? readPeriodPicks(Object? reply, PeriodMenu menu) {
  if (reply is! String) return null;
  var text = reply.trim();
  final fenced = _fence.firstMatch(text);
  if (fenced != null) text = fenced.group(1)!.trim();
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (decoded is! Map || decoded.length != 1) return null;
  final picks = decoded['pick'];
  if (picks is! List || picks.isEmpty || picks.length > kPeriodMaxPicks) {
    return null;
  }
  final ids = <String>[];
  for (final p in picks) {
    if (p is! String || menu.entry(p) == null || ids.contains(p)) return null;
    ids.add(p);
  }
  return ids;
}

/// The picked lines, each proved again over the records as they are now:
/// the same owner, the same areas on, the same records found for the period
/// and every picked number the same as when the menu was built. Null
/// (nothing said) otherwise. [template] gives the app's words of a line,
/// with `{0}` where its number goes; they are proved with it.
Future<List<PeriodLine>?> provePeriodPicks(
  SearchIndex index,
  PeriodMenu menu,
  List<String> picks, {
  required String owner,
  required int enabledMask,
  required DateTime now,
  required String Function(PeriodMenuEntry entry) template,
  @visibleForTesting int maxRecords = kPeriodAnswerMaxRecords,
  @visibleForTesting int plannerRows = kSearchMaxLimit,
}) async {
  if (owner != menu.owner || enabledMask != menu.enabledMask) return null;
  final found = await _openPeriod(
    index,
    areaKey: menu.areaKey,
    fromDay: menu.fromDay,
    toDay: menu.toDay,
    owner: owner,
    enabledMask: enabledMask,
    now: now,
    maxRecords: maxRecords,
    plannerRows: plannerRows,
  );
  if (found == null) return null;
  final (refs, opened) = found;
  if (refs.length != menu.refs.length || !refs.toSet().containsAll(menu.refs)) {
    return null;
  }
  final lines = <PeriodLine>[];
  for (final id in picks) {
    final entry = menu.entry(id);
    if (entry == null) return null;
    final answer = proveAnswer(
      AnswerDraft(
        refs: entry.figure.refs,
        figures: [entry.figure],
        template: template(entry),
      ),
      opened,
    );
    if (answer == null) return null;
    // Each record still says what the line says (a count reads no field:
    // an expense turned into an income in between is not counted as one).
    final byRef = {for (final o in opened) o.hit.ref: o};
    for (final ref in entry.figure.refs) {
      final o = byRef[ref];
      if (o == null || _groupOf(o)?.key != entry.group) return null;
    }
    final now = answer.figures.single;
    if (now.value != entry.proved.value ||
        now.currency != entry.proved.currency ||
        now.unit != entry.proved.unit) {
      return null;
    }
    lines.add(PeriodLine(entry: entry, answer: answer));
  }
  return lines;
}
