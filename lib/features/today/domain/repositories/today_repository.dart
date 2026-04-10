import '../entities/today_entry.dart';

/// Abstract repository for Today entries.
abstract class TodayRepository {
  Future<int> save(TodayEntry entry);
  Future<TodayEntry?> getByDate(int userId, DateTime date);
  Future<List<TodayEntry>> getRange(int userId, DateTime start, DateTime end);
  Future<int> getStreak(int userId);
}
