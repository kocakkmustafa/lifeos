/// L2-062 — choose, undo, drop and fix of strip items. Choose is exactly ONE
/// journaled write through the gate of L2-038; undo is the gate's undo with
/// the owner key.
library;

import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show ExpenseProposal;
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Write key of a story item: 'story:<inputId>:<itemId>:<attempt>'.
String storyWriteKey(StripItem item) =>
    'story:${item.input.inputId}:${item.itemId}:${item.attempt}';

/// Write key of a source item (requests/L2-151.md section 10 point 1):
/// 'src:<ownerRef>:<sourceId>:<externalId>:<attempt>'.
String sourceWriteKey(StripItem item, String ownerRef) {
  final s = item.source!;
  return 'src:$ownerRef:${s.sourceId}:${s.externalId}:${item.attempt}';
}

/// The journal id the gate gives a key ('j-' + key).
String storyJournalId(String key) => 'j-$key';

class StoryCommit {
  StoryCommit({
    required this.kinds,
    required this._activeOwner,
    required this._isUndone,
    JournaledWriter? Function()? gate,
    StoryOriginStore? Function()? origins,
  }) : _gate = gate ?? (() => JournaledWriters.current),
       _origins = origins ?? (() => StoryOriginStores.current);

  /// L2-063: where each saved record came from (null = not kept). A failure
  /// of this store never changes the answer of a write or an undo; a link
  /// that could not be kept is said on the saved item ([StripItem.linkLost]).
  final StoryOriginStore? Function() _origins;

  /// Reads the journal: an undo row exists for this journal id. A repeated
  /// key whose row was undone is answered as undone, never as saved.
  final Future<bool> Function(String journalId) _isUndone;

  final StoryKinds kinds;
  final JournaledWriter? Function() _gate;

  /// The signed-in owner now. Read right before the write and the undo, with
  /// no await in between: an account that signed in meanwhile gets nothing,
  /// even when the port below does not check the owner.
  final String Function() _activeOwner;

  /// The gate now; null = no gate (the surface keeps the old path).
  JournaledWriter? currentGate() => _gate();

  /// Exactly one KindWriter.write. [ownerRefNow] (read when the person taps)
  /// differing from the item's owner gives foreignOwner; nothing is written.
  /// [withoutAsking]: the confirm switch is off and the rule of L2-055 let
  /// the item through; the journal row is [WriteOrigin.unconfirmed]. The
  /// key is the same as for a tap, so a tap after it finds the same write.
  Future<StripItem> choose(
    StripItem item, {
    required String ownerRefNow,
    DateTime? now,
    bool withoutAsking = false,
  }) => _write(
    item,
    owner: item.input.ownerRef,
    ownerRefNow: ownerRefNow,
    key: storyWriteKey(item),
    source: WriteSource.chat,
    now: now,
    origin: withoutAsking ? WriteOrigin.unconfirmed : WriteOrigin.confirmed,
  );

  /// A source item: [ownerRef] is the owner taken at the read.
  Future<StripItem> chooseSource(
    StripItem item, {
    required String ownerRef,
    required String ownerRefNow,
    DateTime? now,
  }) => _write(
    item,
    owner: ownerRef,
    ownerRefNow: ownerRefNow,
    key: sourceWriteKey(item, ownerRef),
    source: WriteSource.import,
    now: now,
  );

  Future<StripItem> _write(
    StripItem item, {
    required String owner,
    required String ownerRefNow,
    required String key,
    required WriteSource source,
    DateTime? now,
    WriteOrigin origin = WriteOrigin.confirmed,
  }) async {
    if (item.state == StripItemState.saved) {
      return item.copyWith(note: StripNote.duplicate);
    }
    if (item.state != StripItemState.open) return item;
    if (item.origin == StoryOrigin.example ||
        item.input.origin == StoryOrigin.example) {
      return item.copyWith(note: StripNote.rejected);
    }
    if (ownerRefNow != owner) {
      return item.copyWith(note: StripNote.foreignOwner);
    }
    if (!item.canChoose) return item.copyWith(note: StripNote.rejected);
    var kind = kinds.byId(item.proposal.kindId);
    if (kind == null) return item.copyWith(note: StripNote.rejected);
    if (kind is KindPrepare && item.source == null) {
      // The write takes exactly what the prepare step gives for the shown
      // words now: an entity clash is asked, also when the surface did not
      // prepare after a switch or a split.
      if (_activeOwner() != owner) {
        return item.copyWith(note: StripNote.foreignOwner);
      }
      // The saved twin is the kind's writer's to answer here (its own
      // duplicate rule, or a refusal the strip turns into keep / replace).
      final ready = await prepare(item, now ?? DateTime.now());
      if (!ready.canChoose) return ready.copyWith(note: StripNote.rejected);
      item = ready;
      kind = kinds.byId(item.proposal.kindId)!;
    }
    final gate = _gate();
    if (gate == null) return item.copyWith(note: StripNote.noGate);
    final (:replace, :writeKey, :recordId) = _target(item, key);
    final p = item.proposal;
    final day = parseStoryDay(_dayOf(p)) ?? item.input.writtenAt;
    if (_activeOwner() != owner) {
      return item.copyWith(note: StripNote.foreignOwner);
    }
    // The entry is kept BEFORE the write, from the item the person chose (a
    // restart cannot rebuild their choices); an entry of an earlier write of
    // this key stays. Any answer without a record takes it back.
    final planned = storyJournalId(writeKey);
    final withoutAsking = origin == WriteOrigin.unconfirmed;
    final entry = await _remember(
      owner,
      item.copyWith(journalId: planned),
      recordId: recordId,
      onlyIfMissing: true,
      withoutAsking: withoutAsking,
    );
    Future<void> takeBack() async {
      if (entry == _Entry.added) await _forget(owner, planned);
    }

    final r = await kind.writer.write(
      p,
      KindWriteContext(
        ownerRef: owner,
        key: writeKey,
        recordId: recordId,
        source: source,
        occurredAt: DateTime(day.year, day.month, day.day, 12),
        gate: gate,
        op: replace ? WriteOp.update : WriteOp.create,
        replaces: replace ? item.existing!.recordId : null,
        origin: origin,
      ),
    );
    switch (r.status) {
      case StoryWriteStatus.applied:
      case StoryWriteStatus.duplicate:
        final jid = r.journalId ?? storyJournalId(writeKey);
        if (r.status == StoryWriteStatus.duplicate && await _isUndone(jid)) {
          await takeBack();
          return item.copyWith(
            state: StripItemState.undone,
            journalId: jid,
            note: StripNote.duplicate,
          );
        }
        final saved = item.copyWith(
          state: StripItemState.saved,
          journalId: jid,
          note: r.status == StoryWriteStatus.duplicate
              ? StripNote.duplicate
              : StripNote.none,
        );
        await _settle(kind, owner, p);
        var kept = entry;
        if (jid != planned || kept == _Entry.missing) {
          // A gate with its own journal ids: the entry moves to that id. One
          // that could not be kept before the write is tried once more, from
          // the item the person chose; an entry that stands is never replaced.
          kept = await _remember(
            owner,
            saved,
            recordId: r.recordId ?? recordId,
            onlyIfMissing: true,
            withoutAsking: withoutAsking,
          );
        }
        if (jid != planned) await takeBack();
        return saved.copyWith(
          linkLost: kept == _Entry.missing && _linkOf(p) != null,
        );
      case StoryWriteStatus.noGate:
        await takeBack();
        return item.copyWith(note: StripNote.noGate);
      case StoryWriteStatus.foreignOwner:
        await takeBack();
        return item.copyWith(note: StripNote.foreignOwner);
      case StoryWriteStatus.rejected:
        await takeBack();
        if (r.error == 'exists' && !replace) {
          // Saved since the strip looked: the person chooses keep / replace.
          final found = await _twin(item);
          if (_newTwin(item, found)) {
            return found.copyWith(note: StripNote.none);
          }
        }
        return item.copyWith(note: StripNote.rejected, refusal: r.error);
      case StoryWriteStatus.failed:
        await takeBack();
        // A gate that keeps a row under a failed key: the next choose takes
        // a new one, so a retry writes exactly once. A gate that left nothing
        // keeps the key, so a restart never has to look past gaps for it.
        return item.copyWith(
          note: StripNote.failed,
          attempt: r.keySpent ? item.attempt + 1 : item.attempt,
        );
    }
  }

  /// Where a choose of [item] under [key] writes: a twin to replace keeps
  /// its record, anything else gets the record of its write key.
  static ({bool replace, String writeKey, String recordId}) _target(
    StripItem item,
    String key,
  ) {
    final replace =
        item.duplicate == DuplicateVerdict.likely &&
        item.conflict == ConflictChoice.replace &&
        item.existing != null;
    final writeKey = replace ? '$key:replace' : key;
    return (
      replace: replace,
      writeKey: writeKey,
      recordId: replace
          ? item.existing!.recordId
          : '${item.proposal.kindId}:$writeKey',
    );
  }

  /// Keeps the way back to the words of a saved [item] under its journal id.
  /// One entry per journal id; [onlyIfMissing] never replaces the entry of an
  /// earlier write. A failure is the answer [_Entry.missing], never thrown.
  Future<_Entry> _remember(
    String owner,
    StripItem item, {
    String? recordId,
    bool onlyIfMissing = false,
    bool withoutAsking = false,
  }) async {
    final store = _origins(), jid = item.journalId;
    if (store == null || jid == null) return _Entry.missing;
    // Only into the scope signed in now: never a guest entry after a claim,
    // never an account that signed out meanwhile.
    if (_activeOwner() != owner) return _Entry.missing;
    try {
      if (onlyIfMissing && await store.of(owner, jid) != null) {
        return _Entry.stood;
      }
      if (_activeOwner() != owner) return _Entry.missing;
      await store.put(
        owner,
        jid,
        originRefOf(
          item,
          entity: _linkOf(item.proposal),
          recordId: recordId,
          withoutAsking: withoutAsking,
        ),
      );
      return _Entry.added;
    } on Object {
      // Missing, never wrong: the write goes on without its entry.
      return _Entry.missing;
    }
  }

  /// The person, account, place or thing the record is linked to.
  static EntityRef? _linkOf(Proposal p) =>
      p is ExpenseProposal ? p.entityRef : null;

  /// Forgets the entry of an undone write; a failure is repaired by the next
  /// restore (it forgets every undone key it meets).
  Future<void> _forget(String owner, String jid) async {
    if (_activeOwner() != owner) return;
    try {
      await _origins()?.forget(owner, jid);
    } on Object {
      // Repaired by the next restore.
    }
  }

  /// Derived rows after a write or an undo; a failure here never changes the
  /// answer of the write (the next settle or the screen's read repairs it).
  Future<void> _settle(StoryKind kind, String owner, Proposal p) async {
    final day = _dayOf(p);
    if (day == null) return;
    try {
      await kind.writer.settle(owner, day);
    } on Object {
      // Repaired by the next settle (start, screen read).
    }
  }

  /// After a restart: an item whose key (attempt 1, 2, ...) has a journal row
  /// is saved (applied) or undone (an undo row exists); [isUndone] and
  /// [isApplied] read the journal of the gate. Every key an item may have
  /// written is probed: each alternative's input, the ':replace' key, and for
  /// a source item the 'src:' key of [ownerRef]. A failed attempt leaves a
  /// gap, so up to [_gaps] missing attempts in a row are passed over.
  Future<List<StripItem>> restore(
    List<StripItem> items, {
    required Future<bool> Function(String journalId) isApplied,
    required Future<bool> Function(String journalId) isUndone,
    String? ownerRef,
  }) async {
    final out = <StripItem>[];
    final expanded = <StripItem>[];
    for (final item in items) {
      expanded.addAll(await _splitsOf(item, ownerRef, isApplied));
    }
    for (final item in expanded) {
      var it = item;
      var missing = 0;
      for (var attempt = item.attempt; missing < _gaps; attempt++) {
        final hit = await _appliedKey(
          it.copyWith(attempt: attempt),
          ownerRef,
          isApplied,
        );
        if (hit == null) {
          missing++;
          continue;
        }
        missing = 0;
        final (shown, jid) = hit;
        final probe = it.copyWith(attempt: attempt, shown: shown);
        if (await isUndone(jid)) {
          it = probe.copyWith(state: StripItemState.undone, journalId: jid);
          // An undo whose entry stayed (a cut, a failed forget): gone now.
          if (ownerOf(it, ownerRef) case final owner?) {
            await _forget(owner, jid);
          }
          continue;
        }
        // No entry is made here: a rebuilt item lacks the person's choices
        // (an entity picked on a clash), and the entry was kept before the
        // write. One that failed then stays missing, never wrong.
        it = probe.copyWith(state: StripItemState.saved, journalId: jid);
        break;
      }
      out.add(it);
    }
    return out;
  }

  static const _gaps = 3;

  /// A merged item rebuilt after a restart whose alternative was split off
  /// and written under its own id comes back as the two items again, so the
  /// written one is found saved and the rest stays open.
  Future<List<StripItem>> _splitsOf(
    StripItem item,
    String? ownerRef,
    Future<bool> Function(String journalId) isApplied,
  ) async {
    if (item.source != null) return [item];
    final taken = <StripItem>[];
    var rest = item;
    var a = 0;
    while (rest.alternatives.length > 1 && a < rest.alternatives.length) {
      final parts = splitAlternative(rest, a)!;
      var written = false;
      for (var n = 1; n < item.attempt + _gaps && !written; n++) {
        written =
            await _appliedKey(
              parts.$2.copyWith(attempt: n),
              ownerRef,
              isApplied,
            ) !=
            null;
      }
      if (written) {
        taken.add(parts.$2);
        rest = parts.$1;
      } else {
        a++;
      }
    }
    return [rest, ...taken];
  }

  /// (alternative shown, journal id) of the first key of [item] with a
  /// journal row; null when none has one.
  Future<(int, String)?> _appliedKey(
    StripItem item,
    String? ownerRef,
    Future<bool> Function(String journalId) isApplied,
  ) async {
    final keys = <(int, String)>[
      if (item.source != null && ownerRef != null)
        (item.shown, sourceWriteKey(item, ownerRef))
      else
        for (var a = 0; a < item.alternatives.length; a++)
          (a, storyWriteKey(item.copyWith(shown: a))),
    ];
    for (final (a, key) in keys) {
      for (final k in [key, '$key:replace']) {
        final jid = storyJournalId(k);
        if (await isApplied(jid)) return (a, jid);
      }
    }
    return null;
  }

  /// gate.undo(journalId, ownerRef: ownerRefNow). An undone item may be
  /// chosen again (attempt + 1, a new key).
  Future<StripItem> undo(StripItem item, {required String ownerRefNow}) async {
    final jid = item.journalId;
    if (jid == null) return item;
    if (item.state == StripItemState.undone) {
      return item.copyWith(note: StripNote.duplicate);
    }
    final gate = _gate();
    if (gate == null) return item.copyWith(note: StripNote.noGate);
    if (_activeOwner() != ownerRefNow) {
      return item.copyWith(note: StripNote.foreignOwner);
    }
    final r = await gate.undo(jid, ownerRef: ownerRefNow);
    switch (r.status) {
      case UndoStatus.undone:
      case UndoStatus.duplicate:
        final kind = kinds.byId(item.proposal.kindId);
        final done = item.copyWith(
          state: StripItemState.undone,
          note: r.status == UndoStatus.duplicate
              ? StripNote.duplicate
              : StripNote.none,
        );
        if (kind != null) await _settle(kind, ownerRefNow, item.proposal);
        await _forget(ownerRefNow, jid);
        return done;
      case UndoStatus.foreignOwner:
        return item.copyWith(note: StripNote.foreignOwner);
      case UndoStatus.interfered:
        return item.copyWith(note: StripNote.interfered);
      case UndoStatus.expired:
        return item.copyWith(note: StripNote.expired);
      case UndoStatus.unknown:
      case UndoStatus.failed:
        return item.copyWith(note: StripNote.failed);
    }
  }

  /// Opens an undone item again for a new choose (attempt + 1).
  StripItem reopen(StripItem item) => item.state == StripItemState.undone
      ? item.copyWith(
          state: StripItemState.open,
          attempt: item.attempt + 1,
          clearJournalId: true,
          note: StripNote.none,
        )
      : item;

  /// No write, no journal row.
  StripItem drop(StripItem item) => item.state == StripItemState.open
      ? item.copyWith(state: StripItemState.dropped)
      : item;

  /// The async step of a [KindPrepare] kind on the shown alternative, then
  /// the check again. Call it after propose and after every [fix] or
  /// [switchAlternative]; an item of another owner than the signed-in one is
  /// not prepared (no read of another account's data).
  ///
  /// [twins]: the item is also checked against the owner's saved records
  /// with the words it shows now (see [_twin]).
  Future<StripItem> prepare(
    StripItem item,
    DateTime now, {
    bool twins = false,
  }) async {
    if (item.state != StripItemState.open) return item;
    final kind = kinds.byId(item.proposal.kindId);
    if (kind is! KindPrepare && !(twins && kind is KindDuplicates)) {
      return item;
    }
    final owner = item.input.ownerRef;
    if (_activeOwner() != owner) {
      return item.copyWith(note: StripNote.foreignOwner);
    }
    var out = item;
    if (kind is KindPrepare) {
      final k = kind as KindPrepare;
      final p = k is KindPrepareOwn
          ? await k.prepareOwn(
              item.proposal,
              owner,
              _target(
                item,
                item.source == null
                    ? storyWriteKey(item)
                    : sourceWriteKey(item, owner),
              ).recordId,
            )
          : await k.prepare(item.proposal, owner);
      final alts = [...item.alternatives];
      alts[item.shown] = StripAlternative(p, item.input);
      out = _recheck(item.copyWith(alternatives: alts), now);
    }
    return twins ? _twin(out) : out;
  }

  /// [item] against the owner's saved records again, with the words it shows
  /// now (a reminder knows its thing only after prepare; a fixed name may
  /// meet another record or none): a twin found is asked as keep / replace,
  /// one no longer met is let go. A source item keeps its own verdict.
  Future<StripItem> _twin(StripItem item) async {
    final kind = kinds.byId(item.proposal.kindId);
    if (kind is! KindDuplicates || item.source != null) return item;
    if (item.origin == StoryOrigin.example ||
        item.input.origin == StoryOrigin.example) {
      return item;
    }
    final owner = item.input.ownerRef;
    if (_activeOwner() != owner) return item;
    final dup = kind as KindDuplicates;
    final found = await savedTwin(dup, item.proposal, owner);
    if (found == null) {
      return item.duplicate == DuplicateVerdict.likely
          ? item.copyWith(
              duplicate: DuplicateVerdict.none,
              clearExisting: true,
              conflict: ConflictChoice.keepExisting,
            )
          : item;
    }
    if (item.duplicate == DuplicateVerdict.likely &&
        item.existing?.recordId == found.recordId) {
      // A replace in another currency than the saved one is refused by the
      // writer: the choice goes back to keep (Replace is not offered).
      final told = item.proposal.field('amount')?.value;
      final refused =
          item.conflict == ConflictChoice.replace &&
          found.currency != null &&
          told is Money &&
          told.currency != found.currency;
      return item.copyWith(
        existing: found,
        conflict: refused ? ConflictChoice.keepExisting : null,
      );
    }
    return item.copyWith(
      duplicate: DuplicateVerdict.likely,
      existing: found,
      conflict: ConflictChoice.keepExisting,
    );
  }

  static bool _newTwin(StripItem before, StripItem after) =>
      after.duplicate == DuplicateVerdict.likely &&
      after.existing != null &&
      after.existing?.recordId != before.existing?.recordId;

  /// Changes one field of the shown proposal; checked and validated again.
  /// A saved item is not fixed here (a later change is L2-080).
  StripItem fix(StripItem item, String key, Object? value, DateTime now) {
    if (item.state != StripItemState.open) return item;
    final p = item.proposal.withField(key, value);
    final alts = [...item.alternatives];
    alts[item.shown] = StripAlternative(p, item.input);
    return _recheck(
      item.copyWith(alternatives: alts, note: _afterChange(item)),
      now,
    );
  }

  /// Shows another alternative of the item (the item id stays).
  StripItem switchAlternative(StripItem item, int shown, DateTime now) {
    if (item.state != StripItemState.open ||
        shown < 0 ||
        shown >= item.alternatives.length) {
      return item;
    }
    return _recheck(item.copyWith(shown: shown, note: _afterChange(item)), now);
  }

  /// A refusal belongs to the words that were refused: a change lets it go.
  static StripNote? _afterChange(StripItem item) =>
      item.note == StripNote.rejected ? StripNote.none : null;

  /// Takes alternative [index] of a merged item out as an item of its own,
  /// both checked again (see [splitAlternative]); null when it cannot be
  /// split.
  (StripItem, StripItem)? split(StripItem item, int index, DateTime now) {
    final parts = splitAlternative(item, index);
    if (parts == null) return null;
    return (_recheck(parts.$1, now), _recheck(parts.$2, now));
  }

  StripItem _recheck(StripItem item, DateTime now) {
    final kind = kinds.byId(item.proposal.kindId);
    if (kind == null) return item;
    if (item.source != null) {
      // Source items: no text to check; the kind's validator decides.
      final ctx = storyContextOf(item.input, now);
      return item.copyWith(problems: kind.validate(item.proposal, ctx));
    }
    final ctx = storyContextOf(item.input, now);
    final part = item.proposal.partIndex;
    final verdict = checkProposal(
      item.proposal,
      kind,
      item.input,
      now: now,
      languageCode: part >= 0 && part < ctx.parts.length
          ? ctx.parts[part].language
          : ctx.routed.language,
    );
    return item.copyWith(
      verdict: verdict,
      problems: kind.validate(item.proposal, ctx),
      state: verdict.refused.contains(0) ? StripItemState.refused : null,
    );
  }
}

/// The entry of a write in the origin store: put by this call, there from an
/// earlier one, or not kept.
enum _Entry { added, stood, missing }

/// The owner of a restored [item]: the source read's owner for a source
/// item, else the story's.
String? ownerOf(StripItem item, String? ownerRef) =>
    item.source != null ? ownerRef : item.input.ownerRef;

String? _dayOf(Proposal p) => p.field('day')?.value as String?;
