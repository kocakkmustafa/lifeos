import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'decisions_dao.g.dart';

@DriftAccessor(tables: [Decisions])
class DecisionsDao extends DatabaseAccessor<AppDatabase>
    with _$DecisionsDaoMixin {
  DecisionsDao(super.db);

  /// Returns all decisions for a user, newest first.
  Future<List<Decision>> getDecisions(int userId) {
    return (select(decisions)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.decidedAt)]))
        .get();
  }

  /// Inserts a new decision and returns its id.
  Future<int> insertDecision(DecisionsCompanion companion) =>
      into(decisions).insert(companion);

  /// Returns decisions older than [daysAgo] days that haven't been reviewed
  /// yet (aiAnalysis is null).
  Future<List<Decision>> getDecisionsForReview(int userId, int daysAgo) {
    final cutoff =
        DateTime.now().toUtc().subtract(Duration(days: daysAgo));
    return (select(decisions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.aiAnalysis.isNull() &
              t.decidedAt.isSmallerOrEqualValue(cutoff))
          ..orderBy([(t) => OrderingTerm.asc(t.decidedAt)]))
        .get();
  }

  /// Updates a decision (e.g. to save AI analysis).
  Future<bool> updateDecision(DecisionsCompanion companion) =>
      update(decisions).replace(companion);
}
