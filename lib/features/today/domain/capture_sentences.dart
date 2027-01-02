/// L2-080 — the sentence a saved record was made from goes with the record.
///
/// The confirmed capture (table `capture_candidates`) keeps the person's own
/// words beside the entry or movement they became. Each capture belongs to
/// ONE record: a message told as several records has one row for each, so the
/// words of a record that stays are never touched. A delete that can be taken
/// back takes the row out at once and keeps it in memory only, for its undo.
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/capture_sentence_rows.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';

class CaptureSentences {
  CaptureSentences(AppDatabase db) : _table = CaptureSentenceRows(db);
  final CaptureSentenceRows _table;

  static const _place = 'drift/capture_candidates';

  static final _changes = ValueNotifier<int>(0);

  /// Told after sentences went or came back: what shows them reads again.
  static Listenable get changes => _changes;
  static void changed() => _changes.value++;

  static final String _guest = FinanceOwnerRefs.forScope(
    ScopeService.guestScope,
  );

  /// The key the record of [c] carries in its id; null without a reference
  /// (captures of an early version name no record).
  static String? _keyOf(CaptureCandidateRow c) {
    final ref = c.sourceRef?.trim();
    return ref == null || ref.isEmpty ? null : surfaceKey(c.ownerRef, ref);
  }

  static final int _keyLength = surfaceKey('', '').length;

  /// The key an entry id begins with (`key` or `key-type`).
  static String _keyIn(String entryId) =>
      entryId.length > _keyLength && entryId[_keyLength] == '-'
      ? entryId.substring(0, _keyLength)
      : entryId;

  /// Null: the store of the day entries cannot be read yet.
  static Future<bool?> _stored(String scope, String id) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return null;
    final target = HealthEntryHiveExecutor.target(scope, id);
    return await ex.read(StoreKind.hive, target) != null;
  }

  /// The captures of [owner], and those told as a guest: a record that moved
  /// into the account kept its id, and its words kept their first owner.
  Future<List<CaptureCandidateRow>> _rows(String owner) =>
      _table.of({owner, _guest});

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
      if (_keyOf(c) == _keyIn(entryId))
        if (await _mayTake(c, owner, entryId)) c,
  ];

  /// [forGood]: nothing brings them back, so the protected copy of the old
  /// store loses them too (L2-045), also when this is cut.
  Future<void> _remove(
    List<CaptureCandidateRow> rows, {
    bool forGood = false,
  }) async {
    if (rows.isEmpty) return;
    if (forGood) {
      for (final c in rows) {
        await RecordErasureHook.erasing([c.id], ownerRef: c.ownerRef);
      }
    } else {
      // Nothing else names them later: a mood's id does not carry their key.
      for (final c in rows) {
        await RecordErasureHook.left(_place, c.id, c.ownerRef);
      }
    }
    await _table.remove([for (final c in rows) c.id]);
    if (forGood) {
      for (final c in rows) {
        await RecordErasureHook.forgotten(c.id, ownerRef: c.ownerRef);
      }
    }
    changed();
  }

  /// Takes the words of [entryId] out of the store; answers the rows.
  Future<List<CaptureCandidateRow>> take(
    String owner,
    String entryId, {
    bool forGood = false,
  }) async {
    final rows = await of(owner, entryId);
    await _remove(rows, forGood: forGood);
    return rows;
  }

  /// Takes the capture of [key], one telling, whose record is a day's mood:
  /// the mood carries the key itself and moves, it is never copied.
  /// Answers the rows it took.
  Future<List<CaptureCandidateRow>> takeKey(
    String owner,
    String key, {
    bool forGood = false,
  }) async {
    final rows = [
      for (final c in await _rows(owner))
        if (_keyOf(c) == key) c,
    ];
    await _remove(rows, forGood: forGood);
    return rows;
  }

  /// [take] after a delete that stands already; answers the words for its
  /// undo. A failure here does not make the delete undone: [sweep] takes the
  /// words later, and the undo still knows them.
  Future<List<CaptureCandidateRow>> takeAfterDelete(
    String owner,
    String entryId, {
    bool forGood = false,
  }) async {
    var rows = const <CaptureCandidateRow>[];
    try {
      rows = await of(owner, entryId);
      await _remove(rows, forGood: forGood);
    } catch (e) {
      debugPrint('capture_sentences: later: ${e.runtimeType}');
    }
    return rows;
  }

  /// Runs [undo] of a delete with [kept] back in place. The words come first:
  /// cut in between, the record is still deleted and [sweep] takes them. When
  /// the record does not stand afterwards they go again. Words that cannot be
  /// written do not hold the record back.
  Future<T> bringBack<T>(
    List<CaptureCandidateRow> kept,
    Future<T> Function() undo, {
    required String owner,
    required String entryId,
    required Future<bool> Function() stands,
  }) async {
    if (kept.isEmpty) return undo();
    try {
      await _table.putBack(kept);
      for (final c in kept) {
        await RecordErasureHook.back(_place, c.id, c.ownerRef);
      }
      changed();
    } catch (e) {
      debugPrint('capture_sentences: not back: ${e.runtimeType}');
    }
    try {
      return await undo();
    } finally {
      try {
        if (!await stands()) await takeAfterDelete(owner, entryId);
      } catch (e) {
        debugPrint('capture_sentences: unsettled: ${e.runtimeType}');
      }
    }
  }

  /// Takes the sentences whose record the person deleted without them: by an
  /// earlier version, or cut in between. Only with a proof of the delete
  /// ([CaptureSentenceRows.deletedRecordIds]) and only while the record does
  /// not stand. A record that is merely missing proves nothing: its sentence
  /// stays. After the write gate is up; before that it does nothing. Never
  /// throws.
  Future<int> sweep() async {
    if (TrackerEntryGateWriter.executor == null) return 0;
    var gone = 0;
    try {
      final scope = ScopeService.currentScope();
      final owner = FinanceOwnerRefs.forScope(scope);
      final deleted = {
        for (final id in await _table.deletedRecordIds(owner)) _keyIn(id): id,
      };
      if (deleted.isEmpty) return 0;
      for (final c in await _rows(owner)) {
        final id = deleted[_keyOf(c)];
        if (id == null) continue;
        try {
          final took = await AccountSwitchBarrier.hold(() async {
            if (ScopeService.currentScope() != scope) return false;
            return RecordErasureHook.guard([id], () async {
              // Unknown counts as standing.
              if (await _stored(scope, id) != false ||
                  await _table.movementStands(id) ||
                  !await _mayTake(c, owner, id)) {
                return false;
              }
              await _remove([c], forGood: true);
              return true;
            });
          });
          if (took) gone++;
        } catch (e) {
          // One that cannot be judged now does not hold the others back.
          debugPrint('capture_sentences: sweep: ${e.runtimeType}');
        }
      }
    } catch (e) {
      debugPrint('capture_sentences: sweep: ${e.runtimeType}');
    }
    if (gone > 0) changed();
    return gone;
  }
}
