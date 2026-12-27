/// L2-133: the copies an older app left on this phone, before the first
/// encrypted run weighs them.
///
/// The older app took the clock of the plain tables for UTC, so a copy it
/// pulled carries a time that is off by a zone. It also never pulled what
/// another phone stored after its last run. A copy without an unsent change is
/// therefore the version of its plain row or an older one, whatever its time
/// says: it takes the time of that version ([plainVersionTime]) or one just
/// before it, and no later edit or deletion loses to it.
///
/// The cursor of the older app lies ahead where it held such a time, so a copy
/// before it can still be an edit nobody has sent. The log tells: its times are
/// those of this phone. An edit after the last good run keeps its time; one near
/// it, without a log or without a plain row gets the earlier time but counts as unsent, so it is
/// shown when it loses. A deletion never came from a plain row: its time is true.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/plain_sync_pages.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';

/// Account meta key: true once the copies of the older app have their times.
const String kSyncOldCopiesTimedMetaKey = 'syncOldCopiesTimed';

const _zones = Duration(hours: 26);

/// An edit made while a run was going may have missed it.
const _aRun = Duration(minutes: 5);

/// The end of the last good run by the clock of this phone; null: not known.
/// The newest is the first. A time after [now] is of a clock that was wrong.
int? lastGoodRunAt(List<Map<String, dynamic>> logs, int now) {
  for (final log in logs) {
    if (log['status'] != 'ok') continue;
    final at = log['at'];
    return at is int && at <= now ? at : null;
  }
  return null;
}

/// The time a copy of [at] gets. [plainAt]: [plainVersionTime] of its plain
/// row; null without one. Asked again with the answer, it says the same as long
/// as there is a plain row.
int oldCopyTime(int at, int? plainAt) {
  // Without a plain row nobody has a later version, but maybe a deletion.
  if (plainAt == null) return at - _zones.inMilliseconds;
  // Written in a zone between UTC-12 and UTC+14, a multiple of 15 minutes.
  final late = at - plainAt;
  final same =
      late >= 0 &&
      late <= _zones.inMilliseconds &&
      late % const Duration(minutes: 15).inMilliseconds == 0;
  return same ? plainAt : plainAt - 1;
}

/// Once per account, before anything is pulled. A kill in between repeats it.
Future<void> timeOldCopies(
  SupabaseClient client,
  String userId,
  int lastSyncEpochMs,
  void Function() checkCurrent,
  Future<void> Function(Future<void> Function() write) runLocal,
) async {
  final meta = HiveService.readScopedMeta();
  if (meta[kSyncOldCopiesTimedMetaKey] == true) return;
  // An encrypted run came to its end here: no copy of an older app is left.
  if (meta[kSyncRunAtMetaKey] is! int) {
    bool isOldCopy(Map<String, dynamic> row) =>
        row['localSyncPending'] != true &&
        row['isDeleted'] != true &&
        row['updatedAtEpochMs'] is int &&
        (row['updatedAtEpochMs'] as int) <= lastSyncEpochMs;
    final copies = [
      for (final row in HiveService.readTrackers())
        if (isOldCopy(row)) ('tracker', row),
      for (final row in HiveService.readTrackerEntries())
        if (isOldCopy(row)) ('entry', row),
    ];
    final plain = <String, int>{};
    if (copies.isNotEmpty) {
      for (final box in const ['trackers', 'tracker_entries']) {
        await for (final row in plainSyncPages(
          client,
          box,
          userId,
          checkCurrent,
          columns: 'id, user_id, updated_at',
        )) {
          plain['${row['id']}'] = plainVersionTime(
            row['updated_at']?.toString(),
          );
        }
      }
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastRun = lastGoodRunAt(HiveService.readSyncLogs(), now);
    final queue = SyncSendQueue.read();
    final times = <(String, String, int, int)>[];
    for (final (kind, row) in copies) {
      final id = '${row['id']}';
      final at = row['updatedAtEpochMs'] as int;
      // Done before a kill.
      if (queue[id]?.at == at) continue;
      final plainAt = plain[id];
      var time = oldCopyTime(at, plainAt);
      if (time != plainAt) {
        // Without a plain row another phone may have deleted it since.
        if (plainAt != null && lastRun != null && at > lastRun) time = at;
        if (lastRun == null || at > lastRun - _aRun.inMilliseconds) {
          queue.wait(
            id,
            kind: kind,
            at: time,
            reason: SyncSendReason.later,
            now: now,
          );
        }
      }
      if (time != at) times.add((kind, id, at, time));
    }
    // First what counts as unsent: a kill in between must not forget it.
    await runLocal(
      () =>
          HiveService.updateScopedMeta({kSyncSendQueueMetaKey: queue.toMeta()}),
    );
    for (final (kind, id, at, time) in times) {
      await runLocal(
        () => TrackerSyncGateWriter.retime(
          kind == 'tracker'
              ? TrackerSyncGateWriter.trackers
              : TrackerSyncGateWriter.entries,
          id,
          verify: checkCurrent,
          at: (row) =>
              isOldCopy(row) && row['updatedAtEpochMs'] == at ? time : null,
        ),
      );
    }
  }
  await runLocal(
    () => HiveService.updateScopedMeta({kSyncOldCopiesTimedMetaKey: true}),
  );
}
