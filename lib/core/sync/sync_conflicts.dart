/// L2-132: what one pull does with a version that loses. It is kept on this
/// device BEFORE the other version is written over it; when it cannot be kept,
/// nothing is written.
library;

import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/bare_deletion.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/sync/encrypted_sync_payloads.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/models/conflict_audit.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_resync.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';

/// Account meta key: the server's number of the last change this device has
/// read. A later one written by another device is a change made since, whatever
/// the clocks of the two devices say.
const String kSyncSeenChangeMetaKey = 'syncSeenChange';

/// Account meta key: id → `updatedAt` of every tracker and plan the server had
/// when the last run ended. They carry no mark of an unsent change, and their
/// time alone cannot say it: a clock that was wrong for a while stamps an edit
/// before the run that came before it.
const String kSyncSentVersionsMetaKey = 'syncSentVersions';

final class SyncConflicts {
  SyncConflicts({
    required this.deviceId,
    required this.lastRunAt,
    this.seenChange,
    this.sentVersions,
    SyncSendQueue? queue,
  }) : _queue = queue ?? SyncSendQueue({});

  /// Of the open account, for a pull whose time cursor is [cursorEpochMs].
  factory SyncConflicts.read(String deviceId, int cursorEpochMs) {
    final meta = HiveService.readScopedMeta();
    final seen = meta[kSyncSeenChangeMetaKey];
    final sent = meta[kSyncSentVersionsMetaKey];
    return SyncConflicts(
      deviceId: deviceId,
      lastRunAt: guardCursorEpochMs(meta, cursorEpochMs),
      seenChange: seen is int ? seen : null,
      sentVersions: sent is Map ? Map<String, Object?>.from(sent) : null,
      queue: SyncSendQueue.read(),
    );
  }

  /// No id of a record; gone with the next complete run.
  static const String restoredMark = 'restored';

  final String deviceId;

  /// The last complete sync by the clock of this device.
  final int lastRunAt;
  final int? seenChange;

  /// Null before the first run that wrote it. After a backup file was restored
  /// it only holds [restoredMark]: nobody knows then which of its rows the
  /// server ever had.
  final Map<String, Object?>? sentVersions;
  final SyncSendQueue _queue;

  /// What [kSyncSentVersionsMetaKey] is after a complete run: everything that
  /// does not wait in [queue] and is not [held]; those keep the version they
  /// had there.
  static Map<String, int> sentNow(SyncSendQueue queue, Map<String, int> held) {
    final before = HiveService.readScopedMeta()[kSyncSentVersionsMetaKey];
    return {
      for (final row in [
        ...HiveService.readTrackers(),
        ...HiveService.readTrackerPlans(),
      ])
        if ((row['id'], row['updatedAtEpochMs']) case (
          final String id,
          final int at,
        ))
          if (!queue.contains(id) && !held.containsKey(id))
            id: at
          else if (before is Map && before[id] is int)
            id: before[id] as int,
    };
  }

  /// The ids this run has read from the server. [resumed]: it goes on after an
  /// interruption, so an earlier run has read some that are not named here.
  final arrived = <String>{};
  bool resumed = false;

  int total = 0;
  int autoMerged = 0;
  int deleteWins = 0;
  int manualNeeded = 0;

  /// Whether [local] is an edit of this device that the server did not get yet.
  bool changedHere(String kind, String id, Map<String, dynamic> local) {
    if (local['localSyncPending'] == true) return true;
    final author = local['deviceId'];
    if (author is String && author.isNotEmpty && author != deviceId) {
      return false;
    }
    final at = local['updatedAtEpochMs'];
    final sent = sentVersions;
    if (sent != null && kind != 'entry') return at is! int || sent[id] != at;
    return at is! int ||
        at > lastRunAt ||
        _queue[id]?.at == at ||
        // The clock of this device was set back since: no time decides that.
        lastRunAt > DateTime.now().millisecondsSinceEpoch;
  }

  /// Whether [local] is an edit the server does not have, as far as that is
  /// known without a clock: by its mark, by the send queue, or by the version
  /// the server had when the last run ended. Such an edit is nowhere else, so
  /// when it loses somebody has to see it, whoever wrote the other version and
  /// whenever: a clock that was ahead makes an older version the later one.
  bool unsentHere(String kind, String id, Map<String, dynamic> local) {
    final at = local['updatedAtEpochMs'];
    if (local['localSyncPending'] == true ||
        local[BareDeletion.contentHereOnlyKey] == true) {
      return true;
    }
    if (at is int && _queue[id]?.at == at) return true;
    final sent = sentVersions;
    // Before the first complete run only [arrived] is known to be there: a file
    // can have been restored before the person signed in.
    if (sent == null && lastRunAt <= 0 && !resumed && !arrived.contains(id)) {
      return true;
    }
    // Entries carry the mark, except those of a restored backup file.
    if (kind == 'entry')
      return at is! int || (sent?.containsKey(restoredMark) ?? false);
    // Whoever wrote it: a restored row can name an older phone of the person.
    if (sent != null) return at is! int || sent[id] != at;
    return changedHere(kind, id, local);
  }

  /// Whether another device wrote the version of [record] since the last pull.
  /// The author inside the envelope counts before the column beside it.
  bool changedThere(DecryptedSyncRecord record) => _changedThere(
    record.meta.id,
    record.meta.change,
    _authorOf(record.payload, record.meta.deviceId),
    record.meta.updatedAt,
  );

  static String _authorOf(Map<String, dynamic> payload, String column) =>
      switch (payload['deviceId']) {
        final String author when author.isNotEmpty => author,
        _ => column,
      };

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
    required DecryptedSyncRecord? record,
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
          (takesRemote && unsentHere(kind, id, local)) ||
          (changedHere(kind, id, local) &&
              (record == null || changedThere(record))),
    );
  }

  /// [remote] for a record that is not stored here, or its version kept beside
  /// when this device deleted the record later than that.
  ({Map<String, dynamic>? row, ConflictAudit? heldBack}) unlessDeletedHere(
    Map<String, dynamic> remote,
    DecryptedSyncRecord? record,
  ) => isDeletedHere(remote)
      ? (row: null, heldBack: auditOfHeldBack(record))
      : (row: remote, heldBack: null);

  /// The record of a version that is not taken in, because this device holds a
  /// later deletion of it that is still to be sent; null when it is no change
  /// of another device. Kept with the pull that reads it: afterwards the
  /// version counts as seen, and the send may break off before the deletion.
  ConflictAudit? auditOfHeldBack(DecryptedSyncRecord? record) {
    if (record == null) return null;
    final mark = HiveService.readTombstone(record.meta.id);
    if (mark == null || !changedThere(record)) return null;
    return conflictAuditOf(
      kind: record.meta.recordType,
      id: record.meta.id,
      local: mark,
      remote: {...record.payload, 'deviceId': record.meta.deviceId},
      takesRemote: false,
      strategy: 'delete-wins',
      review: true,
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
    if (isReadable(kind, local) &&
        !changedHere(kind, id, local) &&
        !unsentHere(kind, id, local) &&
        // What the person wrote under a tracker stays behind without it.
        !(kind == 'tracker' && hasRecordsUnder(id))) {
      return null;
    }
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

  /// Whether an entry or a plan hangs under the tracker [id].
  static bool hasRecordsUnder(String id) =>
      HiveService.readTrackerEntries().any(
        (e) =>
            (e['trackerId'] ?? e['categoryId']) == id && e['isDeleted'] != true,
      ) ||
      HiveService.readTrackerPlans().any(
        (p) => (p['trackerId'] ?? p['categoryId']) == id,
      );

  /// "Sync again" deletes [r], stored as [raw], because the server or its
  /// tracker says so: an edit that was not sent is kept to be looked at.
  Future<void> keepBeforeDeletion(
    ResyncLocal r,
    Map<String, dynamic>? raw,
    void Function() checkCurrent,
  ) {
    final parent = r.parentId;
    final mark =
        HiveService.readTombstone(r.id) ??
        (parent == null ? null : HiveService.readTombstone(parent));
    return keep(
      auditOfDeletion(r.kind.name, raw, {
        'deletedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
        ...?mark,
        'id': r.id,
      }),
      checkCurrent,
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
    if (!_changedThere(
      id,
      change is int ? change : null,
      _authorOf(payload, author),
      updatedAt,
    )) {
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

  /// Whether this device has the version of [at], so a plain row of that time
  /// says nothing new: another phone may have read its other times differently
  /// (L2-133).
  static bool hasVersion(String kind, String id, int at) {
    final local = kind == 'tracker'
        ? HiveService.readTracker(id)
        : HiveService.readEntry(id);
    return local != null &&
        local['updatedAtEpochMs'] == at &&
        isReadable(kind, local);
  }

  /// Whether this device has a later version than the one of [at].
  static bool hasLaterVersion(String kind, String id, int at) {
    final local = kind == 'tracker'
        ? HiveService.readTracker(id)
        : HiveService.readEntry(id);
    final here = local?['updatedAtEpochMs'];
    return here is int && here > at && isReadable(kind, local!);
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
    // Every ordinary change of another device replaces a version: no warning.
    if (!audit.needsReview) return;
    manualNeeded++;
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
