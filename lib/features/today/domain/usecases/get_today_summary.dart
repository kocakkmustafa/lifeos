import '../entities/today_entry.dart';
import '../repositories/today_repository.dart';

class GetTodaySummary {
  const GetTodaySummary(this._repo);
  final TodayRepository _repo;

  /// Returns entries from the last [days] days.
  Future<List<TodayEntry>> call(int userId, {int days = 7}) {
    final now = DateTime.now().toUtc();
    final start = now.subtract(Duration(days: days));
    return _repo.getRange(userId, start, now);
  }
}
