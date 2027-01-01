/// L2-230: what stands inside the seal of a `record` (format 2) and of the
/// deletion of one. The envelope, its key and its bound columns stay those of
/// `sync_envelope.dart`; this file only makes and reads the content.
///
/// Rust twin: `rust/crate/src/record_seal.rs`; both pass
/// `test/fixtures/record_sync/seals.json`.
library;

import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

/// The answer to one opened row: a state, or why it is refused.
typedef RecordRead = ({RecordState? state, SyncRefusal? refusal});

abstract final class RecordSeal {
  /// `entityType` of the deletion of a record.
  static const String deletedType = 'record';

  /// The content to seal for [state]. Number fields are written with a
  /// decimal point, so 5 and 5.0 are one content; what stays on this phone is
  /// left out.
  static Map<String, Object?> write(RecordState state) => switch (state) {
    final RecordVersion v => _sealed(v),
    final DeletedRecord d => {
      for (final e in d.unknown.entries)
        if (!_deletionFields.contains(e.key)) e.key: e.value,
      'id': d.id,
      'entityType': deletedType,
      'deletedAtEpochMs': d.deletedAt,
      'deviceId': d.deviceId,
      'sourceRef': ?d.sourceRef,
      if (d.gone.isNotEmpty) 'gone': RecordVersion.inOrder(d.gone),
      if (d.over.isNotEmpty) 'over': RecordVersion.inOrder(d.over),
      'mergedInto': ?d.mergedInto,
    },
    ErasedRecord() => throw ArgumentError.value(state, 'state', 'erased'),
  };

  static const Set<String> _deletionFields = {
    'id',
    'entityType',
    'deletedAtEpochMs',
    'deviceId',
    'sourceRef',
    'gone',
    'over',
    'mergedInto',
  };

  static Map<String, Object?> _sealed(RecordVersion v) {
    Map<String, Object?> payload(Object? p, int kindVersion) => {
      for (final e in (p! as Map<String, Object?>).entries)
        if (!kLocalFields.contains(e.key))
          e.key: _number(v.kind, kindVersion, e.key, e.value),
    };
    Object? field(String name, Object? value) =>
        _number(v.kind, v.kindVersion, name, value);
    return {
      ...v.toMap(),
      'payload': payload(v.payload, v.kindVersion),
      if (v.aside.isNotEmpty)
        'aside': [
          for (final a in v.asides)
            {
              for (final e in _sealed(a).entries)
                if (!_notAside.contains(e.key)) e.key: e.value,
            },
        ],
      if (v.open.isNotEmpty)
        'open': {
          for (final MapEntry(key: part, value: choice) in v.open.entries)
            part: {
              'base': switch (choice.base) {
                final Map<String, Object?> b when part == kWholeRecord => {
                  for (final e in b.entries) e.key: field(e.key, e.value),
                },
                final other => field(part, other),
              },
              'sides': [
                for (final side in choice.sides)
                  part == kWholeRecord
                      ? {
                          ...side,
                          'payload': payload(
                            side['payload'],
                            side['kindVersion']! as int,
                          ),
                        }
                      : {...side, 'value': field(part, side['value'])},
              ],
            },
        },
    };
  }

  /// What [RecordVersion.ofSide] gives to one that was put aside.
  static const Set<String> _notAside = {
    'id',
    'form',
    'kind',
    'sourceRef',
    'recordedAt',
  };

  static Object? _number(String kind, int version, String name, Object? v) =>
      v is int &&
          lookupKind(kind, version)?.field(name)?.type ==
              PayloadFieldType.number
      ? v.toDouble()
      : v;

  /// Reads the opened content [sealed] of a row whose columns are given and
  /// already authenticated. The format was accepted by
  /// [SyncRecordFormat.classify].
  static RecordRead read({
    required String recordType,
    required String id,
    required int updatedAtMs,
    required int? deletedAtMs,
    required String deviceId,
    required Map<String, Object?> sealed,
  }) {
    const damaged = (state: null, refusal: SyncRefusal.tryAgain);
    if (sealed['id'] != id || sealed['deviceId'] != deviceId) return damaged;
    if (recordType == 'tombstone') {
      final d = _deletion(sealed);
      return d == null || d.deletedAt != updatedAtMs || deletedAtMs != d.at
          ? damaged
          : (state: d, refusal: null);
    }
    if (recordType != 'record' ||
        deletedAtMs != null ||
        sealed['updatedAt'] != updatedAtMs) {
      return damaged;
    }
    final RecordVersion v;
    final List<RecordVersion> all;
    try {
      v = RecordVersion.fromMap(sealed);
      all = [...v.candidates, ...v.asides];
      if (!all.every(_plain)) return damaged;
    } on FormatException {
      return damaged;
    }
    final form = recordSyncFormOf(v.form);
    // A form or version this app has no rule for: written by a newer one.
    if (form == null ||
        all
            .followedBy([v])
            .any((c) => !form.formats.containsKey(c.kindVersion))) {
      return (state: null, refusal: SyncRefusal.updateApp);
    }
    List<String> parts(RecordVersion c) =>
        switch (recordRuleOf(form, c.payload)) {
          RecordRule.value => const [kWholeRecord],
          RecordRule.parts => form.fields,
          _ => const [],
        };
    return !_plain(v) ||
            v.kind != anyRecordFormNamed(v.form)?.kind ||
            !all
                .followedBy([v])
                .every((c) => c.open.keys.every(parts(c).contains))
        ? damaged
        // Another phone's path or handle means nothing here.
        : (state: withLocalFields(v, const {}), refusal: null);
  }

  static bool _plain(RecordVersion v) {
    try {
      LocalDay.parse(v.localDay);
    } on FormatException {
      return false;
    }
    return isValidUtcOffsetMinutes(v.utcOffsetMinutes) && v.kindVersion >= 1;
  }

  static DeletedRecord? _deletion(Map<String, Object?> m) {
    final (id, at, by) = (m['id'], m['deletedAtEpochMs'], m['deviceId']);
    if (id is! String ||
        m['entityType'] != deletedType ||
        at is! int ||
        by is! String) {
      return null;
    }
    for (final name in ['sourceRef', 'mergedInto']) {
      if (m[name] is! String?) return null;
    }
    final Writings gone, over;
    try {
      gone = RecordVersion.writingsFrom(m['gone']);
      over = RecordVersion.writingsFrom(m['over']);
    } on FormatException {
      return null;
    }
    return DeletedRecord(
      id: id,
      deletedAt: at,
      deviceId: by,
      sourceRef: m['sourceRef'] as String?,
      gone: gone,
      over: over,
      mergedInto: m['mergedInto'] as String?,
      unknown: {
        for (final e in m.entries)
          if (!_deletionFields.contains(e.key)) e.key: e.value,
      },
    );
  }
}
