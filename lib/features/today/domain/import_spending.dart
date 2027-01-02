/// The spending of the days of an ordinary file import, each amount under
/// the id of its movement, and finished when the import was cut.
///
/// THE RULE: once a day was read, its list and its spending say what the
/// movements that stand say, each once; whatever was applied, cut, finished,
/// taken back and applied again before, in any order, and whether the day was
/// read before, after or while that happened.
///
/// It holds because nothing here acts on what it saw before it waited. Each
/// step takes the lock of the run, then of the movement, asks there whether
/// the movement stands NOW, and brings the day to that: [_settle]. An amount
/// is added only to a movement that is listed, and the row leaves the list
/// under the same locks as its amount leaves the spending, so what is counted
/// is always found again. A new step must go through [_settle] too.
///
/// WHOSE: the owner of an import is fixed in the step that begins it, before
/// any wait, and handed to everything after it. Each write (the mark, the
/// movements, the list, the spending) is made for that owner or, when the
/// account changed meanwhile, not at all; never for whoever is signed in by
/// then. What is left is finished when the same owner is back. A new step
/// takes the owner it is given and asks nobody else.
///
/// The movements of a run are written first, as one unit; the spending of
/// their days is DERIVED from them. A mark of the run stands before its first
/// write and goes after its last amount. While it stands, [finishPending]
/// (start of the app, change of account, next import, next delete, an error
/// of the run itself) adds what is missing. An amount that is there already
/// is not added twice, for the day knows it by its id.
///
/// The mark names the run only. What is finished is read from the movements
/// that stand then: one deleted or taken back meanwhile is not added. A run
/// from before the mark was kept cannot be told from a whole one and is left
/// as it is.
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/repositories/write/finance_saved_movement_store.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/features/brain/story_day_cells.dart'
    show StoryShareReset;
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_spending_fanout.dart'
    show OwnedSpendingIngest;
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';

/// One expense of a run: its place in the plan, its amount, its day.
typedef ImportedExpense = ({int index, double amount, DateTime day});

class ImportSpending {
  ImportSpending({
    required this._store,
    required this._journal,
    required this._eraser,
    required this._list,
    required this._unlist,
    required this._spend,
  });

  final FinanceSavedMovementStore _store;
  final FinanceBridgeJournal _journal;
  final CaptureRecordEraser _eraser;

  /// Puts the missing movements of a day into its list. An amount is added
  /// only when its movement is listed: what the list never held is not found
  /// again when the run is taken back.
  final Future<void> Function(DateTime day, FinanceOwner owner) _list;

  /// Takes one movement out of the list; a missing one is no error.
  final Future<void> Function(String id, FinanceOwner owner) _unlist;

  /// Adds one contribution to the spending of a day, once per id.
  final OwnedSpendingIngest _spend;

  /// One worker per run: the import itself or its repair. Taken before the
  /// lock of a record and the lock of a day, never inside one of them.
  static Future<T> _held<T>(String batchId, Future<T> Function() body) =>
      RecordErasureHook.guard(['import-run:$batchId'], body);

  /// Stores the movements of run [batchId] with [write] and adds [expenses]
  /// to their days. [write] calls its argument right before its first write;
  /// one that keeps nothing durable does not, and then there is nothing to
  /// finish later. An error is passed on, after one try to finish.
  Future<void> record(
    String batchId,
    Future<void> Function(Future<void> Function() begin) write,
    List<ImportedExpense> expenses,
  ) async {
    final owner = FinanceOwner.capture();
    await finishPending();
    var marked = false;
    try {
      await _held(batchId, () async {
        owner.check();
        await write(() async {
          marked = true;
          await _journal.beginImport(batchId, owner);
        });
        for (final e in expenses) {
          owner.check();
          final id = financeImportTxId(batchId, e.index);
          // Without a mark nothing durable was written that could be asked.
          marked
              ? await _settle(owner, id, e.amount, e.day)
              : await _spend(e.amount, e.day, id, owner);
        }
        if (marked) await _journal.endImport(batchId, owner);
      });
    } catch (_) {
      if (marked) await finishPending();
      rethrow;
    }
  }

  /// Brings [day] to what the movement [id] says now. The caller holds the
  /// lock of its run. Can be repeated after a cut at any step.
  ///
  /// It stands: its amount is counted, and the entry of an earlier taking
  /// back goes. It is gone: an entry that names it stands against its amount,
  /// as a delete does, and then it leaves the list. An amount that the day
  /// does not name is looked for only when the run is from before the names;
  /// a later one that is not named was never added. Answers whether it stands.
  Future<bool> _settle(
    FinanceOwner owner,
    String id,
    double amount,
    DateTime day,
  ) => RecordErasureHook.guard([id], () async {
    owner.check();
    final out = 'file:$id';
    if (await _store.standing(owner.ref, id) != null) {
      // The cell of a day is refused to another owner by its store too.
      owner.check();
      await _eraser.dropSpending(day, out);
      await _spend(amount, day, id, owner);
      return true;
    }
    owner.check();
    if (await _eraser.countsSpending(day, id) ||
        isFinanceImportUnnamed(id) && await _eraser.holdsUnnamed(day, amount)) {
      await _spend(-amount, day, out, owner);
    }
    owner.check();
    await _unlist(id, owner);
    return false;
  });

  /// Finishes the cut runs of the owner who is active now. Never throws; a
  /// run that cannot be finished keeps its mark for the next time.
  Future<void> finishPending() async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return;
    void later(Object e) =>
        debugPrint('ImportSpending: not finished: ${e.runtimeType}');
    try {
      for (final batchId in (await _journal.openImports(owner)).keys) {
        try {
          await _held(batchId, () => _finish(batchId, owner));
        } catch (e) {
          // One run does not hold up the others.
          later(e);
        }
      }
    } catch (e) {
      later(e);
    }
  }

  /// True while the run of the movement [id] is not finished: the day does
  /// not say yet whether it holds the amount.
  Future<bool> owes(String id, FinanceOwner owner) async {
    final batchId = financeImportBatchOf(id);
    return batchId != null &&
        (await _journal.openImports(owner)).containsKey(batchId);
  }

  Future<void> _finish(String batchId, FinanceOwner owner) async {
    owner.check();
    // Another worker may have finished it while this one waited.
    final begun = (await _journal.openImports(owner))[batchId];
    if (begun == null) return;
    // What the brain held before its reset does not come back.
    if (!await StoryShareReset.since(begun)) {
      final standing = await _store.expensesOfImport(owner.ref, batchId);
      for (final day in {for (final tx in standing) tx.date}) {
        await _list(DateTime.parse(day), owner);
      }
      for (final tx in standing) {
        await _settle(owner, tx.id, tx.amount, DateTime.parse(tx.date));
      }
    }
    await _journal.endImport(batchId, owner);
  }

  /// The entry [id] of a run that was undone as a whole, of which only the id
  /// is left (L2-229): what its [day] holds under that id, or without a name
  /// for a run from before the names, goes out of the spending. Waits for the run as [takeBack] does.
  Future<void> takeBackUnmade(
    String id,
    DateTime day,
    FinanceOwner owner,
  ) async {
    final batchId = financeImportBatchOf(id);
    if (batchId == null) return;
    await _held(batchId, () async {
      final amount =
          await _eraser.countedSpending(day, id) ??
          // A run from before the names is from before the records too.
          (isFinanceImportUnnamed(id)
              ? await _store.expenseBeforeRecords(owner.ref, id)
              : null);
      if (amount != null) await _settle(owner, id, amount, day);
    });
  }

  /// Takes the movement [e] of a run that was undone as a whole out of its
  /// day, the spending and the list. Waits for the run, which may be adding
  /// the amount now or may be applied again: then the movement stands and is
  /// left. Answers whether it was taken out.
  Future<bool> takeBack(DailyFinanceEntry e, FinanceOwner owner) async {
    final batchId = financeImportBatchOf(e.id);
    if (e.type == FinanceEntryType.expense && batchId != null) {
      return !await _held(
        batchId,
        () => _settle(owner, e.id, e.amount, e.date),
      );
    }
    // An income, or a row of a statement run, was never in the spending.
    return RecordErasureHook.guard([e.id], () async {
      owner.check();
      if (await _store.standing(owner.ref, e.id) != null) return false;
      await _unlist(e.id, owner);
      return true;
    });
  }
}
