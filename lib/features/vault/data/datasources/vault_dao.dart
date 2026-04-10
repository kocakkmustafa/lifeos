import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'vault_dao.g.dart';

@DriftAccessor(tables: [VaultItems])
class VaultDao extends DatabaseAccessor<AppDatabase> with _$VaultDaoMixin {
  VaultDao(super.db);

  Future<List<VaultItem>> getItems(int userId) =>
      (select(vaultItems)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<VaultItem>> getByCategory(int userId, String category) =>
      (select(vaultItems)
            ..where(
                (t) => t.userId.equals(userId) & t.category.equals(category))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<int> insertItem(VaultItemsCompanion item) =>
      into(vaultItems).insert(item);

  Future<int> deleteItem(int id) =>
      (delete(vaultItems)..where((t) => t.id.equals(id))).go();

  Future<List<VaultItem>> searchItems(int userId, String query) =>
      (select(vaultItems)
            ..where((t) =>
                t.userId.equals(userId) &
                (t.title.like('%$query%') | t.notes.like('%$query%')))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();
}
