import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/portfolio_snapshot.dart';

abstract class FinanceReadRepository {
  Future<FinanceProfile?> getFinanceProfile(String userId);
  Future<List<Asset>> getAssets();
  Future<List<FinanceTransaction>> getTransactionsForDate(String date);

  /// Paginated fetch for finance daily logs.
  Future<List<FinanceDailyLog>> getFinanceDailyLogsPaginated({
    required int limit,
    String? lastDate,
  });
}
