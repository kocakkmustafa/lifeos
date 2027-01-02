import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType;
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// Brain sink of the spending series: add or take back the contribution of
/// one movement (`CaptureBrainBridge.ingest` / `.withdraw` with
/// `CaptureType.expense`), both repeatable per [mutationId].
abstract interface class SpendingBrainCell {
  Future<void> add(double amount, DateTime day, String mutationId);
  Future<void> remove(DateTime day, String mutationId);
}

/// L2-043 — the finance method of the story slice (`requests/L2-062.md`
/// sections 11 P1, 12 point 1, 13 and 14 point 1).
///
/// [record] writes ONE journaled Drift movement (kind `finance_tx`), keyed
/// by the story's idempotency key; nothing else. The Today strip row (Hive)
/// and the brain cell are DERIVED from it by [settle], with the movement id
/// as their id: missing ones of applied movements are written, those of
/// movements taken back by an undo are removed. Every step is repeatable
/// without a double, so a cut between `applied` (or `undone`) and [settle]
/// is repaired by the next [settle]. [settlePending] settles every day with
/// a story journal row newer than the owner's last finished mark (start of
/// the app; no day limit) and moves the mark only after success.
final class FinanceStoryExpense {
  FinanceStoryExpense(
    this._store,
    this._repo,
    this._brain,
    this._journal, {
    String? Function(String note, double amount)? categoryOf,
    // The parameter is public, the field is private.
    // ignore: prefer_initializing_formals
  }) : _categoryOf = categoryOf;

  final FinanceStoryExpenseStore _store;
  final FinanceRepository _repo;
  final SpendingBrainCell _brain;
  final FinanceBridgeJournal _journal;

  /// The person's own category rules, asked when no category is given, as
  /// for an expense typed in the finance screens.
  final String? Function(String note, double amount)? _categoryOf;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Movement id of an expense with [key] on [day].
  static String txId(DateTime day, String key) =>
      financeStoryTxId(dayKey(day), key);

  /// Writes the expense as one journaled movement of [ownerRef] through
  /// [gate]; refused (nothing written) when the active finance owner is
  /// another. The same [key] again is `duplicate` with the same journal id.
  Future<WriteResult> record(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required double amount,
    required DateTime day,
    String? category,
    String? note,
    WriteSource source = WriteSource.ui,
    WriteOrigin origin = WriteOrigin.confirmed,
    DateTime? occurredAt,
  }) async {
    final owner = _ownerOf(ownerRef);
    final d = DateTime(day.year, day.month, day.day);
    final now = DateTime.now();
    final named = (category == null || category.trim().isEmpty)
        ? _categoryOf?.call(note ?? '', amount)
        : category;
    final result = await _store.write(
      gate,
      ownerRef: owner.ref,
      key: key,
      source: source,
      origin: origin,
      occurredAt: (occurredAt ?? now).toUtc().millisecondsSinceEpoch,
      tx: FinanceTransaction(
        id: txId(d, key),
        date: dayKey(d),
        type: FinanceEntryType.expense,
        amount: amount,
        category: (named == null || named.trim().isEmpty) ? 'general' : named,
        note: note ?? '',
        createdAt: now,
        updatedAt: now,
      ),
    );
    // The same key after its movement was taken back runs nothing; never
    // answer that as stored. The story gives a new key for a new choice.
    if (result.duplicate &&
        !(await _store.storedOn(
          owner.ref,
          dayKey(d),
        )).any((t) => t.id == txId(d, key))) {
      throw FinanceStoryKeyTakenBack(key);
    }
    return result;
  }

  /// L2-080 — corrects amount and note of the story movement saved under
  /// [storyKey] (one journaled update keyed by [key]); refused when the
  /// active finance owner is another, or when [day] is not the movement's
  /// day (a day change moves no movement: nothing is written).
  Future<WriteResult> change(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required String storyKey,
    required double amount,
    required DateTime day,
    String? note,
    WriteSource source = WriteSource.ui,
    DateTime? occurredAt,
  }) async {
    final owner = _ownerOf(ownerRef);
    final tx = await _store.byKey(owner.ref, storyKey);
    final id = txId(day, storyKey);
    // Another day than the movement's: refused (a missing movement goes to
    // the gate, which answers a retry of a change that stood as that write
    // and writes nothing else).
    if (tx != null && tx.id != id) return _otherDay;
    owner.check();
    return _store.change(
      gate,
      ownerRef: owner.ref,
      key: key,
      txId: id,
      amount: amount,
      note: note ?? '',
      source: source,
      occurredAt: (occurredAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch,
    );
  }

  /// L2-080 — deletes the story movement saved under [storyKey] (one
  /// journaled delete keyed by [key]; the row is marked, the undo brings it
  /// back).
  Future<WriteResult> remove(
    JournaledWriter gate, {
    required String ownerRef,
    required String key,
    required String storyKey,
    required DateTime day,
    WriteSource source = WriteSource.ui,
    DateTime? occurredAt,
  }) async {
    final owner = _ownerOf(ownerRef);
    final tx = await _store.byKey(owner.ref, storyKey);
    final id = txId(day, storyKey);
    if (tx != null && tx.id != id) return _otherDay;
    owner.check();
    return _store.remove(
      gate,
      ownerRef: owner.ref,
      key: key,
      txId: id,
      source: source,
      occurredAt: (occurredAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch,
    );
  }

  static const _otherDay = WriteResult(
    status: WriteStatus.rejected,
    error: 'day',
  );

  /// Derived rows of [ownerRef]'s story expenses on [day]: written where
  /// missing, removed where the movement was taken back. Fails (writes
  /// nothing) when the active finance owner is not [ownerRef].
  Future<void> settle(String ownerRef, String day) async {
    final owner = _ownerOf(ownerRef);
    final date = DateTime.parse(day);
    await _repo.ensureBoxOpen();
    owner.check();
    final stored = await _store.storedOn(owner.ref, day);
    // L2-080: a movement deleted from the history goes like one taken back.
    final takenBack = {
      ...await _store.takenBackOn(owner.ref, day),
      ...await _store.deletedOn(owner.ref, day),
    };
    owner.check();
    final shownRows = {
      for (final e in await _repo.entriesOn(date))
        if (financeStoryDayOf(e.id) == day) e.id: e,
    };
    for (final id in {for (final t in stored) t.id, ...takenBack}) {
      // A change of this movement holds its lock until the list and the
      // spending followed: what was read above may be from before it.
      await RecordErasureHook.guard([id], () async {
        owner.check();
        final t = await _store.standing(owner.ref, id);
        owner.check();
        if (t == null) {
          if (!takenBack.contains(id)) return;
          if (shownRows.containsKey(id)) {
            await _repo.deleteEntryAs(id, owner);
            owner.check();
          }
          await _brain.remove(date, id);
        } else {
          await _settleOne(t, shownRows[id], date, owner);
        }
        owner.check();
      });
    }
  }

  Future<void> _settleOne(
    FinanceTransaction t,
    DailyFinanceEntry? row,
    DateTime date,
    FinanceOwner owner,
  ) async {
    // L2-080: a corrected movement (or one whose correction was undone)
    // replaces its derived row and its brain contribution.
    final differs =
        row != null && (row.amount != t.amount || (row.note ?? '') != t.note);
    if (differs) {
      await _repo.deleteEntryAs(t.id, owner);
      owner.check();
    }
    if (row == null || differs) {
      await _repo.addEntryAs(
        DailyFinanceEntry(
          id: t.id,
          date: date,
          type: t.type,
          amount: t.amount,
          category: t.category,
          note: t.note.isEmpty ? null : t.note,
          createdAt: t.createdAt,
        ),
        owner,
      );
      owner.check();
    }
    // The brain cell keeps the first amount of an id: its contribution is
    // taken back and added again from the movement as it stands, so a
    // correction (or its undo) settled elsewhere is never left behind.
    await _brain.remove(date, t.id);
    owner.check();
    await _brain.add(t.amount, date, t.id);
  }

  /// Settles every day of [ownerRef] with a story journal row newer than
  /// its last finished mark, then moves the mark.
  Future<void> settlePending(String ownerRef) async {
    final owner = _ownerOf(ownerRef);
    // No story movement of this owner at all: nothing to settle, and the
    // mark's store is not opened (a list read right before a close).
    if ((await _store.journalSince(owner.ref, 0)).newest == null) return;
    owner.check();
    final mark = await _journal.settleMark(owner);
    final since = await _store.journalSince(owner.ref, mark);
    final newest = since.newest;
    if (newest == null) return;
    for (final day in since.days.toList()..sort()) {
      await settle(owner.ref, day);
    }
    await _journal.moveSettleMark(owner, newest);
  }

  static FinanceOwner _ownerOf(String ownerRef) {
    final owner = FinanceOwner.capture();
    if (owner.ref != ownerRef) {
      throw StateError('Active finance owner is not the expense owner');
    }
    return owner;
  }
}

/// The movement of this idempotency key was taken back by an undo: the gate
/// answers the same key with `duplicate` and writes nothing. A new choice of
/// the story needs a new key.
final class FinanceStoryKeyTakenBack implements Exception {
  const FinanceStoryKeyTakenBack(this.key);
  final String key;
  @override
  String toString() => 'Story expense key was taken back: $key';
}

/// [SpendingBrainCell] over the capture brain bridge's spending series.
final class BridgeSpendingBrainCell implements SpendingBrainCell {
  BridgeSpendingBrainCell(this._ingest, this._withdraw);

  final Future<void> Function(
    CaptureType type,
    double amount,
    DateTime day, {
    String? mutationId,
  })
  _ingest;
  final Future<void> Function(CaptureType type, DateTime day, String id)
  _withdraw;

  @override
  Future<void> add(double amount, DateTime day, String mutationId) =>
      _ingest(CaptureType.expense, amount, day, mutationId: mutationId);

  @override
  Future<void> remove(DateTime day, String mutationId) =>
      _withdraw(CaptureType.expense, day, mutationId);
}

/// L2-063: the record id the story origin memory keeps for the story expense
/// movement [txId] (`expense:<key>`), or null for another movement.
String? storyRecordIdOfTx(String txId) {
  final day = financeStoryDayOf(txId);
  if (day == null) return null;
  return 'expense:${txId.substring(financeStoryIdPrefix.length + 11)}';
}
