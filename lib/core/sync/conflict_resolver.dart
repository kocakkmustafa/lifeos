import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/sync/models/conflict_audit.dart';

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

/// Deterministic winner for two versions of a record with the SAME timestamp.
///
/// Every input is a property of the two ROWS, never of the machine asking. That
/// is the whole requirement: both devices hold both rows, so both must compute
/// the same answer, or each keeps its own version and no later sync repairs it.
///
/// An earlier version compared the remote row against the RUNNING device's id
/// whenever the local row had none. That looks like a harmless fallback and is
/// not: each side substitutes a DIFFERENT value, so the comparison stops being
/// the same comparison. Measured divergence in two arrangements — both rows
/// missing a device id, and one row missing one. `?? ''` does not fix it
/// either: with both ids empty the rows are genuinely indistinguishable by
/// device, so the rule has to fall through to something that differs BETWEEN
/// THE ROWS. Content is the only such thing left.
///
/// Rows carrying identical content resolve to 'local' — at that point the two
/// sides hold the same data and the choice cannot be observed.
String syncTiebreak(TrackerEntry local, TrackerEntry remote) {
  final byDevice = (remote.deviceId ?? '').compareTo(local.deviceId ?? '');
  if (byDevice != 0) return byDevice > 0 ? 'remote' : 'local';

  final byContent = syncContentKey(remote).compareTo(syncContentKey(local));
  if (byContent != 0) return byContent > 0 ? 'remote' : 'local';
  return 'local';
}

/// Canonical, order-stable rendering of the fields that define a record.
///
/// Built from named scalars in a fixed order rather than from toMap(), because
/// `meta` is a nested map whose key order can differ between devices — which
/// would make the "same on both sides" property depend on insertion order.
String syncContentKey(TrackerEntry e) => [
      e.id,
      e.trackerId,
      e.occurredAt.millisecondsSinceEpoch,
      e.entryDate.millisecondsSinceEpoch,
      e.valueNum,
      e.valueBool,
      e.valueText,
      e.note,
      e.isDeleted,
    ].join('|');

/// Canonical rendering of an arbitrary record map, for the same tiebreak on
/// code paths that do not build a [TrackerEntry].
///
/// Keys are SORTED, not taken in insertion order: two devices can serialise the
/// same record with different key orders, and a tiebreak that depends on that
/// is not the same comparison on both sides — which is the entire failure this
/// exists to prevent. Volatile bookkeeping fields are excluded so the key
/// describes the record rather than the sync attempt.
String syncContentKeyFromMap(Map<String, dynamic> map) {
  const ignored = {'updatedAtEpochMs', 'createdAtEpochMs', 'deviceId'};
  final keys = map.keys.where((k) => !ignored.contains(k)).toList()..sort();
  return keys.map((k) => '$k=${map[k]}').join('|');
}

class ConflictResolver {
  ResolutionResult resolveEntry({
    required TrackerEntry local,
    required TrackerEntry remote,
    required int lastSyncedAtEpochMs,
    required String localDeviceId,
    required bool remoteDeleted,
  }) {
    final localUpdated = local.updatedAtEpochMs;
    final remoteUpdated = remote.updatedAtEpochMs;
    final localFresh = localUpdated > lastSyncedAtEpochMs;
    final remoteFresh = remoteUpdated > lastSyncedAtEpochMs;
    final resolvedAtIso = DateTime.now().toIso8601String();
    final localSnapshot = local.toMap();
    final remoteSnapshot = remote.toMap();

    final isLocalDeleted = local.isDeleted;
    final isRemoteDeleted = remoteDeleted || remote.isDeleted;
    if (isLocalDeleted || isRemoteDeleted) {
      final merged =
          _deletedMerge(local, remote, localDeviceId, isLocalDeleted);
      final audit = ConflictAudit(
        entityId: local.id,
        detectedAtIso: resolvedAtIso,
        localUpdatedAtIso: _toIso(localUpdated),
        remoteUpdatedAtIso: _toIso(remoteUpdated),
        strategyUsed: 'delete-wins',
        fieldDiffs: const [],
        chosenSide: isLocalDeleted ? 'local' : 'remote',
        localSnapshot: localSnapshot,
        remoteSnapshot: remoteSnapshot,
        mergedSnapshot: merged.toMap(),
        needsReview: !isLocalDeleted || !isRemoteDeleted,
      );
      return ResolutionResult(
        merged: merged,
        audit: audit,
        strategy: 'delete-wins',
        needsReview: true,
      );
    }

    final diffs = <FieldDiff>[];
    bool hasConflict = false;

    String? trackerId = _mergeField(
      field: 'trackerId',
      localValue: local.trackerId,
      remoteValue: remote.trackerId,
      localFresh: localFresh,
      remoteFresh: remoteFresh,
      diffs: diffs,
      conflict: () => hasConflict = true,
      choose: () => _chooseSide(local, remote, localDeviceId),
    );

    DateTime occurredAt = _mergeDate(
      field: 'occurredAt',
      localValue: local.occurredAt,
      remoteValue: remote.occurredAt,
      localFresh: localFresh,
      remoteFresh: remoteFresh,
      diffs: diffs,
      conflict: () => hasConflict = true,
      choose: () => _chooseSide(local, remote, localDeviceId),
    );

    DateTime entryDate = _mergeDate(
      field: 'entryDate',
      localValue: local.entryDate,
      remoteValue: remote.entryDate,
      localFresh: localFresh,
      remoteFresh: remoteFresh,
      diffs: diffs,
      conflict: () => hasConflict = true,
      choose: () => _chooseSide(local, remote, localDeviceId),
    );

    final valueNum = _mergeNum(
      field: 'valueNum',
      localValue: local.valueNum,
      remoteValue: remote.valueNum,
      localFresh: localFresh,
      remoteFresh: remoteFresh,
      diffs: diffs,
      conflict: () => hasConflict = true,
      choose: () => _chooseSide(local, remote, localDeviceId),
    );

    final valueBool = _mergeBool(
      field: 'valueBool',
      localValue: local.valueBool,
      remoteValue: remote.valueBool,
      localFresh: localFresh,
      remoteFresh: remoteFresh,
      diffs: diffs,
      conflict: () => hasConflict = true,
      choose: () => _chooseSide(local, remote, localDeviceId),
    );

    final valueText = _mergeText(
      field: 'valueText',
      localValue: local.valueText,
      remoteValue: remote.valueText,
      localFresh: localFresh,
      remoteFresh: remoteFresh,
      diffs: diffs,
      conflict: () => hasConflict = true,
      choose: () => _chooseSide(local, remote, localDeviceId),
    );

    final note = _mergeNote(
      field: 'note',
      localValue: local.note,
      remoteValue: remote.note,
      localFresh: localFresh,
      remoteFresh: remoteFresh,
      diffs: diffs,
      conflict: () => hasConflict = true,
      choose: () => _chooseSide(local, remote, localDeviceId),
    );

    final tags = _mergeTags(local.meta, remote.meta, diffs);

    final chosenSide = _chooseSide(local, remote, localDeviceId);
    final updatedAt = _max(localUpdated, remoteUpdated);
    final createdAt = _min(local.createdAtEpochMs, remote.createdAtEpochMs);

    final merged = TrackerEntry(
      id: local.id,
      trackerId: trackerId ?? local.trackerId,
      occurredAt: occurredAt,
      entryDate: DateTime(entryDate.year, entryDate.month, entryDate.day),
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: _mergeMeta(local.meta, remote.meta, tags),
      createdAtEpochMs: createdAt,
      updatedAtEpochMs: updatedAt,
      deviceId: chosenSide == 'remote' ? remote.deviceId : localDeviceId,
      isDeleted: false,
    );

    if (!hasConflict && diffs.isEmpty) {
      return ResolutionResult(
        merged: merged,
        audit: null,
        strategy: 'auto-merge',
        needsReview: false,
      );
    }

    final strategy = hasConflict ? 'field-conflict' : 'auto-merge';
    final audit = ConflictAudit(
      entityId: local.id,
      detectedAtIso: resolvedAtIso,
      localUpdatedAtIso: _toIso(localUpdated),
      remoteUpdatedAtIso: _toIso(remoteUpdated),
      strategyUsed: strategy,
      fieldDiffs: diffs,
      chosenSide: hasConflict ? 'merged' : chosenSide,
      localSnapshot: localSnapshot,
      remoteSnapshot: remoteSnapshot,
      mergedSnapshot: merged.toMap(),
      needsReview: hasConflict,
    );
    return ResolutionResult(
      merged: merged,
      audit: audit,
      strategy: strategy,
      needsReview: hasConflict,
    );
  }

  TrackerEntry _deletedMerge(
    TrackerEntry local,
    TrackerEntry remote,
    String localDeviceId,
    bool keepLocal,
  ) {
    final base = keepLocal ? local : remote;
    final updatedAt = _max(local.updatedAtEpochMs, remote.updatedAtEpochMs);
    return TrackerEntry(
      id: base.id,
      trackerId: base.trackerId,
      occurredAt: base.occurredAt,
      entryDate: base.entryDate,
      valueNum: base.valueNum,
      valueBool: base.valueBool,
      valueText: base.valueText,
      note: base.note,
      meta: base.meta,
      createdAtEpochMs: _min(local.createdAtEpochMs, remote.createdAtEpochMs),
      updatedAtEpochMs: updatedAt,
      deviceId: localDeviceId,
      isDeleted: true,
    );
  }

  /// Picks a winner for one field.
  ///
  /// The tiebreak compares the two ROWS' authoring devices, not the remote row
  /// against the machine this code happens to be running on. That distinction
  /// is the difference between converging and diverging forever:
  /// [resolveEntry] sets `merged.deviceId = remote.deviceId` whenever the
  /// remote side wins, so after any sync the local row carries another
  /// device's id — `local.deviceId == localDeviceId` is a starting condition,
  /// not the steady state. Comparing against [localDeviceId] made the rule
  /// asymmetric as soon as a third device had touched the record: each side
  /// kept its own value, both believed the conflict resolved, and no later
  /// sync repaired it. Found by independent review, 2026-08-19, and
  /// reproduced before this change.
  ///
  /// [localDeviceId] is still taken so a local row that has never been written
  /// (null deviceId) has a stable identity to compare with.
  String _chooseSide(
    TrackerEntry local,
    TrackerEntry remote,
    String localDeviceId,
  ) {
    if (remote.updatedAtEpochMs > local.updatedAtEpochMs) return 'remote';
    if (remote.updatedAtEpochMs < local.updatedAtEpochMs) return 'local';
    return syncTiebreak(local, remote);
  }

  String? _mergeField({
    required String field,
    required String localValue,
    required String remoteValue,
    required bool localFresh,
    required bool remoteFresh,
    required List<FieldDiff> diffs,
    required void Function() conflict,
    required String Function() choose,
  }) {
    if (localValue == remoteValue) return localValue;
    if (localValue.trim().isEmpty) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: remoteValue,
        resolvedBy: 'remote',
      ));
      return remoteValue;
    }
    if (remoteValue.trim().isEmpty) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: localValue,
        resolvedBy: 'local',
      ));
      return localValue;
    }
    final side = _resolveSide(localFresh, remoteFresh, choose);
    if (localFresh == remoteFresh) {
      conflict();
    }
    diffs.add(FieldDiff(
      field: field,
      localValue: localValue,
      remoteValue: remoteValue,
      mergedValue: side == 'remote' ? remoteValue : localValue,
      resolvedBy: side,
    ));
    return side == 'remote' ? remoteValue : localValue;
  }

  DateTime _mergeDate({
    required String field,
    required DateTime localValue,
    required DateTime remoteValue,
    required bool localFresh,
    required bool remoteFresh,
    required List<FieldDiff> diffs,
    required void Function() conflict,
    required String Function() choose,
  }) {
    if (localValue == remoteValue) return localValue;
    final side = _resolveSide(localFresh, remoteFresh, choose);
    if (localFresh == remoteFresh) {
      conflict();
    }
    diffs.add(FieldDiff(
      field: field,
      localValue: localValue.toIso8601String(),
      remoteValue: remoteValue.toIso8601String(),
      mergedValue: side == 'remote'
          ? remoteValue.toIso8601String()
          : localValue.toIso8601String(),
      resolvedBy: side,
    ));
    return side == 'remote' ? remoteValue : localValue;
  }

  double? _mergeNum({
    required String field,
    required double? localValue,
    required double? remoteValue,
    required bool localFresh,
    required bool remoteFresh,
    required List<FieldDiff> diffs,
    required void Function() conflict,
    required String Function() choose,
  }) {
    if (localValue == remoteValue) return localValue;
    if (localValue == null) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: remoteValue,
        resolvedBy: 'remote',
      ));
      return remoteValue;
    }
    if (remoteValue == null) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: localValue,
        resolvedBy: 'local',
      ));
      return localValue;
    }
    final side = _resolveSide(localFresh, remoteFresh, choose);
    if (localFresh == remoteFresh) {
      conflict();
    }
    diffs.add(FieldDiff(
      field: field,
      localValue: localValue,
      remoteValue: remoteValue,
      mergedValue: side == 'remote' ? remoteValue : localValue,
      resolvedBy: side,
    ));
    return side == 'remote' ? remoteValue : localValue;
  }

  bool? _mergeBool({
    required String field,
    required bool? localValue,
    required bool? remoteValue,
    required bool localFresh,
    required bool remoteFresh,
    required List<FieldDiff> diffs,
    required void Function() conflict,
    required String Function() choose,
  }) {
    if (localValue == remoteValue) return localValue;
    if (localValue == null) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: remoteValue,
        resolvedBy: 'remote',
      ));
      return remoteValue;
    }
    if (remoteValue == null) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: localValue,
        resolvedBy: 'local',
      ));
      return localValue;
    }
    final side = _resolveSide(localFresh, remoteFresh, choose);
    if (localFresh == remoteFresh) {
      conflict();
    }
    diffs.add(FieldDiff(
      field: field,
      localValue: localValue,
      remoteValue: remoteValue,
      mergedValue: side == 'remote' ? remoteValue : localValue,
      resolvedBy: side,
    ));
    return side == 'remote' ? remoteValue : localValue;
  }

  String? _mergeText({
    required String field,
    required String? localValue,
    required String? remoteValue,
    required bool localFresh,
    required bool remoteFresh,
    required List<FieldDiff> diffs,
    required void Function() conflict,
    required String Function() choose,
  }) {
    if ((localValue ?? '') == (remoteValue ?? '')) return localValue;
    final localText = (localValue ?? '').trim();
    final remoteText = (remoteValue ?? '').trim();
    if (localText.isEmpty) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: remoteValue,
        resolvedBy: 'remote',
      ));
      return remoteValue;
    }
    if (remoteText.isEmpty) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: localValue,
        resolvedBy: 'local',
      ));
      return localValue;
    }
    if (localText.contains(remoteText)) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: localValue,
        resolvedBy: 'local',
      ));
      return localValue;
    }
    if (remoteText.contains(localText)) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: remoteValue,
        resolvedBy: 'remote',
      ));
      return remoteValue;
    }
    final side = _resolveSide(localFresh, remoteFresh, choose);
    if (localFresh == remoteFresh) {
      conflict();
    }
    diffs.add(FieldDiff(
      field: field,
      localValue: localValue,
      remoteValue: remoteValue,
      mergedValue: side == 'remote' ? remoteValue : localValue,
      resolvedBy: side,
    ));
    return side == 'remote' ? remoteValue : localValue;
  }

  String? _mergeNote({
    required String field,
    required String? localValue,
    required String? remoteValue,
    required bool localFresh,
    required bool remoteFresh,
    required List<FieldDiff> diffs,
    required void Function() conflict,
    required String Function() choose,
  }) {
    if ((localValue ?? '') == (remoteValue ?? '')) return localValue;
    final localText = (localValue ?? '').trim();
    final remoteText = (remoteValue ?? '').trim();
    if (localText.isEmpty) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: remoteValue,
        resolvedBy: 'remote',
      ));
      return remoteValue;
    }
    if (remoteText.isEmpty) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: localValue,
        resolvedBy: 'local',
      ));
      return localValue;
    }
    if (localText.contains(remoteText)) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: localValue,
        resolvedBy: 'local',
      ));
      return localValue;
    }
    if (remoteText.contains(localText)) {
      diffs.add(FieldDiff(
        field: field,
        localValue: localValue,
        remoteValue: remoteValue,
        mergedValue: remoteValue,
        resolvedBy: 'remote',
      ));
      return remoteValue;
    }
    final side = _resolveSide(localFresh, remoteFresh, choose);
    if (localFresh == remoteFresh) {
      conflict();
    }
    diffs.add(FieldDiff(
      field: field,
      localValue: localValue,
      remoteValue: remoteValue,
      mergedValue: side == 'remote' ? remoteValue : localValue,
      resolvedBy: side,
    ));
    return side == 'remote' ? remoteValue : localValue;
  }

  List<String> _mergeTags(
    Map<String, dynamic>? localMeta,
    Map<String, dynamic>? remoteMeta,
    List<FieldDiff> diffs,
  ) {
    final localTags = _readTags(localMeta);
    final remoteTags = _readTags(remoteMeta);
    if (localTags.isEmpty && remoteTags.isEmpty) return const [];
    final merged = {...localTags, ...remoteTags}.toList()..sort();
    if (localTags.toString() != remoteTags.toString()) {
      diffs.add(FieldDiff(
        field: 'tags',
        localValue: localTags,
        remoteValue: remoteTags,
        mergedValue: merged,
        resolvedBy: 'merged',
      ));
    }
    return merged;
  }

  Map<String, dynamic>? _mergeMeta(
    Map<String, dynamic>? localMeta,
    Map<String, dynamic>? remoteMeta,
    List<String> mergedTags,
  ) {
    final next = <String, dynamic>{};
    if (localMeta != null) next.addAll(localMeta);
    if (remoteMeta != null) next.addAll(remoteMeta);
    if (mergedTags.isNotEmpty) {
      next['tags'] = mergedTags;
    }
    return next.isEmpty ? null : next;
  }

  Set<String> _readTags(Map<String, dynamic>? meta) {
    if (meta == null) return {};
    final raw = meta['tags'];
    if (raw is List) {
      return raw.map((e) => e.toString()).toSet();
    }
    if (raw is String) {
      return raw
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet();
    }
    return {};
  }

  int _max(int a, int b) => a > b ? a : b;
  int _min(int a, int b) => a < b ? a : b;

  String _resolveSide(
    bool localFresh,
    bool remoteFresh,
    String Function() choose,
  ) {
    if (localFresh && !remoteFresh) return 'local';
    if (remoteFresh && !localFresh) return 'remote';
    return choose();
  }

  String? _toIso(int epochMs) {
    if (epochMs <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(epochMs).toIso8601String();
  }
}
