/// L2-080 — the history of what the story slice saved: see each record
/// again (also after a restart), correct it and delete it. Every change and
/// every deletion is ONE journaled write through the gate of L2-038 and can
/// be undone; an undo takes back only its own change while that change still
/// stands (the gate answers `interfered` otherwise and writes nothing). A
/// deletion is written only with the person's confirmation.
///
/// A correction typed into the form and one said in the chat go through the
/// same path ([StoryHistory.correct]), so both give the same record.
library;

import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Every kept origin entry of an owner (journal id -> reference), read from
/// the store [StoryOriginStore] writes into.
abstract interface class StoryHistoryIndex {
  Future<Map<String, StoryOriginRef>> entriesOf(String ownerRef);
}

/// What the journal says about one journal id.
class JournalFact {
  const JournalFact({
    required this.op,
    required this.ts,
    required this.undone,
    this.ownerRef,
  });
  final WriteOp op;

  /// Time of the write (milliseconds); orders the changes of one record.
  final int ts;

  /// An undo row exists for this journal id.
  final bool undone;

  /// The owner the journal row names; null when the lookup does not say.
  final String? ownerRef;
}

/// Reads the journal row of [journalId]; null = no row (the write never
/// stood: a cut before the gate, a refused write).
typedef JournalLookup = Future<JournalFact?> Function(String journalId);

/// Reads the record a kind saved, as a proposal of that kind with the
/// values the record holds now. A kind without a reader is shown by its
/// words only and offers neither correction nor deletion.
abstract interface class StoryRecordReader {
  /// The record [recordId] of [ownerRef]; null when it is gone or belongs to
  /// another owner.
  Future<Proposal?> current(String ownerRef, String recordId);
}

/// Readers by kind id, bound at start next to the kinds' ports.
abstract final class StoryRecordReaders {
  static Map<String, StoryRecordReader> current = const {};
}

/// The state of a saved record in the history.
enum HistoryState { saved, changed, deleted }

/// One saved record: where it came from and what stands now.
class HistoryRecord {
  const HistoryRecord({
    required this.ownerRef,
    required this.recordId,
    required this.origin,
    required this.journalId,
    required this.state,
    required this.at,
    this.proposal,
  });

  final String ownerRef;
  final String recordId;

  /// The words the record was saved from (the first write that stands).
  final StoryOriginRef origin;

  /// The newest write of the record that stands (the one an undo takes back).
  final String journalId;
  final HistoryState state;

  /// Time of that write (milliseconds).
  final int at;

  /// The values the record holds now; null when deleted or no reader.
  final Proposal? proposal;

  String get kindId => origin.kindId;

  /// A correction or a deletion is offered.
  bool get canChange => state != HistoryState.deleted && proposal != null;
}

/// Answer of a correction, a deletion or an undo from the history.
enum HistoryStatus {
  applied,
  duplicate,

  /// A deletion without the person's confirmation: nothing written.
  needsConfirm,

  /// The corrected values have problems ([HistoryResult.problems]).
  invalid,

  /// Nothing to change (deleted, no reader, unknown kind, nothing new).
  notOffered,
  foreignOwner,
  noGate,
  rejected,
  failed,

  /// Undo: the record was changed after this write; nothing was written.
  interfered,

  /// Undo: the prior value is gone; nothing was written.
  expired,
}

class HistoryResult {
  const HistoryResult(this.status, {this.journalId, this.problems = const []});
  final HistoryStatus status;

  /// The journal id of the change (what an undo takes back).
  final String? journalId;
  final List<FieldProblem> problems;

  bool get written =>
      status == HistoryStatus.applied || status == HistoryStatus.duplicate;

  @override
  String toString() => 'HistoryResult(${status.name}, $journalId)';
}

/// Write key of a correction: 'edit:<recordId>:<actionId>'. [actionId] is
/// made once when the person taps, so a retry writes exactly once.
String historyEditKey(String recordId, String actionId) =>
    'edit:$recordId:$actionId';

/// Write key of a deletion: 'delete:<recordId>:<actionId>'.
String historyDeleteKey(String recordId, String actionId) =>
    'delete:$recordId:$actionId';

class StoryHistory {
  StoryHistory({
    required this.kinds,
    required this.index,
    required this.journal,
    required this._activeOwner,
    JournaledWriter? Function()? gate,
    StoryOriginStore? Function()? origins,
    Map<String, StoryRecordReader> Function()? readers,
  }) : _gate = gate ?? (() => JournaledWriters.current),
       _origins = origins ?? (() => StoryOriginStores.current),
       _readers = readers ?? (() => StoryRecordReaders.current);

  final StoryKinds kinds;
  final StoryHistoryIndex index;
  final JournalLookup journal;
  final String Function() _activeOwner;
  final JournaledWriter? Function() _gate;
  final StoryOriginStore? Function() _origins;
  final Map<String, StoryRecordReader> Function() _readers;

  /// Saved records of [ownerRef], newest change first. Built from the kept
  /// entries and the journal only, so a restart shows the same list. Only
  /// the signed-in owner's history is read.
  Future<List<HistoryRecord>> list(String ownerRef) async {
    if (_activeOwner() != ownerRef) return const [];
    final entries = await index.entriesOf(ownerRef);
    final byRecord = <String, List<(String, StoryOriginRef, JournalFact)>>{};
    for (final e in entries.entries) {
      final recordId = e.value.recordId;
      if (recordId == null) continue;
      final fact = await journal(e.key);
      // No row: the write never stood. Undone: taken back. Another owner's
      // row is never shown here.
      if (fact == null || fact.undone) continue;
      if (fact.ownerRef != null && fact.ownerRef != ownerRef) continue;
      (byRecord[recordId] ??= []).add((e.key, e.value, fact));
    }
    final out = <HistoryRecord>[];
    for (final MapEntry(key: recordId, value: writes) in byRecord.entries) {
      writes.sort((a, b) => a.$3.ts.compareTo(b.$3.ts));
      final first = writes.first, last = writes.last;
      final state = switch (last.$3.op) {
        WriteOp.delete => HistoryState.deleted,
        WriteOp.update => HistoryState.changed,
        WriteOp.create => HistoryState.saved,
      };
      Proposal? now;
      final reader = _readers()[first.$2.kindId];
      if (state != HistoryState.deleted && reader != null) {
        try {
          now = await reader.current(ownerRef, recordId);
        } on Object {
          now = null; // shown by its words; no change offered
        }
      }
      out.add(
        HistoryRecord(
          ownerRef: ownerRef,
          recordId: recordId,
          origin: first.$2,
          journalId: last.$1,
          state: state,
          at: last.$3.ts,
          proposal: now,
        ),
      );
    }
    out.sort((a, b) => b.at.compareTo(a.at));
    return out;
  }

  /// Fields named in [words] (the chat's way of correcting): the values the
  /// record's kind reads from them with their source in the words. Empty
  /// when the words name nothing of that kind.
  Map<String, Object?> fieldsFromWords(
    HistoryRecord record,
    String words, {
    required DateTime now,
    String? appLanguage,
    String? profileCurrency,
  }) {
    final kind = kinds.byId(record.kindId);
    if (kind == null || words.trim().isEmpty) return const {};
    final input = StoryInput(
      inputId: 'history',
      text: words.trim(),
      ownerRef: record.ownerRef,
      writtenAt: now,
      appLanguage: appLanguage,
      profileCurrency: profileCurrency,
    );
    final items = proposeStory(input, [kind], now: now);
    for (final item in items) {
      final p = item.proposal;
      if (p.kindId != record.kindId) continue;
      return {
        for (final f in p.fields)
          if (f.value != null && f.span != null) f.key: f.value,
      };
    }
    return const {};
  }

  /// A correction said in the chat: [fieldsFromWords], then [correct].
  Future<HistoryResult> correctFromWords(
    HistoryRecord record,
    String words, {
    required String ownerRefNow,
    required String actionId,
    required DateTime now,
    String? appLanguage,
    String? profileCurrency,
  }) {
    final fields = fieldsFromWords(
      record,
      words,
      now: now,
      appLanguage: appLanguage,
      profileCurrency: profileCurrency,
    );
    return correct(
      record,
      fields,
      ownerRefNow: ownerRefNow,
      actionId: actionId,
      now: now,
    );
  }

  /// One journaled update of [record] with [fields] (key -> value as the
  /// strip's field specs hold them). The values are checked by the kind's
  /// validator; a problem writes nothing.
  Future<HistoryResult> correct(
    HistoryRecord record,
    Map<String, Object?> fields, {
    required String ownerRefNow,
    required String actionId,
    required DateTime now,
  }) async {
    final base = record.proposal;
    final kind = kinds.byId(record.kindId);
    if (!record.canChange || base == null || kind == null || fields.isEmpty) {
      return const HistoryResult(HistoryStatus.notOffered);
    }
    var p = base;
    var changed = false;
    for (final e in fields.entries) {
      final f = p.field(e.key);
      if (f == null) return const HistoryResult(HistoryStatus.notOffered);
      if (f.value == e.value) continue;
      p = p.withField(e.key, e.value);
      changed = true;
    }
    if (!changed) return const HistoryResult(HistoryStatus.notOffered);
    final ctx = storyContextOf(_inputOf(record, now), now);
    final problems = kind.validate(p, ctx);
    if (problems.isNotEmpty) {
      return HistoryResult(HistoryStatus.invalid, problems: problems);
    }
    return _write(
      record,
      kind,
      p,
      op: WriteOp.update,
      key: historyEditKey(record.recordId, actionId),
      ownerRefNow: ownerRefNow,
      now: now,
    );
  }

  /// One journaled deletion of [record]; only with [confirmed] (the person
  /// said yes to the question), else nothing is written.
  Future<HistoryResult> delete(
    HistoryRecord record, {
    required bool confirmed,
    required String ownerRefNow,
    required String actionId,
    required DateTime now,
  }) async {
    final p = record.proposal;
    final kind = kinds.byId(record.kindId);
    if (!record.canChange || p == null || kind == null) {
      return const HistoryResult(HistoryStatus.notOffered);
    }
    if (!confirmed) return const HistoryResult(HistoryStatus.needsConfirm);
    return _write(
      record,
      kind,
      p,
      op: WriteOp.delete,
      key: historyDeleteKey(record.recordId, actionId),
      ownerRefNow: ownerRefNow,
      now: now,
    );
  }

  Future<HistoryResult> _write(
    HistoryRecord record,
    StoryKind kind,
    Proposal p, {
    required WriteOp op,
    required String key,
    required String ownerRefNow,
    required DateTime now,
  }) async {
    final owner = record.ownerRef;
    if (ownerRefNow != owner) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    final gate = _gate();
    if (gate == null) return const HistoryResult(HistoryStatus.noGate);
    final day = parseStoryDay(p.field('day')?.value as String?) ?? now;
    // Read right before the write, with no await in between.
    if (_activeOwner() != owner) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    final KindWriteResult r;
    try {
      r = await kind.writer.write(
        p,
        KindWriteContext(
          ownerRef: owner,
          key: key,
          recordId: record.recordId,
          source: WriteSource.ui,
          occurredAt: DateTime(day.year, day.month, day.day, 12),
          gate: gate,
          op: op,
          replaces: record.recordId,
        ),
      );
    } on Object {
      return const HistoryResult(HistoryStatus.failed);
    }
    switch (r.status) {
      case StoryWriteStatus.applied:
      case StoryWriteStatus.duplicate:
        final jid = r.journalId ?? 'j-$key';
        await _keep(owner, jid, record.origin);
        await _settle(kind, owner, p);
        return HistoryResult(
          r.status == StoryWriteStatus.applied
              ? HistoryStatus.applied
              : HistoryStatus.duplicate,
          journalId: jid,
        );
      case StoryWriteStatus.foreignOwner:
        return const HistoryResult(HistoryStatus.foreignOwner);
      case StoryWriteStatus.noGate:
        return const HistoryResult(HistoryStatus.noGate);
      case StoryWriteStatus.rejected:
        return const HistoryResult(HistoryStatus.rejected);
      case StoryWriteStatus.failed:
        return const HistoryResult(HistoryStatus.failed);
    }
  }

  /// Takes back the change [journalId] of [record] through the gate's undo
  /// with the owner key. A later change of the record makes it `interfered`
  /// and nothing is written.
  Future<HistoryResult> undo(
    HistoryRecord record,
    String journalId, {
    required String ownerRefNow,
    DateTime? now,
  }) async {
    final owner = record.ownerRef;
    if (ownerRefNow != owner) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    final gate = _gate();
    if (gate == null) return const HistoryResult(HistoryStatus.noGate);
    if (_activeOwner() != owner) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    final UndoResult r;
    try {
      r = await gate.undo(journalId, ownerRef: owner);
    } on Object {
      return const HistoryResult(HistoryStatus.failed);
    }
    switch (r.status) {
      case UndoStatus.undone:
      case UndoStatus.duplicate:
        await _forget(owner, journalId);
        final kind = kinds.byId(record.kindId), p = record.proposal;
        if (kind != null && p != null) await _settle(kind, owner, p);
        return HistoryResult(
          r.status == UndoStatus.undone
              ? HistoryStatus.applied
              : HistoryStatus.duplicate,
          journalId: journalId,
        );
      case UndoStatus.foreignOwner:
        return const HistoryResult(HistoryStatus.foreignOwner);
      case UndoStatus.interfered:
        return const HistoryResult(HistoryStatus.interfered);
      case UndoStatus.expired:
        return const HistoryResult(HistoryStatus.expired);
      case UndoStatus.unknown:
      case UndoStatus.failed:
        return const HistoryResult(HistoryStatus.failed);
    }
  }

  StoryInput _inputOf(HistoryRecord record, DateTime now) => StoryInput(
    inputId: 'history',
    text: '',
    ownerRef: record.ownerRef,
    writtenAt: now,
  );

  /// The change's entry points at the same words and record, so the list
  /// finds it after a restart. Missing, never wrong: a failure here never
  /// changes the answer of the write.
  Future<void> _keep(String owner, String jid, StoryOriginRef origin) async {
    if (_activeOwner() != owner) return;
    try {
      await _origins()?.put(owner, jid, origin);
    } on Object {
      // The change stands; only its line in the history is missing.
    }
  }

  Future<void> _forget(String owner, String jid) async {
    if (_activeOwner() != owner) return;
    try {
      await _origins()?.forget(owner, jid);
    } on Object {
      // An undone entry is not shown (the journal says undone).
    }
  }

  Future<void> _settle(StoryKind kind, String owner, Proposal p) async {
    final day = p.field('day')?.value as String?;
    if (day == null) return;
    try {
      await kind.writer.settle(owner, day);
    } on Object {
      // Repaired by the next settle.
    }
  }
}
