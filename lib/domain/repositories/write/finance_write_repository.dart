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

/// L2-043 — the finance rows of one import run, written as ONE unit: all of
/// them or none (budget totals never see half a run). Ids are fixed by the
/// run (`imp-<batch>-<n>`), so a second call of the same run stores nothing
/// new. [importedOn] lists this owner's active imported rows of one day, for
/// the mirror of the movements list.
abstract interface class FinanceImportBatchWriter {
  Future<void> insertImportBatch(
    String batchId,
    List<FinanceTransaction> transactions,
  );

  Future<List<FinanceTransaction>> importedOn(String day);

  /// Which of [ids] (imported ids of the current owner) belong to a run
  /// that was taken back by undo and are no longer in the main database.
  /// Only these movements may be removed by the mirror.
  Future<Set<String>> importIdsTakenBack(Set<String> ids);
}

/// Id prefix of the finance rows written by an import run.
const financeImportIdPrefix = 'imp-';

/// Id of the finance row of import run [batchId] that comes from the plan
/// item [index]. Fixed by the plan, so a repeated run finds its rows.
String financeImportTxId(String batchId, int index) =>
    '$financeImportIdPrefix$batchId-$index';
