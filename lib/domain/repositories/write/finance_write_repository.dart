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

/// The run of a [financeImportTxId], or null for another id.
String? financeImportBatchOf(String id) =>
    RegExp(r'^imp-(.+)-[0-9]+$').firstMatch(id)?.group(1);

/// Begins the name of a run whose amounts stand in the spending of their days
/// under the ids of its movements. An earlier run is named by a bare UUID,
/// which never begins so: only its amounts may stand there without a name.
const financeImportNamedRun = 'n';

/// True for a movement of a run from before its amounts were named.
bool isFinanceImportUnnamed(String id) =>
    financeImportBatchOf(id)?.startsWith(financeImportNamedRun) == false;

/// L2-043 — names of an import run keyed by the content of its file
/// (`requests/L2-151.md` section 10 point 6, section 11). The caller gives
/// the run's [batchId] (keyed hash of the file bytes) and a stable keyed id
/// per row; both are letters and digits only. The same file read again gives
/// the same run key (the gate answers `duplicate`); a newer file with old
/// rows writes only the rows whose ids the owner does not hold yet.
abstract final class FinanceImportRuns {
  /// Id prefix of the finance rows of a keyed run.
  static const idPrefix = 'imr-';

  /// Journal kind of a keyed run.
  static const kind = 'finance_import_run';

  static final _key = RegExp(r'^[A-Za-z0-9]{1,128}$');

  /// True for a batch or row id a run accepts.
  static bool validKey(String s) => _key.hasMatch(s);

  /// Journal record id of the run [batchId] of [ownerRef].
  static String runId(String ownerRef, String batchId) =>
      '$kind:${Uri.encodeComponent(ownerRef)}/${Uri.encodeComponent(batchId)}';

  /// Idempotency key of the run (journal id `j-<key>`): one per owner and file.
  static String runKey(String ownerRef, String batchId) =>
      'imr:${Uri.encodeComponent(ownerRef)}:$batchId';

  /// Finance row id of row [rowId] of run [batchId].
  static String txId(String batchId, String rowId) =>
      '$idPrefix$batchId-$rowId';

  /// `(batchId, rowId)` of a keyed run's row id, or null for another id.
  static (String, String)? parseTxId(String id) {
    if (!id.startsWith(idPrefix)) return null;
    final rest = id.substring(idPrefix.length);
    final cut = rest.indexOf('-');
    if (cut < 0 || rest.indexOf('-', cut + 1) >= 0) return null;
    final batch = rest.substring(0, cut);
    final row = rest.substring(cut + 1);
    return validKey(batch) && validKey(row) ? (batch, row) : null;
  }

  /// `(ownerRef, batchId)` of a [runId], or null.
  static (String, String)? parseRunId(String id) {
    if (!id.startsWith('$kind:')) return null;
    final parts = id.substring(kind.length + 1).split('/');
    if (parts.length != 2) return null;
    try {
      final o = Uri.decodeComponent(parts[0]);
      final b = Uri.decodeComponent(parts[1]);
      return o.isEmpty || !validKey(b) ? null : (o, b);
    } on ArgumentError {
      return null;
    }
  }
}

/// True for a finance row written by an import (numbered or keyed run).
bool isFinanceImportTxId(String id) =>
    id.startsWith(financeImportIdPrefix) ||
    FinanceImportRuns.parseTxId(id) != null;

/// One row of a keyed import run: the caller's stable keyed [rowId] and the
/// movement (its id is replaced by [FinanceImportRuns.txId]).
final class ImportRunRow {
  const ImportRunRow(this.rowId, this.transaction);
  final String rowId;
  final FinanceTransaction transaction;
}

/// What [FinanceImportRunWriter.recordImportRun] did.
final class ImportRunResult {
  const ImportRunResult({
    required this.journalId,
    required this.duplicate,
    required this.writtenRowIds,
    required this.heldRowIds,
  });

  /// Journal id of the run's single row; null when nothing was journaled
  /// (every row already held, or no gate bound).
  final String? journalId;

  /// The same file of the same owner was recorded before: nothing now.
  final bool duplicate;

  /// Rows written now, and rows skipped because the owner holds them.
  final List<String> writtenRowIds;
  final List<String> heldRowIds;
}

/// L2-043 — the keyed import run: ONE journaled write (kind
/// [FinanceImportRuns.kind]) of all rows the owner does not hold yet, all or
/// nothing; its undo is one undo. Refused (nothing written) when the active
/// finance owner is not [ownerRef].
abstract interface class FinanceImportRunWriter {
  Future<ImportRunResult> recordImportRun(
    String ownerRef, {
    required String batchId,
    required List<ImportRunRow> rows,
  });

  /// Which of [rowIds] [ownerRef] already holds in a keyed run (also a row
  /// the person deleted afterwards); a row of a run taken back is not held.
  Future<Set<String>> heldRowIds(String ownerRef, Set<String> rowIds);
}
