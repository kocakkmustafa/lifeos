/// L2-132: what one pull does with a version that loses. It is kept on this
/// device BEFORE the other version is written over it; when it cannot be kept,
/// nothing is written.
library;

import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/models/conflict_audit.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';

/// Account meta key: the server's number of the last change this device has
/// read. A later one written by another device is a change made since, whatever
/// the clocks of the two devices say.
const String kSyncSeenChangeMetaKey = 'syncSeenChange';

final class SyncConflicts {
  SyncConflicts({
    required this.deviceId,
    required this.lastRunAt,
    this.seenChange,
    SyncSendQueue? queue,
  }) : _queue = queue ?? SyncSendQueue({});

  /// Of the open account, for a pull whose time cursor is [cursorEpochMs].
  factory SyncConflicts.read(String deviceId, int cursorEpochMs) {
    final meta = HiveService.readScopedMeta();
    final seen = meta[kSyncSeenChangeMetaKey];
    return SyncConflicts(
      deviceId: deviceId,
      lastRunAt: guardCursorEpochMs(meta, cursorEpochMs),
      seenChange: seen is int ? seen : null,
      queue: SyncSendQueue.read(),
    );
  }

  final String deviceId;

  /// The last complete sync by the clock of this device.
  final int lastRunAt;
  final int? seenChange;
  final SyncSendQueue _queue;

  int total = 0;
  int autoMerged = 0;
  int deleteWins = 0;
  int manualNeeded = 0;

  /// Whether [local] is an edit of this device that the server did not get yet.
  bool changedHere(String id, Map<String, dynamic> local) {
    if (local['localSyncPending'] == true) return true;
    final author = local['deviceId'];
    if (author is String && author.isNotEmpty && author != deviceId) {
      return false;
    }
    final at = local['updatedAtEpochMs'];
    return at is! int ||
        at > lastRunAt ||
        _queue[id]?.at == at ||
        // The clock of this device was set back since: no time decides that.
        lastRunAt > DateTime.now().millisecondsSinceEpoch;
  }

  /// Whether another device wrote the version of [meta] since the last pull.
  bool changedThere(EncryptedSyncRecordMeta meta) =>
      _changedThere(meta.id, meta.change, meta.deviceId, meta.updatedAt);

  bool _changedThere(String id, int? change, String author, DateTime at) {
    // This device had an edit waiting because it could not read this version.
    final waited = _queue[id]?.reason;
    if (waited == SyncSendReason.newerFormat ||
        waited == SyncSendReason.unreadable) {
      return true;
    }
    final seen = seenChange;
    if (change == null || seen == null) {
      return at.millisecondsSinceEpoch > lastRunAt;
    }
    return change > seen && author != deviceId;
  }

  /// The record of a tracker or plan of which one version loses; null when
  /// both have the same content. [remote] is what would be stored here.
  ConflictAudit? auditOf(
    String kind, {
    required EncryptedSyncRecordMeta? meta,
    required Map<String, dynamic> local,
    required Map<String, dynamic> remote,
    required bool takesRemote,
  }) {
    final id = '${remote['id']}';
    final readable = isReadable(kind, local);
    if (readable &&
        syncContentKeyFromMap(SyncRecordFormat.wireOf(kind, local)) ==
            syncContentKeyFromMap(SyncRecordFormat.wireOf(kind, remote))) {
      return null;
    }
    return conflictAuditOf(
      kind: kind,
      id: id,
      // Pin and target stay on this device whichever version counts; with them
      // the same two versions would look new after each change of a pin.
      local: readable && kind == 'tracker'
          ? ({...local}..removeWhere(
              (field, _) => SyncRecordFormat.trackerLocalFields.contains(field),
            ))
          : local,
      remote: remote,
      takesRemote: takesRemote,
      strategy: readable ? 'later-wins' : 'damaged',
      review:
          !readable ||
          (changedHere(id, local) && (meta == null || changedThere(meta))),
    );
  }

  /// The record of a version deleted by another device; null when the server
  /// had it already: then exactly the version was deleted that the person saw.
  ConflictAudit? auditOfDeletion(
    String kind,
    Map<String, dynamic>? local,
    Map<String, dynamic> tombstone,
  ) {
    if (local == null) return null;
    final id = '${tombstone['id']}';
    if (!changedHere(id, local)) return null;
    return conflictAuditOf(
      kind: kind,
      id: id,
      local: local,
      remote: tombstone,
      takesRemote: true,
      strategy: 'delete-wins',
      review: true,
    );
  }

  /// The record of a version that came to the server after this run read it and
  /// that [sent] now replaces there; null when it is no change of another
  /// device. Nothing is written over it here, so no pull would keep it.
  ConflictAudit? auditOfReplaced(
    String id,
    Map<String, dynamic> sent,
    EncryptedSyncCandidate there,
  ) {
    final kind = there.row['record_type'];
    if (kind is! String || kind == 'tombstone') return null;
    final change = there.row['change_seq'];
    final EncryptedSyncVersion(deviceId: author, :updatedAt, :payload) =
        there.version;
    if (!_changedThere(id, change is int ? change : null, author, updatedAt)) {
      return null;
    }
    return conflictAuditOf(
      kind: kind,
      id: id,
      local: sent,
      remote: {...payload, 'deviceId': author},
      takesRemote: false,
      strategy: 'later-wins',
      review: true,
    );
  }

  /// A damaged row cannot be compared: the version of the server counts, and
  /// the row stays in the records as it was.
  static bool isReadable(String kind, Map<String, dynamic> local) {
    if (local['updatedAtEpochMs'] is! int?) return false;
    try {
      SyncRecordFormat.wireOf(kind, local);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Keeps [audit]; throws when that is not possible.
  Future<void> keep(ConflictAudit? audit, void Function() checkCurrent) async {
    if (audit == null) return;
    final row = audit.toMap();
    // Nothing of a record erased for good stays anywhere on this device. Asked
    // again afterwards: the erasure may have looked for copies meanwhile.
    if (ErasedRecordCopies.isCopyOfErased(row)) return;
    final added = await HiveService.appendConflictAudit(row);
    if (ErasedRecordCopies.isCopyOfErased(row)) {
      await HiveService.conflictAudits?.removeWhere((a) => a['id'] == audit.id);
      return;
    }
    checkCurrent();
    if (!added) return;
    total++;
    if (audit.strategyUsed == 'delete-wins') {
      deleteWins++;
    } else if (!audit.needsReview) {
      autoMerged++;
    }
    if (audit.needsReview) manualNeeded++;
    await HiveService.appendLog({
      'level': 'warn',
      'tag': 'sync',
      'message': 'Conflict detected',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {
        'kind': audit.entityType,
        'entryId': audit.entityId,
        'strategy': audit.strategyUsed,
        'needsReview': audit.needsReview,
      },
    });
  }

  Future<void> logSummary() async {
    if (total == 0) return;
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'sync',
      'message': 'Sync conflicts summary',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {
        'total': total,
        'autoMerged': autoMerged,
        'deleteWins': deleteWins,
        'manualNeeded': manualNeeded,
      },
    });
  }
}
