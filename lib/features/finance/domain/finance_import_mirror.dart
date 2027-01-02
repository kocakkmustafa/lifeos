import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// L2-043 — keeps the movements list (Hive) equal to the imported rows that
/// budget totals read (Drift) for one day.
///
/// An import stores its finance rows in the main database first, as one unit
/// ([FinanceImportBatchWriter.insertImportBatch]); the movements list then
/// gets the same rows with the same ids. If the app is cut between the two,
/// the next reading of that day adds the missing movements here, before the
/// list is shown. Movements of an import whose rows were taken back (undo)
/// are removed, only when the journal shows that run undone. Only rows of
/// the import path (`imp-` ids and keyed `imr-` ids) of the owner captured at the start are
/// touched; a manual or older entry is never added or removed, and a switch
/// of account in between stops the mirror before its next write.
///
/// L2-229: for an owner whose entries are records there is one list and
/// nothing to mirror. Only the spending of a day still has to hear of a run
/// that was taken back.
final class FinanceImportMirror {
  FinanceImportMirror(
    this._repo,
    this._writer, {
    this._takenBack,
    this._unmade,
  });

  /// Takes the amount of an entry of an undone run, of which only the id is
  /// left, out of the spending of its day.
  final Future<void> Function(String id, DateTime day, FinanceOwner owner)?
  _unmade;

  final FinanceRepository _repo;
  final FinanceImportBatchWriter _writer;

  /// Takes a movement of an undone run out of the spending of its day and out
  /// of the list. Answers false when it stands again by now and was left.
  final Future<bool> Function(DailyFinanceEntry entry, FinanceOwner owner)?
  _takenBack;

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Adds the missing movements of [owner] on [date] and removes none.
  Future<void> addMissing(DateTime date, FinanceOwner owner) =>
      _mirror(date, owner, remove: false);

  /// Returns how many movements were added or removed.
  Future<int> mirrorDay(DateTime date) =>
      _mirror(date, FinanceOwner.capture(), remove: true);

  Future<void> _forgetUnmade(DateTime day, FinanceOwner owner) async {
    final gone = {
      for (final id in await _repo.unmadeOn(day, owner))
        if (isFinanceImportTxId(id)) id,
    };
    if (gone.isEmpty) return;
    for (final id in await _writer.importIdsTakenBack(gone)) {
      owner.check();
      await _unmade?.call(id, day, owner);
    }
  }

  Future<int> _mirror(
    DateTime date,
    FinanceOwner owner, {
    required bool remove,
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    owner.check();
    await _repo.ensureBoxOpen();
    owner.check();
    if (await _repo.entriesAreRecords()) {
      if (remove) await _forgetUnmade(day, owner);
      return 0;
    }
    owner.check();
    final stored = await _writer.importedOn(_day(day));
    owner.check();
    final storedIds = {for (final t in stored) t.id};
    final listed = {
      for (final e in await _repo.entriesOn(day))
        if (isFinanceImportTxId(e.id)) e.id: e,
    };
    final shown = listed.keys.toSet();
    final undone = await _writer.importIdsTakenBack(shown);
    owner.check();
    var changed = 0;
    for (final t in stored) {
      if (shown.contains(t.id)) continue;
      await _repo.addEntryAs(
        DailyFinanceEntry(
          id: t.id,
          date: day,
          type: t.type,
          amount: t.amount,
          category: t.category,
          note: t.note.isEmpty ? null : t.note,
          createdAt: t.createdAt,
        ),
        owner,
      );
      owner.check();
      changed++;
    }
    if (!remove) return changed;
    for (final id in shown) {
      // Only a movement of a run taken back by undo is removed.
      if (storedIds.contains(id) || !undone.contains(id)) continue;
      final takeBack = _takenBack;
      if (takeBack == null) {
        await _repo.deleteEntryAs(id, owner);
        changed++;
      } else if (await takeBack(listed[id]!, owner)) {
        changed++;
      }
      owner.check();
    }
    return changed;
  }
}
