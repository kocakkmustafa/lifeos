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

enum DuplicateVerdict { none, known, likely }

/// What the doubles rules need from outside, given by the application layer.
abstract interface class SourceMemory {
  /// Refs of [refs] already written for [ownerRef] (any attempt), read from
  /// the journal of the write gate and from saved records' refs.
  Future<Set<SourceRecordRef>> known(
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
  });

  final SourceRead read;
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
  final knownRefs = records.isEmpty
      ? const <SourceRecordRef>{}
      : await memory.known(ownerRef, [for (final r in records) r.ref]);
  final fresh = <SourceRecord>[];
  final known = <SourceRecord>[];
  final same = <SourceRecord>[];
  for (final r in records) {
    if (knownRefs.contains(r.ref)) {
      known.add(r);
    } else if (likely != null && await likely(r)) {
      same.add(r);
    } else {
      fresh.add(r);
    }
  }
  return SortedRead(read: read, fresh: fresh, known: known, likely: same);
}

/// Status after a sorted read.
SourceStatus statusOfSorted(SortedRead s, {SourceStatus? before}) =>
    statusAfter(
      s.read,
      before: before,
      known: s.known.length,
      conflicts: s.likely.length,
      usableCount: s.fresh.length + s.known.length + s.likely.length,
    );
