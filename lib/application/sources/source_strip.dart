/// L2-151 — from a source read to strip items and one status row
/// (requests/L2-151.md sections 3.3, 3.4 and 10). Reading writes nothing;
/// choose is one write per record through `StoryCommit.chooseSource`.
library;

import 'dart:convert';

import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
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
const kRejectRepeat = 'repeat_ref';
const kRejectTypeNotGranted = 'type_not_granted';
const kErrorReadFailed = 'read_failed';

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
    this.knownTypeDays = const {},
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

  /// (type, day) of the known records: the source had them (L2-154).
  final Set<(String, String)> knownTypeDays;

  SourceBatch withItems(List<StripItem> items) => SourceBatch(
    ownerRef: ownerRef,
    status: status,
    items: items,
    known: known,
    rejects: rejects,
    knownTypeDays: knownTypeDays,
  );
}

class SourceStrip {
  SourceStrip({
    required this.sources,
    required this.kinds,
    required this.status,
    required this.commit,
    required this.memory,
    required this.keys,
  });

  final Sources sources;
  final StoryKinds kinds;
  final SourceStatusStore status;
  final StoryCommit commit;
  final SourceMemory memory;

  /// The owner's key for the keyed ids of [SourceStatus.kept].
  final SourceRowKeys keys;

  /// Reads, sorts by rules 1 to 3, updates the status row; writes no record.
  /// [offerUndone]: records the person had undone come back as items (the
  /// next attempt), else they stay known and counted as undone.
  Future<SourceBatch> read(
    SourceId id,
    SourceReadRequest r,
    SourceCancel cancel, {
    bool offerUndone = false,
  }) async {
    final owner = r.ownerRef;
    final start = _ReadStart(owner, id, await status.get(owner, id));
    final before = start.before;
    try {
      return await _read(id, r, cancel, start, offerUndone);
    } on Object {
      // A failing platform or store shows what went wrong; old items stay.
      final failed = SourceRead(
        sourceId: id,
        readAt: DateTime.now(),
        records: const [],
        error: kErrorReadFailed,
      );
      return _finish(owner, statusAfter(failed, before: before), start);
    }
  }

  Future<SourceBatch> _read(
    SourceId id,
    SourceReadRequest r,
    SourceCancel cancel,
    _ReadStart start,
    bool offerUndone,
  ) async {
    final owner = r.ownerRef;
    final before = start.before;
    final adapter = sources.byId(id);
    if (adapter == null) {
      final failed = SourceRead(
        sourceId: id,
        readAt: DateTime.now(),
        records: const [],
        error: kRejectNoAdapter,
      );
      return _finish(owner, statusAfter(failed, before: before), start);
    }
    final raw = withRevoked(await adapter.read(r, cancel), before);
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
      return _finish(owner, statusAfter(read, before: before), start);
    }

    // Only chosen types; each record a proposal of an existing kind, else a
    // reject with its reason (never dropped).
    final rejects = [...read.rejects];
    final mapped = <SourceRecord>[];
    final proposals = <SourceRecordRef, Proposal>{};
    final all = kinds.all;
    final seen = <SourceRecordRef>{};
    for (final rec in read.records) {
      if ((read.access[rec.type] ?? TypeAccess.granted) != TypeAccess.granted) {
        rejects.add(SourceReject(rec.ref.line, kRejectTypeNotGranted));
        continue;
      }
      if (!r.types.contains(rec.type)) {
        rejects.add(SourceReject(rec.ref.line, kRejectTypeNotChosen));
        continue;
      }
      if (!seen.add(rec.ref)) {
        rejects.add(SourceReject(rec.ref.line, kRejectRepeat));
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
    final changedAtSource = <SourceRecordRef>{};
    final likelyOf = <SourceRecordRef, ExistingRecord>{};
    // In a file, one saved record answers at most one row (N equal rows, M
    // saved: N-M are new); two equal rows of a statement are two movements.
    // A platform's two records of one thing (Watch, phone) stay one thing.
    // So is a said workout: it answers one workout of a health source, the
    // second workout of that day is its own (L2-154).
    final oneToOne = id.startsWith('file:');
    final matched = <String>{};
    for (final rec in mapped) {
      final p = proposals[rec.ref]!;
      final kind = kinds.byId(p.kindId);
      if (kind is! KindDuplicates) continue;
      final d = kind as KindDuplicates;
      for (final e in await savedOn(d, p.kindId, rec.day)) {
        if (e.sourceRef == rec.ref) {
          if (d.same(p, e)) {
            bySourceRef.add(rec.ref);
          } else {
            // Changed at the source: replace offered, also when the
            // journal holds the first write of this record.
            likelyOf[rec.ref] = e;
            changedAtSource.add(rec.ref);
          }
          matched.add(e.recordId);
          break;
        }
        if (!likelyOf.containsKey(rec.ref) &&
            !((oneToOne || p.kindId == MeasureKind.kindId) &&
                matched.contains(e.recordId)) &&
            d.same(p, e)) {
          likelyOf[rec.ref] = e;
        }
      }
      if (bySourceRef.contains(rec.ref)) likelyOf.remove(rec.ref);
      final taken = likelyOf[rec.ref];
      if (taken != null) matched.add(taken.recordId);
    }
    final sorted = await sortRead(
      kept,
      ownerRef: owner,
      memory: _WithSaved(memory, bySourceRef),
      likely: (rec) async => likelyOf.containsKey(rec.ref),
    );
    var known = [
      for (final rec in sorted.known)
        if (!changedAtSource.contains(rec.ref)) rec,
    ];
    var fresh = [...sorted.fresh];
    var likely = [
      ...sorted.likely,
      for (final rec in sorted.known)
        if (changedAtSource.contains(rec.ref)) rec,
    ];
    if (offerUndone) {
      final again = [
        for (final rec in known)
          if (sorted.traces[rec.ref]?.undone ?? false) rec,
      ];
      known = [
        for (final rec in known)
          if (!again.contains(rec)) rec,
      ];
      fresh = [...again, ...fresh];
    }
    // A record that is the same thing as a written record of this read (the
    // phone's steps beside the Watch's chosen ones) is known with it: one
    // group, one write, never offered again.
    bool sameAsKnown(SourceRecord rec) {
      if (oneToOne) return false;
      final p = proposals[rec.ref]!;
      final kind = kinds.byId(p.kindId);
      if (kind is! KindDuplicates) return false;
      final d = kind as KindDuplicates;
      return known.any((k) {
        final q = proposals[k.ref]!;
        return q.kindId == p.kindId && d.sameProposal(q, p);
      });
    }

    // Also when the saved twin makes it a conflict (the Watch's written
    // record seen by the phone's), unless it changed at the source.
    final grouped = [
      for (final rec in [...fresh, ...likely])
        if (!changedAtSource.contains(rec.ref) && sameAsKnown(rec)) rec,
    ];
    fresh = [
      for (final rec in fresh)
        if (!grouped.contains(rec)) rec,
    ];
    likely = [
      for (final rec in likely)
        if (!grouped.contains(rec)) rec,
    ];
    known = [...known, ...grouped];

    // A conflict the person answered with "keep existing" is not asked again
    // while the source brings the same value (section 11); it is known.
    final answers = before?.kept ?? const <String, String>{};
    if (likely.isNotEmpty && answers.isNotEmpty) {
      final key = await keys.keyFor(owner);
      bool answered(SourceRecord rec) =>
          answers[keptRefId(rec.ref, key: key)] ==
          keptValue(proposals[rec.ref]!.toJson(), key: key);
      known = [...known, ...likely.where(answered)];
      likely = [...likely.where((rec) => !answered(rec))];
    }
    final traces = await memory.traces(owner, [
      for (final rec in fresh) rec.ref,
      for (final rec in likely) rec.ref,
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
    for (final rec in fresh) {
      // Two records of one read for the same thing (Watch and phone): one
      // item, the second an alternative.
      final p = proposals[rec.ref]!;
      final kind = kinds.byId(p.kindId);
      final at = kind is KindDuplicates && !oneToOne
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
    for (final rec in likely) {
      items.add(item(rec, e: likelyOf[rec.ref]));
    }
    // A new record that is the same thing as a conflict (the phone's twin
    // of a Watch workout a said one answers) goes with that conflict: one
    // item, written at most once (L2-154).
    if (!oneToOne) {
      for (var i = items.length - 1; i >= 0; i--) {
        final it = items[i];
        if (it.duplicate != SourceDuplicate.none) continue;
        final kind = kinds.byId(it.proposal.kindId);
        if (kind is! KindDuplicates) continue;
        final at = items.indexWhere(
          (c) =>
              c.duplicate == SourceDuplicate.likely &&
              c.proposal.kindId == it.proposal.kindId &&
              (kind as KindDuplicates).sameProposal(c.proposal, it.proposal),
        );
        if (at < 0) continue;
        items[at] = items[at].copyWith(
          alternatives: [...items[at].alternatives, ...it.alternatives],
        );
        items.removeAt(i);
      }
    }
    final st = statusAfter(
      kept,
      before: before,
      known: known.length,
      conflicts: likely.length,
      usableCount: fresh.length + known.length + likely.length,
      undone: known
          .where((rec) => sorted.traces[rec.ref]?.undone ?? false)
          .length,
    );
    final saved = await _put(owner, st, start);
    return SourceBatch(
      ownerRef: owner,
      status: saved,
      items: items,
      known: known.length,
      rejects: rejects,
      knownTypeDays: {for (final rec in known) (rec.type, rec.day)},
    );
  }

  Future<SourceBatch> _finish(
    String owner,
    SourceStatus st,
    _ReadStart start,
  ) async => SourceBatch(ownerRef: owner, status: await _put(owner, st, start));

  /// Writes the status of a read; the choice and the answers are taken from
  /// the row as it is now, so a pause, a keep or a forget given while the
  /// read ran stays. A forget given while it ran is not undone: a row that
  /// was there at the start and is gone now is not made again. A cancelled
  /// read writes only over the very row it began with and only while no
  /// later read of the source began, so its late answer never covers a
  /// later read, a pause or a forget, and a cancelled first read leaves no
  /// row behind.
  Future<SourceStatus> _put(
    String owner,
    SourceStatus st,
    _ReadStart start,
  ) async {
    final before = start.before;
    // What this read ends with, with the answers as they are now; shown to
    // the caller also when it is not written.
    var shown = st;
    await status.updateIf(owner, st.sourceId, (now) {
      shown = _copy(
        st,
        choice: now?.choice,
        clearChoice: now?.choice == null,
        kept: now?.kept ?? const {},
        runs: now?.runs ?? const {},
        readTypes: now?.readTypes,
        readDays: now?.readDays,
        clearRead: now?.readTypes == null,
      );
      if (now == null && before != null) return null;
      if (st.state == SourceState.cancelled &&
          (!start.isLatest || !_sameRow(now, before))) {
        return null;
      }
      return shown;
    });
    return shown;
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

  /// The person's "keep existing" for conflict items ([itemIds]): nothing is
  /// written; the status row of the source remembers each record's keyed id
  /// with the keyed refused value, so the next read with the same value does
  /// not ask again. Another owner now changes nothing.
  Future<SourceBatch> keepExisting(
    SourceBatch b, {
    required String ownerRefNow,
    required Set<String> itemIds,
  }) async {
    bool answers(StripItem i) =>
        itemIds.contains(i.itemId) &&
        i.state == StripItemState.open &&
        i.duplicate == SourceDuplicate.likely &&
        i.source != null;
    if (!b.items.any(answers)) return b;
    if (ownerRefNow != b.ownerRef) {
      return b.withItems([
        for (final i in b.items)
          answers(i) ? i.copyWith(note: StripNote.foreignOwner) : i,
      ]);
    }
    final key = await keys.keyFor(b.ownerRef);
    final id = b.status.sourceId;
    final answered = {
      for (final i in b.items)
        if (answers(i))
          keptRefId(i.source!, key: key): keptValue(
            i.proposal.toJson(),
            key: key,
          ),
    };
    final n = b.items.where(answers).length;
    final st = await status.update(b.ownerRef, id, (now) {
      final s = now ?? b.status;
      final moved = n > s.conflictCount ? s.conflictCount : n;
      return SourceStatus(
        sourceId: s.sourceId,
        state: s.state,
        lastReadAt: s.lastReadAt,
        access: s.access,
        newCount: s.newCount,
        knownCount: s.knownCount + moved,
        undoneCount: s.undoneCount,
        conflictCount: s.conflictCount - moved,
        rejectCount: s.rejectCount,
        errorCode: s.errorCode,
        choice: s.choice,
        kept: {...s.kept, ...answered},
        runs: s.runs,
        readTypes: s.readTypes,
        readDays: s.readDays,
      );
    });
    return SourceBatch(
      ownerRef: b.ownerRef,
      status: st,
      known: b.known + n,
      rejects: b.rejects,
      items: [
        for (final i in b.items)
          answers(i)
              ? i.copyWith(
                  state: StripItemState.dropped,
                  conflict: ConflictChoice.keepExisting,
                )
              : i,
      ],
    );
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
    await status.update(
      ownerRef,
      id,
      (now) => _copy(
        now ?? SourceStatus(sourceId: id, state: SourceState.notConnected),
        choice: choice,
      ),
    );
  }
}

SourceStatus _copy(
  SourceStatus s, {
  SourceChoice? choice,
  bool clearChoice = false,
  Map<String, String>? kept,
  Map<String, List<String>>? runs,
  Set<String>? readTypes,
  int? readDays,
  bool clearRead = false,
}) => SourceStatus(
  sourceId: s.sourceId,
  state: s.state,
  lastReadAt: s.lastReadAt,
  access: s.access,
  newCount: s.newCount,
  knownCount: s.knownCount,
  undoneCount: s.undoneCount,
  conflictCount: s.conflictCount,
  rejectCount: s.rejectCount,
  errorCode: s.errorCode,
  choice: clearChoice ? null : (choice ?? s.choice),
  kept: kept ?? s.kept,
  runs: runs ?? s.runs,
  readTypes: clearRead ? null : (readTypes ?? s.readTypes),
  readDays: clearRead ? null : (readDays ?? s.readDays),
);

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

/// The same stored row: nothing was written between the two reads of it.
bool _sameRow(SourceStatus? a, SourceStatus? b) =>
    a != null &&
    b != null &&
    jsonEncode(sourceStatusToJson(a)) == jsonEncode(sourceStatusToJson(b));

/// One read of one source for one owner: the row it began with, and its
/// place among the reads of that source (kept for the life of the app; a
/// late answer only ever comes within it).
class _ReadStart {
  _ReadStart(this.owner, this.id, this.before)
    : seq = _last[(owner, id)] = (_last[(owner, id)] ?? 0) + 1;

  static final _last = <(String, SourceId), int>{};

  final String owner;
  final SourceId id;
  final SourceStatus? before;
  final int seq;

  /// No later read of the same source and owner began.
  bool get isLatest => _last[(owner, id)] == seq;
}
