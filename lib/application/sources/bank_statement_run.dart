/// L2-155 — the chosen rows of one statement written as ONE finance import
/// run (`requests/L2-151.md` section 3.4 exception, section 10 point 6): all
/// or nothing, one journal row, one undo. The run is keyed by the file's
/// content with the owner's key, and each row by its keyed id, so the same
/// file read again writes nothing and a newer file with old rows writes only
/// the rows the owner does not hold yet.
library;

import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

/// Category of a movement read from a statement (the person may change it).
const kStatementCategory = 'other';

class BankStatementRun {
  BankStatementRun({
    required this.writer,
    required this.keys,
    required this.profileCurrency,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final FinanceImportRunWriter writer;
  final SourceRowKeys keys;

  /// The currency the finance store of [ownerRef] keeps its amounts in; a
  /// row in another currency is never written (no silent conversion).
  final Future<String?> Function(String ownerRef) profileCurrency;
  final DateTime Function() _clock;

  /// Writes every choosable item of [b] (a statement batch; conflicts only
  /// when the person said "keep both") except [except], as one run. Saved
  /// items carry the run's journal id: undo of one is the undo of the run
  /// ([SourceStrip.undoAll]). Another owner now writes nothing.
  Future<SourceBatch> choose(
    SourceBatch b,
    SourceFile file, {
    required String ownerRefNow,
    Set<String> except = const {},
  }) async {
    bool chosen(StripItem i) =>
        !except.contains(i.itemId) &&
        i.canChoose &&
        i.source != null &&
        kBankSourceIds.contains(i.source!.sourceId) &&
        i.source!.sourceId == b.status.sourceId &&
        (i.duplicate == DuplicateVerdict.none ||
            i.conflict == ConflictChoice.keepBoth) &&
        i.proposal is ExpenseProposal;
    final picked = b.items.where(chosen).toList();
    if (picked.isEmpty) return b;
    if (ownerRefNow != b.ownerRef) {
      return b.withItems([
        for (final i in b.items)
          chosen(i) ? i.copyWith(note: StripNote.foreignOwner) : i,
      ]);
    }
    final currency = await profileCurrency(b.ownerRef);
    final now = _clock();
    final rows = <ImportRunRow>[];
    final byRow = <String, StripItem>{};
    final refused = <String>{};
    for (final i in picked) {
      final p = i.proposal as ExpenseProposal;
      final m = p.money;
      final day = p.dayValue;
      if (m == null ||
          day == null ||
          currency == null ||
          m.currency != currency) {
        refused.add(i.itemId);
        continue;
      }
      final rowId = statementRowId(i.source!);
      byRow[rowId] = i;
      rows.add(
        ImportRunRow(
          rowId,
          FinanceTransaction(
            id: rowId,
            date: day,
            type: p.income ? 'income' : 'expense',
            amount: fromMinor(m.minor, m.currency),
            category: kStatementCategory,
            note: (p.note.value as String?) ?? '',
            createdAt: now,
            updatedAt: now,
          ),
        ),
      );
    }
    final result = rows.isEmpty
        ? null
        : await writer.recordImportRun(
            b.ownerRef,
            batchId: statementBatchId(
              file.bytes,
              await keys.keyFor(b.ownerRef),
            ),
            rows: rows,
          );
    final written = result?.writtenRowIds.toSet() ?? const <String>{};
    final held = result?.heldRowIds.toSet() ?? const <String>{};
    final duplicate = result?.duplicate ?? false;
    return b.withItems([
      for (final i in b.items)
        if (refused.contains(i.itemId))
          i.copyWith(state: StripItemState.refused, note: StripNote.rejected)
        else if (!picked.contains(i))
          i
        else
          () {
            final row = statementRowId(i.source!);
            if (written.contains(row) && result?.journalId != null) {
              return i.copyWith(
                state: StripItemState.saved,
                journalId: result!.journalId,
              );
            }
            if (held.contains(row) || duplicate) {
              // Already the owner's: written once, never twice.
              return i.copyWith(
                state: StripItemState.dropped,
                note: StripNote.duplicate,
              );
            }
            return i.copyWith(note: StripNote.failed);
          }(),
    ]);
  }
}

/// Rule 1 for statement rows: a row the owner holds in a finance import run
/// is known (written), besides what the journal of single writes knows.
class RunHeldSourceMemory implements SourceMemory {
  RunHeldSourceMemory(this._inner, this._writer);
  final SourceMemory _inner;
  final FinanceImportRunWriter _writer;

  @override
  Future<Map<SourceRecordRef, SourceTrace>> traces(
    String ownerRef,
    List<SourceRecordRef> refs,
  ) async {
    final t = await _inner.traces(ownerRef, refs);
    final bank = [
      for (final r in refs)
        if (kBankSourceIds.contains(r.sourceId)) r,
    ];
    if (bank.isEmpty) return t;
    final held = await _writer.heldRowIds(ownerRef, {
      for (final r in bank) statementRowId(r),
    });
    return {
      ...t,
      for (final r in bank)
        if (held.contains(statementRowId(r)))
          r: SourceTrace(lastAttempt: t[r]?.lastAttempt ?? 1),
    };
  }
}
