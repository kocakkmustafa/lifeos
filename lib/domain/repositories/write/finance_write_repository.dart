import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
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

/// Optional new-manual capability: legacy implementers/callers stay compatible.
abstract interface class FinanceConditionalTransactionWriter {
  bool get manualDeleteGuardInstalled;
  bool get manualWriteGuardInstalled;
  Future<void> ensureNewTransaction(
    FinanceTransaction transaction,
    FinanceEntryWriteToken token,
  );
}

final class FinanceTransactionConflict implements Exception {
  const FinanceTransactionConflict();
  @override
  String toString() => 'Finance transaction ID conflicts with existing data';
}
