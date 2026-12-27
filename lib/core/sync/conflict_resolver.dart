import 'dart:convert';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/sync/models/conflict_audit.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/domain/write_gate/conflict_rules.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

class ResolutionResult {
  final TrackerEntry merged;
  final ConflictAudit? audit;
  final String strategy;
  final bool needsReview;

  const ResolutionResult({
    required this.merged,
    required this.audit,
    required this.strategy,
    required this.needsReview,
  });
}

/// Canonical, order-stable rendering of the fields that define a record.
String syncContentKey(TrackerEntry e) => syncContentKeyFromMap(e.toMap());

/// Canonical rendering of a record, used as the last tiebreak when two versions
/// carry the same timestamp and the same device.
///
/// JSON over a RECURSIVELY key-sorted copy, which closes three separate ways an
/// ad-hoc encoding gets this wrong — all three were found by review:
///
///   * nested ordering — an earlier version sorted only TOP-LEVEL keys and
///     interpolated values with '$k=${map[k]}'. Dart renders a Map in
///     INSERTION order, so `meta: {a:1, b:2}` and `meta: {b:2, a:1}` produced
///     different keys for the same record. Sorting has to be recursive or it
///     does not hold where records actually nest.
///   * null vs "null" — `join` rendered a null field and the literal string
///     "null" identically. JSON writes `null` and `"null"`.
///   * separator collisions — with a '|' join, valueText 'aa' + note 'bb|cc'
///     and valueText 'aa|bb' + note 'cc' produced the same key. JSON is
///     unambiguous by construction.
///
/// The later version counts as a whole, so nothing after this key would catch
/// such a collision.
///
/// L2-127: the key starts with the number of fields that carry a value
/// (zero-padded, so the text order is the number order). Of two versions with
/// the same time and author the one with MORE such fields wins; only at an
/// equal number does the JSON decide. A version that lost a field it could not
/// read (an older app) therefore never wins over the version that has it.
///
/// The excluded fields are bookkeeping about the sync attempt, not the record:
/// `updatedAtEpochMs` is the value being tied on, `deviceId` was already
/// compared, and `createdAtEpochMs` is not user-visible — so two rows differing
/// only in creation time compare equal and each device keeps its own, which is
/// the intended outcome.
String syncContentKeyFromMap(Map<String, dynamic> map) {
  final filtered = <String, dynamic>{
    for (final e in map.entries)
      if (!_bookkeeping.contains(e.key)) e.key: e.value,
  };
  final filled = filtered.values.where((v) => v != null).length;
  return '${filled.toString().padLeft(4, '0')}:'
      '${jsonEncode(_canonical(filtered))}';
}

const _bookkeeping = {'updatedAtEpochMs', 'createdAtEpochMs', 'deviceId'};

Object? _canonical(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    return {for (final k in keys) k: _canonical(value[k])};
  }
  if (value is List) return value.map(_canonical).toList();
  if (value is DateTime) return value.millisecondsSinceEpoch;
  return value;
}

/// Decides between the stored entry and the same entry from another device.
///
/// The rule is [decideConflict]: the later version counts as a whole. An
/// emptied field is not filled from the older version and tags are not joined;
/// both brought back what the person had removed, and the mixed record belonged
/// to neither device. The version that lost stays in the audit, complete.
class ConflictResolver {
  /// [lastSyncedAtEpochMs] only decides whether the person should look at it.
  /// [localChanged] and [remoteChanged] say it instead where the caller knows
  /// it without comparing clocks; [localUnsent]: the local version is nowhere
  /// else, so it is looked at whenever it loses. [localStored] and [remoteStored] are the two
  /// versions as they are stored, with the fields this app does not know.
  /// [localDeviceId] is not used: an answer that depends on the device that
  /// asks would differ between two devices.
  ResolutionResult resolveEntry({
    required TrackerEntry local,
    required TrackerEntry remote,
    required int lastSyncedAtEpochMs,
    required String localDeviceId,
    required bool remoteDeleted,
    bool? localChanged,
    bool? remoteChanged,
    bool localUnsent = false,
    Map<String, dynamic>? localStored,
    Map<String, dynamic>? remoteStored,
  }) {
    final incoming = remoteDeleted && !remote.isDeleted
        ? TrackerEntry.fromMap({...remote.toMap(), 'isDeleted': true})
        : remote;
    // The pull already refused rows of another account and matched the id.
    const owner = 'account';
    VersionFact fact(TrackerEntry e, bool? changed) => VersionFact(
      owner: owner,
      recordId: local.id,
      state: e.isDeleted ? VersionState.deleted : VersionState.live,
      updatedAtMs: e.updatedAtEpochMs,
      deviceId: e.deviceId ?? '',
      contentKey: syncContentKey(e),
      changed: changed ?? e.updatedAtEpochMs > lastSyncedAtEpochMs,
    );
    final decision = decideConflict(
      owner: owner,
      stored: Lookup.found(fact(local, localChanged)),
      incoming: Lookup.found(fact(incoming, remoteChanged)),
    );
    final takesRemote = decision.action == ConflictAction.take;
    final merged = takesRemote ? incoming : local;
    final review =
        decision.review || (localUnsent && takesRemote && decision.keepOther);
    final strategy = merged.isDeleted
        ? 'delete-wins'
        : review
        ? 'field-conflict'
        : 'auto-merge';
    return ResolutionResult(
      merged: merged,
      audit: decision.keepOther
          ? conflictAuditOf(
              kind: 'entry',
              id: local.id,
              local: localStored ?? local.toMap(),
              remote: remoteStored ?? incoming.toMap(),
              takesRemote: takesRemote,
              strategy: strategy,
              review: review,
            )
          : null,
      strategy: strategy,
      needsReview: review,
    );
  }
}

/// The record of two versions of one tracker, entry or plan ([kind]) of which
/// one lost. [local] and [remote] are the versions as they are stored; for a
/// deletion on the other device [remote] is its deletion mark.
ConflictAudit conflictAuditOf({
  required String kind,
  required String id,
  required Map<String, dynamic> local,
  required Map<String, dynamic> remote,
  required bool takesRemote,
  required String strategy,
  required bool review,
}) {
  final here = SyncRecordFormat.lifted(local);
  final there = SyncRecordFormat.lifted(remote);
  final deleted = remote.containsKey('deletedAtEpochMs');
  final deletion = deleted || local.containsKey('deletedAtEpochMs');
  return ConflictAudit(
    entityType: kind,
    entityId: id,
    detectedAtIso: DateTime.now().toIso8601String(),
    localUpdatedAtIso: _toIso(
      local['deletedAtEpochMs'] ?? local['updatedAtEpochMs'],
    ),
    remoteUpdatedAtIso: _toIso(
      remote[deleted ? 'deletedAtEpochMs' : 'updatedAtEpochMs'],
    ),
    strategyUsed: strategy,
    fieldDiffs: [
      if (!deletion)
        for (final field in {...here.keys, ...there.keys})
          if (!_bookkeeping.contains(field) &&
              field != SyncRecordFormat.unknownKey &&
              !(kind == 'tracker' &&
                  SyncRecordFormat.trackerLocalFields.contains(field)) &&
              jsonEncode(_canonical(here[field])) !=
                  jsonEncode(_canonical(there[field])))
            FieldDiff(
              field: field,
              localValue: here[field],
              remoteValue: there[field],
              mergedValue: takesRemote ? there[field] : here[field],
              resolvedBy: takesRemote ? 'remote' : 'local',
            ),
    ],
    chosenSide: takesRemote ? 'remote' : 'local',
    localSnapshot: local,
    remoteSnapshot: remote,
    needsReview: review,
  );
}

String? _toIso(Object? epochMs) {
  if (epochMs is! int || epochMs <= 0) return null;
  return DateTime.fromMillisecondsSinceEpoch(epochMs).toIso8601String();
}
