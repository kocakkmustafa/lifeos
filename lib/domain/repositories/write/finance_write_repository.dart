import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/asset.dart';

abstract class FinanceWriteRepository {
  Future<void> insertFinanceProfile(FinanceProfile profile);
  Future<void> insertTransaction(FinanceTransaction transaction);
  Future<void> insertAsset(Asset asset);

  /// v2 L5.4 — köprülü kaydın silinmesinde Drift tarafını soft-delete eder
  /// (hard-delete YOK — invariant korunur).
  Future<void> softDeleteTransaction(String id);
}
