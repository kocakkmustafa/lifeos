/// L2-151 — from a source read to strip items and one status row
/// (requests/L2-151.md sections 3.3, 3.4 and 10). Reading writes nothing;
/// choose is one write per record through `StoryCommit.chooseSource`.
library;

import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// Reject reasons the strip itself gives.
const kRejectTypeNotChosen = 'type_not_chosen';
const kRejectNoAdapter = 'no_adapter';

/// The model check of L2-061 does not run on a source item (there is no
/// text); the source is the origin of every value (section 10 point 7).
const SourceVerdict kSourceVerdict = SourceVerdict(
  gaps: [],
  refused: {},
  conversions: {},
);

/// Item id of a source item (section 10 point 4).
String sourceItemId(SourceRecordRef ref) =>
    'src:${ref.sourceId}:${ref.externalId}';

class SourceBatch {
  const SourceBatch({
    required this.ownerRef,
    required this.status,
    this.items = const [],
    this.known = 0,
    this.rejects = const [],
  });

  /// The owner taken at the read; a choose by another owner writes nothing.
  final String ownerRef;
  final SourceStatus status;

  /// New and conflict items; each has a source.
  final List<StripItem> items;

  /// Already written records: not shown, counted.
  final int known;

  /// Shown with their reasons.
  final List<SourceReject> rejects;

  SourceBatch withItems(List<StripItem> items) => SourceBatch(
    ownerRef: ownerRef,
    status: status,
    items: items,
    known: known,
    rejects: rejects,
  );
}

class SourceStrip {
  SourceStrip({
    required this.sources,
    required this.kinds,
    required this.status,
    required this.commit,
    required this.memory,
  });

  final Sources sources;
  final StoryKinds kinds;
  final SourceStatusStore status;
  final StoryCommit commit;
  final SourceMemory memory;

  /// Reads, sorts by rules 1 to 3, updates the status row; writes no record.
  Future<SourceBatch> read(
    SourceId id,
    SourceReadRequest r,
    SourceCancel cancel,
  ) async {
    final owner = r.ownerRef;
    final before = await status.get(owner, id);
    final adapter = sources.byId(id);
    if (adapter == null) {
      final failed = SourceRead(
        sourceId: id,
        readAt: DateTime.now(),
        records: const [],
        error: kRejectNoAdapter,
      );
      return _finish(owner, statusAfter(failed, before: before));
    }
    final raw = await adapter.read(r, cancel);
    final read = cancel.cancelled && !raw.cancelled
        ? SourceRead(
            sourceId: raw.sourceId,
            readAt: raw.readAt,
            records: raw.records,
            access: raw.access,
            rejects: raw.rejects,
            cancelled: true,
          )
        : raw;
    if (read.cancelled || read.error != null) {
      return _finish(owner, statusAfter(read, before: before));
    }

    // Only chosen types; each record a proposal of an existing kind, else a
    // reject with its reason (never dropped).
    final rejects = [...read.rejects];
    final mapped = <SourceRecord>[];
    final proposals = <SourceRecordRef, Proposal>{};
    final all = kinds.all;
    for (final rec in read.usable) {
      if (!r.types.contains(rec.type)) {
        rejects.add(SourceReject(rec.ref.line, kRejectTypeNotChosen));
        continue;
      }
      if (proposals.containsKey(rec.ref)) {
        mapped.add(rec); // a repeat of one ref counts once in sortRead
        continue;
      }
      final p = adapter.toProposal(rec, all);
      if (p == null) {
        rejects.add(SourceReject(rec.ref.line, adapter.rejectReason(rec)));
        continue;
      }
      proposals[rec.ref] = p;
      mapped.add(rec);
    }
    final kept = SourceRead(
      sourceId: read.sourceId,
      readAt: read.readAt,
      records: mapped,
      access: read.access,
      rejects: rejects,
    );

    // Rule 1b and rule 2 need the saved records of the kind on that day.
    final existing = <(String, String), List<ExistingRecord>>{};
    Future<List<ExistingRecord>> savedOn(
      KindDuplicates d,
      String kindId,
      String day,
    ) async => existing[(kindId, day)] ??= await d.existingOn(owner, day);
    final bySourceRef = <SourceRecordRef>{};
    final likelyOf = <SourceRecordRef, ExistingRecord>{};
    for (final rec in mapped) {
      final p = proposals[rec.ref]!;
      final kind = kinds.byId(p.kindId);
      if (kind is! KindDuplicates) continue;
      final d = kind as KindDuplicates;
      for (final e in await savedOn(d, p.kindId, rec.day)) {
        if (e.sourceRef == rec.ref) {
          bySourceRef.add(rec.ref);
          break;
        }
        if (!likelyOf.containsKey(rec.ref) && d.same(p, e)) {
          likelyOf[rec.ref] = e;
        }
      }
    }
    final sorted = await sortRead(
      kept,
      ownerRef: owner,
      memory: _WithSaved(memory, bySourceRef),
      likely: (rec) async => likelyOf.containsKey(rec.ref),
    );
    final traces = await memory.traces(owner, [
      for (final rec in sorted.fresh) rec.ref,
      for (final rec in sorted.likely) rec.ref,
    ]);

    final input = StoryInput(
      inputId: 'src:$id',
      text: '',
      ownerRef: owner,
      writtenAt: read.readAt,
    );
    StripItem item(SourceRecord rec, {ExistingRecord? e}) => StripItem(
      itemId: sourceItemId(rec.ref),
      alternatives: [StripAlternative(proposals[rec.ref]!, input)],
      verdict: kSourceVerdict,
      attempt: traces[rec.ref]?.nextAttempt ?? 1,
      source: rec.ref,
      duplicate: e == null ? SourceDuplicate.none : SourceDuplicate.likely,
      existing: e,
    );
    final items = <StripItem>[];
    for (final rec in sorted.fresh) {
      // Two records of one read for the same thing (Watch and phone): one
      // item, the second an alternative.
      final p = proposals[rec.ref]!;
      final kind = kinds.byId(p.kindId);
      final at = kind is KindDuplicates
          ? items.indexWhere(
              (i) =>
                  i.duplicate == SourceDuplicate.none &&
                  i.proposal.kindId == p.kindId &&
                  (kind as KindDuplicates).sameProposal(i.proposal, p),
            )
          : -1;
      if (at >= 0) {
        items[at] = items[at].copyWith(
          alternatives: [...items[at].alternatives, StripAlternative(p, input)],
        );
      } else {
        items.add(item(rec));
      }
    }
    for (final rec in sorted.likely) {
      items.add(item(rec, e: likelyOf[rec.ref]));
    }
    final st = statusOfSorted(sorted, before: before);
    await status.put(owner, st);
    return SourceBatch(
      ownerRef: owner,
      status: st,
      items: items,
      known: sorted.known.length,
      rejects: rejects,
    );
  }

  Future<SourceBatch> _finish(String owner, SourceStatus st) async {
    await status.put(owner, st);
    return SourceBatch(ownerRef: owner, status: st);
  }

  /// One write per choosable item (each its own transaction). Another owner
  /// now writes nothing; a second run after a cut writes only the rest (the
  /// gate answers a written key as a duplicate).
  Future<SourceBatch> chooseAll(
    SourceBatch b, {
    required String ownerRefNow,
    Set<String> except = const {},
    DateTime? now,
  }) async {
    if (ownerRefNow != b.ownerRef) {
      return b.withItems([
        for (final i in b.items)
          i.state == StripItemState.open
              ? i.copyWith(note: StripNote.foreignOwner)
              : i,
      ]);
    }
    final out = <StripItem>[];
    for (final i in b.items) {
      if (except.contains(i.itemId) || !i.canChoose) {
        out.add(i);
        continue;
      }
      out.add(
        await commit.chooseSource(
          i,
          ownerRef: b.ownerRef,
          ownerRefNow: ownerRefNow,
          now: now,
        ),
      );
    }
    return b.withItems(out);
  }

  /// Undo of every saved item; each reports undone, interfered or another
  /// owner in its note.
  Future<SourceBatch> undoAll(
    SourceBatch b, {
    required String ownerRefNow,
  }) async => b.withItems([
    for (final i in b.items)
      i.state == StripItemState.saved
          ? await commit.undo(i, ownerRefNow: ownerRefNow)
          : i,
  ]);

  /// The person's choice for a source; "forget" empties its status row,
  /// never a saved record.
  Future<void> choose(String ownerRef, SourceId id, SourceChoice choice) async {
    if (choice == SourceChoice.forget) {
      await status.forget(ownerRef, id);
      return;
    }
    final s = await status.get(ownerRef, id);
    await status.put(
      ownerRef,
      SourceStatus(
        sourceId: id,
        state: s?.state ?? SourceState.notConnected,
        lastReadAt: s?.lastReadAt,
        access: s?.access ?? const {},
        newCount: s?.newCount ?? 0,
        knownCount: s?.knownCount ?? 0,
        undoneCount: s?.undoneCount ?? 0,
        conflictCount: s?.conflictCount ?? 0,
        rejectCount: s?.rejectCount ?? 0,
        errorCode: s?.errorCode,
        choice: choice,
      ),
    );
  }
}

/// The journal's traces plus records a saved record already names by its
/// ref (rule 1, second half).
class _WithSaved implements SourceMemory {
  _WithSaved(this._inner, this._saved);
  final SourceMemory _inner;
  final Set<SourceRecordRef> _saved;

  @override
  Future<Map<SourceRecordRef, SourceTrace>> traces(
    String ownerRef,
    List<SourceRecordRef> refs,
  ) async {
    final t = await _inner.traces(ownerRef, refs);
    return {
      ...t,
      for (final r in refs)
        if (_saved.contains(r) && !(t[r]?.written ?? false))
          r: SourceTrace(lastAttempt: t[r]?.lastAttempt ?? 0),
    };
  }
}
