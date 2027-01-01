/// L2-161 — undo of a whole import run that keeps every record the person
/// changed after it.
///
/// A run is what one choose of a source batch saved (one journal row per
/// record), or the one journal row of a finance import run. Its undo is ONE
/// plan per run ([RunUndoPlan]), kept for the owner BEFORE the first record
/// is touched and carried out through the journal: each record is undone by
/// the gate in its own transaction, which puts the prior state back only
/// when the record still holds what the import wrote. A record the person
/// changed later stays as it is and is counted for them
/// ([RunUndoReport.keptChanged]); nothing of it is lost.
///
/// A cut in the middle goes on: the plan names what is still open, and
/// [ImportRunUndo.resume] (at start and after an account change) carries it
/// on. Nothing is undone twice: a record whose undo already stands answers
/// `duplicate` at the gate and counts once; a finished plan is dropped, and
/// the same run asked again gets the gate's answers again (undone before,
/// or changed later), never a second undo.
///
/// The plan holds journal ids, kinds and days only (no amount, text or
/// other value of a record); a finished plan is dropped; it lives in the personal meta of the owner's scope (key
/// [importUndoKey]), so another account never sees or carries on it, and a
/// deleted account takes it with it.
///
/// The undos of one owner run one after another, whoever asked (the button,
/// the start, an account change), so a plan is never written back after it
/// was finished. An erasure waits for the record being undone and stops the
/// rest; what was asked before it does not begin after it.
library;

import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lifeos/application/sources/source_status_store.dart'
    show scopeOfSourceOwner;
import 'package:lifeos/application/sources/source_strip.dart' show SourceBatch;
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/sources/source_types.dart' show SourceId;
import 'package:lifeos/domain/story/story_pipeline.dart' show StripItemState;
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// Personal meta key: runId -> plan JSON ([RunUndoPlan.toJson]).
const String importUndoKey = 'import_undo';

/// Where each record of a run stands in its undo.
enum RunUndoMark {
  /// Not undone yet (also after a storage error: tried again).
  open,

  /// The prior state is back (now or by an undo that already stood).
  undone,

  /// The person changed the record after the import: it stays.
  keptChanged,

  /// Its prior value is gone (30 days, or erased for good): it stays.
  expired,

  /// The journal row is not this owner's: nothing touched.
  foreign,

  /// No journal row (any more): nothing to undo.
  missing,
}

class RunUndoEntry {
  const RunUndoEntry({
    required this.journalId,
    this.kindId,
    this.day,
    this.mark = RunUndoMark.open,
  });
  final String journalId;

  /// The kind whose derived rows are settled after the undo; null for a
  /// finance run (its family settles itself).
  final String? kindId;
  final String? day;
  final RunUndoMark mark;

  RunUndoEntry marked(RunUndoMark m) =>
      RunUndoEntry(journalId: journalId, kindId: kindId, day: day, mark: m);

  Map<String, Object?> toJson() => {
    'j': journalId,
    'k': ?kindId,
    'd': ?day,
    'm': mark.name,
  };

  static RunUndoEntry? fromJson(Object? raw) {
    if (raw is! Map || raw['j'] is! String) return null;
    final m = RunUndoMark.values.where((v) => v.name == raw['m']);
    return RunUndoEntry(
      journalId: raw['j'] as String,
      kindId: raw['k'] is String ? raw['k'] as String : null,
      day: raw['d'] is String ? raw['d'] as String : null,
      mark: m.isEmpty ? RunUndoMark.open : m.first,
    );
  }
}

/// The undo of one run of one owner.
class RunUndoPlan {
  const RunUndoPlan({
    required this.runId,
    required this.ownerRef,
    required this.sourceId,
    required this.entries,
    this.finished = false,
  });
  final String runId;
  final String ownerRef;
  final SourceId sourceId;
  final List<RunUndoEntry> entries;

  /// Every record has its final mark and the derived rows are settled.
  final bool finished;

  int count(RunUndoMark m) => entries.where((e) => e.mark == m).length;
  bool get hasOpen => entries.any((e) => e.mark == RunUndoMark.open);

  RunUndoPlan copyWith({List<RunUndoEntry>? entries, bool? finished}) =>
      RunUndoPlan(
        runId: runId,
        ownerRef: ownerRef,
        sourceId: sourceId,
        entries: entries ?? this.entries,
        finished: finished ?? this.finished,
      );

  Map<String, Object?> toJson() => {
    'run': runId,
    'owner': ownerRef,
    'source': sourceId,
    'done': finished,
    'entries': [for (final e in entries) e.toJson()],
  };

  static RunUndoPlan? fromJson(Object? raw) {
    if (raw is! Map ||
        raw['run'] is! String ||
        raw['owner'] is! String ||
        raw['source'] is! String ||
        raw['entries'] is! List) {
      return null;
    }
    final entries = <RunUndoEntry>[];
    for (final e in raw['entries'] as List) {
      final x = RunUndoEntry.fromJson(e);
      // A plan this version cannot read whole is not carried on blind.
      if (x == null) return null;
      entries.add(x);
    }
    return RunUndoPlan(
      runId: raw['run'] as String,
      ownerRef: raw['owner'] as String,
      sourceId: raw['source'] as String,
      entries: entries,
      finished: raw['done'] == true,
    );
  }
}

/// What the undo of a run did, for the person.
class RunUndoReport {
  const RunUndoReport({
    required this.runId,
    this.undone = 0,
    this.undoneNow = 0,
    this.keptChanged = 0,
    this.expired = 0,
    this.foreign = 0,
    this.missing = 0,
    this.open = 0,
    this.finished = false,
    this.repeated = false,
    this.notOwner = false,
  });

  factory RunUndoReport.of(
    RunUndoPlan p, {
    int undoneNow = 0,
    bool repeated = false,
  }) => RunUndoReport(
    runId: p.runId,
    undone: p.count(RunUndoMark.undone),
    undoneNow: undoneNow,
    keptChanged: p.count(RunUndoMark.keptChanged),
    expired: p.count(RunUndoMark.expired),
    foreign: p.count(RunUndoMark.foreign),
    missing: p.count(RunUndoMark.missing),
    open: p.count(RunUndoMark.open),
    finished: p.finished,
    repeated: repeated,
  );

  final String runId;
  final int undone;

  /// Of [undone]: taken back by this call, not by an earlier one.
  final int undoneNow;

  /// Records the person changed after the import; they stay.
  final int keptChanged;
  final int expired;
  final int foreign;
  final int missing;

  /// Still to undo (a storage error, no gate, or the account changed
  /// meanwhile); [ImportRunUndo.resume] carries them on.
  final int open;
  final bool finished;

  /// The run's undo had finished before: nothing was touched now.
  final bool repeated;

  /// Asked for another owner than the one signed in: nothing touched.
  final bool notOwner;
}

/// The plans of each owner.
abstract interface class RunUndoStore {
  Future<RunUndoPlan?> get(String ownerRef, String runId);
  Future<List<RunUndoPlan>> all(String ownerRef);
  Future<void> put(RunUndoPlan plan);

  /// Drops a finished plan: asked again, the gate answers each record as
  /// undone before, so nothing is undone twice and the counts stay true.
  Future<void> remove(String ownerRef, String runId);
}

/// Plans in the personal meta of the owner's scope. Writes run one after
/// another (read, change, write), so two quick writes never lose one.
class PersonalMetaRunUndoStore implements RunUndoStore {
  const PersonalMetaRunUndoStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });
  final Map<String, dynamic> Function({String? scope}) read;
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Before a read: a box that did not open at the start is opened now. While
  /// it stays closed, [PersonalMetaBox.write] replaces nothing unread.
  final Future<bool> Function() ensureOpen;

  static Future<void> _queue = Future<void>.value();

  Map<String, Object?> _rows(String scope) {
    final raw = read(scope: scope)[importUndoKey];
    return raw is Map
        ? {
            for (final e in raw.entries)
              if (e.key is String) e.key as String: e.value,
          }
        : {};
  }

  RunUndoPlan? _own(Object? raw, String ownerRef) {
    final p = RunUndoPlan.fromJson(raw);
    return p != null && p.ownerRef == ownerRef ? p : null;
  }

  @override
  Future<RunUndoPlan?> get(String ownerRef, String runId) async {
    await ensureOpen();
    return _own(_rows(scopeOfSourceOwner(ownerRef))[runId], ownerRef);
  }

  @override
  Future<List<RunUndoPlan>> all(String ownerRef) async {
    await ensureOpen();
    return [
      for (final v in _rows(scopeOfSourceOwner(ownerRef)).values)
        ?_own(v, ownerRef),
    ];
  }

  @override
  Future<void> put(RunUndoPlan plan) =>
      _change(plan.ownerRef, (rows) => rows[plan.runId] = plan.toJson());

  @override
  Future<void> remove(String ownerRef, String runId) =>
      _change(ownerRef, (rows) => rows.remove(runId));

  Future<void> _change(
    String ownerRef,
    void Function(Map<String, Object?> rows) change,
  ) {
    final scope = scopeOfSourceOwner(ownerRef);
    final done = _queue.then((_) async {
      await ensureOpen();
      final rows = _rows(scope);
      change(rows);
      await write({importUndoKey: rows}, scope: scope);
    });
    _queue = done.catchError((Object _) {});
    return done;
  }
}

class MemoryRunUndoStore implements RunUndoStore {
  final _plans = <String, Map<String, Object?>>{};
  var puts = 0;

  @override
  Future<RunUndoPlan?> get(String ownerRef, String runId) async {
    final p = RunUndoPlan.fromJson(_plans[runId]);
    return p != null && p.ownerRef == ownerRef ? p : null;
  }

  @override
  Future<List<RunUndoPlan>> all(String ownerRef) async => [
    for (final v in _plans.values)
      if (RunUndoPlan.fromJson(v) case final p? when p.ownerRef == ownerRef) p,
  ];

  @override
  Future<void> remove(String ownerRef, String runId) async {
    final p = RunUndoPlan.fromJson(_plans[runId]);
    if (p != null && p.ownerRef == ownerRef) _plans.remove(runId);
  }

  @override
  Future<void> put(RunUndoPlan plan) async {
    puts++;
    _plans[plan.runId] =
        jsonDecode(jsonEncode(plan.toJson())) as Map<String, Object?>;
  }
}

class ImportRunUndo {
  ImportRunUndo({
    required this.kinds,
    required this.store,
    this.progressEvery = 50,
    required this._activeOwner,
    JournaledWriter? Function()? gate,
    StoryOriginStore? Function()? origins,
  }) : _gate = gate ?? (() => JournaledWriters.current),
       _origins = origins ?? (() => StoryOriginStores.current);

  final StoryKinds kinds;
  final RunUndoStore store;

  /// Marks between two writes of a plan's progress.
  final int progressEvery;
  final String Function() _activeOwner;
  final JournaledWriter? Function() _gate;
  final StoryOriginStore? Function() _origins;

  /// The end of the last undo of each owner, over every instance.
  static final _last = <String, Future<void>>{};

  /// Runs [body] after the owner's earlier undos and under a lease that an
  /// erasure waits for. [refused] while an erasure runs: nothing asked before
  /// it may write after it.
  static Future<T> _inTurn<T>(
    String owner,
    Future<T> Function() body, {
    required T refused,
  }) {
    final done = (_last[owner] ?? Future<void>.value()).then((_) async {
      if (BackupLifecycle.isWiping) return refused;
      final lease = BackupLifecycle.begin();
      try {
        return await body();
      } finally {
        lease.close();
      }
    });
    final end = done.then<void>((_) {}, onError: (Object _) {});
    _last[owner] = end;
    unawaited(
      end.then((_) {
        if (identical(_last[owner], end)) _last.remove(owner);
      }),
    );
    return done;
  }

  /// Whether [owner]'s undo may touch the next record.
  bool _mayGoOn(String owner) =>
      !BackupLifecycle.isWiping && _activeOwner() == owner;

  /// The id of a run: its owner, source and journal ids, whatever their
  /// order; the same run asked twice is the same plan.
  static String runIdOf(
    String ownerRef,
    SourceId sourceId,
    Iterable<String> journalIds,
  ) {
    final ids = journalIds.toSet().toList()..sort();
    final h = sha256.convert(
      utf8.encode([ownerRef, sourceId, ...ids].join('\u001f')),
    );
    return 'run:${h.toString().substring(0, 32)}';
  }

  /// The plan of what [b] saved; null when it saved nothing.
  static RunUndoPlan? planOf(SourceBatch b) {
    final entries = <String, RunUndoEntry>{};
    for (final i in b.items) {
      final jid = i.journalId;
      if (i.state != StripItemState.saved || jid == null) continue;
      final day = i.proposal.field('day')?.value;
      entries[jid] = RunUndoEntry(
        journalId: jid,
        kindId: i.proposal.kindId,
        day: day is String ? day : null,
      );
    }
    if (entries.isEmpty) return null;
    return RunUndoPlan(
      runId: runIdOf(b.ownerRef, b.status.sourceId, entries.keys),
      ownerRef: b.ownerRef,
      sourceId: b.status.sourceId,
      entries: entries.values.toList(),
    );
  }

  /// Undo of everything [b] saved, as one run.
  Future<RunUndoReport?> undoBatch(
    SourceBatch b, {
    required String ownerRefNow,
  }) async {
    final p = planOf(b);
    return p == null ? null : undoRun(p, ownerRefNow: ownerRefNow);
  }

  /// Undo of the run [asked]. A plan already kept for its id wins (it knows
  /// what is done); a finished one is answered as it stands.
  Future<RunUndoReport> undoRun(
    RunUndoPlan asked, {
    required String ownerRefNow,
  }) => _inTurn(
    ownerRefNow,
    () => _undoRun(asked, ownerRefNow),
    refused: RunUndoReport.of(asked.copyWith(finished: false)),
  );

  Future<RunUndoReport> _undoRun(RunUndoPlan asked, String ownerRefNow) async {
    if (asked.ownerRef != ownerRefNow || _activeOwner() != ownerRefNow) {
      return RunUndoReport(runId: asked.runId, notOwner: true);
    }
    final kept = await store.get(ownerRefNow, asked.runId);
    if (kept != null && kept.finished) {
      return RunUndoReport.of(kept, repeated: true);
    }
    var plan = kept ?? asked.copyWith(finished: false);
    // The plan stands before the first record is touched: a cut from here
    // on is carried on by [resume].
    if (kept == null) await store.put(plan);
    return _carryOn(plan, ownerRefNow);
  }

  /// Carries on every plan of [ownerRefNow] a cut left open. A plan that
  /// meets an error stays for the next resume and holds up no other one.
  Future<List<RunUndoReport>> resume({required String ownerRefNow}) =>
      _inTurn(ownerRefNow, () async {
        if (_activeOwner() != ownerRefNow) return const [];
        final out = <RunUndoReport>[];
        for (final p in await store.all(ownerRefNow)) {
          if (p.finished) continue;
          try {
            out.add(await _carryOn(p, ownerRefNow));
          } on Object {
            out.add(RunUndoReport.of(p));
          }
        }
        return out;
      }, refused: const []);

  Future<RunUndoReport> _carryOn(RunUndoPlan start, String owner) async {
    var plan = start;
    var marked = 0;
    var now = 0;
    final gate = _gate();
    if (gate != null) {
      for (var i = 0; i < plan.entries.length; i++) {
        final e = plan.entries[i];
        if (e.mark != RunUndoMark.open) continue;
        // Another account signed in meanwhile: it gets nothing; this
        // owner's plan waits for them. An erasure takes the plan with it.
        if (!_mayGoOn(owner)) break;
        if (i == 0) {
          plan = plan.copyWith(
            entries: [...plan.entries]..[i] = e.marked(RunUndoMark.undone),
          );
          marked++;
          continue;
        }
        final r = await gate.undo(e.journalId, ownerRef: owner);
        final mark = switch (r.status) {
          UndoStatus.undone || UndoStatus.duplicate => RunUndoMark.undone,
          UndoStatus.interfered => RunUndoMark.keptChanged,
          UndoStatus.expired => RunUndoMark.expired,
          UndoStatus.foreignOwner => RunUndoMark.foreign,
          UndoStatus.unknown => RunUndoMark.missing,
          UndoStatus.failed => RunUndoMark.open,
        };
        if (mark == RunUndoMark.open) continue;
        if (r.status == UndoStatus.undone) now++;
        plan = plan.copyWith(entries: [...plan.entries]..[i] = e.marked(mark));
        // Progress is kept every [progressEvery] marks: a cut before it
        // only makes the gate answer those records as undone before.
        if (++marked % progressEvery == 0) await store.put(plan);
      }
    }
    if (plan.hasOpen) {
      if (marked % progressEvery != 0) await store.put(plan);
      return RunUndoReport.of(plan, undoneNow: now);
    }
    // Another account signed in before the settle: the plan stays for this
    // owner's next resume (its gate answers are kept), nothing is settled.
    if (!_mayGoOn(owner)) {
      await store.put(plan);
      return RunUndoReport.of(plan, undoneNow: now);
    }
    await _settle(plan, owner);
    plan = plan.copyWith(finished: true);
    // A finished plan is dropped (see [RunUndoStore.remove]).
    await store.remove(owner, plan.runId);
    return RunUndoReport.of(plan, undoneNow: now);
  }

  /// Derived rows of each undone day once, and the origins of the undone
  /// records; a failure here never changes the undo (the next settle or
  /// the screen's read repairs it).
  Future<void> _settle(RunUndoPlan plan, String owner) async {
    final days = <(String, String)>{};
    // Another account signed in meanwhile: nothing is touched for it; the
    // next settle or the screen's read repairs this owner's rows.
    if (_activeOwner() != owner) return;
    for (final e in plan.entries) {
      if (e.mark != RunUndoMark.undone) continue;
      if (e.kindId != null && e.day != null) days.add((e.kindId!, e.day!));
      try {
        await _origins()?.forget(owner, e.journalId);
      } on Object {
        // Repaired by the next restore.
      }
    }
    for (final (kindId, day) in days) {
      final kind = kinds.byId(kindId);
      if (kind == null) continue;
      try {
        await kind.writer.settle(owner, day);
      } on Object {
        // Repaired by the next settle (start, screen read).
      }
    }
  }
}
