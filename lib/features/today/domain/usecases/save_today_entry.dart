import '../entities/today_entry.dart';
import '../repositories/today_repository.dart';

class SaveTodayEntry {
  const SaveTodayEntry(this._repo);
  final TodayRepository _repo;

  Future<int> call(TodayEntry entry) => _repo.save(entry);
}
