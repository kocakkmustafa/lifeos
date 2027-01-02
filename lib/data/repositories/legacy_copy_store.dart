// L2-045: the copy of the old store into the protected area
// (`requests/L2-045.md` sections 2 and 3). The old store is only read; this
// file writes only `legacy_holds` and `legacy_copy_runs`.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_entry_lists.dart';
import 'package:lifeos/data/repositories/legacy_erasure_debts.dart';
import 'package:lifeos/data/repositories/legacy_erasure_log.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

/// Result of one source in a run.
final class LegacyCopySourceResult {
  LegacyCopySourceResult(this.store, this.name);
  final String store;
  final String name;
  int copied = 0;
  int refused = 0;

  /// Owner → first difference of the reconcile (only owners with one).
  final Map<String, String> differences = {};
}

/// Result of [LegacyCopier.run].
final class LegacyCopyResult {
  LegacyCopyResult(this.runId);
  final String runId;
  final List<LegacyCopySourceResult> sources = [];
  bool get equal => sources.every((s) => s.differences.isEmpty);
}

/// Thrown by a test hook to cut a batch (section 4).
typedef LegacyCopyCut =
    void Function(String store, String name, int writtenInBatch);

/// Copies every value of the given sources into `legacy_holds`, in batches,
/// resumable after a cut at any point, then reconciles (section 3).
class LegacyCopier {
  LegacyCopier(
    this.db, {
    this.batch = 200,
    int Function()? nowMs,
    this.moneyOf = const {},
    this.cutAt,
  }) : _nowMs = nowMs ?? (() => DateTime.now().toUtc().millisecondsSinceEpoch);

  final AppDatabase db;

  /// Whether what a hold of a guest's list had at that time went to the first
  /// account with its store. Set where the erasure of copies is bound.
  static bool Function(String sourceRef, int heldAt)? wentAway;

  /// Old entries per batch (one entry of `app_meta` gives several values).
  final int batch;
  final int Function() _nowMs;

  /// Money of a source (`'<store>/<name>'`) for the sums of the reconcile.
  final Map<String, LegacyMoneyOf> moneyOf;

  /// Test hook, called inside the batch transaction after each hold.
  final LegacyCopyCut? cutAt;

  static const _star = '*';

  String _rowId(String run, String store, String name, String owner) =>
      '$run|$store|$name|$owner';

  /// Runs (or continues) a copy over [sources]. An open run (a cut one) is
  /// continued after the cursor of each source; a finished one starts anew.
  Future<LegacyCopyResult> run(List<LegacyCopySource> sources) async {
    final runId = await _openRun();
    await _readDeleted();
    final result = LegacyCopyResult(runId);
    for (final s in sources) {
      try {
        result.sources.add(await _copySource(runId, s));
      } on _SourceReadFailed catch (e) {
        // A source that fails while it is read is a difference of its own
        // (every owner of it waits); the other sources are still copied.
        result.sources.add(
          await _copySource(
            runId,
            LegacyUnreadableSource(
              s.store,
              s.name,
              'source not readable at the copy (${e.type})',
            ),
          ),
        );
      }
    }
    await db.customStatement(
      'UPDATE legacy_copy_runs SET finished_at = ? WHERE id = ?',
      [_nowMs(), _rowId(runId, _star, _star, _star)],
    );
    await _keepLastRuns();
    return result;
  }

  /// Gives every value of [sources] that is held already the value it has now,
  /// as [run] would; nothing new is copied. So the copy does not go on with
  /// what the person changed when no run follows. A record in [undoable]
  /// waits: a deletion that left another value can still be taken back.
  Future<void> follow(
    List<LegacyCopySource> sources, {
    required Set<String> undoable,
  }) async {
    final held = {
      for (final r
          in await db
              .customSelect('SELECT owner_ref, source_ref FROM legacy_holds')
              .get())
        '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}',
    };
    if (held.isEmpty) return;
    await _readDeleted();
    for (final s in sources) {
      if (s is LegacyUnreadableSource) continue;
      String? after;
      while (true) {
        final (:mark, :at) =
            (s is HiveBoxCopySource ? s.snapshotRead : null) ??
            (mark: LegacyErasureLog.mark, at: _nowMs());
        final LegacyCopyPage page;
        try {
          page = await _read(s, after);
        } on _SourceReadFailed {
          break;
        }
        await db.transaction(() async {
          for (final v in page.values.where((v) => v.copied)) {
            if (!held.contains('${v.ownerRef} ${v.sourceRef}') ||
                undoable.contains(legacyRecordIdOf(v.sourceRef))) {
              continue;
            }
            final LegacyHoldDraft h;
            try {
              h = LegacyCopyPlan.holdOf(v);
            } on LegacyCodecRefused {
              continue;
            }
            await _put(await _withEarlier(h, v.value), at);
            await _touch(h, v.value, at);
          }
          await LegacyErasureLog.repeatSince(mark);
        });
        if (page.done || page.lastKey == null) break;
        after = page.lastKey;
        // Leave the screen its frame between batches.
        await Future<void>.delayed(Duration.zero);
      }
    }
  }

  /// One page of [s]; an error of the source itself (not of this store)
  /// becomes [_SourceReadFailed].
  Future<LegacyCopyPage> _read(LegacyCopySource s, String? after) async {
    try {
      return await s.read(after: after, limit: batch);
    } catch (e) {
      // The type only: a message may carry a value.
      throw _SourceReadFailed(e.runtimeType.toString());
    }
  }

  /// Runs kept in `legacy_copy_runs` (counts and digests only, no value of
  /// a person): older finished runs are removed so the table stays small.
  static const keptRuns = 3;

  Future<void> _keepLastRuns() => db.customStatement(
    'DELETE FROM legacy_copy_runs WHERE run_id IN ('
    'SELECT run_id FROM legacy_copy_runs WHERE store = ? AND name = ? '
    'AND owner_ref = ? AND finished_at IS NOT NULL '
    'ORDER BY finished_at DESC, run_id DESC LIMIT -1 OFFSET ?)',
    [_star, _star, _star, keptRuns],
  );

  /// True when the last finished run ended less than [within] ago and found
  /// no difference: the start then does not read every store again. A run cut
  /// since then is continued at once: while it is open, no handover begins.
  Future<bool> recentEqualRun(Duration within) async {
    final open = await db
        .customSelect(
          'SELECT 1 FROM legacy_copy_runs WHERE store = ? AND name = ? '
          'AND owner_ref = ? AND finished_at IS NULL LIMIT 1',
          variables: [
            Variable.withString(_star),
            Variable.withString(_star),
            Variable.withString(_star),
          ],
        )
        .get();
    if (open.isNotEmpty) return false;
    final last = await db
        .customSelect(
          'SELECT run_id, finished_at FROM legacy_copy_runs WHERE store = ? '
          'AND name = ? AND owner_ref = ? AND finished_at IS NOT NULL '
          'ORDER BY finished_at DESC, run_id DESC LIMIT 1',
          variables: [
            Variable.withString(_star),
            Variable.withString(_star),
            Variable.withString(_star),
          ],
        )
        .getSingleOrNull();
    if (last == null) return false;
    // A clock set back after a run (negative age) never skips the copy.
    final age = _nowMs() - last.read<int>('finished_at');
    if (age < 0 || age >= within.inMilliseconds) return false;
    final differ = await db
        .customSelect(
          'SELECT 1 FROM legacy_copy_runs WHERE run_id = ? AND '
          '(difference IS NOT NULL OR refused_count > 0) LIMIT 1',
          variables: [Variable.withString(last.read<String>('run_id'))],
        )
        .get();
    return differ.isEmpty;
  }

  Future<String> _openRun() async {
    final open = await db
        .customSelect(
          'SELECT run_id FROM legacy_copy_runs WHERE store = ? AND name = ? '
          'AND owner_ref = ? AND finished_at IS NULL LIMIT 1',
          variables: [
            Variable.withString(_star),
            Variable.withString(_star),
            Variable.withString(_star),
          ],
        )
        .get();
    if (open.isNotEmpty) return open.first.read<String>('run_id');
    final runId = 'r${DateTime.now().toUtc().microsecondsSinceEpoch}';
    await _ensureRow(runId, _star, _star, _star);
    return runId;
  }

  Future<void> _ensureRow(
    String run,
    String store,
    String name,
    String owner,
  ) => db.customStatement(
    'INSERT OR IGNORE INTO legacy_copy_runs (id, run_id, store, name, '
    'owner_ref, codec_version, copied_count, refused_count) '
    'VALUES (?, ?, ?, ?, ?, ?, 0, 0)',
    [
      _rowId(run, store, name, owner),
      run,
      store,
      name,
      owner,
      kLegacyCodecVersion,
    ],
  );

  Future<LegacyCopySourceResult> _copySource(
    String runId,
    LegacyCopySource s,
  ) async {
    final out = LegacyCopySourceResult(s.store, s.name);
    if (s is LegacyUnreadableSource) {
      // Every owner with holds of this source (and the unclaimed ones) gets
      // the difference: no owner's handover may pass while it is unread.
      final owners = {
        '',
        for (final r
            in await db
                .customSelect(
                  'SELECT DISTINCT owner_ref FROM legacy_holds '
                  'WHERE substr(source_ref, 1, ?) = ?',
                  variables: [
                    Variable.withInt('${s.store}/${s.name}/'.length),
                    Variable.withString('${s.store}/${s.name}/'),
                  ],
                )
                .get())
          r.read<String>('owner_ref'),
      };
      for (final owner in owners) {
        await _ensureRow(runId, s.store, s.name, owner);
        await db.customStatement(
          'UPDATE legacy_copy_runs SET difference = ?, finished_at = ? '
          'WHERE id = ?',
          [s.reason, _nowMs(), _rowId(runId, s.store, s.name, owner)],
        );
        out.differences[owner] = s.reason;
      }
      return out;
    }
    final cursorId = _rowId(runId, s.store, s.name, _star);
    await _ensureRow(runId, s.store, s.name, _star);
    final cursor = await db
        .customSelect(
          'SELECT last_key, finished_at FROM legacy_copy_runs WHERE id = ?',
          variables: [Variable.withString(cursorId)],
        )
        .getSingle();
    if (cursor.read<int?>('finished_at') == null) {
      var after = cursor.read<String?>('last_key');
      while (true) {
        // A value is as old as its read: a deletion since then is newer.
        final (:mark, :at) =
            (s is HiveBoxCopySource ? s.snapshotRead : null) ??
            (mark: LegacyErasureLog.mark, at: _nowMs());
        final page = await _read(s, after);
        await db.transaction(() async {
          var written = 0;
          final counts = <String, (int, int)>{};
          for (final v in page.values.where((v) => v.copied)) {
            final LegacyHoldDraft h;
            try {
              h = LegacyCopyPlan.holdOf(v);
            } on LegacyCodecRefused {
              final c = counts[v.ownerRef] ?? (0, 0);
              counts[v.ownerRef] = (c.$1, c.$2 + 1);
              continue;
            }
            await _put(await _withEarlier(h, v.value), at);
            await _touch(h, v.value, at);
            final c = counts[v.ownerRef] ?? (0, 0);
            counts[v.ownerRef] = (c.$1 + 1, c.$2);
            cutAt?.call(s.store, s.name, ++written);
          }
          // A record erased for good since the read does not come back.
          await LegacyErasureLog.repeatSince(mark);
          for (final MapEntry(key: owner, value: (copied, refused))
              in counts.entries) {
            await _ensureRow(runId, s.store, s.name, owner);
            await db.customStatement(
              'UPDATE legacy_copy_runs SET copied_count = copied_count + ?, '
              'refused_count = refused_count + ? WHERE id = ?',
              [copied, refused, _rowId(runId, s.store, s.name, owner)],
            );
          }
          if (page.lastKey != null) {
            await db.customStatement(
              'UPDATE legacy_copy_runs SET last_key = ? WHERE id = ?',
              [page.lastKey, cursorId],
            );
          }
        });
        if (page.done || page.lastKey == null) break;
        after = page.lastKey;
        // Leave the screen its frame between batches.
        await Future<void>.delayed(Duration.zero);
      }
      await _reconcile(runId, s);
      await db.customStatement(
        'UPDATE legacy_copy_runs SET finished_at = ? WHERE id = ?',
        [_nowMs(), cursorId],
      );
    }
    for (final r
        in await db
            .customSelect(
              'SELECT owner_ref, copied_count, refused_count, difference '
              'FROM legacy_copy_runs WHERE run_id = ? AND store = ? AND name = ? '
              'AND owner_ref <> ?',
              variables: [
                Variable.withString(runId),
                Variable.withString(s.store),
                Variable.withString(s.name),
                Variable.withString(_star),
              ],
            )
            .get()) {
      out.copied += r.read<int>('copied_count');
      out.refused += r.read<int>('refused_count');
      final d = r.read<String?>('difference');
      if (d != null) out.differences[r.read<String>('owner_ref')] = d;
    }
    return out;
  }

  /// Id of the hold of (owner, source): stable, so a repeat finds it.
  static String holdId(String ownerRef, String sourceRef) =>
      'h-${sha256.convert(utf8.encode('$ownerRef\u0000$sourceRef')).toString().substring(0, 40)}';

  /// An entry a list no longer has, and a row as it was before it was marked,
  /// stay held until their own deletion is over ([LegacyEntryLists]).
  Future<LegacyHoldDraft> _withEarlier(LegacyHoldDraft h, Object? value) async {
    final list = LegacyEntryLists.has(h.sourceRef);
    if (!list && !LegacyEntryLists.marked(h.sourceRef, value)) return h;
    final held = await db
        .customSelect(
          'SELECT payload, held_at FROM legacy_holds WHERE source_ref = ? AND '
          '(owner_ref = ? OR id = ?)',
          variables: [
            Variable.withString(h.sourceRef),
            Variable.withString(h.ownerRef),
            Variable.withString(holdId(h.ownerRef, h.sourceRef)),
          ],
        )
        .getSingleOrNull();
    if (held == null ||
        list &&
            (wentAway?.call(h.sourceRef, held.read<int>('held_at')) ?? false)) {
      return h;
    }
    final all = LegacyEntryLists.heldOf(
      h.sourceRef,
      value,
      legacyDecode(held.read<String>('payload')),
    );
    if (identical(all, value)) return h;
    return LegacyHoldDraft(
      ownerRef: h.ownerRef,
      sourceRef: h.sourceRef,
      legacyStore: h.legacyStore,
      legacyName: h.legacyName,
      reason: h.reason,
      payload: legacyEncode(all),
    );
  }

  /// The records a deletion is known of. One of them that stands now was
  /// written again: its hold says so by its time, also with the same value,
  /// and an entry of a list by a note of its own.
  final Set<String> _deletedOnce = {};

  Future<void> _readDeleted() async {
    _deletedOnce.clear();
    for (final r
        in await db
            .customSelect(
              'SELECT DISTINCT record_id FROM write_journals '
              "WHERE op = 'delete' AND record_id <> ''",
            )
            .get()) {
      _deletedOnce.addAll(recordIdsOfJournal(r.read<String>('record_id')));
    }
    for (final d in await LegacyErasureDebts(db).open()) {
      _deletedOnce.add(d.id);
    }
  }

  Future<void> _touch(LegacyHoldDraft h, Object? value, int at) async {
    if (_deletedOnce.isEmpty) return;
    if (LegacyEntryLists.marked(h.sourceRef, value)) return;
    if (LegacyEntryLists.has(h.sourceRef)) {
      return LegacyErasureDebts(db).seen(
        LegacyEntryLists.ids(value).where(_deletedOnce.contains),
        LegacyEntryLists.ownerRefOf(h.sourceRef),
        at,
      );
    }
    final id = legacyRecordIdOf(h.sourceRef);
    if (!_deletedOnce.contains(id)) return;
    await db.customStatement(
      'UPDATE legacy_holds SET held_at = ? WHERE owner_ref = ? AND '
      'source_ref = ?',
      [at, h.ownerRef, h.sourceRef],
    );
  }

  /// Inserts the hold, or replaces the payload of the existing hold when the
  /// old value changed. An unclaimed value whose hold was claimed since
  /// (the claimed hold keeps the id of the unclaimed one, [holdId] of `''`)
  /// adds no second hold: that claimed hold takes the changed value. A hold
  /// another owner has of the same ref (the value had their stamp once)
  /// stays theirs and unchanged.
  Future<void> _put(LegacyHoldDraft h, int at) async {
    if (h.ownerRef.isEmpty) {
      final id = holdId('', h.sourceRef);
      final claimed = await db
          .customSelect(
            'SELECT owner_ref FROM legacy_holds WHERE id = ?',
            variables: [Variable.withString(id)],
          )
          .getSingleOrNull();
      if (claimed != null && claimed.read<String>('owner_ref').isNotEmpty) {
        await db.customStatement(
          'UPDATE legacy_holds SET payload = ?, reason = ?, held_at = ? '
          'WHERE id = ? AND payload IS NOT ?',
          [h.payload, h.reason, at, id, h.payload],
        );
        return;
      }
    }
    await db.customStatement(
      'INSERT INTO legacy_holds (id, owner_ref, source_ref, legacy_store, '
      'legacy_name, reason, payload, held_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?) '
      'ON CONFLICT (owner_ref, source_ref) DO UPDATE SET '
      'payload = excluded.payload, reason = excluded.reason, '
      'legacy_store = excluded.legacy_store, '
      'legacy_name = excluded.legacy_name, held_at = excluded.held_at '
      'WHERE legacy_holds.payload IS NOT excluded.payload',
      [
        holdId(h.ownerRef, h.sourceRef),
        h.ownerRef,
        h.sourceRef,
        h.legacyStore,
        h.legacyName,
        h.reason,
        h.payload,
        at,
      ],
    );
  }

  /// A note of work under way, no record of a person: its store takes it out
  /// when the work is done, and the copy of it has nothing to keep then.
  static bool _finishedWork(String sourceRef) =>
      sourceRef.startsWith('hive/finance_bridge_journal/');

  /// Step 3: per owner, count, digest, money and every value (to the
  /// microsecond) of the old store equal to its holds. A difference is
  /// written to the owner's row; no old value or hold is changed.
  Future<void> _reconcile(String runId, LegacyCopySource s) async {
    final old = <String, Map<String, (String, Object?)>>{};
    final refused = <String, int>{};
    final twiceRead = <String, int>{};
    final seen = <String>{};
    String? after;
    while (true) {
      final page = await _read(s, after);
      for (final v in page.values.where((v) => v.copied)) {
        // Two values under one ref would hide one of them.
        if (!seen.add(v.sourceRef)) {
          twiceRead[v.ownerRef] = (twiceRead[v.ownerRef] ?? 0) + 1;
        }
        try {
          final h = LegacyCopyPlan.holdOf(v);
          (old[v.ownerRef] ??= {})[v.sourceRef] = (
            h.payload,
            v.sealed ? null : v.value,
          );
        } on LegacyCodecRefused {
          refused[v.ownerRef] = (refused[v.ownerRef] ?? 0) + 1;
        }
      }
      if (page.done || page.lastKey == null) break;
      after = page.lastKey;
      // Leave the screen its frame between pages.
      await Future<void>.delayed(Duration.zero);
    }
    final prefix = '${s.store}/${s.name}/';
    // Taken out by the person's own deletion: the copy waits for its undo
    // time and is then let go ([LegacyDebtSort.left]), nothing was lost.
    final deleted = {
      for (final d in await LegacyErasureDebts(db).open())
        if (d.sort == LegacyDebtSort.left) (d.ownerRef, d.id),
    };
    final holds = await db
        .customSelect(
          'SELECT id, owner_ref, source_ref, payload FROM legacy_holds '
          'WHERE substr(source_ref, 1, ?) = ?',
          variables: [
            Variable.withInt(prefix.length),
            Variable.withString(prefix),
          ],
        )
        .get();
    final byOwner = <String, Map<String, String>>{};
    // ref -> the hold claimed from its unclaimed value (owner, payload).
    final claimedOf = <String, (String, String)>{};
    for (final r in holds) {
      final owner = r.read<String>('owner_ref');
      final ref = r.read<String>('source_ref');
      final payload = r.read<String>('payload');
      (byOwner[owner] ??= {})[ref] = payload;
      if (owner.isNotEmpty && r.read<String>('id') == holdId('', ref)) {
        claimedOf[ref] = (owner, payload);
      }
    }
    // ref -> the owner its old value has now.
    final ownerNow = <String, String>{
      for (final MapEntry(key: owner, value: refs) in old.entries)
        for (final ref in refs.keys) ref: owner,
    };
    final money = moneyOf['${s.store}/${s.name}'];
    for (final owner in {
      ...old.keys,
      ...byOwner.keys,
      ...refused.keys,
      ...twiceRead.keys,
    }) {
      final mine = old[owner] ?? const {};
      final matched = <(String, String)>[];
      final matchedValues = <(String, Object?)>[];
      final oldValues = <(String, Object?)>[];
      var missing = 0, changed = 0;
      final used = <String>{};
      for (final MapEntry(key: ref, value: (payload, value)) in mine.entries) {
        oldValues.add((ref, value));
        var held = byOwner[owner]?[ref];
        if (held != null) {
          used.add(ref);
        } else if (owner.isEmpty) {
          // Claimed since: the hold has its new owner now.
          held = claimedOf[ref]?.$2;
        }
        if (held == null) {
          missing++;
          continue;
        }
        final back = held == kLegacySealedPayload ? null : legacyDecode(held);
        // What is held on top or from before a mark is no difference.
        final all = back == null
            ? value
            : LegacyEntryLists.heldOf(ref, value, back);
        final same =
            legacyDeepEquals(back, all) &&
            held == (identical(all, value) ? payload : legacyEncode(all));
        if (!same) changed++;
        matched.add((ref, same ? payload : held));
        matchedValues.add((ref, same ? value : back));
      }
      // A hold this owner claimed from a value that is still unclaimed is
      // counted there. A hold whose old value has another owner now (a
      // guest move, a stamp set later) is named as moved: it stays, and
      // the handover waits for the person to see it.
      var extra = 0, moved = 0;
      for (final r in byOwner[owner]?.keys ?? const <String>[]) {
        if (used.contains(r)) continue;
        final now = ownerNow[r];
        if (now == '' && claimedOf[r]?.$1 == owner) continue;
        if (now != null && now != owner) {
          moved++;
        } else if (_finishedWork(r)) {
          await db.customStatement(
            'DELETE FROM legacy_holds WHERE owner_ref = ? AND source_ref = ?',
            [owner, r],
          );
        } else if (!deleted.contains((
          owner,
          '$prefix${legacyRecordIdOf(r)}',
        ))) {
          extra++;
        }
      }
      final digestOld = LegacyCopyPlan.digest([
        for (final e in mine.entries) (e.key, e.value.$1),
      ]);
      final digestHeld = LegacyCopyPlan.digest(matched);
      String? difference;
      if ((twiceRead[owner] ?? 0) > 0) {
        difference = '${twiceRead[owner]} old values share a ref with another';
      } else if (missing > 0) {
        difference = '$missing old values without a hold';
      } else if (changed > 0 || digestOld != digestHeld) {
        difference = '$changed holds differ from their old value';
      } else if ((refused[owner] ?? 0) > 0) {
        difference = '${refused[owner]} old values the codec refused';
      } else if (moved > 0) {
        difference = '$moved holds whose old value moved to another owner';
      } else if (extra > 0) {
        difference = '$extra holds without a current old value';
      }
      String? sums;
      if (money != null) {
        final a = LegacyCopyPlan.sums(oldValues, money);
        final b = LegacyCopyPlan.sums(matchedValues, money);
        sums = jsonEncode(a);
        if (difference == null && jsonEncode(a) != jsonEncode(b)) {
          difference = 'sums differ: ${jsonEncode(a)} / ${jsonEncode(b)}';
        }
      }
      await _ensureRow(runId, s.store, s.name, owner);
      await db.customStatement(
        'UPDATE legacy_copy_runs SET digest = ?, sums = ?, difference = ?, '
        'finished_at = ? WHERE id = ?',
        [
          digestOld,
          sums,
          difference,
          _nowMs(),
          _rowId(runId, s.store, s.name, owner),
        ],
      );
    }
  }
}

/// Reads the protected area (section 2). Holds are never summed, synced or
/// shown as normal records; the person reads them here.
class LegacyHoldReader {
  LegacyHoldReader(this.db, {this.brainLegacyClaimant});
  final AppDatabase db;

  /// The device's legacy claimant of unstamped brain cells for an asking
  /// owner, only from a kept or final decision (`legacyBrainFinalClaimant`):
  /// only that owner may claim such a cell. Without it no one may (they stay
  /// held, listed, unclaimed).
  final String? Function(String ownerRef)? brainLegacyClaimant;

  /// Holds of [ownerRef] (`'guest'` or `'acct:<id>'`); none for `''`.
  Future<List<LegacyHoldRow>> forOwner(String ownerRef) async {
    if (!isClaimedOwnerRef(ownerRef)) return const [];
    return (db.select(db.legacyHolds)
          ..where((t) => t.ownerRef.equals(ownerRef))
          ..orderBy([(t) => OrderingTerm.asc(t.sourceRef)]))
        .get();
  }

  /// Unclaimed holds of the device: listed, never summed or synced.
  Future<List<LegacyHoldRow>> unclaimed() =>
      (db.select(db.legacyHolds)
            ..where((t) => t.ownerRef.equals(''))
            ..orderBy([(t) => OrderingTerm.asc(t.sourceRef)]))
          .get();

  /// True when the value stays in its secure store (key name only).
  static bool isSealed(LegacyHoldRow row) =>
      row.payload == kLegacySealedPayload;

  /// The old value of [row] as it was; throws for a sealed hold.
  static Object? valueOf(LegacyHoldRow row) {
    if (isSealed(row)) {
      throw StateError('sealed hold: the value stays in its secure store');
    }
    return legacyDecode(row.payload);
  }

  /// The person claims an unclaimed hold for [ownerRef]: sets the owner
  /// once. Refused (false) when the owner is not a claimed one, the hold is
  /// not unclaimed any more, its kept key names another scope, or an owner
  /// already holds the same old value (it had their stamp: it is theirs,
  /// and the same owner cannot hold one ref twice).
  Future<bool> claim(String holdId, String ownerRef) async {
    if (!isClaimedOwnerRef(ownerRef)) return false;
    return db.transaction(() async {
      final row = await (db.select(
        db.legacyHolds,
      )..where((t) => t.id.equals(holdId))).getSingleOrNull();
      if (row == null || row.ownerRef.isNotEmpty) return false;
      final value = isSealed(row) ? null : legacyDecode(row.payload);
      final brain = row.sourceRef.startsWith('brain/');
      final named = brain
          ? legacyBrainNamedOwner(row.sourceRef, value)
          : legacyNamedOwner(row.sourceRef, value);
      if (named == kLegacyBrainLegacyClaim) {
        if (brainLegacyClaimant?.call(ownerRef) != ownerRef) return false;
        final scoped = legacyBrainScopedOwner(
          row.sourceRef.substring('brain/cells/'.length),
        );
        if (scoped != null && scoped != ownerRef) return false;
      } else if (named.isNotEmpty && named != ownerRef) {
        return false;
      }
      if (row.sourceRef.startsWith('brain/edges/') &&
          !await _endsHeldBy(value, ownerRef)) {
        return false;
      }
      final owned = await db
          .customSelect(
            "SELECT 1 FROM legacy_holds WHERE source_ref = ? AND owner_ref <> ''",
            variables: [Variable.withString(row.sourceRef)],
          )
          .get();
      if (owned.isNotEmpty) return false;
      final n = await db.customUpdate(
        "UPDATE legacy_holds SET owner_ref = ? WHERE id = ? AND owner_ref = ''",
        variables: [Variable.withString(ownerRef), Variable.withString(holdId)],
        updates: {db.legacyHolds},
        updateKind: UpdateKind.update,
      );
      return n == 1;
    });
  }

  /// A relation is claimed only after its ends: each end is a cell held
  /// under [ownerRef] only, or an id scoped for [ownerRef] that has no hold.
  /// Two ends of different owners, an end still unclaimed, or an end with
  /// no hold (a plain id, a row the copy refused or has not reached) refuse
  /// the claim: no relation reaches a person whose cells it does not join.
  Future<bool> _endsHeldBy(Object? edge, String ownerRef) async {
    if (edge is! Map) return false;
    for (final end in [edge['from_cell_id'], edge['to_cell_id']]) {
      final owners = [
        for (final r
            in await db
                .customSelect(
                  'SELECT owner_ref FROM legacy_holds WHERE source_ref = ?',
                  variables: [Variable.withString('brain/cells/$end')],
                )
                .get())
          r.read<String>('owner_ref'),
      ];
      final ok = owners.isEmpty
          ? legacyBrainScopedOwner('$end') == ownerRef
          : owners.every((o) => o == ownerRef);
      if (!ok) return false;
    }
    return true;
  }
}

/// A source failed while it was read (see [LegacyCopier.run]).
final class _SourceReadFailed implements Exception {
  const _SourceReadFailed(this.type);
  final String type;
}

/// The id of the record a source ref names, without its owner; null when it
/// names none.
String? legacyRecordIdOf(String sourceRef) {
  final key = sourceRef.split('/').skip(2).join('/');
  return switch (sourceRef.split('/').first) {
    'drift' when key.startsWith('[') => switch (legacyDecode(key)) {
      [final String one] => one,
      _ => null,
    },
    'hive' => key.substring(key.contains('::') ? key.indexOf('::') + 2 : 2),
    'brain' => switch (legacyBrainScopedOwner(key)) {
      null => key,
      final owner => key.substring(
        '$kLegacyBrainScopeMarker${owner.length}:$owner:'.length,
      ),
    },
    _ => null,
  };
}
