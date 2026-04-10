import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'correlation_dao.g.dart';

@DriftAccessor(tables: [Correlations, Insights])
class CorrelationDao extends DatabaseAccessor<AppDatabase>
    with _$CorrelationDaoMixin {
  CorrelationDao(super.db);

  Future<int> saveCorrelation(CorrelationsCompanion entry) {
    return into(correlations).insert(entry);
  }

  Future<List<Correlation>> getCorrelations(int userId) {
    return (select(correlations)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.calculatedAt)]))
        .get();
  }

  Future<int> saveInsight(InsightsCompanion entry) {
    return into(insights).insert(entry);
  }

  Future<List<Insight>> getUnreadInsights(int userId) {
    return (select(insights)
          ..where((t) => t.userId.equals(userId) & t.isRead.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<List<Insight>> getAllInsights(int userId, {int limit = 50}) {
    return (select(insights)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<void> markInsightRead(int id) {
    return (update(insights)..where((t) => t.id.equals(id)))
        .write(const InsightsCompanion(isRead: Value(true)));
  }
}
