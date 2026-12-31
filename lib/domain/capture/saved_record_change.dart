/// L2-080 — the answer of a correction or deletion made from the list that
/// shows a saved record. Pure Dart.
library;

/// What a change or its undo did.
enum RecordChange {
  done,

  /// Changed again since: the undo took nothing back.
  changedSince,

  /// Nothing was written.
  notDone,
}

/// The answer of one change; [undo] takes exactly this change back and is
/// there only when the change was written.
class RecordChangeAnswer {
  const RecordChangeAnswer(this.change, {this.undo, this.told = false});
  const RecordChangeAnswer.notDone() : this(RecordChange.notDone);

  /// Not done, and the person was already told why.
  const RecordChangeAnswer.refused() : this(RecordChange.notDone, told: true);
  final RecordChange change;
  final Future<RecordChange> Function()? undo;
  final bool told;
}
