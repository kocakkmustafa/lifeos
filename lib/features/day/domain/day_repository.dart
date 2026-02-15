import 'event.dart';
import 'snapshot_models.dart';

abstract class DayRepository {
  Future<DailySnapshot> getSnapshot(String dayId);
  Stream<DailySnapshot> watchSnapshot(String dayId);
  
  Future<void> logEvent(DayEvent event);
  
  // Kept for manual sync if needed, though requirements imply queue handles it.
  Future<void> sync(); 
}
