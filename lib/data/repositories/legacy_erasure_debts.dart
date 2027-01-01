// Erasures the protected copy of the old store still owes (L2-045): noted
// before a record goes for good, or when the undo time of its deletion ends;
// taken out once the copy no longer has the record. What a cut leaves here is
// finished at the next start, whoever is signed in.
import 'package:drift/drift.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_hold_erasure.dart'
    show LegacyLiveReader;
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';

/// One erased record of one owner (`'guest'` or `'acct:<scope>'`).
typedef LegacyErasureDebt = ({String id, String ownerRef});

/// Rows of `legacy_copy_runs` under a run id of their own, as the handover
/// marks: an id and its owner, no value of a person.
class LegacyErasureDebts {
  const LegacyErasureDebts(this.db);
  final AppDatabase db;

  static const _run = 'erasure';

  static String _rowId(String id, String ownerRef) => '$_run|$ownerRef|$id';

  /// Whether there is or was a copy to clean. Without one nothing is noted.
  Future<bool> get wanted async =>
      (await db
              .customSelect(
                'SELECT 1 FROM legacy_holds UNION ALL '
                "SELECT 1 FROM legacy_copy_runs WHERE store = '*' LIMIT 1",
              )
              .get())
          .isNotEmpty;

  Future<void> note(Iterable<LegacyErasureDebt> debts) async {
    final rows = [
      for (final d in debts)
        if (d.id.isNotEmpty && isClaimedOwnerRef(d.ownerRef)) d,
    ];
    if (rows.isEmpty || !await wanted) return;
    await db.transaction(() async {
      for (final d in rows) {
        await db.customStatement(
          'INSERT OR IGNORE INTO legacy_copy_runs (id, run_id, store, name, '
          'owner_ref, codec_version, copied_count, refused_count) '
          'VALUES (?, ?, ?, ?, ?, ?, 0, 0)',
          [
            _rowId(d.id, d.ownerRef),
            _run,
            _run,
            d.id,
            d.ownerRef,
            kLegacyCodecVersion,
          ],
        );
      }
    });
  }

  Future<List<LegacyErasureDebt>> open() async => [
    for (final r
        in await db
            .customSelect(
              'SELECT name, owner_ref FROM legacy_copy_runs '
              'WHERE run_id = ? ORDER BY id',
              variables: [Variable.withString(_run)],
            )
            .get())
      (id: r.read<String>('name'), ownerRef: r.read<String>('owner_ref')),
  ];

  Future<void> settled(String id, String ownerRef) => db.customStatement(
    'DELETE FROM legacy_copy_runs WHERE id = ?',
    [_rowId(id, ownerRef)],
  );
}

/// The rows the old tables only mark as deleted that nothing brings back any
/// more ([DriftTableCopySource.withoutOver]) and the copy still has.
Future<List<LegacyErasureDebt>> legacyMarkedOver(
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
                'SELECT t.id AS id, h.owner_ref AS owner_ref, '
                'h.source_ref AS ref FROM "${t.actualTableName}" t '
                'JOIN legacy_holds h ON h.source_ref = '
                "'drift/${t.actualTableName}/[\"' || t.id || '\"]' "
                "WHERE t.deleted_at IS NOT NULL AND h.owner_ref <> ''",
              )
              .get())
        if (await live(r.read<String>('ref')) case (value: null))
          (id: r.read<String>('id'), ownerRef: r.read<String>('owner_ref')),
];
