import '../../../data/models/models.dart';

abstract class FinanceReadRepository {
  Future<FinanceProfile?> getFinanceProfile(String userId);
  Future<List<Asset>> getAssets();
  Future<List<FinanceTransaction>> getTransactionsForDate(String date);
}
