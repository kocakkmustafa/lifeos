/// L2-133: the copies an older app left on this phone, before the first
/// encrypted run weighs them.
///
/// The older app took the clock of the plain tables for UTC, so a copy it
/// pulled carries a time that is off by a zone. It also never pulled what
/// another phone stored after its last run. A copy without an unsent change is
/// therefore the version of its plain row or an older one, whatever its time
/// says: it takes the time of that version ([plainVersionTime]) or one just
/// before it, and no later edit or deletion loses to it.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/plain_sync_pages.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';

/// Account meta key: true once the copies of the older app have their times.
const String kSyncOldCopiesTimedMetaKey = 'syncOldCopiesTimed';

const _zones = Duration(hours: 26);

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
        row['updatedAtEpochMs'] is int &&
        (row['updatedAtEpochMs'] as int) <= lastSyncEpochMs;
    final copies = [
      for (final row in HiveService.readTrackers())
        if (isOldCopy(row)) (TrackerSyncGateWriter.trackers, '${row['id']}'),
      for (final row in HiveService.readTrackerEntries())
        if (isOldCopy(row)) (TrackerSyncGateWriter.entries, '${row['id']}'),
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
    for (final (box, id) in copies) {
      await runLocal(
        () => TrackerSyncGateWriter.retime(
          box,
          id,
          verify: checkCurrent,
          at: (row) => isOldCopy(row)
              ? oldCopyTime(row['updatedAtEpochMs'] as int, plain[id])
              : null,
        ),
      );
    }
  }
  await runLocal(
    () => HiveService.updateScopedMeta({kSyncOldCopiesTimedMetaKey: true}),
  );
}
