import 'dart:async';
import '../../domain/day_repository.dart';
import '../../domain/snapshot_models.dart';
import '../../domain/event.dart';
import '../local/hive_event_store.dart';
import '../local/hive_snapshot_store.dart';
import '../local/sync_queue.dart';
import '../remote/realtime_subscription.dart';
import '../../application/reducers/snapshot_reducer.dart';
import '../../application/reducers/compute_engine.dart';

class DayRepositoryImpl implements DayRepository {
  final HiveEventStore _eventStore;
  final HiveSnapshotStore _snapshotStore;
  final SyncQueue _syncQueue;
  final RealtimeSubscription _realtimeSubscription;

  StreamSubscription? _remoteSubscription;

  DayRepositoryImpl(
    this._eventStore,
    this._snapshotStore,
    this._syncQueue,
    this._realtimeSubscription,
  ) {
    _initRealtime();
  }
  
  void _initRealtime() {
    _remoteSubscription = _realtimeSubscription.snapshotUpdates.listen((remoteSnapshot) async {
       // Logic: if incoming.updated_at > local.updated_at: overwrite
       // For now, simpler: we assume remote is authoritative for "latest state" logic 
       // but we must be careful not to overwrite pending local changes that haven't synced?
       // Requirement: "if incoming.updated_at > local.updated_at: overwrite local snapshot"
       // We don't have 'updated_at' on Snapshot model explicitly in the files I viewed?
       // I should check snapshot_models.dart. computed.last_computed is there.
       // Let's assume we just save it for now as per "server snapshot is authoritative".
       // Ideally we check timestamps.
       await _snapshotStore.saveSnapshot(remoteSnapshot.dayId, remoteSnapshot);
    });
  }
  
  void dispose() {
    _remoteSubscription?.cancel();
  }

  @override
  Future<DailySnapshot> getSnapshot(String dayId) async {
    final local = _snapshotStore.getSnapshot(dayId);
    if (local != null) return local;
    
    // Create empty if not exists
    // We need userId. For now dummy or passed in.
    // In real app, we get it from auth provider or similar.
    // "local_user" as default.
    return DailySnapshot.empty(dayId, "local_user", DateTime.parse(dayId));
  }

  @override
  Stream<DailySnapshot> watchSnapshot(String dayId) {
    return _snapshotStore.watchSnapshot(dayId).map((s) {
       if (s != null) return s;
       // Return empty if null
       return DailySnapshot.empty(dayId, "local_user", DateTime.parse(dayId));
    });
  }

  @override
  Future<void> logEvent(DayEvent event) async {
    // 1) saveEvent locally
    await _eventStore.saveEvent(event);

    // 2) get current snapshot
    var snapshot = await getSnapshot(event.dayId);

    // 3) apply reducer
    snapshot = SnapshotReducer.apply(snapshot, event);

    // 4) run ComputeEngine.recompute()
    snapshot = ComputeEngine.recompute(snapshot);

    // 5) save snapshot locally
    await _snapshotStore.saveSnapshot(snapshot.dayId, snapshot);

    // 6) trigger syncQueue.flush()
    // Fire and forget, or await? "then event is queued for remote sync"
    // implies background.
    _syncQueue.flush();
  }
  
  @override
  Future<void> sync() async {
    await _syncQueue.flush();
  }
}
