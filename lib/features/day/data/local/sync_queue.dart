import 'dart:async';
import 'package:logging/logging.dart';
import 'hive_event_store.dart';
import '../remote/supabase_day_api.dart';

class SyncQueue {
  final HiveEventStore _eventStore;
  final SupabaseDayApi _dayApi;
  final _log = Logger('SyncQueue');
  
  bool _isSyncing = false;
  
  SyncQueue(this._eventStore, this._dayApi);

  /// Trigger a flush of the sync queue.
  /// Uses a simple lock to prevent concurrent syncs.
  /// Implements rudimentary exponential backoff via retries logic if needed,
  /// but for simplicity, we just try to sync available events sequentially.
  Future<void> flush() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final unsynced = _eventStore.getUnsyncedEvents();
      if (unsynced.isEmpty) {
        _isSyncing = false;
        return;
      }

      _log.info('Syncing ${unsynced.length} events...');

      for (final event in unsynced) {
        try {
          await _dayApi.applyEvent(event);
          await _eventStore.markSynced(event.id);
        } catch (e) {
          _log.severe('Failed to sync event ${event.id}: $e');
          // Start exponential backoff or simpler stop-on-first-error strategy
          // To preserve order, we must stop on first error for a given day/causality chain.
          // Since all events are independent aggregations mostly, strict order might be less critical 
          // but for "event sourcing" strictly, order matters.
          // We will abort sync for now and retry later.
          break;
        }
      }
    } finally {
      _isSyncing = false;
    }
  }
}
