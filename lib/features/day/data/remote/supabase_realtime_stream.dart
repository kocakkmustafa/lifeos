import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/snapshot_models.dart';


class SupabaseRealtimeStream {
  final _client = Supabase.instance.client;
  
  Stream<DailySnapshot> subscribeToSnapshots(String userId) {
    // We listen to changes on daily_snapshots table for this user
    return _client
        .from('daily_snapshots')
        .stream(primaryKey: ['day_id'])
        .eq('user_id', userId)
        .map((List<Map<String, dynamic>> data) {
           if (data.isEmpty) throw Exception("No data");
           return DailySnapshot.fromJson(data.first);
        });
  }
  
  // Realtime subscription using channel
  RealtimeChannel? _channel;
  
  void subscribe(String dayId, void Function(Map<String, dynamic>) onUpdate) {
    _channel = _client.channel('public:daily_snapshots:day_id=eq.$dayId')
      .onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'daily_snapshots',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'day_id',
          value: dayId,
        ),
        callback: (payload) {
          onUpdate(payload.newRecord);
        },
      )
      .subscribe();
  }

  void unsubscribe() {
    _channel?.unsubscribe();
  }
}
