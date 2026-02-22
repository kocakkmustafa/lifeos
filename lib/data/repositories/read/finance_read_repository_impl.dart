import '../../../domain/repositories/read/finance_read_repository.dart';
import '../../database/app_database.dart';
import '../../models/models.dart';

class FinanceReadRepositoryImpl implements FinanceReadRepository {
  final AppDatabase db;
  FinanceReadRepositoryImpl(this.db);

  @override
  Future<FinanceProfile?> getFinanceProfile(String userId) async {
    return (db.select(db.financeProfiles)..where((t) => t.userId.equals(userId))).getSingleOrNull();
  }

  @override
  Future<List<Asset>> getAssets() async {
    return db.select(db.assets).get();
  }

  @override
  Future<List<FinanceTransaction>> getTransactionsForDate(String date) async {
    return (db.select(db.financeTransactions)..where((t) => t.date.equals(date))).get();
  }
}
