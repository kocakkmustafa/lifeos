import 'package:lifeos/domain/repositories/read/finance_read_repository.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:drift/drift.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/portfolio_snapshot.dart';

class FinanceReadRepositoryImpl implements FinanceReadRepository {
  final db.AppDatabase _db;
  FinanceReadRepositoryImpl(this._db);

  @override
  Future<FinanceProfile?> getFinanceProfile(String userId) async {
    final data = await (_db.select(_db.financeProfiles)
          ..where((t) => t.userId.equals(userId))
          ..where((t) => t.deletedAt.isNull()))
        .getSingleOrNull();
    return data != null ? FinanceProfileMapper.fromData(data) : null;
  }

  @override
  Future<List<Asset>> getAssets() async {
    final data = await (_db.select(_db.assets)..where((t) => t.deletedAt.isNull())).get();
    return data.map<Asset>(AssetMapper.fromData).toList();
  }

  @override
  Future<List<FinanceTransaction>> getTransactionsForDate(String date) async {
    final data = await (_db.select(_db.financeTransactions)
          ..where((t) => t.date.equals(date))
          ..where((t) => t.deletedAt.isNull()))
        .get();
    return data.map<FinanceTransaction>(FinanceTransactionMapper.fromData).toList();
  }

  @override
  Future<List<FinanceDailyLog>> getFinanceDailyLogsPaginated({
    required int limit,
    String? lastDate,
  }) async {
    // FinanceDailyLog is often modeled via snapshots in our new V11
    final query = _db.select(_db.portfolioSnapshots)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      ])
      ..limit(limit);

    if (lastDate != null) {
      query.where((t) => t.date.isSmallerThanValue(lastDate));
    }

    final results = await query.get();
    return results.map<FinanceDailyLog>(PortfolioSnapshotMapper.fromData).toList();
  }
}
