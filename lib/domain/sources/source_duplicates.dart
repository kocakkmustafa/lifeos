/// L2-151 — which records of a read are new, already written (known) or the
/// same thing as a record saved by another path (likely). Pure Dart.
///
/// Rules, in this order (requests/L2-151.md section 3.3):
/// 1. known: a write of this record exists for the owner (its journal key),
///    or a saved record carries this record's ref. Not shown, counted. Also a
///    record that was erased for good stays known: erasure keeps the journal
///    row, so the next read never offers it again as new.
/// 2. likely: the kind recognises the same thing from another path. Shown as
///    a conflict; the default writes nothing.
/// 3. none: a normal item.
library;

import 'package:lifeos/domain/sources/source_types.dart';

enum SourceDuplicate { none, known, likely }

/// The first name of [SourceDuplicate]; another `DuplicateVerdict` lives in
/// `capture_candidate.dart`. Kept until the story files use the new name.
typedef DuplicateVerdict = SourceDuplicate;

/// What the journal knows of one source record of one owner.
class SourceTrace {
  const SourceTrace({
    required this.lastAttempt,
    this.written = true,
    this.undone = false,
  });

  /// Highest attempt that has a journal row in any state (1 = first). A
  /// failed or rolled back key is never used again: the gate answers it as a
  /// duplicate.
  final int lastAttempt;

  /// An attempt was written (applied). Only then is the record known.
  final bool written;

  /// The newest written attempt was undone by the person. It stays known
  /// (the person decided); offering it again writes [nextAttempt].
  final bool undone;

  int get nextAttempt => lastAttempt + 1;

  @override
  bool operator ==(Object other) =>
      other is SourceTrace &&
      other.lastAttempt == lastAttempt &&
      other.written == written &&
      other.undone == undone;

  @override
  int get hashCode => Object.hash(lastAttempt, written, undone);

  @override
  String toString() =>
      'SourceTrace($lastAttempt, written: $written, undone: $undone)';
}

/// What the doubles rules need from outside, given by the data layer
/// (`journal_source_memory.dart`).
abstract interface class SourceMemory {
  /// Traces of those [refs] that have a journal row of [ownerRef] (any
  /// attempt, any state). A ref without a trace was never tried.
  Future<Map<SourceRecordRef, SourceTrace>> traces(
    String ownerRef,
    List<SourceRecordRef> refs,
  );
}

/// Decides "same thing from another path" for one record; null = the kind of
/// this record does not recognise doubles (then rule 2 never applies).
typedef LikelyCheck = Future<bool> Function(SourceRecord record);

class SortedRead {
  const SortedRead({
    required this.read,
    required this.fresh,
    required this.known,
    required this.likely,
    this.traces = const {},
  });

  final SourceRead read;

  /// Journal traces of the [known] records.
  final Map<SourceRecordRef, SourceTrace> traces;

  /// Known records the person had undone.
  int get undoneCount =>
      known.where((r) => traces[r.ref]?.undone ?? false).length;
  final List<SourceRecord> fresh;
  final List<SourceRecord> known;
  final List<SourceRecord> likely;
}

/// Sorts the usable records of [read] by rules 1 to 3. Two records of one
/// read with the same ref are one record (the first is kept).
Future<SortedRead> sortRead(
  SourceRead read, {
  required String ownerRef,
  required SourceMemory memory,
  LikelyCheck? likely,
}) async {
  final unique = <SourceRecordRef, SourceRecord>{};
  for (final r in read.usable) {
    unique.putIfAbsent(r.ref, () => r);
  }
  final records = unique.values.toList();
  final traces = records.isEmpty
      ? const <SourceRecordRef, SourceTrace>{}
      : await memory.traces(ownerRef, [for (final r in records) r.ref]);
  final fresh = <SourceRecord>[];
  final known = <SourceRecord>[];
  final same = <SourceRecord>[];
  for (final r in records) {
    if (traces[r.ref]?.written ?? false) {
      known.add(r);
    } else if (likely != null && await likely(r)) {
      same.add(r);
    } else {
      fresh.add(r);
    }
  }
  return SortedRead(
    read: read,
    fresh: fresh,
    known: known,
    likely: same,
    traces: {for (final r in known) r.ref: traces[r.ref]!},
  );
}

/// Status after a sorted read.
SourceStatus statusOfSorted(SortedRead s, {SourceStatus? before}) =>
    statusAfter(
      s.read,
      before: before,
      known: s.known.length,
      conflicts: s.likely.length,
      usableCount: s.fresh.length + s.known.length + s.likely.length,
      undone: s.undoneCount,
    );
