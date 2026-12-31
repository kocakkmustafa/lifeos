/// L2-080 — corrects or deletes ONE number of a day's health row (calories,
/// protein, carbohydrates, fat: what a sentence to the AI journal saved),
/// from the list that shows it, and takes that change back. The rest of the
/// day stays. Another account's day is never touched.
library;

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/health_day_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

export 'package:lifeos/data/repositories/write/health_day_writes.dart'
    show HealthDayFigure;

/// One number as its list shows it. [ownerRef]: whose list that is.
class DayFigure {
  const DayFigure(this.ownerRef, this.date, this.figure, this.value);
  final String ownerRef;

  /// `YYYY-MM-DD`, as the row keeps it.
  final String date;
  final HealthDayFigure figure;
  final num value;
}

class SavedDayFigureChange {
  SavedDayFigureChange(AppDatabase db, {required this._changed})
    : _writes = HealthDayWrites(db);

  final HealthDayWrites _writes;

  /// Told after a change stands, so that open screens read again.
  final void Function() _changed;

  /// More than this is no amount of a day.
  static const max = 20000;

  /// The row keeps whole numbers: a part of one is refused, never rounded.
  Future<RecordChangeAnswer> correct(DayFigure f, double value) async =>
      value > 0 && value <= max && value % 1 == 0
      ? await HealthValueConsent.given()
            ? _change(f, value.toInt())
            : const RecordChangeAnswer.refused()
      : const RecordChangeAnswer.notDone();

  Future<RecordChangeAnswer> delete(DayFigure f) => _change(f, 0);

  /// The gate and the owner while the account of the list is still in.
  (JournaledWriter, OwnerAtWrite)? _now(DayFigure f) {
    final gate = JournaledWriters.current;
    final owner = OwnerAtWrite.now();
    return gate == null || owner.ownerRef != f.ownerRef ? null : (gate, owner);
  }

  Future<T> _held<T>(DayFigure f, Future<T> Function() body) =>
      RecordErasureHook.guard([
        Kinds042.healthDayId(OwnerAtWrite.now().scope, f.date),
      ], body);

  Future<RecordChangeAnswer> _change(DayFigure f, int value) =>
      _held(f, () async {
        final at = _now(f);
        if (at == null) return const RecordChangeAnswer.notDone();
        final (gate, owner) = at;
        final r = await _writes.changeFigure(
          gate,
          owner,
          f.date,
          f.figure,
          asSeen: (now) => now == f.value,
          value: value,
        );
        final journalId = r?.journalId;
        if (r == null || !r.ok || journalId == null) {
          return const RecordChangeAnswer.notDone();
        }
        _changed();
        return RecordChangeAnswer(
          RecordChange.done,
          undo: () => _undo(f, journalId),
        );
      });

  Future<RecordChange> _undo(DayFigure f, String journalId) =>
      _held(f, () async {
        final at = _now(f);
        if (at == null) return RecordChange.notDone;
        final (gate, owner) = at;
        final r = await gate.undo(journalId, ownerRef: owner.ownerRef);
        switch (r.status) {
          case UndoStatus.undone:
          case UndoStatus.duplicate:
            _changed();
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
