/// L2-080 — corrects or deletes ONE saved day entry (water, sleep) by its own
/// id, from the list that shows it: one journaled write through the gate, the
/// day's brain cell follows, and the change can be taken back. The AI journal
/// keeps the same number a second time in the day's health row, which fills
/// a night without an entry: that copy goes along. Another
/// account's entry is never touched, and without a gate nothing is written.
///
/// This is not the whole erasure ([CaptureRecordEraser.erase]), which keeps
/// nothing to bring back.
library;

import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/repositories/write/health_day_writes.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:uuid/uuid.dart';

class SavedDayEntryChange {
  SavedDayEntryChange(this._eraser, this._day, {HealthEntryWrites? writes})
    : _writes = writes ?? HealthEntryWrites();

  final HealthDayWrites _day;
  final CaptureRecordEraser _eraser;
  final HealthEntryWrites _writes;
  static const _uuid = Uuid();

  static EraseKind? _kindOf(DailyEntry e) => switch (e.trackerType) {
    TrackerTypes.hydrationMl => EraseKind.water,
    TrackerTypes.sleepTstMin => EraseKind.sleep,
    _ => null,
  };

  /// [value] in the unit the entry is stored in. The rest of [e] stays. A
  /// night longer than a day is no value, as when it is first told.
  Future<RecordChangeAnswer> correct(DailyEntry e, double value) =>
      !value.isFinite ||
          value <= 0 ||
          (_kindOf(e) == EraseKind.sleep && value > 24 * 60)
      ? Future.value(const RecordChangeAnswer.notDone())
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
      String? copy;
      final r = await RecordErasureHook.guard<WriteResult?>([e.id], () async {
        // The list may be older than the store: a record that is gone is not
        // "deleted", and only the value of a standing one changes.
        final now = await _writes.stored(owner, e.id);
        if (now == null) return null;
        copy = await _changeCopy(e, now['value'], value);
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
        if (!w.ok) await _undoCopy(copy, owner);
        return w;
      });
      final jid = r?.journalId;
      if (r == null || !r.ok || jid == null) {
        return const RecordChangeAnswer.notDone();
      }
      if (kind != null) await _eraser.settleDay(kind, e.date);
      return RecordChangeAnswer(
        RecordChange.done,
        undo: () => _undo(e, jid, scope, owner, before, copy),
      );
    });
  }

  /// The number of the day's health row that is the copy of [e] (it equals
  /// [was]) becomes [value]. The last night of a day takes the row's night
  /// along whatever it says: the sleep screen would show it with nothing to
  /// open. The journal id, or null when nothing was written.
  Future<String?> _changeCopy(DailyEntry e, Object? was, double? value) async {
    final gate = JournaledWriters.current;
    if (gate == null || was is! num) return null;
    final sleep = _kindOf(e) == EraseKind.sleep;
    if (!sleep && _kindOf(e) != EraseKind.water) return null;
    final per = sleep ? 60 : 1;
    final last = sleep && value == null && !await _eraser.hasOther(e);
    String two(int n) => '$n'.padLeft(2, '0');
    final r = await _day.changeFigure(
      gate,
      OwnerAtWrite.now(),
      '${'${e.date.year}'.padLeft(4, '0')}-${two(e.date.month)}-'
      '${two(e.date.day)}',
      sleep ? HealthDayFigure.sleep : HealthDayFigure.water,
      asSeen: (now) =>
          now > 0 && (last || (now * per - was).abs() <= (sleep ? .01 : .5)),
      value: (value ?? 0) / per,
    );
    return r != null && r.ok ? r.journalId : null;
  }

  static Future<void> _undoCopy(String? journalId, String owner) async {
    if (journalId == null) return;
    await JournaledWriters.current?.undo(journalId, ownerRef: owner);
  }

  Future<RecordChange> _undo(
    DailyEntry e,
    String journalId,
    String scope,
    String owner,
    Cell? before,
    String? copy,
  ) => AccountSwitchBarrier.hold(() async {
    final gate = JournaledWriters.current;
    if (gate == null || ScopeService.currentScope() != scope) {
      return RecordChange.notDone;
    }
    final r = await RecordErasureHook.guard<UndoResult>([
      e.id,
    ], () => gate.undo(journalId, ownerRef: owner));
    switch (r.status) {
      case UndoStatus.undone:
      case UndoStatus.duplicate:
        // Not taken back when the day's row changed since: the entry counts.
        await _undoCopy(copy, owner);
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
