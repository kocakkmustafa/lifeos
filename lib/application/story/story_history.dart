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

import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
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
    this.recordId,
  });
  final WriteOp op;

  /// Time of the write (milliseconds); orders the changes of one record.
  final int ts;

  /// An undo row exists for this journal id.
  final bool undone;

  /// The owner the journal row names; null when the lookup does not say.
  final String? ownerRef;

  /// The record the write changed, as its store names it; null when the
  /// lookup does not say.
  final String? recordId;
}

/// Reads the journal row of [journalId]; null = no row (the write never
/// stood: a cut before the gate, a refused write).
typedef JournalLookup = Future<JournalFact?> Function(String journalId);

/// The journal lookup bound at start (`story_history_binding.dart`); null =
/// not bound, no history is offered.
abstract final class StoryJournalLookups {
  static JournalLookup? current;
}

/// Reads the record a kind saved, as a proposal of that kind with the
/// values the record holds now. A kind without a reader is shown by its
/// words only and offers neither correction nor deletion.
abstract interface class StoryRecordReader {
  /// The record [recordId] of [ownerRef]; null when it is gone or belongs to
  /// another owner.
  Future<Proposal?> current(String ownerRef, String recordId);

  /// The changes the kind's writer carries out as asked ([WriteOp.update]
  /// in place under the record id, [WriteOp.delete] removing it). The
  /// history offers only these; a kind whose writer does not honour an op
  /// leaves it out.
  Set<WriteOp> get ops;
}

/// A reader of a kind whose store gives its record an id of its own: the
/// record of an entry is the one its journal row names
/// ([JournalFact.recordId]), so a story that changed a saved record (a task
/// it closed) belongs to the history of that record. [current] and the
/// kind's writer get that id ([KindWriteContext.recordId] and
/// [KindWriteContext.replaces]).
abstract class StoryRowReader implements StoryRecordReader {
  const StoryRowReader();

  /// The fields of [now] (what [current] gave) a correction may change; the
  /// form shows exactly these, whatever their form (a day and a choice too).
  Set<String> editable(Proposal now);

  /// The corrected proposal before the kind's check: what the kind's own
  /// prepare step reads from the store for the changed words.
  Future<Proposal> ready(String ownerRef, String recordId, Proposal p) async =>
      p;

  /// Whether the deleted record would stand again after an undo that brings
  /// back it alone; false when what it belongs to is gone.
  Future<bool> canReturn(String ownerRef, String recordId) async => true;

  /// A deletion of [recordId] puts back what stood there before the story
  /// (the day's mood): it can be deleted from here although the story only
  /// changed what was there.
  bool putsBack(String recordId) => false;
}

/// A field of a reader's proposal: the value the record holds now.
SourcedField savedField(String key, FieldSpec spec, Object? value) =>
    SourcedField(
      key: key,
      spec: spec,
      value: value,
      conversion: SourceConversion.confirmed,
      checkFields: spec is MoneySpec
          ? const {SourceField.amount, SourceField.currency}
          : const {},
    );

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
    this.ops = const {},
    this.editable,
    this.made = true,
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

  /// The changes the kind offers ([StoryRecordReader.ops]).
  final Set<WriteOp> ops;

  /// The fields a correction may change ([StoryRowReader.editable]); null =
  /// every one the kind's check accepts.
  final Set<String>? editable;

  /// The first write that stands made the record, or a deletion puts back
  /// what was there ([StoryRowReader.putsBack]). False: the story only
  /// changed a record saved elsewhere; its change can be undone, but the
  /// record is never deleted from here.
  final bool made;

  String get kindId => origin.kindId;

  /// A correction or a deletion is offered.
  bool get canChange =>
      state != HistoryState.deleted && proposal != null && ops.isNotEmpty;

  bool get canCorrect =>
      canChange &&
      ops.contains(WriteOp.update) &&
      (editable == null || editable!.isNotEmpty);

  bool get canDelete => canChange && made && ops.contains(WriteOp.delete);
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

  /// The same tap again after its change was undone: nothing written, the
  /// change is not shown as standing.
  undone,
}

class HistoryResult {
  const HistoryResult(
    this.status, {
    this.journalId,
    this.problems = const [],
    this.told = false,
  });
  final HistoryStatus status;

  /// The journal id of the change (what an undo takes back).
  final String? journalId;
  final List<FieldProblem> problems;

  /// The person did not agree to save a health value and was told so: nothing
  /// more is said.
  final bool told;

  bool get written =>
      status == HistoryStatus.applied || status == HistoryStatus.duplicate;

  @override
  String toString() => 'HistoryResult(${status.name}, $journalId)';
}

/// Write key of a correction: 'edit:<recordId>:<actionId>'. [actionId] is
/// made once when the person taps, so a retry writes exactly once.
String historyEditKey(String recordId, String actionId) =>
    'edit:$recordId:$actionId';

/// Write key of a deletion: 'delete:<recordId>:<actionId>'; the history reads
/// the record back from it, so [actionId] holds no ':'.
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
      if (e.value.recordId == null) continue;
      final fact = await journal(e.key);
      // No row: the write never stood. Undone: taken back. Another owner's
      // row is never shown here.
      if (fact == null || fact.undone) continue;
      if (fact.ownerRef != null && fact.ownerRef != ownerRef) continue;
      final recordId = _recordOf(e.key, e.value, fact)!;
      (byRecord[recordId] ??= []).add((e.key, e.value, fact));
    }
    final out = <HistoryRecord>[];
    for (final MapEntry(key: recordId, value: writes) in byRecord.entries) {
      _order(writes);
      final first = writes.first, last = writes.last;
      var state = switch (last.$3.op) {
        WriteOp.delete => HistoryState.deleted,
        WriteOp.update => HistoryState.changed,
        WriteOp.create => HistoryState.saved,
      };
      Proposal? now;
      final reader = _readers()[first.$2.kindId];
      if (state != HistoryState.deleted && reader != null) {
        try {
          now = await reader.current(ownerRef, recordId);
          // A deletion that put back what stood there before (the day's mood
          // of the mood screen): nothing of the story is left.
          if (now == null && _deletedBy(last.$1) != null) {
            state = HistoryState.deleted;
          }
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
          // A kind that is not live offers no change, even with a reader.
          ops: kinds.byId(first.$2.kindId) == null
              ? const {}
              : reader?.ops ?? const {},
          editable: reader is StoryRowReader && now != null
              ? reader.editable(now)
              : null,
          made:
              reader is! StoryRowReader ||
              first.$3.op == WriteOp.create ||
              reader.putsBack(recordId),
        ),
      );
    }
    out.sort((a, b) => b.at.compareTo(a.at));
    return out;
  }

  /// The record of the entry [jid]: the one its journal row names for a
  /// [StoryRowReader] kind, else the one the entry names. A deletion said
  /// here is of the record it was asked for, also when the row names the
  /// whole that went along (a study session and its course).
  String? _recordOf(String jid, StoryOriginRef entry, JournalFact fact) =>
      _readers()[entry.kindId] is StoryRowReader
      ? (fact.op == WriteOp.delete ? _deletedBy(jid) : null) ??
            fact.recordId ??
            entry.recordId
      : entry.recordId;

  /// The record a journal id of [historyDeleteKey] names; the action after
  /// it holds no ':'. Null for any other id.
  static String? _deletedBy(String jid) {
    const start = 'j-delete:';
    final end = jid.lastIndexOf(':');
    return jid.startsWith(start) && end > start.length
        ? jid.substring(start.length, end)
        : null;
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
    final items = [
      for (final i in proposeStory(input, [kind], now: now))
        if (i.proposal.kindId == record.kindId &&
            i.state != StripItemState.refused)
          i,
    ];
    // "make yesterday's coffee 3 euros" is no record of its own: its words
    // are read for this record, as the chat reads them.
    final said = CorrectionWords(
      words,
      ownerRef: record.ownerRef,
      now: now,
      appLanguage: appLanguage,
    );
    if (items.isEmpty || said.isChange) return saidOf(record, said);
    // Two values of the kind in the words ("3 litre değil 2 litre", water
    // and sleep in one sentence): which one is meant is not guessed.
    if (items.length != 1 || !said.isPlainAmount(profileCurrency)) {
      return const {};
    }
    // Another currency, unit or thing ("waist" for a weight): the form would
    // show the bare number as the record's own.
    for (final f in items.single.proposal.fields) {
      final old = record.proposal?.field(f.key)?.value;
      if (f.value == null || old == null || f.key == 'day') continue;
      final same = switch ((f.value, old)) {
        (Money(currency: final a), Money(currency: final b)) => a == b,
        (Quantity(unit: final a), Quantity(unit: final b)) => a == b,
        _ => f.spec is! ChoiceSpec || f.value == old,
      };
      if (!same) return const {};
    }
    // A free text field holds the whole sentence it came from: the words of
    // a correction never replace the record's note.
    return {
      for (final f in items.single.proposal.fields)
        if (f.value != null && f.span != null && f.spec is! TextSpec)
          f.key: f.value,
    };
  }

  /// The values [words] give [record], by the rules on the device; empty when
  /// it cannot be corrected or the words say no value for it.
  Map<String, Object?> saidOf(HistoryRecord record, CorrectionWords words) {
    final kind = kinds.byId(record.kindId), now = record.proposal;
    if (kind == null || now == null || !record.canCorrect) return const {};
    return words.valuesFor(now, kind, editable: record.editable);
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
    final kind = kinds.byId(record.kindId);
    if (!record.canCorrect || kind == null || fields.isEmpty) {
      return const HistoryResult(HistoryStatus.notOffered);
    }
    if (ownerRefNow != record.ownerRef || _activeOwner() != record.ownerRef) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    // The values the record holds NOW: only the named fields change, a
    // change made since the list was read stays.
    final base = await _current(record);
    if (base == null) return const HistoryResult(HistoryStatus.notOffered);
    final reader = _readers()[record.kindId];
    final row = reader is StoryRowReader ? reader : null;
    var p = base;
    var changed = false;
    for (final e in fields.entries) {
      final f = p.field(e.key);
      if (f == null) return const HistoryResult(HistoryStatus.notOffered);
      if (f.value == e.value) continue;
      if (row != null && !row.editable(base).contains(e.key)) {
        return const HistoryResult(HistoryStatus.notOffered);
      }
      p = p.withField(e.key, e.value);
      changed = true;
    }
    if (!changed) {
      // The same tap again after its write stood: answered as that write.
      final jid = 'j-${historyEditKey(record.recordId, actionId)}';
      final fact = await journal(jid);
      if (fact == null) return const HistoryResult(HistoryStatus.notOffered);
      return HistoryResult(
        fact.undone ? HistoryStatus.undone : HistoryStatus.duplicate,
        journalId: jid,
      );
    }
    if (row != null) {
      try {
        p = await row.ready(record.ownerRef, record.recordId, p);
      } on Object {
        return const HistoryResult(HistoryStatus.failed);
      }
      if (_activeOwner() != record.ownerRef) {
        return const HistoryResult(HistoryStatus.foreignOwner);
      }
    }
    // The currency the record is kept in is the one its kind checks against.
    final kept = row == null
        ? null
        : [
            for (final f in base.fields)
              if (f.value case final Money m) m.currency,
          ].firstOrNull;
    final ctx = storyContextOf(_inputOf(record, now, currency: kept), now);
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
      before: base,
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
    final kind = kinds.byId(record.kindId);
    if (!record.canDelete || kind == null) {
      return const HistoryResult(HistoryStatus.notOffered);
    }
    if (!confirmed) return const HistoryResult(HistoryStatus.needsConfirm);
    if (ownerRefNow != record.ownerRef || _activeOwner() != record.ownerRef) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    final p = await _current(record);
    if (p == null) return const HistoryResult(HistoryStatus.notOffered);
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
    Proposal? before,
  }) async {
    final owner = record.ownerRef;
    if (ownerRefNow != owner) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    final gate = _gate();
    if (gate == null) return const HistoryResult(HistoryStatus.noGate);
    final day = parseStoryDay(p.field('day')?.value as String?) ?? now;
    // The change's entry is kept BEFORE the write under the journal id the
    // gate gives the key: a change that stands is always in the history
    // (so it can be undone there), also after a cut right after the write.
    // An entry that cannot be kept means no write.
    final planned = 'j-$key';
    final kept = await _keep(owner, planned, record.origin);
    if (kept == null) return const HistoryResult(HistoryStatus.failed);
    Future<void> takeBack() async {
      if (kept) await _forget(owner, planned);
    }

    // Read right before the write, with no await in between.
    if (_activeOwner() != owner) {
      await takeBack();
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
          correction: true,
        ),
      );
    } on Object {
      await takeBack();
      return const HistoryResult(HistoryStatus.failed);
    }
    switch (r.status) {
      case StoryWriteStatus.applied:
      case StoryWriteStatus.duplicate:
        final jid = r.journalId ?? planned;
        if (jid != planned) {
          // A gate with its own journal ids: the entry moves to that id.
          if (await _keep(owner, jid, record.origin) == null) {
            return HistoryResult(HistoryStatus.failed, journalId: jid);
          }
          await takeBack();
        }
        if (r.status == StoryWriteStatus.duplicate &&
            ((await journal(jid))?.undone ?? false)) {
          // The same tap after its change was undone: not standing.
          await _forget(owner, jid);
          return HistoryResult(HistoryStatus.undone, journalId: jid);
        }
        await _settle(kind, owner, p);
        final old = before ?? record.proposal;
        if (old != null) await _settle(kind, owner, old);
        return HistoryResult(
          r.status == StoryWriteStatus.applied
              ? HistoryStatus.applied
              : HistoryStatus.duplicate,
          journalId: jid,
        );
      case StoryWriteStatus.foreignOwner:
        await takeBack();
        return const HistoryResult(HistoryStatus.foreignOwner);
      case StoryWriteStatus.noGate:
        await takeBack();
        return const HistoryResult(HistoryStatus.noGate);
      case StoryWriteStatus.rejected:
        await takeBack();
        return HistoryResult(
          HistoryStatus.rejected,
          told: r.error == kHealthValueNotAllowed,
        );
      case StoryWriteStatus.failed:
        await takeBack();
        return const HistoryResult(HistoryStatus.failed);
    }
  }

  /// The journal id of the newest standing write of [recordId]; null when
  /// none stands.
  Future<String?> _newestOf(String owner, String recordId) async {
    final entries = await index.entriesOf(owner);
    final writes = <(String, StoryOriginRef, JournalFact)>[];
    for (final e in entries.entries) {
      final fact = await journal(e.key);
      if (fact == null || fact.undone) continue;
      if (fact.ownerRef != null && fact.ownerRef != owner) continue;
      if (_recordOf(e.key, e.value, fact) != recordId) continue;
      writes.add((e.key, e.value, fact));
    }
    if (writes.isEmpty) return null;
    _order(writes);
    return writes.last.$1;
  }

  /// The record as its reader gives it now; null when gone, unreadable or
  /// the signed-in owner is another.
  Future<Proposal?> _current(HistoryRecord record) async {
    if (_activeOwner() != record.ownerRef) return null;
    final reader = _readers()[record.kindId];
    if (reader == null) return null;
    try {
      return await reader.current(record.ownerRef, record.recordId);
    } on Object {
      return null;
    }
  }

  /// Takes back the change [journalId] of [record] through the gate's undo
  /// with the owner key. A later change of the record makes it `interfered`,
  /// a row under a deleted course `rejected`; nothing is written then.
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
    // Only the newest change of the record that stands is taken back: the
    // gate compares values, and a later change back to the same value would
    // otherwise be lost.
    final newest = await _newestOf(owner, record.recordId);
    if (newest != journalId) {
      return const HistoryResult(HistoryStatus.interfered);
    }
    if (_activeOwner() != owner) {
      return const HistoryResult(HistoryStatus.foreignOwner);
    }
    final reader = _readers()[record.kindId];
    final UndoResult r;
    try {
      if (reader is StoryRowReader) {
        final fact = await journal(journalId);
        // A row that names another record brings that one back as well.
        // `rejected`: nobody changed the row itself since.
        if (fact?.op == WriteOp.delete &&
            fact?.recordId == record.recordId &&
            !await reader.canReturn(owner, record.recordId)) {
          return const HistoryResult(HistoryStatus.rejected);
        }
        if (_activeOwner() != owner) {
          return const HistoryResult(HistoryStatus.foreignOwner);
        }
      }
      r = await gate.undo(journalId, ownerRef: owner);
    } on Object {
      return const HistoryResult(HistoryStatus.failed);
    }
    switch (r.status) {
      case UndoStatus.undone:
      case UndoStatus.duplicate:
        await _forget(owner, journalId);
        // An undone deletion has no values in the list: the record as it
        // stands again names the day whose derived rows come back.
        final kind = kinds.byId(record.kindId);
        final p = record.proposal ?? await _current(record);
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

  StoryInput _inputOf(HistoryRecord record, DateTime now, {String? currency}) =>
      StoryInput(
        inputId: 'history',
        text: '',
        ownerRef: record.ownerRef,
        writtenAt: now,
        profileCurrency: currency,
      );

  /// Keeps the change's entry (same words, same record) so the list finds
  /// it after a restart. True when added, false when it was there, null when
  /// it could not be kept (no store, another owner signed in, a failure).
  Future<bool?> _keep(String owner, String jid, StoryOriginRef origin) async {
    final store = _origins();
    if (store == null || _activeOwner() != owner) return null;
    try {
      if (await store.of(owner, jid) != null) return false;
      if (_activeOwner() != owner) return null;
      await store.put(owner, jid, origin);
      return true;
    } on Object {
      return null;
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

/// Oldest first by the journal's time; in the same millisecond the create
/// first, then the order the store kept.
void _order(List<(String, StoryOriginRef, JournalFact)> writes) {
  final order = {for (var i = 0; i < writes.length; i++) writes[i].$1: i};
  writes.sort((a, b) {
    final t = a.$3.ts.compareTo(b.$3.ts);
    if (t != 0) return t;
    final c = (a.$3.op == WriteOp.create ? 0 : 1).compareTo(
      b.$3.op == WriteOp.create ? 0 : 1,
    );
    return c != 0 ? c : order[a.$1]!.compareTo(order[b.$1]!);
  });
}
