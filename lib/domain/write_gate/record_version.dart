/// A version of a record as it travels between two phones, and what counts as
/// its content (L2-230). Pure: no storage, clock or network.
///
/// Rust twin: `rust/crate/src/record_version.rs`.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:lifeos/domain/registry/kind_registry.dart';

/// The whole record, for forms whose values are not weighed one by one.
const String kWholeRecord = '*';

/// Prefix of the source of a record born in the record store: it names no
/// other record.
const String kNewSourcePrefix = 'new/';

/// Writings by their names: who wrote ([writtenNow]) → the number of their
/// last one. Whoever has that one in view has every earlier one of the same
/// writer behind it, so one entry for each is enough.
///
/// Number 0 is a beginning: a record that was made or brought back. Nothing
/// else is ever named so, and each beginning has a name of its own.
typedef Writings = Map<String, int>;

/// Whether every one of [all] is in [known].
bool hasAll(Writings known, Writings all) =>
    all.entries.every((e) => (known[e.key] ?? -1) >= e.value);

/// [a] and [b] together.
Writings together(Writings a, Writings b) => {
  ...a,
  for (final e in b.entries)
    if ((a[e.key] ?? -1) < e.value) e.key: e.value,
};

/// [all] without what is in [known].
Writings without(Writings all, Writings known) => {
  for (final e in all.entries)
    if ((known[e.key] ?? -1) < e.value) e.key: e.value,
};

/// The beginnings among [all].
Writings beginningsIn(Writings all) => {
  for (final e in all.entries)
    if (e.value == 0) e.key: 0,
};

/// What this phone, or the server, holds of one record id.
sealed class RecordState {
  const RecordState();
  String get id;

  /// UTC epoch ms at which this state was written.
  int get at;

  /// The writings of this thing that a person who saw them deleted, with all
  /// that stood before them.
  Writings get gone => const {};

  /// Those that something else took the place of: a person wrote over them, or
  /// the rule of the form settled it and kept them to be looked at.
  ///
  /// Together with [gone] it says what this state has behind it. Both only
  /// grow, on every phone, so it does not matter what is heard first, late or
  /// more than once.
  Writings get over => const {};
}

/// Erased for good: only the id is left.
final class ErasedRecord extends RecordState {
  const ErasedRecord(this.id);
  @override
  final String id;
  @override
  int get at => 0;
}

/// A deletion that can be taken back.
final class DeletedRecord extends RecordState {
  const DeletedRecord({
    required this.id,
    required this.deletedAt,
    required this.deviceId,
    this.sourceRef,
    this.gone = const {},
    this.over = const {},
    this.mergedInto,
    this.unknown = const {},
    this.localFields = const {},
  });

  @override
  final String id;
  final int deletedAt;
  final String deviceId;

  /// Source of the deleted record; null when it was born in the record store.
  final String? sourceRef;

  @override
  final Writings gone;

  @override
  final Writings over;

  /// The record this one became part of.
  final String? mergedInto;

  /// Fields a newer app wrote.
  final Map<String, Object?> unknown;

  /// The [kLocalFields] of the deleted version, for the day it comes back.
  /// They have to be stored with the deletion and are never sealed.
  final Map<String, Object?> localFields;

  @override
  int get at => deletedAt;

  DeletedRecord copyWith({
    int? deletedAt,
    String? deviceId,
    Writings? gone,
    Writings? over,
    String? mergedInto,
    Map<String, Object?>? localFields,
  }) => DeletedRecord(
    id: id,
    deletedAt: deletedAt ?? this.deletedAt,
    deviceId: deviceId ?? this.deviceId,
    sourceRef: sourceRef,
    gone: gone ?? this.gone,
    over: over ?? this.over,
    mergedInto: mergedInto ?? this.mergedInto,
    unknown: unknown,
    localFields: localFields ?? this.localFields,
  );
}

/// Two or more values of one part that wait for the person.
final class OpenChoice {
  const OpenChoice({required this.base, required this.sides});

  /// The last value both sides knew; null = there was none. Of a whole record
  /// its value fields.
  final Object? base;

  /// Of a whole record: each version without what all share. Of a part:
  /// `value`, `updatedAt`, `deviceId`. Each with its own `writings`; without,
  /// it is said by all the record is made of.
  final List<Map<String, Object?>> sides;
}

/// A living version.
///
/// With an open choice of the whole record its own fields are those of the
/// last common version; without one, those of one side, and the record is no
/// part of any total ([versionForTotals]).
final class RecordVersion extends RecordState {
  const RecordVersion({
    required this.id,
    required this.form,
    required this.kind,
    required this.kindVersion,
    required this.sourceRef,
    required this.occurredAt,
    required this.recordedAt,
    required this.localDay,
    required this.utcOffsetMinutes,
    required this.source,
    required this.updatedAt,
    required this.deviceId,
    required this.payload,
    this.naturalKey,
    this.open = const {},
    this.aside = const [],
    this.writings = const {},
    this.gone = const {},
    this.over = const {},
    this.unknown = const {},
  });

  @override
  final String id;
  final String form;
  final String kind;
  final int kindVersion;
  final String sourceRef;
  final String? naturalKey;
  final int occurredAt;
  final int recordedAt;

  /// The day the person wrote it for; never computed again.
  final String localDay;
  final int utcOffsetMinutes;
  final String source;
  final int updatedAt;

  /// The device that wrote this version.
  final String deviceId;
  final Map<String, Object?> payload;

  /// Part, or [kWholeRecord] → what waits for the person.
  final Map<String, OpenChoice> open;

  /// What gave way when two beginnings ([Writings]) became one record and the
  /// form does not ask: each a version without what all share, under its own
  /// `writings`. Nobody sees it here. It is for the case that somebody deletes
  /// what stands who never saw the two together: then it stands again. The next
  /// person who writes or deletes this record settles it.
  final List<Map<String, Object?>> aside;

  /// See [writingsOf], which is to be asked.
  final Writings writings;

  @override
  final Writings gone;

  @override
  final Writings over;

  /// Top-level fields a newer app wrote. Unknown payload fields stay in
  /// [payload].
  final Map<String, Object?> unknown;

  @override
  int get at => updatedAt;

  /// The fields of [toMap]; every other one is unknown.
  static const Set<String> fieldNames = {
    'id',
    'form',
    'kind',
    'kindVersion',
    'sourceRef',
    'naturalKey',
    'occurredAt',
    'recordedAt',
    'localDay',
    'utcOffsetMinutes',
    'source',
    'updatedAt',
    'deviceId',
    'payload',
    'open',
    'aside',
    'writings',
    'gone',
    'over',
  };

  /// What stands once for the whole record, so a side leaves it out.
  static const Set<String> _shared = {
    'id',
    'form',
    'kind',
    'sourceRef',
    'recordedAt',
    'open',
    'aside',
    'writings',
    'gone',
    'over',
  };

  Map<String, Object?> toMap() => {
    for (final e in unknown.entries)
      if (!fieldNames.contains(e.key)) e.key: e.value,
    'id': id,
    'form': form,
    'kind': kind,
    'kindVersion': kindVersion,
    'sourceRef': sourceRef,
    'naturalKey': ?naturalKey,
    'occurredAt': occurredAt,
    'recordedAt': recordedAt,
    'localDay': localDay,
    'utcOffsetMinutes': utcOffsetMinutes,
    'source': source,
    'updatedAt': updatedAt,
    'deviceId': deviceId,
    'payload': payload,
    if (open.isNotEmpty)
      'open': {
        for (final e in open.entries)
          e.key: {'base': e.value.base, 'sides': e.value.sides},
      },
    if (aside.isNotEmpty) 'aside': aside,
    if (writings.isNotEmpty) 'writings': inOrder(writings),
    if (gone.isNotEmpty) 'gone': inOrder(gone),
    if (over.isNotEmpty) 'over': inOrder(over),
  };

  static Writings inOrder(Writings w) => {
    for (final key in w.keys.toList()..sort()) key: w[key]!,
  };

  /// Throws a [FormatException] for a missing or wrong-typed field.
  factory RecordVersion.fromMap(Map<String, Object?> map) {
    T field<T extends Object>(String name) {
      final v = map[name];
      return v is T ? v : throw FormatException('record field $name');
    }

    final open = map['open'];
    if (open != null && open is! Map<String, Object?>) {
      throw const FormatException('record field open');
    }
    return RecordVersion(
      id: field('id'),
      form: field('form'),
      kind: field('kind'),
      kindVersion: field('kindVersion'),
      sourceRef: field('sourceRef'),
      naturalKey: map['naturalKey'] == null ? null : field('naturalKey'),
      occurredAt: field('occurredAt'),
      recordedAt: field('recordedAt'),
      localDay: field('localDay'),
      utcOffsetMinutes: field('utcOffsetMinutes'),
      source: field('source'),
      updatedAt: field('updatedAt'),
      deviceId: field('deviceId'),
      payload: field('payload'),
      open: {
        for (final e in (open as Map<String, Object?>? ?? const {}).entries)
          e.key: _openOf(e.value),
      },
      aside: switch (map['aside']) {
        null => const [],
        final List l when l.every((x) => x is Map<String, Object?>) => [
          ...l.cast(),
        ],
        _ => throw const FormatException('record field aside'),
      },
      writings: writingsFrom(map['writings']),
      gone: writingsFrom(map['gone']),
      over: writingsFrom(map['over']),
      unknown: {
        for (final e in map.entries)
          if (!fieldNames.contains(e.key)) e.key: e.value,
      },
    );
  }

  /// Writings as they stand in a map; null: none.
  static Writings writingsFrom(Object? v) => switch (v) {
    null => const {},
    final Map<String, Object?> m
        when m.values.every((n) => n is int && n >= 0) =>
      m.cast(),
    _ => throw const FormatException('record field writings'),
  };

  static OpenChoice _openOf(Object? v) {
    if (v is Map<String, Object?>) {
      final sides = v['sides'];
      if (sides is List &&
          sides.length >= 2 &&
          sides.every(
            (s) =>
                s is Map<String, Object?> &&
                s['updatedAt'] is int &&
                s['deviceId'] is String,
          )) {
        for (final s in sides) {
          writingsFrom((s as Map)['writings']);
        }
        return OpenChoice(base: v['base'], sides: [...sides.cast()]);
      }
    }
    throw const FormatException('record field open');
  }

  /// This version as one side of an open choice.
  Map<String, Object?> asSide() => {
    for (final e in toMap().entries)
      if (!_shared.contains(e.key)) e.key: e.value,
  };

  /// The version that [side] of this record stands for, settled.
  RecordVersion ofSide(Map<String, Object?> side) => RecordVersion.fromMap({
    ...side,
    'id': id,
    'form': form,
    'kind': kind,
    'sourceRef': sourceRef,
    'recordedAt': recordedAt,
  });

  /// The versions this record offers: its open sides, or itself.
  List<RecordVersion> get candidates => switch (open[kWholeRecord]) {
    null => [this],
    final choice => [for (final side in choice.sides) ofSide(side)],
  };

  /// The versions [aside] stands for.
  List<RecordVersion> get asides => [for (final a in aside) ofSide(a)];

  RecordVersion copyWith({
    String? id,
    int? kindVersion,
    String? sourceRef,
    int? recordedAt,
    int? updatedAt,
    String? deviceId,
    Map<String, Object?>? payload,
    Map<String, OpenChoice>? open,
    List<Map<String, Object?>>? aside,
    Writings? writings,
    Writings? gone,
    Writings? over,
    String? naturalKey,
    bool clearNaturalKey = false,
  }) => RecordVersion(
    id: id ?? this.id,
    form: form,
    kind: kind,
    kindVersion: kindVersion ?? this.kindVersion,
    sourceRef: sourceRef ?? this.sourceRef,
    naturalKey: clearNaturalKey ? null : naturalKey ?? this.naturalKey,
    occurredAt: occurredAt,
    recordedAt: recordedAt ?? this.recordedAt,
    localDay: localDay,
    utcOffsetMinutes: utcOffsetMinutes,
    source: source,
    updatedAt: updatedAt ?? this.updatedAt,
    deviceId: deviceId ?? this.deviceId,
    payload: payload ?? this.payload,
    open: open ?? this.open,
    aside: aside ?? this.aside,
    writings: writings ?? this.writings,
    gone: gone ?? this.gone,
    over: over ?? this.over,
    unknown: unknown,
  );
}

/// One text for one JSON value: keys sorted by UTF-16 unit, a null field left
/// out, 5 and 5.0 the same number. Dart and Rust write the same text.
String canonicalText(Object? value) {
  final out = StringBuffer();
  _canonical(value, out);
  return out.toString();
}

void _canonical(Object? value, StringBuffer out) {
  switch (value) {
    case final Map map:
      final keys = [
        for (final e in map.entries)
          if (e.value != null) e.key as String,
      ]..sort();
      out.write('{');
      for (final (i, k) in keys.indexed) {
        if (i > 0) out.write(',');
        out
          ..write(jsonEncode(k))
          ..write(':');
        _canonical(map[k], out);
      }
      out.write('}');
    case final List list:
      out.write('[');
      for (final (i, v) in list.indexed) {
        if (i > 0) out.write(',');
        _canonical(v, out);
      }
      out.write(']');
    case final double d
        when d == d.truncateToDouble() && d.abs() < 9007199254740992:
      out.write(d.toInt());
    default:
      out.write(jsonEncode(value));
  }
}

/// The payload without what is no content: its own time of change and what
/// stays on this phone.
Map<String, Object?> _said(Map<String, Object?> payload) => {
  for (final e in payload.entries)
    if (e.key != 'updatedAt' &&
        e.value != null &&
        !kLocalFields.contains(e.key))
      e.key: e.value,
};

/// What only this phone knows of [state].
Map<String, Object?> localFieldsOf(RecordState? state) => switch (state) {
  RecordVersion(:final payload) => {
    for (final e in payload.entries)
      if (e.value != null && kLocalFields.contains(e.key)) e.key: e.value,
  },
  DeletedRecord(:final localFields) => localFields,
  _ => const {},
};

/// [state] with [fields] as all that only this phone knows. The sides of an
/// open choice, and what was put aside, have none of their own: they are
/// versions of one record, and this phone holds one file of it.
RecordState withLocalFields(RecordState state, Map<String, Object?> fields) {
  if (state is DeletedRecord && fields.isEmpty && state.localFields.isEmpty) {
    return state;
  }
  Map<String, Object?> plain(Map<String, Object?> payload) => {
    for (final e in payload.entries)
      if (!kLocalFields.contains(e.key)) e.key: e.value,
  };
  return switch (state) {
    final RecordVersion v => v.copyWith(
      payload: {...plain(v.payload), ...fields},
      open: {
        for (final e in v.open.entries)
          e.key: e.key != kWholeRecord
              ? e.value
              : OpenChoice(
                  base: e.value.base,
                  sides: [
                    for (final side in e.value.sides)
                      {
                        ...side,
                        if (side['payload'] case final Map<String, Object?> p)
                          'payload': plain(p),
                      },
                  ],
                ),
      },
      aside: [
        for (final a in v.aside)
          {
            ...a,
            if (a['payload'] case final Map<String, Object?> p)
              'payload': plain(p),
          },
      ],
    ),
    final DeletedRecord d => d.copyWith(localFields: fields),
    ErasedRecord() => state,
  };
}

const Set<String> _bookkeeping = {
  'updatedAt',
  'deviceId',
  'recordedAt',
  'sourceRef',
  'naturalKey',
  'kindVersion',
  'source',
  'aside',
  'writings',
  'gone',
  'over',
};

const Set<String> _times = {'occurredAt', 'utcOffsetMinutes'};

Map<String, Object?> _content(RecordVersion v, {required bool times}) => {
  for (final e in v.toMap().entries)
    if (e.value != null &&
        e.key != 'id' &&
        !_bookkeeping.contains(e.key) &&
        (times || !_times.contains(e.key)))
      e.key: switch (e.key) {
        'payload' => _said(v.payload),
        'open' => {
          for (final o in v.open.entries)
            o.key: {
              'base': o.value.base,
              'sides': [
                for (final side in o.value.sides)
                  o.key == kWholeRecord
                      ? canonicalText(_content(v.ofSide(side), times: times))
                      : canonicalText(side['value']),
              ]..sort(),
            },
        },
        _ => e.value,
      },
};

/// What the person sees of [v]. Equal texts are the same content. Without
/// [times] also of two records that were made at different moments.
String contentTextOf(RecordVersion v, {bool times = true}) =>
    canonicalText(_content(v, times: times));

/// The last step of the order of two versions (`decideConflict`): the one with
/// more filled fields is the later one, then the text decides. A version that
/// lost a field never wins over the one that has it.
String contentKeyOf(RecordVersion v) {
  final filled =
      _said(v.payload).length +
      v.unknown.values.where((x) => x != null).length +
      v.open.length;
  return '${'$filled'.padLeft(4, '0')}:${contentTextOf(v)}';
}

/// Tag of the content of [v], times left out. It stands only inside the seal.
String contentTagOf(RecordVersion v) =>
    sha256.convert(utf8.encode(contentTextOf(v, times: false))).toString();

/// The writings [v] is made of. One that was only made is a beginning named by
/// its source and its content, so the same old record brought by two phones is
/// one writing. What a phone joins is made of those of both.
Writings writingsOf(RecordVersion v) => v.writings.isEmpty
    ? {
        _nameOf([v.sourceRef, contentTagOf(v)]): 0,
      }
    : v.writings;

/// All that [state] has behind it, itself included.
Writings knownOf(RecordState state) => together(
  together(state.over, state.gone),
  state is RecordVersion ? writingsOf(state) : const {},
);

String _nameOf(List<Object> parts) => sha256
    .convert(utf8.encode(canonicalText(parts)))
    .toString()
    .substring(0, 16);

/// [v] as one new writing of a person who had [known] in view. Its writer is
/// this device on this id, on what began as this record did: so whoever writes
/// again under the name has the earlier writing in view. The number is the
/// time, and always a higher one than that of the writing before.
RecordVersion writtenNow(RecordVersion v, Writings known) {
  final writer = _nameOf([
    v.id,
    v.deviceId,
    beginningsIn(known).keys.toList()..sort(),
  ]);
  final last = known[writer] ?? 0;
  return _madeOf(v, {
    writer: v.updatedAt > last ? v.updatedAt : last + 1,
  }, known);
}

/// Whether [state] holds something [deviceId] wrote that is not in [known]: a
/// phone that finds this about itself was set back to an earlier day and may
/// not write under that name again.
bool wroteUnknown(RecordState state, String deviceId, Writings known) {
  final there = knownOf(state);
  final by = switch (state) {
    RecordVersion(:final deviceId) ||
    DeletedRecord(:final deviceId) => deviceId,
    ErasedRecord() => null,
  };
  if (by == deviceId && !hasAll(known, there)) return true;
  final begun = beginningsIn(there).keys.toList()..sort();
  return [
    begun,
    for (final one in begun) [one],
  ].any((names) {
    final writer = _nameOf([state.id, deviceId, names]);
    return (there[writer] ?? -1) > (known[writer] ?? -1);
  });
}

/// [v] as a new beginning on the deletion [was], made by a person who had
/// [known] in view.
RecordVersion begunNow(
  RecordVersion v,
  DeletedRecord was,
  Writings known,
) => _madeOf(v, {
  // With what stands behind [was] no two are named alike, whatever the
  // clocks say.
  _nameOf([v.id, v.deviceId, v.updatedAt, contentTagOf(v), knownOf(was)]): 0,
}, known);

RecordVersion _madeOf(RecordVersion v, Writings writings, Writings known) =>
    v.copyWith(
      // Whoever wrote had all of it in view and left open what is open.
      open: {
        for (final e in v.open.entries)
          e.key: OpenChoice(
            base: e.value.base,
            sides: [
              for (final side in e.value.sides)
                {
                  for (final x in side.entries)
                    if (x.key != 'writings') x.key: x.value,
                },
            ],
          ),
      },
      aside: const [],
      writings: writings,
      over: without(without(known, v.gone), writings),
    );

/// The deletion of [v], by somebody who saw it.
DeletedRecord deletionOf(
  RecordVersion v, {
  required int nowMs,
  required String deviceId,
}) => DeletedRecord(
  id: v.id,
  deletedAt: nowMs > v.updatedAt ? nowMs : v.updatedAt + 1,
  deviceId: deviceId,
  sourceRef: v.sourceRef.startsWith(kNewSourcePrefix) ? null : v.sourceRef,
  gone: knownOf(v),
  localFields: localFieldsOf(v),
);

/// The version totals, budgets, charts and scores read: the last value both
/// sides knew. Null: there was none, the record is left out and the total
/// says so. A part without one is missing in the payload.
RecordVersion? versionForTotals(RecordVersion v) {
  final whole = v.open[kWholeRecord];
  return whole != null && whole.base == null ? null : v;
}
