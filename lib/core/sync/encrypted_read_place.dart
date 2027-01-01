/// Where a sync run starts to read the encrypted records.
///
/// The server numbers every change of an account (`change_seq`), a later change
/// always higher. After a complete run this device knows of every record of the
/// server up to a number: it is stored here, or it is known to be unsent. The
/// next run therefore reads only what came after that number, and a record that
/// did not arrive and was not changed here is on the server as it is here.
///
/// The place moves only with a complete run. A run that broke off is weighed
/// again from the same place, and the place never passes a row this app had to
/// refuse. When anything says that the knowledge no longer holds, there is no
/// place and everything is read, as on a new device: after a restored backup
/// file (`SyncConflicts.restoredMark` takes the place with it), on another
/// device, when the stored rows or the time of the last run are not those that
/// run left, after a long absence, when the person asks for a sync, and once in
/// [kReadAllEvery] in any case.
library;

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_pull_place.dart';
import 'package:lifeos/core/sync/encrypted_sync_sender.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';

/// Everything is read again at the latest after this time. It finds what no
/// number tells: a row the server lost, or one numbered below the place after
/// its clock stepped back. Well below [kSyncOfflineGuardThreshold], so a
/// deletion the server has forgotten is weighed against the whole account.
const Duration kReadAllEvery = Duration(days: 7);

final class EncryptedReadPlace {
  const EncryptedReadPlace._(
    this.after,
    this.allReadAt,
    this._runAt,
    this._deviceId,
    this._sent,
  );

  /// The number up to which everything is known.
  final int after;
  final int allReadAt;
  final int _runAt;
  final String _deviceId;
  final Map<Object?, Object?> _sent;

  // Beside the ids in [kSyncSentVersionsMetaKey]: written with them in one
  // write at the end of a complete run, and gone with them.
  static const String _after = 'readUpTo';
  static const String _allAt = 'allReadAt';
  static const String _run = 'runAt';
  static const String _entries = 'entries';
  static const String _sentEntries = 'sentEntries';
  static const String _device = 'device';
  static String _deleted(String id) => 'deleted:$id';

  static bool _isId(Object? key) =>
      key is String &&
      key != SyncConflicts.restoredMark &&
      !const {
        _after,
        _allAt,
        _run,
        _entries,
        _sentEntries,
        _device,
      }.contains(key) &&
      !key.startsWith(_deleted(''));

  static int _numberOf(String deviceId) => int.parse(
    SyncEnvelope.hashPayload({'device': deviceId}).substring(0, 12),
    radix: 16,
  );

  static Map<Object?, Object?> _stored() {
    final raw = HiveService.readScopedMeta()[kSyncSentVersionsMetaKey];
    return raw is Map ? raw : const {};
  }

  /// The place of the open account; null: everything has to be read. A place
  /// that no longer holds is forgotten first, so that a full reading that is
  /// interrupted goes on as one. [readAll]: whatever is stored. [write] runs the
  /// local write in the run.
  static Future<EncryptedReadPlace?> open({
    required bool readAll,
    required String deviceId,
    required int cursorEpochMs,
    required int nowEpochMs,
    required Future<void> Function(Future<void> Function() action) write,
  }) async {
    final sent = _stored();
    final after = sent[_after], allAt = sent[_allAt], runAt = sent[_run];
    if (after is! int) return null;
    final meta = HiveService.readScopedMeta();
    final holds =
        !readAll &&
        allAt is int &&
        nowEpochMs >= allAt &&
        nowEpochMs - allAt < kReadAllEvery.inMilliseconds &&
        runAt is int &&
        meta[kSyncRunAtMetaKey] == runAt &&
        !isOfflineBeyondTombstoneRetention(
          lastSyncEpochMs: guardCursorEpochMs(meta, cursorEpochMs),
          nowEpochMs: nowEpochMs,
        ) &&
        sent[_device] == _numberOf(deviceId) &&
        !_differs(sent);
    if (holds) {
      return EncryptedReadPlace._(after, allAt, runAt, deviceId, sent);
    }
    await write(forget);
    return null;
  }

  static Map<String, int> _count() {
    final entries = HiveService.readTrackerEntries();
    return {
      _entries: entries.length,
      _sentEntries: entries.where((e) => e['localSyncPending'] != true).length,
    };
  }

  /// The numbers of entries after a run has changed them itself.
  static Future<void> recount() async {
    final sent = _stored(), now = _count();
    if (!sent.containsKey(_after) ||
        now.entries.every((e) => sent[e.key] == e.value)) {
      return;
    }
    await HiveService.updateScopedMeta({
      kSyncSentVersionsMetaKey: {...sent, ...now},
    });
  }

  /// Whether rows are gone that nobody deleted, or entries came that carry no
  /// mark of being unsent and that no run has brought.
  static bool _differs(Map<Object?, Object?> sent) {
    final entries = sent[_entries], unmarked = sent[_sentEntries];
    final now = _count();
    return entries is! int ||
        unmarked is! int ||
        now[_entries]! < entries ||
        now[_sentEntries]! > unmarked ||
        sent.keys
            .where(_isId)
            .cast<String>()
            .any(
              (id) =>
                  HiveService.readTracker(id) == null &&
                  HiveService.readTrackerPlan(id) == null &&
                  HiveService.readTombstone(id) == null &&
                  !HiveService.isPermanentlyErased(id),
            );
  }

  /// The next run reads everything from the first number on.
  static Future<void> forget() {
    final sent = _stored();
    return HiveService.updateScopedMeta({
      if (sent.containsKey(_after))
        kSyncSentVersionsMetaKey: {
          for (final MapEntry(:key, :value) in sent.entries)
            if (_isId(key) || key == SyncConflicts.restoredMark) key: value,
        },
      kEncryptedPullAfterMetaKey: null,
      kEncryptedPullRefusedMetaKey: null,
    });
  }

  /// Whether the server had this very version when the last complete run ended.
  /// Only for a record that did not arrive since and does not wait in the send
  /// queue. An entry carries the mark of an unsent change itself; one of this
  /// device that is later than that run is asked for all the same.
  bool has(SyncSendRecord record) => switch (record.kind) {
    'entry' =>
      !record.pending && (record.at < _runAt || record.deviceId != _deviceId),
    'tombstone' => _sent[_deleted(record.id)] == record.at,
    _ => _sent[record.id] == record.at,
  };

  /// What is kept beside the sent versions after a complete run that has read
  /// up to [readUpTo] (null: not known, the next run reads everything).
  /// [dealtWith] says whether the run has sent or found this deletion there: one
  /// made while it was ending is still to be sent.
  static Map<String, int> next({
    required int? readUpTo,
    required int allReadAt,
    required int runAt,
    required String deviceId,
    required bool Function(SyncSendRecord deletion) dealtWith,
  }) => readUpTo == null
      ? const {}
      : {
          _after: readUpTo,
          _allAt: allReadAt,
          _device: _numberOf(deviceId),
          _run: runAt,
          ..._count(),
          for (final raw in HiveService.readTombstones())
            if (SyncSendRecord.tombstone(raw) case final deletion?)
              if (dealtWith(deletion)) _deleted(deletion.id): deletion.at,
        };
}
