/// The spending of the days of an ordinary file import, each amount under
/// the id of its movement, and finished when the import was cut.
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
    show SpendingBrainIngest;
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';

/// One expense of a run: its place in the plan, its amount, its day.
typedef ImportedExpense = ({int index, double amount, DateTime day});

class ImportSpending {
  ImportSpending({
    required this._store,
    required this._journal,
    required this._eraser,
    required this._spend,
  });

  final FinanceSavedMovementStore _store;
  final FinanceBridgeJournal _journal;
  final CaptureRecordEraser _eraser;

  /// Adds one contribution to the spending of a day, once per id.
  final SpendingBrainIngest _spend;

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
    await finishPending();
    var marked = false;
    try {
      await _held(batchId, () async {
        final owner = FinanceOwner.capture();
        await write(() async {
          marked = true;
          await _journal.beginImport(batchId, owner);
        });
        for (final e in expenses) {
          owner.check();
          await _spend(e.amount, e.day, financeImportTxId(batchId, e.index));
        }
        if (marked) await _journal.endImport(batchId, owner);
      });
    } catch (_) {
      if (marked) await finishPending();
      rethrow;
    }
  }

  /// Finishes the cut runs of the owner who is active now. Never throws; a
  /// run that cannot be finished keeps its mark for the next time.
  Future<void> finishPending() async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return;
    try {
      for (final batchId in (await _journal.openImports(owner)).keys) {
        await _held(batchId, () => _finish(batchId, owner));
      }
    } catch (e) {
      debugPrint('ImportSpending: not finished: ${e.runtimeType}');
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
      for (final tx in await _store.expensesOfImport(owner.ref, batchId)) {
        final day = DateTime.parse(tx.date);
        await RecordErasureHook.guard([tx.id], () async {
          owner.check();
          if (await _store.standing(owner.ref, tx.id) == null) return;
          await _spend(tx.amount, day, tx.id);
        });
      }
    }
    await _journal.endImport(batchId, owner);
  }

  /// Takes the movement [e] of a run that was undone as a whole out of the
  /// spending of its day. Can be repeated.
  Future<void> takeBack(DailyFinanceEntry e) async {
    if (e.type != FinanceEntryType.expense ||
        financeImportBatchOf(e.id) == null) {
      return;
    }
    if (await _eraser.countsSpending(e.date, e.id)) {
      await _eraser.dropSpending(e.date, e.id);
    } else if (await _eraser.holdsUnnamed(e.date, e.amount)) {
      await _spend(-e.amount, e.date, 'file:${e.id}');
    }
  }
}
