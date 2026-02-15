import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/event.dart';

class SupabaseDayApi {
  static const String _rpcName = 'apply_event';

  Future<void> applyEvent(DayEvent event) async {
    final params = {
      'p_date': event.dayId,
      'p_timezone': DateTime.now().timeZoneName, // Inferred
      'p_module': event.module.name,
      'p_entity': event.entity.name,
      'p_action': event.action.name,
      'p_payload': event.payload,
      'p_source': event.source.name,
      'p_client_ts': event.clientTs.toIso8601String(),
      'p_source_ref': null, // Not in event yet
    };

    try {
      await Supabase.instance.client.rpc(_rpcName, params: params);
    } catch (e) {
      // Allow throwing to trigger sync retry
      throw Exception('Failed to apply event: $e');
    }
  }
}
