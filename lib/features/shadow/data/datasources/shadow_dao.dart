import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'shadow_dao.g.dart';

@DriftAccessor(tables: [Commitments])
class ShadowDao extends DatabaseAccessor<AppDatabase>
    with _$ShadowDaoMixin {
  ShadowDao(super.db);

  /// Returns all active commitments for a user.
  Future<List<Commitment>> getActiveCommitments(int userId) {
    return (select(commitments)
          ..where((t) =>
              t.userId.equals(userId) & t.status.equals('active'))
          ..orderBy([(t) => OrderingTerm.asc(t.reviewAt)]))
        .get();
  }

  /// Inserts a new commitment and returns its id.
  Future<int> insertCommitment(CommitmentsCompanion companion) =>
      into(commitments).insert(companion);

  /// Returns commitments that are due for review (reviewAt <= now).
  Future<List<Commitment>> getCommitmentsForReview(
      int userId, DateTime now) {
    return (select(commitments)
          ..where((t) =>
              t.userId.equals(userId) &
              t.status.equals('active') &
              t.reviewAt.isSmallerOrEqualValue(now))
          ..orderBy([(t) => OrderingTerm.asc(t.reviewAt)]))
        .get();
  }
}
