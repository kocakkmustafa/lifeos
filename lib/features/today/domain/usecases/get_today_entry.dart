import '../entities/today_entry.dart';
import '../repositories/today_repository.dart';

class GetTodayEntry {
  const GetTodayEntry(this._repo);
  final TodayRepository _repo;

  Future<TodayEntry?> call(int userId, DateTime date) =>
      _repo.getByDate(userId, date);
}
