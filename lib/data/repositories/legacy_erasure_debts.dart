// What the protected copy of the old store may still have to let go (L2-045):
// notes about one record each, settled at a start of the app, whoever is
// signed in. A note is never a proof by itself: it is checked against the
// journal and the copy when it is settled, and in doubt the copy stays.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_hold_erasure.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

enum LegacyDebtSort {
  /// An erasure for good has begun and has not reached the copy yet.
  cut,

  /// The undo data of a deletion ended.
  over,

  /// One entry was taken out of a list whose journal row names the list only.
  taken,

  /// A record was taken out of a store that deletes past the gate. `id`:
  /// `<store>/<box or table>/<record id>`, `at`: when (epoch ms).
  left,

  /// No debt: a copy met this entry of a list, of which a deletion is known,
  /// in the old store. `at`: when (epoch ms).
  seen,
}

/// One record of one owner (`'guest'` or `'acct:<scope>'`). `at`: for
/// [LegacyDebtSort.cut] the journal's last row and the time it was noted, for
/// [LegacyDebtSort.taken] the journal id of the write, for
/// [LegacyDebtSort.left] the time.
typedef LegacyErasureDebt = ({
  LegacyDebtSort sort,
  String id,
  String ownerRef,
  String at,
});

/// Rows of `legacy_copy_runs` under a run id of their own, as the handover
/// marks: an id and its owner, no value of a person.
class LegacyErasureDebts {
  const LegacyErasureDebts(this.db);
  final AppDatabase db;

  static const _run = 'erasure';

  static String _rowId(LegacyDebtSort sort, String id, String ownerRef) =>
      '$_run|${sort.name}|$ownerRef|$id';

  /// A copy run met the entries [ids] of a list of [ownerRef] ('' when its key
  /// names nobody) at [ms]: a deletion before that is not the last thing known.
  Future<void> seen(Iterable<String> ids, String ownerRef, int ms) =>
      _write(LegacyDebtSort.seen, {...ids}..remove(''), ownerRef, '$ms');

  Future<int> _seenAt(String id, String ownerRef) async {
    final r = await db
        .customSelect(
          'SELECT MAX(CAST(last_key AS INTEGER)) AS ms FROM legacy_copy_runs '
          'WHERE id IN (?, ?)',
          variables: [
            Variable.withString(_rowId(LegacyDebtSort.seen, id, ownerRef)),
            Variable.withString(_rowId(LegacyDebtSort.seen, id, '')),
          ],
        )
        .getSingle();
    return r.read<int?>('ms') ?? 0;
  }

  /// Whether there is or was a copy to clean. Without one nothing is noted.
  Future<bool> get wanted async =>
      (await db
              .customSelect(
                'SELECT 1 FROM legacy_holds UNION ALL '
                "SELECT 1 FROM legacy_copy_runs WHERE store = '*' LIMIT 1",
              )
              .get())
          .isNotEmpty;

  /// Writes down [ids] of [ownerRef]; a later note replaces the earlier one.
  Future<void> note(
    LegacyDebtSort sort,
    Iterable<String> ids,
    String ownerRef, {
    String? at,
  }) async {
    final rows = {...ids}..remove('');
    if (rows.isEmpty || !isClaimedOwnerRef(ownerRef) || !await wanted) return;
    await db.transaction(() async {
      final when =
          at ??
          switch (sort) {
            LegacyDebtSort.cut => await _now(),
            LegacyDebtSort.left =>
              '${DateTime.now().toUtc().millisecondsSinceEpoch}',
            _ => '',
          };
      await _write(sort, rows, ownerRef, when);
    });
  }

  /// The open [LegacyDebtSort.cut] notes of [ids] now also cover the journal
  /// row just written at [ts]: it is part of the erasure itself. In the
  /// transaction of that row.
  Future<void> cutFollows(Set<String> ids, String ownerRef, int ts) async {
    final [row, ms] = (await _now()).split('|');
    final at = '$row|${int.parse(ms) < ts ? ts : ms}';
    for (final id in ids) {
      await db.customStatement(
        'UPDATE legacy_copy_runs SET last_key = ? WHERE id = ?',
        [at, _rowId(LegacyDebtSort.cut, id, ownerRef)],
      );
    }
  }

  /// When every held value was last asked for its value of now (epoch ms).
  Future<int?> followedAt() async =>
      (await db
              .customSelect(
                'SELECT finished_at FROM legacy_copy_runs WHERE id = ?',
                variables: [Variable.withString(_followed)],
              )
              .getSingleOrNull())
          ?.read<int?>('finished_at');

  Future<void> followed(int ms) => db.customStatement(
    'INSERT OR REPLACE INTO legacy_copy_runs (id, run_id, store, name, '
    'owner_ref, codec_version, finished_at, copied_count, refused_count) '
    "VALUES (?, ?, 'follow', '', '', ?, ?, 0, 0)",
    [_followed, _followed, kLegacyCodecVersion, ms],
  );

  static const _followed = 'follow';

  /// The records (by id) whose journal still has undo data.
  Future<Set<String>> undoable() async => {
    for (final r
        in await db
            .customSelect(
              'SELECT DISTINCT record_id FROM write_journals '
              "WHERE length(inverse_enc) > 0 AND record_id <> ''",
            )
            .get())
      ...recordIdsOfJournal(r.read<String>('record_id')),
  };

  Future<void> _write(
    LegacyDebtSort sort,
    Set<String> ids,
    String ownerRef,
    String at,
  ) async {
    for (final id in ids) {
      await db.customStatement(
        'INSERT OR REPLACE INTO legacy_copy_runs (id, run_id, store, name, '
        'owner_ref, codec_version, last_key, copied_count, refused_count) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, 0, 0)',
        [
          _rowId(sort, id, ownerRef),
          _run,
          sort.name,
          id,
          ownerRef,
          kLegacyCodecVersion,
          at,
        ],
      );
    }
  }

  Future<String> _now() async {
    final last = await db
        .customSelect('SELECT MAX(rowid) AS n FROM write_journals')
        .getSingle();
    return '${last.read<int?>('n') ?? 0}|'
        '${DateTime.now().toUtc().millisecondsSinceEpoch}';
  }

  static const _wipe = 'wipe';

  /// An erase of everything [ownerRef] has begins. [missing]: the refs of the
  /// copies without an owner whose record was gone before. Owner `'*'`: the
  /// note is no record of a person and outlives the erase.
  Future<void> wipeBegins(String ownerRef, Set<String> missing) =>
      _wipeIs(ownerRef, {'missing': missing.toList()});

  /// That erase took everything that names nobody, too.
  Future<void> wipeWhole(String ownerRef) => _wipeIs(ownerRef, {'whole': true});

  /// It is settled but for [refs], whose stores could not be read.
  Future<void> wipeLeft(String ownerRef, Set<String> refs) => refs.isEmpty
      ? db.customStatement('DELETE FROM legacy_copy_runs WHERE id = ?', [
          '$_wipe|$ownerRef',
        ])
      : _wipeIs(ownerRef, {'only': refs.toList()});

  Future<void> _wipeIs(String ownerRef, Map<String, Object> state) =>
      db.customStatement(
        'INSERT OR REPLACE INTO legacy_copy_runs (id, run_id, store, name, '
        'owner_ref, codec_version, last_key, copied_count, refused_count) '
        "VALUES (?, '$_wipe', '$_wipe', ?, '*', ?, ?, 0, 0)",
        ['$_wipe|$ownerRef', ownerRef, kLegacyCodecVersion, jsonEncode(state)],
      );

  /// The erases whose copies are not settled yet.
  Future<
    List<
      ({String ownerRef, Set<String> missing, bool whole, Set<String>? only})
    >
  >
  wipes() async => [
    for (final r
        in await db
            .customSelect(
              'SELECT name, last_key FROM legacy_copy_runs '
              "WHERE run_id = '$_wipe'",
            )
            .get())
      if (jsonDecode(r.read<String>('last_key')) case final Map state)
        (
          ownerRef: r.read<String>('name'),
          missing: {...?(state['missing'] as List?)?.cast<String>()},
          whole: state['whole'] == true,
          only: (state['only'] as List?)?.cast<String>().toSet(),
        ),
  ];

  /// What is still to be settled.
  Future<List<LegacyErasureDebt>> open() async => [
    for (final r
        in await db
            .customSelect(
              'SELECT store, name, owner_ref, last_key FROM legacy_copy_runs '
              'WHERE run_id = ? ORDER BY id',
              variables: [Variable.withString(_run)],
            )
            .get())
      if (LegacyDebtSort.values.asNameMap()[r.read<String>('store')]
          case final sort? when sort != LegacyDebtSort.seen)
        (
          sort: sort,
          id: r.read<String>('name'),
          ownerRef: r.read<String>('owner_ref'),
          at: r.read<String?>('last_key') ?? '',
        ),
  ];

  Future<void> settled(LegacyDebtSort sort, String id, String ownerRef) =>
      db.customStatement('DELETE FROM legacy_copy_runs WHERE id = ?', [
        _rowId(sort, id, ownerRef),
      ]);

  /// What allows the copy to let go of the record of [d]. No proof: nothing
  /// does (any more), or with `wait` not yet, its undo time is not over
  /// ([cutoff]: epoch ms).
  Future<({LegacyProof? proof, bool wait})> proofOf(
    LegacyErasureDebt d,
    int cutoff,
  ) async {
    const none = (proof: null, wait: false);
    final seen = await _seenAt(d.id, d.ownerRef);
    switch (d.sort) {
      case LegacyDebtSort.cut:
        final [row, ms] = [for (final n in d.at.split('|')) int.parse(n)];
        // Written, deleted or met since: the erasure did not happen then.
        if (seen > ms) return none;
        for (final r in await _rowsOf(d.id, d.ownerRef)) {
          if (r.row > row || r.ts > ms) return none;
        }
        return (proof: LegacyProof.forGood(ms), wait: false);
      case LegacyDebtSort.seen:
        return (proof: null, wait: true);
      case LegacyDebtSort.left:
        final ts = int.parse(d.at);
        return ts >= cutoff
            ? (proof: null, wait: true)
            : (proof: LegacyProof.ended(ts, const {}), wait: false);
      case LegacyDebtSort.over:
        final rows = await _rowsOf(d.id, d.ownerRef);
        if (rows.isEmpty || rows.any((r) => r.undoable || !r.applied)) {
          return none;
        }
        final kinds = {for (final r in rows) r.kind};
        var last = 0;
        for (final kind in kinds) {
          final of = [
            for (final r in rows)
              if (r.kind == kind) r,
          ];
          // The last by the order of writing, and by the clock.
          final end = of.last;
          if (!end.deletes ||
              end.ownerRef != d.ownerRef ||
              of.any((r) => r.ts > end.ts)) {
            return none;
          }
          if (end.ts >= cutoff || seen > end.ts) return none;
          last = last == 0 || end.ts < last ? end.ts : last;
        }
        return (proof: LegacyProof.ended(last, kinds), wait: false);
      case LegacyDebtSort.taken:
        final r = await db
            .customSelect(
              'SELECT ts, kind, length(inverse_enc) > 0 AS undoable, EXISTS '
              '(SELECT 1 FROM write_journals u WHERE u.undo_of = j.journal_id '
              "AND u.status = 'applied') AS undone FROM write_journals j "
              "WHERE journal_id = ? AND status = 'applied'",
              variables: [Variable.withString(d.at)],
            )
            .getSingleOrNull();
        if (r == null || r.read<bool>('undone')) return none;
        final ts = r.read<int>('ts');
        if (seen > ts) return none;
        if (r.read<bool>('undoable') || ts >= cutoff) {
          return (proof: null, wait: true);
        }
        return (
          proof: LegacyProof.ended(ts, {r.read<String>('kind')}),
          wait: false,
        );
    }
  }

  /// The journal rows that name [id], of [ownerRef] or without an owner, in
  /// the order they were written. A write that failed or was taken back by
  /// the gate itself changed nothing.
  Future<List<_Fact>> _rowsOf(String id, String ownerRef) async => [
    for (final r
        in await db
            .customSelect(
              'SELECT rowid AS n, ts, kind, op, status, owner_ref, '
              'length(inverse_enc) > 0 AS undoable FROM write_journals '
              "WHERE owner_ref IN (?, '') AND "
              "status NOT IN ('failed', 'rolledBack') AND "
              '(record_id = ? OR instr(? || record_id || ?, ?) > 0) '
              'ORDER BY rowid',
              variables: [
                Variable.withString(ownerRef),
                Variable.withString(id),
                Variable.withString(kJournalIdSeparator),
                Variable.withString(kJournalIdSeparator),
                Variable.withString(
                  '$kJournalIdSeparator$id$kJournalIdSeparator',
                ),
              ],
            )
            .get())
      (
        row: r.read<int>('n'),
        ts: r.read<int>('ts'),
        kind: r.read<String>('kind'),
        deletes: r.read<String>('op') == 'delete',
        applied: r.read<String>('status') == 'applied',
        ownerRef: r.read<String>('owner_ref'),
        undoable: r.read<bool>('undoable'),
      ),
  ];
}

typedef _Fact = ({
  int row,
  int ts,
  String kind,
  bool deletes,
  bool applied,
  String ownerRef,
  bool undoable,
});

/// The copies of rows the old tables only mark as deleted and that nothing
/// brings back any more (`DriftTableCopySource.withoutOver`).
Future<List<({String sourceRef, String ownerRef})>> legacyMarkedOver(
  AppDatabase db,
  LegacyLiveReader live,
) async => [
  for (final t in db.allTables)
    if (t.$columns.map((c) => c.name).toSet().containsAll(const {
      'id',
      'deleted_at',
    }))
      for (final r
          in await db
              .customSelect(
                'SELECT h.owner_ref AS owner_ref, h.source_ref AS ref '
                'FROM "${t.actualTableName}" t '
                'JOIN legacy_holds h ON h.source_ref = '
                "'drift/${t.actualTableName}/[\"' || t.id || '\"]' "
                "WHERE t.deleted_at IS NOT NULL AND h.owner_ref <> ''",
              )
              .get())
        if (await live(r.read<String>('ref')) case (value: null))
          (
            sourceRef: r.read<String>('ref'),
            ownerRef: r.read<String>('owner_ref'),
          ),
];
