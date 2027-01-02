import 'package:lifeos/domain/repositories/read/finance_read_repository.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:drift/drift.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/portfolio_snapshot.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// Every query is bound to the captured finance owner BEFORE ordering, LIMIT
/// or folding. Unclaimed legacy and other owners' rows are never returned.
/// Without a ready owner the reads degrade to an empty state.
class FinanceReadRepositoryImpl implements FinanceReadRepository {
  final db.AppDatabase _db;
  FinanceReadRepositoryImpl(this._db);

  @override
  Future<FinanceProfile?> getFinanceProfile(String userId) async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return null;
    final data =
        await (_db.select(_db.financeProfiles)
              ..where((t) => t.ownerRef.equals(owner.ref))
              ..where((t) => t.userId.equals(userId))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    owner.check();
    return data != null ? FinanceProfileMapper.fromData(data) : null;
  }

  @override
  Future<List<Asset>> getAssets() async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const [];
    // L2-229: an owner whose rows are records is read from there.
    final records = SingleStoreRows(_db, _db.assets);
    final data = await records.holds(owner.ref)
        ? await records.active(owner.ref)
        : await (_db.select(_db.assets)
                ..where((t) => t.ownerRef.equals(owner.ref))
                ..where((t) => t.deletedAt.isNull()))
              .get();
    owner.check();
    return data.map<Asset>(AssetMapper.fromData).toList();
  }

  @override
  Future<List<FinanceTransaction>> getTransactionsForDate(String date) async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const [];
    final data =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(owner.ref))
              ..where((t) => t.date.equals(date))
              ..where((t) => t.deletedAt.isNull()))
            .get();
    owner.check();
    return data
        .map<FinanceTransaction>(FinanceTransactionMapper.fromData)
        .toList();
  }

  @override
  Future<List<FinanceDailyLog>> getFinanceDailyLogsPaginated({
    required int limit,
    String? lastDate,
  }) async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const [];
    // FinanceDailyLog is often modeled via snapshots in our new V11
    final query = _db.select(_db.portfolioSnapshots)
      ..where((t) => t.ownerRef.equals(owner.ref))
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      ])
      ..limit(limit);

    if (lastDate != null) {
      query.where((t) => t.date.isSmallerThanValue(lastDate));
    }

    final results = await query.get();
    owner.check();
    return results
        .map<FinanceDailyLog>(PortfolioSnapshotMapper.fromData)
        .toList();
  }
}
