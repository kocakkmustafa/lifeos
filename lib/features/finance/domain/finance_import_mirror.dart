import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';

/// L2-043 — keeps the movements list (Hive) equal to the imported rows that
/// budget totals read (Drift) for one day.
///
/// An import stores its finance rows in the main database first, as one unit
/// ([FinanceImportBatchWriter.insertImportBatch]); the movements list then
/// gets the same rows with the same ids. If the app is cut between the two,
/// the next reading of that day adds the missing movements here, before the
/// list is shown. Movements of an import whose rows were taken back (undo)
/// are removed. Only rows of the import path (`imp-` ids) of the current
/// owner are touched; a manual or older entry is never added or removed.
final class FinanceImportMirror {
  FinanceImportMirror(this._repo, this._writer);

  final FinanceRepository _repo;
  final FinanceImportBatchWriter _writer;

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Returns how many movements were added or removed.
  Future<int> mirrorDay(DateTime date) async {
    final day = DateTime(date.year, date.month, date.day);
    await _repo.ensureBoxOpen();
    final stored = await _writer.importedOn(_day(day));
    final storedIds = {for (final t in stored) t.id};
    final shown = {
      for (final e in _repo.listEntriesByDate(day))
        if (e.id.startsWith(financeImportIdPrefix)) e.id,
    };
    final known = await _writer.importIdsKnown(shown);
    var changed = 0;
    for (final t in stored) {
      if (shown.contains(t.id)) continue;
      await _repo.addEntry(
        DailyFinanceEntry(
          id: t.id,
          date: day,
          type: t.type,
          amount: t.amount,
          category: t.category,
          note: t.note.isEmpty ? null : t.note,
          createdAt: t.createdAt,
        ),
      );
      changed++;
    }
    for (final id in shown) {
      // Still stored (active or deleted by the person): leave it alone.
      if (storedIds.contains(id) || known.contains(id)) continue;
      await _repo.deleteEntry(id);
      changed++;
    }
    return changed;
  }
}
