import '../database/app_database.dart';
import '../../features/today/data/datasources/today_dao.dart';
import '../../features/health/data/datasources/health_dao.dart';

/// Service that queries data from exactly 365 days ago.
///
/// Used for "On this day" / "Year ago" features.
class YearAgoService {
  final TodayDao _todayDao;
  final HealthDao _healthDao;

  YearAgoService({
    required TodayDao todayDao,
    required HealthDao healthDao,
  })  : _todayDao = todayDao,
        _healthDao = healthDao;

  DateTime get _yearAgo =>
      DateTime.now().toUtc().subtract(const Duration(days: 365));

  /// Returns the TodayEntry from exactly 365 days ago, if any.
  Future<TodayEntry?> getTodayEntryYearAgo(int userId) =>
      _todayDao.getByDate(userId, _yearAgo);

  /// Returns sleep logs from exactly 365 days ago.
  Future<List<SleepLog>> getSleepLogsYearAgo(int userId) {
    final date = _yearAgo;
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return _healthDao.getSleepLogs(userId, dayStart, dayEnd);
  }

  /// Returns workout logs from exactly 365 days ago.
  Future<List<WorkoutLog>> getWorkoutLogsYearAgo(int userId) {
    final date = _yearAgo;
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return _healthDao.getWorkoutLogs(userId, dayStart, dayEnd);
  }
}
