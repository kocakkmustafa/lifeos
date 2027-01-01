/// What the person and the totals see of an open choice between values
/// (L2-230). Pure: no storage, clock or network.
library;

import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

/// At most so many values of one part are offered.
const int kMaxChoiceValues = 5;

/// Fields that say what an amount or measure counts in; shown with each value
/// also when all values share them.
const Set<String> _unitFields = {'currency', 'unit'};

/// One part of a record that waits for the person.
final class RecordChoice {
  const RecordChoice({
    required this.recordId,
    required this.part,
    required this.common,
    required this.values,
    required this.sides,
  });

  final String recordId;

  /// [kWholeRecord] or the name of the part.
  final String part;

  /// Field → value of the last version both sides knew; null: there was none.
  final Map<String, Object?>? common;

  /// Field → value, one for each offered side, in the order of [sides].
  final List<Map<String, Object?>> values;

  /// The sides as the record holds them.
  final List<Map<String, Object?>> sides;
}

/// The open choices of [v]; empty when nothing waits, and for a form this app
/// does not know: it could not say what the values are.
List<RecordChoice> choicesOf(RecordVersion v) => [
  if (recordSyncFormOf(v.form) != null)
    for (final e in v.open.entries)
      e.key == kWholeRecord ? _whole(v, e.value) : _part(v.id, e.key, e.value),
];

RecordChoice _part(String id, String part, OpenChoice choice) {
  final sides = [...choice.sides.take(kMaxChoiceValues)];
  return RecordChoice(
    recordId: id,
    part: part,
    common: choice.base == null || choice.base == ''
        ? null
        : {part: choice.base},
    values: [
      for (final side in sides) {part: side['value']},
    ],
    sides: sides,
  );
}

RecordChoice _whole(RecordVersion v, OpenChoice choice) {
  final sides = [...choice.sides.take(kMaxChoiceValues)];
  final versions = [for (final side in sides) v.ofSide(side)];
  final fields = recordSyncFormOf(v.form)?.fields ?? const <String>[];
  final all = [
    for (final s in versions)
      {
        for (final f in fields)
          if (f == 'localDay' ? s.localDay : s.payload[f] case final Object x)
            f: x,
      },
  ];
  final base = choice.base;
  final before = base is Map<String, Object?> ? base : null;
  bool there(Object? x) => x != null && x != '';
  // Nothing and an empty text read alike, so they are no difference.
  String read(Object? x) => there(x) ? canonicalText(x) : '';
  final differing = {
    for (final f in fields)
      if (all.map((m) => read(m[f])).toSet().length > 1) f,
  };
  final written = {
    for (final f in fields)
      if ([...all, ?before].any((m) => there(m[f]))) f,
  };
  final shown = {...(differing.isEmpty ? written : differing)};
  // Another currency or unit says nothing without what it counts.
  if (shown.any(_unitFields.contains)) {
    shown.addAll(written.where((f) => !_unitFields.contains(f)));
  }
  // A shown field stays on every side, also where a side has nothing in it.
  // A unit that is the same everywhere goes with the values it counts.
  bool counts(Map<String, Object?> values) =>
      shown.any((f) => !_unitFields.contains(f) && there(values[f]));
  Map<String, Object?> cut(Map<String, Object?> values) => {
    for (final f in fields)
      if (shown.contains(f) ||
          (_unitFields.contains(f) && there(values[f]) && counts(values)))
        f: values[f],
  };
  // No value before: only a currency or unit is no common value.
  final counted = shown.where(
    (f) =>
        !_unitFields.contains(f) && (f != 'localDay' || differing.contains(f)),
  );
  final common =
      before == null ||
          (counted.isEmpty ? shown : counted).every((f) => !there(before[f]))
      ? null
      : cut(before);
  return RecordChoice(
    recordId: v.id,
    part: kWholeRecord,
    common: common,
    values: [for (final values in all) cut(values)],
    sides: sides,
  );
}

/// One tap on value [index] of [shown]. [now] is the record as it is stored at
/// that moment. Null when it was deleted or its choice is another one now:
/// then nothing is written.
RecordVersion? pickValue(
  RecordState? now,
  RecordChoice shown,
  int index,
  RecordStamp stamp,
) {
  if (now is! RecordVersion || now.id != shown.recordId) return null;
  final open = now.open[shown.part];
  if (open == null || index < 0 || index >= shown.sides.length) return null;
  final sides = [...open.sides.take(kMaxChoiceValues)];
  if (canonicalText(sides) != canonicalText(shown.sides)) return null;
  return chooseSide(now, shown.part, sides[index], stamp);
}

/// What a sum, budget, chart or score reads.
final class ChoiceTotals {
  const ChoiceTotals({
    required this.counted,
    required this.waiting,
    required this.leftOut,
  });

  /// The records to read, each with its last common values.
  final List<RecordVersion> counted;

  /// Records with an open choice.
  final int waiting;

  /// Of those, records of which something is missing from the total, because
  /// there was no common value.
  final int leftOut;
}

/// Splits the living records among [states] for a total. Values of an open
/// choice are never added, averaged or picked by time.
ChoiceTotals choiceTotals(Iterable<RecordState> states) {
  final counted = <RecordVersion>[];
  var waiting = 0;
  var leftOut = 0;
  for (final v in states.whereType<RecordVersion>()) {
    final read = versionForTotals(v);
    if (read != null) counted.add(read);
    if (v.open.isEmpty) continue;
    waiting++;
    if (v.open.values.any((c) => c.base == null)) leftOut++;
  }
  return ChoiceTotals(counted: counted, waiting: waiting, leftOut: leftOut);
}

/// "Keep both" for a journal entry: [kept] as a second entry of its own under
/// [newId]. Only the person asks for it; it is never done by itself.
RecordVersion asSecondEntry(
  RecordVersion kept, {
  required String newId,
  required RecordStamp stamp,
}) {
  if (kept.form != 'journal_entry') {
    throw ArgumentError.value(kept.form, 'form', 'no second entry');
  }
  // A record that was only made: no writings, so it is a beginning like every
  // new record.
  return kept.copyWith(
    id: newId,
    sourceRef: '$kNewSourcePrefix$newId',
    clearNaturalKey: true,
    updatedAt: stamp.after(kept.updatedAt),
    deviceId: stamp.deviceId,
    open: const {},
    aside: const [],
    writings: const {},
    gone: const {},
    over: const {},
  );
}
