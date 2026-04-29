

abstract class TodayRepository {
  Future<bool> hasDailyEntryFlag(String date, String module);
  Future<dynamic> getRoutineLog(String routineId, String date);
  Future<List<dynamic>> getAllConfigs();
  Future<void> disableConfig(String id, String reason);
  Future<void> updatePosition(String id, int position);
}
