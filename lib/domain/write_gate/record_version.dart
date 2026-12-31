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

/// What this phone, or the server, holds of one record id.
sealed class RecordState {
  const RecordState();
  String get id;

  /// UTC epoch ms at which this state was written.
  int get at;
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
    this.contentTag,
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

  /// [contentTagOf] of the version that was deleted.
  final String? contentTag;

  /// The record this one became part of. Such a deletion never counts for
  /// another id.
  final String? mergedInto;

  /// Fields a newer app wrote.
  final Map<String, Object?> unknown;

  /// The [kLocalFields] of the deleted version, for the day it comes back.
  /// They have to be stored with the deletion and are never sealed.
  final Map<String, Object?> localFields;

  @override
  int get at => deletedAt;

  DeletedRecord into(String target, {required int at, required String by}) =>
      DeletedRecord(
        id: id,
        deletedAt: at,
        deviceId: by,
        sourceRef: sourceRef,
        contentTag: contentTag,
        mergedInto: target,
        unknown: unknown,
        localFields: localFields,
      );
}

/// Two or more values of one part that wait for the person.
final class OpenChoice {
  const OpenChoice({required this.base, required this.sides});

  /// The last value both sides knew; null = there was none. Of a whole record
  /// its value fields.
  final Object? base;

  /// Of a whole record: each version without what all share. Of a part:
  /// `value`, `updatedAt`, `deviceId`.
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
  };

  /// What two versions of one record always share, so a side leaves it out.
  static const Set<String> _shared = {
    'id',
    'form',
    'kind',
    'sourceRef',
    'recordedAt',
    'open',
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
      unknown: {
        for (final e in map.entries)
          if (!fieldNames.contains(e.key)) e.key: e.value,
      },
    );
  }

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

  RecordVersion copyWith({
    String? id,
    int? kindVersion,
    String? sourceRef,
    int? recordedAt,
    int? updatedAt,
    String? deviceId,
    Map<String, Object?>? payload,
    Map<String, OpenChoice>? open,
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
/// open choice have none of their own: they are versions of one record, and
/// this phone holds one file of it.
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
    ),
    final DeletedRecord d => DeletedRecord(
      id: d.id,
      deletedAt: d.deletedAt,
      deviceId: d.deviceId,
      sourceRef: d.sourceRef,
      contentTag: d.contentTag,
      mergedInto: d.mergedInto,
      unknown: d.unknown,
      localFields: fields,
    ),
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

/// The deletion of [v].
DeletedRecord deletionOf(
  RecordVersion v, {
  required int nowMs,
  required String deviceId,
}) => DeletedRecord(
  id: v.id,
  deletedAt: nowMs > v.updatedAt ? nowMs : v.updatedAt + 1,
  deviceId: deviceId,
  sourceRef: v.sourceRef.startsWith(kNewSourcePrefix) ? null : v.sourceRef,
  contentTag: contentTagOf(v),
  localFields: localFieldsOf(v),
);

/// The version totals, budgets, charts and scores read: the last value both
/// sides knew. Null: there was none, the record is left out and the total
/// says so. A part without one is missing in the payload.
RecordVersion? versionForTotals(RecordVersion v) {
  final whole = v.open[kWholeRecord];
  return whole != null && whole.base == null ? null : v;
}
