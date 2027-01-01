/// L2-131: the records whose encrypted send has not gone through yet.
///
/// The queue keeps the id and the kind of a record, never its content: what is
/// sent is read from the stored record at the moment of sending, with every
/// field this app does not know (L2-127). It is therefore no second copy of a
/// record, and losing it loses nothing: a run looks at every local record and
/// finds again what the server does not have.
///
/// What it is for: a record the server refuses does not stop the records behind
/// it, is not asked again every minute, and is not taken for a record another
/// device deleted when this device was away for long.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// Account-scoped meta key of the queue.
const String kSyncSendQueueMetaKey = 'syncSendQueue';

/// `syncStatus` when a run did everything it can and only records of a newer
/// app are left: no fault, nothing is asked again before the next run.
const String kSyncStatusUpdateApp = 'update_app';

/// Why a record waits. The names are stored; a name is never reused.
enum SyncSendReason {
  /// Changed while the run was sending; goes with the next run.
  later,

  /// The server holds the record in a format of a newer app: update the app.
  newerFormat,

  /// The server refused this one record.
  refused,

  /// What the server holds under this id could not be read.
  unreadable,

  /// The record on this device is damaged and cannot be put into its form.
  damaged,

  /// Other devices kept writing the record during all attempts.
  contention,

  /// The account has no room for it (L2-130). Deletions and what gets smaller
  /// go through meanwhile, and everything from other devices arrives.
  quota,

  /// This one record is larger than the server takes (L2-130). A shorter
  /// version of the person is tried at once.
  tooLarge;

  /// The server had this record, in a form this app could not read. When it is
  /// no longer there, it was deleted since; it is not "never sent".
  bool get wasOnServer => this == newerFormat || this == unreadable;

  /// The fixed code shown and logged for the reason; null: no fault.
  String? get errorCode => switch (this) {
    later || newerFormat => null,
    refused => kSyncErrConflict,
    unreadable => kSyncErrCrypto,
    damaged => kSyncErrStorage,
    contention => kSyncErrContention,
    quota => kSyncQuotaMessage,
    tooLarge => kSyncErrRecordTooLarge,
  };
}

/// The reason when [error] concerns only the record that was being sent; null
/// when it concerns the whole run (network, sign-in, root key, a stopped server,
/// or an answer this app does not know): then the run ends.
SyncSendReason? sendReasonOf(Object error) {
  if (error is EncryptedSyncContentionException) {
    return SyncSendReason.contention;
  }
  if (error is EncryptedSyncRowException) return SyncSendReason.unreadable;
  if (isSyncQuotaExceeded(error)) {
    return isSyncRecordTooLarge(error)
        ? SyncSendReason.tooLarge
        : SyncSendReason.quota;
  }
  if (error is PostgrestException) {
    final code = error.code ?? '';
    // SQLSTATE class 22: a value the server cannot store (an id that is no
    // uuid); class 23: a rule of the table (a record that was erased for good).
    // Not 23503: then the account itself is gone.
    if (code == '23503') return null;
    if (code.length == 5 && (code.startsWith('22') || code.startsWith('23'))) {
      return SyncSendReason.refused;
    }
    // One record that is too large.
    if (code == '413') return SyncSendReason.tooLarge;
  }
  return null;
}

/// One waiting record. [at] is the version that was tried: a newer one of the
/// person is tried at once.
final class SyncSendWait {
  const SyncSendWait({
    required this.kind,
    required this.at,
    required this.reason,
    this.tries = 0,
    this.nextTryAt = 0,
  });

  final String kind;
  final int at;
  final SyncSendReason reason;
  final int tries;
  final int nextTryAt;

  Map<String, Object> toMap() => {
    'kind': kind,
    'at': at,
    'reason': reason.name,
    'tries': tries,
    'next': nextTryAt,
  };

  static SyncSendWait? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final kind = raw['kind'];
    final at = raw['at'];
    final tries = raw['tries'];
    final next = raw['next'];
    if (kind is! String || at is! int) return null;
    return SyncSendWait(
      kind: kind,
      at: at,
      // A reason of another version of the app counts as a refusal: shown and
      // tried again, never dropped.
      reason:
          SyncSendReason.values.asNameMap()[raw['reason']] ??
          SyncSendReason.refused,
      tries: tries is int && tries > 0 ? tries : 0,
      nextTryAt: next is int ? next : 0,
    );
  }
}

/// The queue of the open account, read once per run and written back whole.
final class SyncSendQueue {
  SyncSendQueue(this._waiting);

  factory SyncSendQueue.read() {
    final raw = HiveService.readScopedMeta()[kSyncSendQueueMetaKey];
    return SyncSendQueue({
      if (raw is Map)
        for (final e in raw.entries)
          if (e.key is String)
            if (SyncSendWait.fromMap(e.value) case final wait?)
              e.key as String: wait,
    });
  }

  final Map<String, SyncSendWait> _waiting;

  /// A refusal is asked again after 2, 4, 8 … minutes, at the latest after this.
  static const Duration longestWait = Duration(hours: 6);

  /// For want of room the wait is shorter: room is also made by an erasure, by
  /// another device or by a higher limit, and nothing tells this device.
  static const Duration longestWaitForRoom = Duration(minutes: 30);

  Set<String> get ids => _waiting.keys.toSet();
  bool contains(String id) => _waiting.containsKey(id);
  SyncSendWait? operator [](String id) => _waiting[id];

  /// Whether a record waits of which it matters that the server no longer has
  /// it ([SyncSendReason.wasOnServer]).
  bool get asksForAbsence => _waiting.values.any((w) => w.reason.wasOnServer);
  bool has(SyncSendReason reason) =>
      _waiting.values.any((w) => w.reason == reason);

  /// The fixed code of the first record that waits because of a fault; a full
  /// account before all others, because the person can change that; a record
  /// that is too large after all others, because its sentence says that the
  /// rest goes on.
  String? get errorCode {
    if (has(SyncSendReason.quota)) return kSyncQuotaMessage;
    for (final w in _waiting.values) {
      if (w.reason == SyncSendReason.tooLarge) continue;
      final code = w.reason.errorCode;
      if (code != null) return code;
    }
    return has(SyncSendReason.tooLarge) ? kSyncErrRecordTooLarge : null;
  }

  /// Whether version [at] of the record is sent in a run at [now]. [manual]:
  /// the person asked for the sync, nothing waits then.
  bool isDue(String id, int at, {required int now, required bool manual}) {
    final wait = _waiting[id];
    if (wait == null || manual || wait.at != at) return true;
    // A clock that was set back must not stretch the wait.
    return now >= wait.nextTryAt ||
        wait.nextTryAt - now > longestWait.inMilliseconds;
  }

  void wait(
    String id, {
    required String kind,
    required int at,
    required SyncSendReason reason,
    required int now,
  }) {
    final before = _waiting[id];
    final tries = before != null && before.at == at ? before.tries + 1 : 1;
    // A newer format costs one question in each run and has no waiting time:
    // the update of the app may have come since.
    final waits = reason.errorCode != null;
    final minutes = tries < 9 ? 1 << tries : longestWait.inMinutes;
    final wait = Duration(minutes: minutes);
    final longest = reason == SyncSendReason.quota
        ? longestWaitForRoom
        : longestWait;
    _waiting[id] = SyncSendWait(
      kind: kind,
      at: at,
      reason: reason,
      tries: tries,
      nextTryAt: waits
          ? now + (wait < longest ? wait : longest).inMilliseconds
          : 0,
    );
  }

  void done(String id) => _waiting.remove(id);

  /// There is room again: what waited for it is asked in the next run.
  void roomFreed() {
    for (final MapEntry(:key, value: w) in _waiting.entries.toList()) {
      if (w.reason != SyncSendReason.quota) continue;
      _waiting[key] = SyncSendWait(kind: w.kind, at: w.at, reason: w.reason);
    }
  }

  /// Records that are no longer on this device have nothing to send.
  void keepOnly(Set<String> localIds) =>
      _waiting.removeWhere((id, _) => !localIds.contains(id));

  /// For [HiveService.updateScopedMeta]; an empty queue leaves an empty map.
  Map<String, Object> toMeta() => {
    for (final e in _waiting.entries) e.key: e.value.toMap(),
  };
}
