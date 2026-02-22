import '../../../data/models/models.dart';

abstract class FinanceWriteRepository {
  Future<void> insertFinanceProfile(FinanceProfilesCompanion profile);
  Future<void> insertTransaction(FinanceTransactionsCompanion transaction);
  Future<void> insertAsset(AssetsCompanion asset);
}
