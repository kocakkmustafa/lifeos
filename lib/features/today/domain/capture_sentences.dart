/// L2-080 — the sentence a saved record was made from goes with the record.
///
/// The confirmed capture (table `capture_candidates`) keeps the person's own
/// words beside the entry or movement they became. Each capture belongs to
/// ONE record: a message told as several records has one row for each, so the
/// words of a record that stays are never touched. A delete that can be taken
/// back takes the row out at once and keeps it in memory only, for its undo.
library;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';

class CaptureSentences {
  const CaptureSentences(this._db);
  final AppDatabase _db;

  static final _changes = ValueNotifier<int>(0);

  /// Told after sentences went or came back: what shows them reads again.
  static Listenable get changes => _changes;

  static final String _guest = FinanceOwnerRefs.forScope(
    ScopeService.guestScope,
  );

  /// The key the record of [c] carries in its id; null without a reference
  /// (captures of an early version name no record).
  static String? _keyOf(CaptureCandidateRow c) {
    final ref = c.sourceRef?.trim();
    return ref == null || ref.isEmpty ? null : surfaceKey(c.ownerRef, ref);
  }

  static Future<bool?> _stored(String scope, String id) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return null;
    final target = HealthEntryHiveExecutor.target(scope, id);
    return await ex.read(StoreKind.hive, target) != null;
  }

  /// The captures of [owner], and those told as a guest: a record that moved
  /// into the account kept its id, and its words kept their first owner.
  Future<List<CaptureCandidateRow>> _rows(String owner) => (_db.select(
    _db.captureCandidates,
  )..where((t) => t.ownerRef.isIn({owner, _guest}))).get();

  /// Whether [c] is of [owner], or its record left the guest.
  Future<bool> _mayTake(
    CaptureCandidateRow c,
    String owner,
    String entryId,
  ) async =>
      c.ownerRef == owner ||
      await _stored(ScopeService.guestScope, entryId) == false;

  /// The captures the entry [entryId] of [owner] was made from.
  Future<List<CaptureCandidateRow>> of(String owner, String entryId) async => [
    for (final c in await _rows(owner))
      if (_keyOf(c) case final key?)
        if (entryId == key || entryId.startsWith('$key-'))
          if (await _mayTake(c, owner, entryId)) c,
  ];

  Future<void> _remove(List<CaptureCandidateRow> rows) async {
    if (rows.isEmpty) return;
    await (_db.delete(
      _db.captureCandidates,
    )..where((t) => t.id.isIn([for (final c in rows) c.id]))).go();
    _changes.value++;
  }

  /// Takes the words of [entryId] out of the store and answers them.
  Future<List<CaptureCandidateRow>> take(String owner, String entryId) async {
    final rows = await of(owner, entryId);
    await _remove(rows);
    return rows;
  }

  /// Takes the capture of [key], one telling, whose record is a day's mood:
  /// the mood carries the key itself and moves, it is never copied.
  Future<void> takeKey(String owner, String key) async => _remove([
    for (final c in await _rows(owner))
      if (_keyOf(c) == key) c,
  ]);

  /// [take] after a delete that stands already: a failure here does not make
  /// it undone, [sweep] takes the words at the next start.
  Future<List<CaptureCandidateRow>> takeAfterDelete(
    String owner,
    String entryId,
  ) async {
    try {
      return await take(owner, entryId);
    } catch (e) {
      debugPrint('capture_sentences: later: ${e.runtimeType}');
      return const [];
    }
  }

  /// Runs [undo] of a delete with [kept] back in place. The words come first:
  /// cut in between, the record is still deleted and [sweep] takes them. When
  /// the record does not stand afterwards they go again.
  Future<T> bringBack<T>(
    List<CaptureCandidateRow> kept,
    Future<T> Function() undo, {
    required String owner,
    required String entryId,
    required Future<bool> Function() stands,
  }) async {
    if (kept.isEmpty) return undo();
    await _db.batch(
      (b) => b.insertAll(
        _db.captureCandidates,
        kept,
        mode: InsertMode.insertOrIgnore,
      ),
    );
    _changes.value++;
    try {
      return await undo();
    } finally {
      if (!await stands()) await takeAfterDelete(owner, entryId);
    }
  }

  /// Takes the sentences whose record the person deleted without them: by an
  /// earlier version, or cut in between. Only with a proof of the delete (the
  /// journal's own row for a day entry, the marked row of a movement) and
  /// only while the record does not stand. A record that is merely missing
  /// proves nothing: its sentence stays. Never throws.
  Future<int> sweep() async {
    var gone = 0;
    try {
      final scope = ScopeService.currentScope();
      final owner = FinanceOwnerRefs.forScope(scope);
      final rows = await _rows(owner);
      if (rows.isEmpty) return 0;
      final deleted = await _deletedIds(owner);
      if (deleted.isEmpty) return 0;
      for (final c in rows) {
        final key = _keyOf(c);
        if (key == null) continue;
        for (final id in deleted.where(
          (x) => x == key || x.startsWith('$key-'),
        )) {
          final took = await AccountSwitchBarrier.hold(() async {
            if (ScopeService.currentScope() != scope) return false;
            return RecordErasureHook.guard([id], () async {
              if (await _stands(scope, owner, id) ||
                  !await _mayTake(c, owner, id)) {
                return false;
              }
              await _remove([c]);
              return true;
            });
          });
          if (took) gone++;
        }
      }
    } catch (e) {
      debugPrint('capture_sentences: sweep: ${e.runtimeType}');
    }
    return gone;
  }

  Future<Set<String>> _deletedIds(String owner) async {
    final j = _db.writeJournals;
    final entries = _db.selectOnly(j, distinct: true)
      ..addColumns([j.recordId])
      ..where(
        j.ownerRef.equals(owner) &
            j.kind.equals(kHealthEntryKind) &
            j.op.equals(WriteOp.delete.name) &
            j.status.equals(JournalStatus.applied.name) &
            j.recordId.like('cap-%'),
      );
    final t = _db.financeTransactions;
    final money = _db.selectOnly(t)
      ..addColumns([t.id])
      ..where(
        t.ownerRef.equals(owner) & t.deletedAt.isNotNull() & t.id.like('cap-%'),
      );
    return {
      for (final r in await entries.get()) ?r.read(j.recordId),
      for (final r in await money.get()) ?r.read(t.id),
    };
  }

  /// Unknown (the store cannot be read) counts as standing.
  Future<bool> _stands(String scope, String owner, String id) async {
    if (await _stored(scope, id) != false) return true;
    final t = _db.financeTransactions;
    final row =
        await (_db.select(t)
              ..where((x) => x.id.equals(id))
              ..where((x) => x.deletedAt.isNull()))
            .getSingleOrNull();
    return row != null;
  }
}
