import 'dart:convert';

import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/search/sourced_answer.dart';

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

/// The most records a summary looks at; a period with more is not summed up
/// (the list could be cut, and a figure over a part is not said).
const int kPeriodAnswerMaxRecords = kSearchDefaultLimit;

/// The most figures the model may choose from, and the most it may pick.
const int kPeriodMenuMaxEntries = 24;
const int kPeriodMaxPicks = 3;

/// Names that describe a group of records in the menu (never a value the
/// person wrote freely: a name outside [_plainName] keeps the group out).
const List<String> _groupFields = [
  'metric',
  'unit',
  'metricKind',
  'currency',
  'direction',
  'txType',
];
final RegExp _plainName = RegExp(r'^[A-Za-z][A-Za-z_]{0,31}$');

/// One figure the model may pick.
class PeriodMenuEntry {
  const PeriodMenuEntry({
    required this.id,
    required this.kind,
    required this.names,
    required this.figure,
    required this.proved,
  });

  /// `f0`, `f1`, ... in the order of the menu.
  final String id;
  final String kind;

  /// The [_groupFields] the records of the figure share.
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
}) async {
  final bit = SearchAreas.bits[areaKey];
  if (bit == null || enabledMask & bit == 0 || owner.isEmpty) return null;
  if (fromDay > toDay) return null;
  final hits = await searchRecords(
    index,
    raw: '',
    now: now,
    owner: owner,
    enabledMask: enabledMask,
    // The area filter keeps only records whose structure names the area:
    // free words that may touch every area do not make a record one of it.
    filters: RecordSearchFilters(areas: bit, fromDay: fromDay, toDay: toDay),
    limit: kPeriodAnswerMaxRecords,
  );
  if (hits.length >= kPeriodAnswerMaxRecords) return null;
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

/// The menu of [areaKey] for the days [fromDay]..[toDay] (both included):
/// per kind and per group of records that share their unit, currency and
/// direction, the count and, for a number every record of it carries, the
/// sum of money or the average, minimum and maximum of anything else. Each
/// entry is proved before it is offered; null when there is nothing to say.
Future<PeriodMenu?> buildPeriodMenu(
  SearchIndex index, {
  required String areaKey,
  required int fromDay,
  required int toDay,
  required String owner,
  required int enabledMask,
  required DateTime now,
}) async {
  final found = await _openPeriod(
    index,
    areaKey: areaKey,
    fromDay: fromDay,
    toDay: toDay,
    owner: owner,
    enabledMask: enabledMask,
    now: now,
  );
  if (found == null) return null;
  final (refs, opened) = found;

  // Groups in the order their first record was found.
  final groups = <String, List<OpenedRecord>>{};
  final names = <String, Map<String, String>>{};
  for (final o in opened) {
    final payload = o.payload;
    if (payload == null) continue;
    final shared = <String, String>{};
    var plain = true;
    for (final f in _groupFields) {
      final v = payload[f];
      if (v == null) continue;
      if (v is! String || !_plainName.hasMatch(v)) {
        plain = false;
        break;
      }
      shared[f] = v;
    }
    if (!plain || !_plainName.hasMatch(o.hit.kind)) continue;
    final key = jsonEncode([o.hit.kind, shared]);
    (groups[key] ??= []).add(o);
    names[key] = shared;
  }

  final entries = <PeriodMenuEntry>[];
  void offer(String key, AnswerFigure figure) {
    if (entries.length >= kPeriodMenuMaxEntries) return;
    final proved = proveAnswer(
      AnswerDraft(refs: figure.refs, figures: [figure]),
      opened,
    );
    if (proved == null) return;
    entries.add(
      PeriodMenuEntry(
        id: 'f${entries.length}',
        kind: groups[key]!.first.hit.kind,
        names: names[key]!,
        figure: figure,
        proved: proved.figures.single,
      ),
    );
  }

  for (final MapEntry(:key, :value) in groups.entries) {
    final groupRefs = [for (final o in value) o.hit.ref];
    offer(key, AnswerFigure(op: AnswerOp.count, refs: groupRefs));
    for (final field in kAnswerNumberFields) {
      if (!value.every((o) => o.payload![field] is num)) continue;
      final ops = field == kMoneyField
          ? const [AnswerOp.sum]
          : const [AnswerOp.average, AnswerOp.min, AnswerOp.max];
      for (final op in ops) {
        offer(key, AnswerFigure(op: op, field: field, refs: groupRefs));
      }
    }
  }
  if (entries.isEmpty) return null;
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
