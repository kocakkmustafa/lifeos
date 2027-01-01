/// L2-127: the formats of encrypted sync records. Which kinds and versions this
/// app reads, how a refusal is told apart, and how fields this app does not
/// know survive pull, local save, edit and send.
///
/// A newer app that adds a field an older app must not drop raises the
/// version of its kind; an older app then refuses the record ("update the
/// app") and never writes over it. An optional field added without a new
/// version is kept: the pulled unknown keys are stored under [unknownKey] in
/// the local record and sent again with every later version of it.
library;

import 'package:lifeos/core/domain/category_models.dart' as models;
import 'package:lifeos/domain/write_gate/record_rules.dart';

/// Why a record was not applied. Each class asks for a different answer.
enum SyncRefusal {
  /// The record belongs to another account. Never shown, never applied.
  notYours,

  /// Written by a newer app (kind, format version or key this app does not
  /// know). Kept on the server, never written over; update the app to read it.
  updateApp,

  /// Unreadable now: changed or cut field, swapped envelope, missing column.
  /// Kept on the server and read again on the next sync.
  tryAgain,
}

abstract final class SyncRecordFormat {
  /// Local key under which the unknown fields of a pulled version are kept.
  /// Never a payload field itself: [wireMap] spreads its content back.
  static const String unknownKey = 'syncUnknown';

  /// The format version this app writes and reads, per record kind.
  ///
  /// The server refuses an update that lowers the version of a row, and a
  /// deletion is such an update: `tombstone` is never below another kind
  /// (L2-131). Whoever raises a kind raises it with that kind.
  static const Map<String, int> knownVersions = {
    'tracker': 1,
    'entry': 1,
    'plan': 1,
    'tombstone': 1,
  };

  /// The format of a sealed `record` (L2-230), a row of the record store.
  static const int recordFormat = 2;

  /// The format versions read once records travel: as [knownVersions], and
  /// beside them a `record` and the deletion of one, both in format 2. What a
  /// record is stands only inside the seal (`record_seal.dart`).
  static const Map<String, int> recordVersions = {
    'record': recordFormat,
    'tombstone': recordFormat,
  };

  /// Tracker fields that stay on the device (pin and target are per device).
  static const Set<String> trackerLocalFields = {
    'pinnedRank',
    'targetValue',
    'targetDirection',
    'aggregation',
  };

  /// Every top-level field this app understands, per kind: what the model
  /// writes plus the older names it still reads. A test fails when a model's
  /// `toMap()` gives a key that is not listed here.
  static const Map<String, Set<String>> knownFields = {
    'tracker': {
      'id',
      'title',
      'icon',
      'colorHex',
      'sortOrder',
      'isArchived',
      'pinnedRank',
      'targetValue',
      'targetDirection',
      'aggregation',
      'valueType',
      'unit',
      'scaleMin',
      'scaleMax',
      'deviceId',
      'createdAtEpochMs',
      'updatedAtEpochMs',
      'iconCodePoint',
      'orderIndex',
      'isDeleted',
    },
    'entry': {
      'id',
      'trackerId',
      'categoryId',
      'occurredAtEpochMs',
      'entryDateEpochMs',
      'dateEpochMs',
      'valueNum',
      'value',
      'valueBool',
      'valueText',
      'note',
      'meta',
      'createdAtEpochMs',
      'updatedAtEpochMs',
      'deviceId',
      'isDeleted',
    },
    'plan': {
      'id',
      'trackerId',
      'categoryId',
      'cadence',
      'title',
      'body',
      'deviceId',
      'createdAtEpochMs',
      'updatedAtEpochMs',
    },
    'tombstone': {'id', 'entityType', 'deletedAtEpochMs', 'deviceId'},
  };

  /// The refusal for a row's plain columns, before any key is asked for;
  /// null when this app can read the row's kind and version. [records]: the
  /// caller reads rows of the record store too; without it they are refused
  /// like every other row of a newer app.
  static SyncRefusal? classify({
    required String recordType,
    required int schemaVersion,
    bool records = false,
  }) {
    final known =
        (records ? recordVersions[recordType] : null) ??
        knownVersions[recordType];
    if (known == null || schemaVersion > known) return SyncRefusal.updateApp;
    // There never was a `record` in format 1.
    if (schemaVersion < (recordType == 'record' ? recordFormat : 1)) {
      return SyncRefusal.tryAgain;
    }
    return null;
  }

  /// The format a version of [form] is written in: the lowest that carries
  /// it, never below [onServer], the format its row has there. Null: not
  /// written, because this app does not sync the form or its version, or the
  /// row on the server is of a newer app.
  static int? writeFormat(String form, int kindVersion, {int? onServer}) {
    final needed = recordSyncFormOf(form)?.formats[kindVersion];
    if (needed == null) return null;
    if (onServer == null || onServer <= needed) return needed;
    return onServer <= recordFormat ? onServer : null;
  }

  /// The format a deletion is written in: that of the row it deletes, so that
  /// every app that could read the record can read its deletion. Null: that
  /// row is of a newer app and is never written over.
  static int? deletionFormat(String recordType, int rowFormat) =>
      classify(
            recordType: recordType,
            schemaVersion: rowFormat,
            records: true,
          ) ==
          null
      ? rowFormat
      : null;

  /// The top-level fields of [payload] that this app does not know for
  /// [kind]. An unknown kind has no known fields, so nothing is lost.
  static Map<String, dynamic> unknownFields(
    String kind,
    Map<String, dynamic> payload,
  ) {
    final known = knownFields[kind] ?? const <String>{};
    return <String, dynamic>{
      for (final e in payload.entries)
        if (!known.contains(e.key) && e.key != unknownKey) e.key: e.value,
    };
  }

  /// The local record a pulled [payload] becomes: the model's map [known]
  /// plus the unknown fields of that payload. A pulled version replaces the
  /// local one whole; nothing of the version it replaces is carried.
  static Map<String, dynamic> stored(
    String kind,
    Map<String, dynamic> known,
    Map<String, dynamic> payload,
  ) {
    final unknown = unknownFields(kind, payload);
    final out = Map<String, dynamic>.from(known)..remove(unknownKey);
    if (unknown.isNotEmpty) out[unknownKey] = unknown;
    return out;
  }

  /// A person's edit [next] keeps the unknown fields of the stored version
  /// [current]. A known field the edit leaves out stays out.
  static Map<String, dynamic> carryUnknown(
    Map<String, dynamic>? current,
    Map<String, dynamic> next,
  ) {
    final kept = current?[unknownKey];
    if (kept is! Map || kept.isEmpty || next.containsKey(unknownKey)) {
      return next;
    }
    return {...next, unknownKey: Map<String, dynamic>.from(kept)};
  }

  /// The payload sent for a stored record: its unknown fields first, then the
  /// model's [known] map over them (a known field always comes from the
  /// model). Also the local side of every order comparison, so that both
  /// sides are compared in the form the server holds.
  static Map<String, dynamic> wireMap(
    String kind,
    Map<String, dynamic> known,
    Map<String, dynamic>? storedRecord,
  ) {
    final kept = storedRecord?[unknownKey];
    final out = <String, dynamic>{
      if (kept is Map)
        for (final e in kept.entries)
          if (e.key is String &&
              !(knownFields[kind] ?? const <String>{}).contains(e.key))
            e.key as String: e.value,
      ...known,
    }..remove(unknownKey);
    if (kind == 'tracker') {
      out.removeWhere((k, _) => trackerLocalFields.contains(k));
    }
    return out;
  }

  /// [raw] with its kept unknown fields lifted beside the known ones (a
  /// stored field wins). A later version that learns one of those fields
  /// reads it from here, so updating the app loses nothing.
  static Map<String, dynamic> lifted(Map<String, dynamic> raw) {
    final kept = raw[unknownKey];
    if (kept is! Map || kept.isEmpty) return raw;
    return {
      for (final e in kept.entries)
        if (e.key is String) e.key as String: e.value,
      ...raw,
    };
  }

  /// [wireMap] of a stored tracker, entry or plan read from its own map.
  static Map<String, dynamic> wireOf(String kind, Map<String, dynamic> raw) {
    final map = lifted(raw);
    return wireMap(kind, switch (kind) {
      'tracker' => models.Tracker.fromMap(map).toMap(),
      'entry' => models.TrackerEntry.fromMap(map).toMap(),
      'plan' => models.TrackerPlan.fromMap(map).toMap(),
      _ => throw ArgumentError.value(kind, 'kind'),
    }, raw);
  }
}
