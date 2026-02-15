import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../day/domain/day_repository.dart';
import '../../day/domain/snapshot_models.dart';
import '../../day/data/local/hive_event_store.dart';
import '../../day/data/local/hive_snapshot_store.dart';
import '../../day/data/local/sync_queue.dart';
import '../../day/data/remote/supabase_day_api.dart';
import '../../day/data/remote/realtime_subscription.dart';
import '../../day/data/repositories/day_repository_impl.dart';
import '../../day/application/day_controller.dart';

// Stores
final hiveEventStoreProvider = Provider((ref) => HiveEventStore());
final hiveSnapshotStoreProvider = Provider((ref) => HiveSnapshotStore());

// Remote
final supabaseDayApiProvider = Provider((ref) => SupabaseDayApi());
final realtimeSubscriptionProvider = Provider((ref) => RealtimeSubscription());

// Sync
final syncQueueProvider = Provider((ref) => SyncQueue(
  ref.watch(hiveEventStoreProvider),
  ref.watch(supabaseDayApiProvider),
));

// Repository
final dayRepositoryProvider = Provider<DayRepository>((ref) {
  return DayRepositoryImpl(
    ref.watch(hiveEventStoreProvider),
    ref.watch(hiveSnapshotStoreProvider),
    ref.watch(syncQueueProvider),
    ref.watch(realtimeSubscriptionProvider),
  );
});

// Current Day ID Provider (Future/Async)
final currentDayIdProvider = FutureProvider<String>((ref) async {
  // In real app, might depend on user timezone or selected date from calendar
  final now = DateTime.now();
  return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
});

// Controller
// Users watch this provider to get the daily snapshot state
final dayControllerProvider = StateNotifierProvider.autoDispose<DayController, AsyncValue<DailySnapshot>>((ref) {
  final repo = ref.watch(dayRepositoryProvider);
  final dayIdAsync = ref.watch(currentDayIdProvider);
  
  // Handling loading/error of dayId if needed, but simplest is to require value
  // or return dummy controller.
  // Better pattern: return AsyncValue<DailySnapshot> directly? 
  // But we need the controller methods.
  // We can unwrap the FutureProvider value if available.
  
  // If dayId is loading, we can throw or return a loading state controller?
  // StateNotifierProvider doesn't support async initialization easily without passing AsyncValue options.
  // However, `currentDayIdProvider` is FutureProvider.
  // Recommended: `ref.watch(currentDayIdProvider.future)`? No, `.requireValue`?
  
  // Let's use `value!` assuming it's quick or preloaded, 
  // OR handle it gracefully.
  
  final dayId = dayIdAsync.asData?.value;
  
  if (dayId == null) {
      // Return a dummy or throw.
      // Ideally UI waits for dayId.
      throw Exception("Day ID not ready");
  }

  return DayController(repo, dayId);
});
