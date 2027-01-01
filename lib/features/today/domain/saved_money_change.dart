/// L2-080 — corrects or deletes ONE saved expense or income by its own id,
/// from the list that shows it, and takes that change back.
///
/// The movement of the main database is changed first, as one journaled
/// write. The row of the day's list and the day's spending in the brain are
/// DERIVED from it, and only where they held this record before. A mark
/// written before the change names both, so a cut in between is finished by
/// [finishPending]; every step can be repeated without counting twice.
///
/// A movement of a file is deleted the same way and never corrected.
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart'
    show CaptureCandidateRow;
import 'package:lifeos/data/repositories/write/finance_saved_movement_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart'
    show financeImportIdPrefix, isFinanceImportUnnamed;
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_spending_fanout.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart'
    show storyRecordIdOfTx;
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/features/today/domain/import_spending.dart';
import 'package:lifeos/features/today/domain/story_words.dart';
import 'package:uuid/uuid.dart';

class SavedMoneyChange {
  SavedMoneyChange({
    required this._store,
    required this._repo,
    required this._journal,
    required this._imports,
    required this._eraser,
    required this._sentences,
    required this._spend,
    required this._changed,
  });

  final FinanceSavedMovementStore _store;
  final FinanceRepository _repo;
  final FinanceBridgeJournal _journal;
  final ImportSpending _imports;
  final CaptureRecordEraser _eraser;
  final CaptureSentences _sentences;

  /// Adds one contribution to the spending of a day, once per id.
  final OwnedSpendingIngest _spend;

  /// Told after a change of [day] stands, so that open screens read again.
  final void Function(DateTime day) _changed;

  static const _uuid = Uuid();
  final _looked = <String>{};

  /// True for a record whose amount can be corrected; the one of a file says
  /// what the file says. While the story's own history is offered, a screen
  /// leaves the story's movements to it.
  static bool covers(String id, String type) =>
      FinanceSavedMovementStore.covers(id, type);

  /// True for a movement of the ordinary import. The day's spending holds its
  /// amount under its id, or without one when it was imported before the ids
  /// were kept. A row of a statement run is listed and was never added there,
  /// so nothing of it can be taken out.
  static bool _ofFile(String id) => id.startsWith(financeImportIdPrefix);

  /// True for a record that can be deleted, also one of a file.
  static bool deletes(String type) => FinanceSavedMovementStore.deletes(type);

  /// [shown]: the amount the person sees; a record changed since is another
  /// one than they mean, and is left as it is.
  Future<RecordChangeAnswer> correct(
    String id,
    double amount, {
    double? shown,
  }) => !amount.isFinite || amount <= 0
      ? Future.value(const RecordChangeAnswer.notDone())
      : _change(
          id,
          (gate, owner, key) => _store.correct(
            gate,
            ownerRef: owner.ref,
            key: key,
            id: id,
            amount: amount,
          ),
          may: covers,
          shown: shown,
        );

  Future<RecordChangeAnswer> delete(String id, {double? shown}) => _change(
    id,
    (gate, owner, key) =>
        _store.remove(gate, ownerRef: owner.ref, key: key, id: id),
    may: (_, type) => deletes(type),
    takesWords: true,
    shown: shown,
  );

  Future<RecordChangeAnswer> _change(
    String id,
    Future<WriteResult> Function(
      JournaledWriter gate,
      FinanceOwner owner,
      String key,
    )
    write, {
    required bool Function(String id, String type) may,
    bool takesWords = false,
    double? shown,
  }) {
    // The account whose list was tapped, taken before any wait: its key, for
    // a captured owner refuses to be read after a switch.
    final ref = FinanceOwner.tryCapture()?.ref;
    const no = RecordChangeAnswer.notDone();
    if (ref == null) return Future.value(no);
    return AccountSwitchBarrier.hold(() async {
      // Before the lock of the record: the day of a cut import is brought to
      // the movements first, then this one is taken out of it.
      if (_ofFile(id)) await _imports.finishPending();
      return RecordErasureHook.guard([id], () async {
        final gate = JournaledWriters.current;
        final owner = FinanceOwner.tryCapture();
        if (gate == null || owner == null || owner.ref != ref) return no;
        final tx = await _store.standing(owner.ref, id);
        final day = tx == null ? null : DateTime.tryParse(tx.date);
        if (tx == null || day == null || !may(id, tx.type)) return no;
        if (shown != null && shown != tx.amount) return no;
        if (await _unfinished(id, owner)) return no;
        final story = takesWords
            ? await storyWordsOf(ref, {?storyRecordIdOfTx(id)})
            : const <String, StoryOriginRef>{};
        final mark = FinanceFollowMark(
          id: id,
          day: day,
          inList: await _row(id, day) != null,
          inBrain:
              await _eraser.countsSpending(day, id) ||
              isFinanceImportUnnamed(id) &&
                  tx.type == 'expense' &&
                  await _eraser.holdsUnnamed(day, tx.amount),
        );
        await _journal.markFollow(mark, owner);
        final r = await write(gate, owner, 'list-money-${_uuid.v4()}');
        final jid = r.journalId;
        if (!r.ok || jid == null) {
          await _journal.clearFollow(id, owner);
          return no;
        }
        final said = takesWords
            ? await _sentences.takeAfterDelete(ref, id)
            : const <CaptureCandidateRow>[];
        await _follow(mark, owner);
        _changed(day);
        return RecordChangeAnswer(
          RecordChange.done,
          undo: () => _undo(mark, jid, ref, said, story),
        );
      });
    });
  }

  Future<RecordChange> _undo(
    FinanceFollowMark mark,
    String journalId,
    String ref,
    List<CaptureCandidateRow> said,
    StoryWords story,
  ) => AccountSwitchBarrier.hold(
    () => RecordErasureHook.guard([mark.id], () async {
      final gate = JournaledWriters.current;
      final now = FinanceOwner.tryCapture();
      if (gate == null || now == null || now.ref != ref) {
        return RecordChange.notDone;
      }
      // A mark still standing belongs to the change itself, whose list and
      // spending did not follow yet: it goes only when they do.
      final owed = (await _journal.follows(now)).any((m) => m.id == mark.id);
      if (!owed) await _journal.markFollow(mark, now);
      Future<bool> stands() async =>
          await _store.standing(ref, mark.id) != null;
      final r = await bringStoryWordsBack(
        ref,
        story,
        () => _sentences.bringBack(
          said,
          () => gate.undo(journalId, ownerRef: now.ref),
          owner: ref,
          entryId: mark.id,
          stands: stands,
        ),
        stands: stands,
      );
      switch (r.status) {
        case UndoStatus.undone:
        case UndoStatus.duplicate:
          await _follow(mark, now);
          _changed(mark.day);
          return RecordChange.done;
        case UndoStatus.interfered:
          if (!owed) await _journal.clearFollow(mark.id, now);
          return RecordChange.changedSince;
        case UndoStatus.foreignOwner:
        case UndoStatus.expired:
        case UndoStatus.unknown:
        case UndoStatus.failed:
          if (!owed) await _journal.clearFollow(mark.id, now);
          return RecordChange.notDone;
      }
    }),
  );

  /// Finishes the changes of this owner that were cut before the day's list
  /// and spending followed. Looked for once per owner; never throws.
  Future<void> finishPending() async {
    await _imports.finishPending();
    final owner = FinanceOwner.tryCapture();
    if (owner == null || !_looked.add(owner.ref)) return;
    try {
      for (final m in await _journal.follows(owner)) {
        await RecordErasureHook.guard([m.id], () async {
          owner.check();
          await _follow(m, owner);
        });
      }
    } catch (e) {
      _looked.clear();
      debugPrint('SavedMoneyChange: not finished: ${e.runtimeType}');
    }
  }

  /// The save of [id] itself was cut and is not finished yet: the repair of
  /// that save would write the first amount again.
  Future<bool> _unfinished(String id, FinanceOwner owner) async {
    if (await _imports.owes(id, owner)) return true;
    final row = await _journal.row(id);
    if (row != null &&
        FinanceOwnerEnvelope.owns(row, owner.ref) &&
        row['state'] == FinanceBridgeJournal.pending) {
      return true;
    }
    final open = await _repo.pendingManual(
      ScopeService.currentScope(),
      BackupLifecycle.revision,
    );
    return open.any((i) => i.id == id);
  }

  Future<DailyFinanceEntry?> _row(String id, DateTime day) async {
    await _repo.ensureBoxOpen();
    return _repo.listEntriesByDate(day).where((e) => e.id == id).firstOrNull;
  }

  /// Brings the day's list and spending to the movement as it stands now.
  /// The movement is stored already: a failure here keeps the mark and is
  /// finished later, it does not make the change undone.
  Future<void> _follow(FinanceFollowMark m, FinanceOwner owner) async {
    try {
      final tx = await _store.standing(owner.ref, m.id);
      final row = await _row(m.id, m.day);
      if (tx == null) {
        if (row != null) await _repo.deleteEntryAs(m.id, owner);
      } else if (m.inList && (row == null || row.amount != tx.amount)) {
        await _repo.addEntryAs(
          DailyFinanceEntry(
            id: tx.id,
            date: m.day,
            type: tx.type,
            amount: tx.amount,
            category: row == null ? tx.category : row.category,
            targetAssetId: row?.targetAssetId,
            note: tx.note.isEmpty ? null : tx.note,
            createdAt: row?.createdAt ?? tx.createdAt,
          ),
          owner,
        );
      }
      if (m.inBrain && _ofFile(m.id)) {
        // An amount of a file stays where it is, for a day that held one is
        // not the person's alone: taken out by an entry of its own, which
        // goes when the movement stands again.
        final out = 'file:${m.id}';
        final amount = await _store.amountOf(owner.ref, m.id);
        if (tx != null) {
          owner.check();
          await _eraser.dropSpending(m.day, out);
        } else if (amount != null) {
          await _spend(-amount, m.day, out, owner);
        }
      } else if (m.inBrain) {
        owner.check();
        await _eraser.dropSpending(m.day, m.id);
        if (tx != null) await _spend(tx.amount, m.day, m.id, owner);
      }
      // The sentence of a story goes with its movement.
      if (storyRecordIdOfTx(m.id) case final String record when tx == null) {
        await StoryOriginStores.current?.forgetRecord(owner.ref, record);
      }
      await _journal.clearFollow(m.id, owner);
    } catch (e) {
      _looked.clear();
      debugPrint('SavedMoneyChange: follows later: ${e.runtimeType}');
    }
  }
}
