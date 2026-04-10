import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'alter_ego_dao.g.dart';

@DriftAccessor(tables: [AlterEgos])
class AlterEgoDao extends DatabaseAccessor<AppDatabase>
    with _$AlterEgoDaoMixin {
  AlterEgoDao(super.db);

  /// Returns the active alter ego for a user, or null.
  Future<AlterEgo?> getActiveEgo(int userId) {
    return (select(alterEgos)
          ..where(
              (t) => t.userId.equals(userId) & t.isActive.equals(true))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Inserts a new alter ego and returns its id.
  Future<int> insertEgo(AlterEgosCompanion companion) =>
      into(alterEgos).insert(companion);

  /// Updates an existing alter ego.
  Future<bool> updateEgo(AlterEgosCompanion companion) =>
      update(alterEgos).replace(companion);

  /// Deletes an alter ego by id.
  Future<int> deleteEgo(int id) =>
      (delete(alterEgos)..where((t) => t.id.equals(id))).go();
}
