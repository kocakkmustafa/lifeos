/// The records of the open account as "sync again" weighs them (moved out of
/// `sync_service.dart`, which has a line limit).
library;

import 'package:lifeos/core/domain/category_models.dart' as models;
import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/sync/sync_resync.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';

/// Yerel kayıtların karar özeti (izleyici/bitki/plan) + kimlik → tür.
/// L2-131: a record in the send queue is an unsent change, also when the last
/// sync is later than its edit: "not on the server" means never sent.
List<ResyncLocal> resyncLocals() {
  final waiting = SyncSendQueue.read().ids;
  return [
    for (final raw in HiveService.readTrackers())
      () {
        final t = models.Tracker.fromMap(raw);
        return ResyncLocal(
          id: t.id,
          kind: ResyncKind.tracker,
          updatedAtEpochMs: t.updatedAtEpochMs,
          pendingLocalChange: waiting.contains(t.id),
        );
      }(),
    for (final raw in HiveService.readTrackerEntries())
      () {
        final e = models.TrackerEntry.fromMap(raw);
        return ResyncLocal(
          id: e.id,
          kind: ResyncKind.entry,
          updatedAtEpochMs: e.updatedAtEpochMs,
          // A restored entry waits without the mark (L2-130).
          pendingLocalChange:
              raw['localSyncPending'] == true || waiting.contains(e.id),
          parentId: e.trackerId,
        );
      }(),
    for (final raw in HiveService.readTrackerPlans())
      () {
        final p = models.TrackerPlan.fromMap(raw);
        return ResyncLocal(
          id: p.id,
          kind: ResyncKind.plan,
          updatedAtEpochMs: p.updatedAtEpochMs,
          pendingLocalChange: waiting.contains(p.id),
          parentId: p.trackerId,
        );
      }(),
  ];
}

/// Kaydın şu anki özeti (silmeden hemen önce yeniden okunur).
ResyncLocal? freshResyncLocal(ResyncLocal r) {
  for (final f in resyncLocals()) {
    if (f.id == r.id) return f;
  }
  return null;
}

Map<String, dynamic>? resyncRowOf(ResyncLocal r) => switch (r.kind) {
  ResyncKind.tracker => HiveService.readTracker(r.id),
  ResyncKind.entry => HiveService.readEntry(r.id),
  ResyncKind.plan => HiveService.readTrackerPlan(r.id),
};

/// Yedek geçmişi: son 3 çalıştırma tutulur; yenisi eskisini ezmez. Aynı
/// çalıştırma kendi girdisini günceller (silmeden önce genişletilir).
Future<void> keepResyncBackup(
  String runId,
  Map<String, Map<String, dynamic>> raws,
  Map<String, ResyncLocal> byId,
) async {
  final run = {
    'at': DateTime.now().millisecondsSinceEpoch,
    'records': raws.map(
      (id, raw) => MapEntry(id, {'kind': byId[id]!.kind.name, 'record': raw}),
    ),
  };
  await ResyncBackupStore.update((runs) {
    runs[runId] = run;
    final keep = runs.keys.toList()..sort();
    while (keep.length > 3) {
      runs.remove(keep.removeAt(0));
    }
    return ErasedRecordCopies.withoutErased(runs);
  });
}
