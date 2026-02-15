import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/snapshot_models.dart';

class RealtimeSubscription {
  final _client = Supabase.instance.client;
  
  // Expose as getter to match Repository expectation, or rename in Repo.
  // Repository expects 'snapshotUpdates' getter?
  Stream<DailySnapshot> get snapshotUpdates {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const Stream.empty();

    final controller = StreamController<DailySnapshot>.broadcast();
    
    final channel = _client.channel('public:daily_snapshots:user_eq_$userId');
    
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'daily_snapshots',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: userId,
      ),
      callback: (payload) {
         if (payload.newRecord.isNotEmpty) {
             try {
               final snapshot = DailySnapshot.fromJson(payload.newRecord);
               controller.add(snapshot);
             } catch (e) {
               // Ignore malformed snapshots or log error
             }
         }
      },
    ).subscribe();

    controller.onCancel = () {
      _client.removeChannel(channel);
      controller.close();
    };

    return controller.stream;
  }
}
