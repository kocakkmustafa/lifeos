import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'life_score_dao.g.dart';

@DriftAccessor(tables: [LifeScores])
class LifeScoreDao extends DatabaseAccessor<AppDatabase>
    with _$LifeScoreDaoMixin {
  LifeScoreDao(super.db);

  Future<int> save(LifeScoresCompanion entry) {
    return into(lifeScores).insert(entry);
  }

  Future<LifeScore?> getByDate(int userId, DateTime date) {
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    return (select(lifeScores)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.isBiggerOrEqualValue(dayStart) &
              t.date.isSmallerThanValue(dayEnd)))
        .getSingleOrNull();
  }

  Future<List<LifeScore>> getRange(
      int userId, DateTime start, DateTime end) {
    return (select(lifeScores)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.isBiggerOrEqualValue(start) &
              t.date.isSmallerOrEqualValue(end))
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();
  }
}
