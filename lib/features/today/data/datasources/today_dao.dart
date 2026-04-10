import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'today_dao.g.dart';

@DriftAccessor(tables: [TodayEntries])
class TodayDao extends DatabaseAccessor<AppDatabase> with _$TodayDaoMixin {
  TodayDao(super.db);

  Future<int> insertEntry(TodayEntriesCompanion entry) =>
      into(todayEntries).insert(entry);

  Future<bool> updateEntry(TodayEntriesCompanion entry, int id) =>
      (update(todayEntries)..where((t) => t.id.equals(id))).write(entry).then(
            (rows) => rows > 0,
          );

  Future<TodayEntry?> getByDate(int userId, DateTime date) {
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return (select(todayEntries)
          ..where(
              (t) => t.userId.equals(userId) & t.date.isBetweenValues(dayStart, dayEnd)))
        .getSingleOrNull();
  }

  Future<List<TodayEntry>> getRange(
      int userId, DateTime start, DateTime end) {
    return (select(todayEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.isBiggerOrEqualValue(start) &
              t.date.isSmallerOrEqualValue(end))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  /// Count consecutive days with an entry ending at today.
  Future<int> getStreak(int userId) async {
    final now = DateTime.now().toUtc();
    int streak = 0;
    for (int i = 0; i < 365; i++) {
      final day = now.subtract(Duration(days: i));
      final entry = await getByDate(userId, day);
      if (entry != null) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}
