/// L2-080 — corrects or deletes ONE saved day entry (water, sleep) by its own
/// id, from the list that shows it: one journaled write through the gate, the
/// day's brain cell follows, and the change can be taken back. The AI journal
/// keeps the same number a second time in the day's health row, which fills
/// a night without an entry: that copy goes along, and so does the sentence
/// the entry was made from. Another
/// account's entry is never touched, and without a gate nothing is written.
///
/// This is not the whole erasure ([CaptureRecordEraser.erase]), which keeps
/// nothing to bring back.
library;

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart'
    show CaptureCandidateRow;
import 'package:lifeos/data/repositories/write/health_day_writes.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart'
    show kAiChatEntrySource;
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:uuid/uuid.dart';

/// A number of the day's row that went along with its entry.
typedef _Copy = ({
  String journalId,
  String date,
  HealthDayFigure figure,
  num from,
  num to,
});

class SavedDayEntryChange {
  SavedDayEntryChange(
    this._eraser,
    this._day,
    this._sentences, {
    HealthEntryWrites? writes,
  }) : _writes = writes ?? HealthEntryWrites();

  final HealthDayWrites _day;
  final CaptureSentences _sentences;
  final CaptureRecordEraser _eraser;
  final HealthEntryWrites _writes;
  static const _uuid = Uuid();

  /// The sources whose water is written into the day's row as well: the
  /// journal, and the first water of a new person.
  static const _inRow = {kAiChatEntrySource, 'onboarding_v2'};

  static EraseKind? _kindOf(DailyEntry e) => switch (e.trackerType) {
    TrackerTypes.hydrationMl => EraseKind.water,
    TrackerTypes.sleepTstMin => EraseKind.sleep,
    _ => null,
  };

  /// [value] in the unit the entry is stored in. The rest of [e] stays. A
  /// night longer than a day is no value, as when it is first told.
  Future<RecordChangeAnswer> correct(DailyEntry e, double value) async =>
      !value.isFinite ||
          value <= 0 ||
          (_kindOf(e) == EraseKind.sleep && value > 24 * 60)
      ? const RecordChangeAnswer.notDone()
      : !await HealthValueConsent.given()
      ? const RecordChangeAnswer.refused()
      : _change(e, value);

  Future<RecordChangeAnswer> delete(DailyEntry e) => _change(e, null);

  /// [value] null: the entry goes.
  Future<RecordChangeAnswer> _change(DailyEntry e, double? value) {
    final op = value == null ? WriteOp.delete : WriteOp.update;
    // The account whose list was tapped, taken before any wait.
    final scope = ScopeService.currentScope();
    final owner = ownerRefForScope(scope);
    return AccountSwitchBarrier.hold(() async {
      if (ScopeService.currentScope() != scope) {
        return const RecordChangeAnswer.notDone();
      }
      final kind = _kindOf(e);
      final before = kind == null ? null : await _eraser.dayCell(kind, e.date);
      _Copy? copy;
      var said = const <CaptureCandidateRow>[];
      final r = await RecordErasureHook.guard<WriteResult?>([e.id], () async {
        // The list may be older than the store: a record that is gone is not
        // "deleted", and only the value of a standing one changes.
        final now = await _writes.stored(owner, e.id);
        if (now == null) return null;
        Future<_Copy?> follow() => _changeCopy(e, now['value'], value, scope);
        // After a deletion the row shows an entry that was there before.
        copy = await (value == null
            ? HealthValueConsent.kept(follow)
            : follow());
        final w = await _writes.write(
          HealthEntryWrite(
            ownerRef: owner,
            idempotencyKey: 'list-${op.name}-${_uuid.v4()}',
            op: op,
            recordId: e.id,
            source: WriteSource.ui,
            occurredAt: DateTime.now(),
            entry: value == null ? null : {...now, 'value': value},
          ),
        );
        if (!w.ok) await _undoCopy(copy, scope);
        if (w.ok && value == null) {
          said = await _sentences.takeAfterDelete(owner, e.id);
        }
        return w;
      });
      final jid = r?.journalId;
      if (r == null || !r.ok || jid == null) {
        return const RecordChangeAnswer.notDone();
      }
      if (kind != null) await _eraser.settleDay(kind, e.date);
      return RecordChangeAnswer(
        RecordChange.done,
        undo: () => _undo(e, jid, scope, owner, before, copy, said),
      );
    });
  }

  /// The number of the day's health row that is the copy of [e] (it equals
  /// [was]) becomes [value]; a deleted one gives way to the newest entry that
  /// stays; of water only the entries [_inRow] count, since what is entered by
  /// hand is never in the row. The last night of a day takes the row's night along
  /// whatever it says: the sleep screen would show it with nothing to open.
  /// Null when nothing was written.
  Future<_Copy?> _changeCopy(
    DailyEntry e,
    Object? was,
    double? value,
    String scope,
  ) async {
    final gate = JournaledWriters.current;
    if (gate == null || was is! num) return null;
    final sleep = _kindOf(e) == EraseKind.sleep;
    if (!sleep && _kindOf(e) != EraseKind.water) return null;
    if (!sleep && !_inRow.contains(e.source)) return null;
    final others = [
      for (final x in await _eraser.othersOf(e))
        if (sleep || _inRow.contains(x.source)) x,
    ];
    if (ScopeService.currentScope() != scope) return null;
    final per = sleep ? 60 : 1;
    bool same(num a, num b) => (a - b).abs() <= (sleep ? .01 : .5);
    // Another entry says the same number: the row is right for that one.
    if (others.any((x) => same(x.value, was))) return null;
    final last = sleep && value == null && others.isEmpty;
    final figure = sleep ? HealthDayFigure.sleep : HealthDayFigure.water;
    final to = (value ?? (others.isEmpty ? 0 : others.last.value)) / per;
    String two(int n) => '$n'.padLeft(2, '0');
    final date =
        '${'${e.date.year}'.padLeft(4, '0')}-${two(e.date.month)}-'
        '${two(e.date.day)}';
    num? from;
    final r = await _day.changeFigure(
      gate,
      OwnerAtWrite(scope),
      date,
      figure,
      asSeen: (now) {
        from = now;
        return now > 0 && (last || same(now * per, was));
      },
      value: to,
    );
    final jid = r != null && r.ok ? r.journalId : null;
    return jid == null || from == null
        ? null
        : (journalId: jid, date: date, figure: figure, from: from!, to: to);
  }

  /// Takes the copy back. When something else of the day's row changed since,
  /// only this number goes back, and only while it is still the one written.
  Future<void> _undoCopy(_Copy? copy, String scope) async {
    final gate = JournaledWriters.current;
    if (copy == null || gate == null) return;
    final owner = OwnerAtWrite(scope);
    final r = await gate.undo(copy.journalId, ownerRef: owner.ownerRef);
    if (r.status != UndoStatus.interfered) return;
    await HealthValueConsent.kept(
      () => _day.changeFigure(
        gate,
        owner,
        copy.date,
        copy.figure,
        asSeen: (now) => (now - copy.to).abs() < .5 / 60,
        value: copy.from,
      ),
    );
  }

  Future<RecordChange> _undo(
    DailyEntry e,
    String journalId,
    String scope,
    String owner,
    Cell? before,
    _Copy? copy,
    List<CaptureCandidateRow> said,
  ) => AccountSwitchBarrier.hold(() async {
    final gate = JournaledWriters.current;
    if (gate == null || ScopeService.currentScope() != scope) {
      return RecordChange.notDone;
    }
    final r = await RecordErasureHook.guard<UndoResult>(
      [e.id],
      () => _sentences.bringBack(
        said,
        () => gate.undo(journalId, ownerRef: owner),
        owner: owner,
        entryId: e.id,
        stands: () async => await _writes.stored(owner, e.id) != null,
      ),
    );
    switch (r.status) {
      case UndoStatus.undone:
      case UndoStatus.duplicate:
        await _undoCopy(copy, scope);
        final kind = _kindOf(e);
        if (kind != null) {
          await _eraser.settleDay(kind, e.date, gone: before);
        }
        return RecordChange.done;
      case UndoStatus.interfered:
        return RecordChange.changedSince;
      case UndoStatus.foreignOwner:
      case UndoStatus.expired:
      case UndoStatus.unknown:
      case UndoStatus.failed:
        return RecordChange.notDone;
    }
  });
}
