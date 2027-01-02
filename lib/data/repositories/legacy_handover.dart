// L2-047: double read and handover mark (roadmap 5.1, stages 4 and 5).
// The old Drift rows of every entry mapped to kinds version 2 are filled
// into `records` for ONE owner and compared value by value, on the device
// only. The mark that hands an owner over is written only when a fresh full
// copy run and the double read are equal; it is a log that only grows, and
// a way back is refused once the owner wrote anything new. Switched off by
// default: then nothing is read and nothing is written.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/earlier_guest.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/legacy_entry_lists.dart';
import 'package:lifeos/data/repositories/money_entry_handover.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:uuid/uuid.dart';

/// Result of the double read of one mapped table for one owner. Refs and
/// column names only, never a value of the person.
final class LegacyTableCheck {
  LegacyTableCheck(this.table);
  final String table;
  int equal = 0;

  /// Source ref → why the row stays a hold (no record; named, not lost).
  final Map<String, String> held = {};

  /// Source ref → what differs. Any entry blocks the handover.
  final Map<String, String> differences = {};

  /// Rows of the table without a claimed owner (`''`). The old app shows
  /// them to a guest that owns bare rows; while one exists no owner is
  /// handed over (they wait for a claim, never guessed).
  int unclaimed = 0;
}

/// Every Drift entry the map sends to a kind, in map order.
List<LegacyKindEntry> get legacyMappedDriftEntries => [
  for (final e in kLegacyKindMap)
    if (e.outcome == LegacyOutcome.mapped && e.store == LegacyStore.drift) e,
];

/// The double read of an owner: old rows against their records.
class LegacyDoubleRead {
  /// [family]: only the tables of that family (L2-229). Its screens will read
  /// the records, so every row has to become one: a row whose id is no uuid
  /// gets a new uuid as record id (the old id stays in the source ref).
  /// Without it every mapped table is read and such a row stays a hold.
  ///
  /// [moneyDays]: the day's list beside the money entries; the handover of
  /// that family reads it.
  LegacyDoubleRead(
    this.db, {
    int Function()? nowMs,
    this.family,
    this.moneyDays,
  }) : nowMs = nowMs ?? (() => DateTime.now().toUtc().millisecondsSinceEpoch);

  final AppDatabase db;
  final SingleStoreFamily? family;
  final MoneyDayList? moneyDays;

  /// What the record of the row [rowId] holds beside the columns: from the
  /// day's list of the money entries. Without that list (a read that is not
  /// their handover) what [had], the record that stands for it, holds.
  Map<String, Object?> _beside(String table, Object? rowId, QueryRow? had) {
    if (table != 'finance_transactions') return const {};
    final days = moneyDays;
    if (days != null) return days.besideOf('$rowId');
    if (had == null) return const {};
    try {
      final payload = jsonDecode(had.read<String>('payload'));
      return {
        if (payload is Map)
          for (final f in const [
            MoneyEntryRows.onlyInField,
            MoneyEntryRows.targetAssetField,
          ])
            f: ?payload[f],
      };
    } on FormatException {
      return const {};
    }
  }

  /// The old rows of [owner] the records of [table] stand for.
  Future<List<LegacyCopyValue>> _rowsOf(
    String table,
    LegacyKindEntry e,
    String owner,
  ) async => [
    ...await _oldRows(table, e, owner),
    if (table == 'finance_transactions') ...?moneyDays?.alone,
  ];

  List<LegacyKindEntry> get _entries => [
    for (final e in legacyMappedDriftEntries)
      if (family == null || family!.tables.contains(legacyColumnOf(e.name))) e,
  ];

  /// The record of [row]; [had] = the record that stands for it already.
  LegacyConversion _convert(
    LegacyKindEntry e,
    String owner,
    Map<String, Object?> row,
    QueryRow? had,
  ) => legacyRecordOf(
    e,
    owner,
    row,
    nowMs: nowMs(),
    idOf: family == null
        ? null
        : () => had?.read<String>('id') ?? const Uuid().v4(),
  );
  final int Function() nowMs;

  /// Gives each row of [owner] in the [family] whose id is empty an id of its
  /// own, in the old tables, and its children with it. 1.6.1 saved a goal that
  /// way: on every phone its last one, so the empty id says nothing about
  /// which goal it is, and as a source ref it would make one thing of the
  /// goals of two phones. The id is random and stands in the row: a second
  /// try, a changed row and a way back keep it, two phones never share it.
  Future<void> nameUnnamed(String owner) => db.transaction(() async {
    for (final e in family == null ? const <LegacyKindEntry>[] : _entries) {
      final name = legacyColumnOf(e.name);
      final table = db.allTables.firstWhere((t) => t.actualTableName == name);
      if (!table.columnsByName.containsKey('id')) continue;
      final any = await db
          .customSelect('SELECT 1 FROM "$name" WHERE "id" = \'\'')
          .get();
      if (any.isEmpty) continue;
      final unnamed = (await _oldRows(name, e, owner)).where(
        (v) =>
            v.ownerRef == owner &&
            v.sourceRef == legacyDriftSourceRef(name, ''),
      );
      if (unnamed.isEmpty) continue;
      final id = const Uuid().v4();
      // A child may name the new id a moment before its parent has it.
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final MapEntry(key: child, value: of)
          in OwnedRows.children.entries) {
        if (of.parent != name) continue;
        await db.customUpdate(
          'UPDATE "$child" SET "${of.key}" = ? WHERE "${of.key}" = \'\'',
          variables: [Variable.withString(id)],
          updates: {db.allTables.firstWhere((t) => t.actualTableName == child)},
          updateKind: UpdateKind.update,
        );
      }
      await db.customUpdate(
        'UPDATE "$name" SET "id" = ? WHERE "id" = \'\'',
        variables: [Variable.withString(id)],
        updates: {table},
        updateKind: UpdateKind.update,
      );
      // Its protected copy goes with it; the next copy run writes its text.
      final ref = legacyDriftSourceRef(name, id);
      await db.customStatement(
        'UPDATE legacy_holds SET id = ?, source_ref = ? '
        'WHERE owner_ref = ? AND source_ref = ?',
        [
          LegacyCopier.holdId(owner, ref),
          ref,
          owner,
          legacyDriftSourceRef(name, ''),
        ],
      );
    }
  });

  /// Old rows of [owner] in [table], read the way the copy reads them (the
  /// row's own owner column, or its parent's).
  Future<List<LegacyCopyValue>> _oldRows(
    String table,
    LegacyKindEntry e,
    String owner,
  ) async {
    final src = DriftTableCopySource(db, table, e);
    final out = <LegacyCopyValue>[];
    String? after;
    while (true) {
      final page = await src.read(after: after, limit: 500);
      out.addAll(page.values);
      if (page.done || page.lastKey == null) return out;
      after = page.lastKey;
    }
  }

  /// A row only marked as deleted that nothing brings back: the copy let it go.
  Future<bool> _over(
    String table,
    LegacyKindEntry e,
    Map<String, Object?> row,
  ) async =>
      row['deleted_at'] != null &&
      await DriftTableCopySource(
            db,
            table,
            e,
            withoutOver: true,
          ).rowOf(['${row['id']}']) ==
          null;

  Future<Map<String, QueryRow>> _records(String table, String owner) async => {
    for (final prefix in [
      'drift/$table/',
      if (moneyDays != null) ?kLegacyBoxOfTable[table],
    ])
      for (final r
          in await db
              .customSelect(
                'SELECT * FROM records WHERE owner_ref = ? '
                'AND substr(source_ref, 1, ?) = ?',
                variables: [
                  Variable.withString(owner),
                  Variable.withInt(prefix.length),
                  Variable.withString(prefix),
                ],
              )
              .get())
        r.read<String>('source_ref'): r,
  };

  /// Writes the record of every convertible old row of [owner]. A record of
  /// the same (owner, source) is replaced only while it is an untouched copy
  /// (revision 1, same id); an id another record already uses is never
  /// taken over. What is not written shows as a difference in [check].
  Future<void> fill(String owner) async {
    for (final e in _entries) {
      final table = legacyColumnOf(e.name);
      final form = recordFormOfTable(table)!;
      final existing = await _records(table, owner);
      for (final v in await _rowsOf(table, e, owner)) {
        if (v.ownerRef != owner) continue;
        final row = v.value;
        if (row is! Map<String, Object?>) continue;
        final had = existing[v.sourceRef];
        final r = _convert(e, owner, row, had).record;
        if (r == null) continue;
        if (had != null) {
          if (had.read<String>('id') != r.id ||
              had.read<int>('revision') != 1) {
            continue;
          }
        } else {
          final taken = await db
              .customSelect(
                'SELECT 1 FROM records WHERE owner_ref = ? AND id = ?',
                variables: [
                  Variable.withString(owner),
                  Variable.withString(r.id),
                ],
              )
              .get();
          if (taken.isNotEmpty) continue;
        }
        await db.customStatement(
          'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
          'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
          'revision, deleted, payload, form, natural_key, updated_at, '
          'deleted_at) VALUES (?,?,?,?,?,?,?,?,?,?,1,?,?,?,?,?,?) '
          'ON CONFLICT(owner_ref, source_ref) DO UPDATE SET '
          'kind = excluded.kind, kind_version = excluded.kind_version, '
          'occurred_at = excluded.occurred_at, '
          'recorded_at = excluded.recorded_at, local_day = excluded.local_day, '
          'utc_offset_minutes = excluded.utc_offset_minutes, '
          'source = excluded.source, deleted = excluded.deleted, '
          'payload = excluded.payload, form = excluded.form, '
          'natural_key = excluded.natural_key, '
          'updated_at = excluded.updated_at, deleted_at = excluded.deleted_at',
          [
            r.id,
            owner,
            v.sourceRef,
            r.kind,
            r.kindVersion,
            r.occurredAt,
            r.recordedAt,
            r.localDay,
            r.utcOffsetMinutes,
            r.source.name,
            r.deletedAt == null ? 0 : 1,
            jsonEncode({...r.payload, ..._beside(table, row['id'], had)}),
            form.form,
            naturalKeyOf(form, localDay: r.localDay, payload: r.payload),
            r.payload['updatedAt'],
            r.deletedAt,
          ],
        );
      }
    }
  }

  /// Compares every old row of [owner] with its record; one check per
  /// mapped table.
  Future<List<LegacyTableCheck>> check(String owner) async {
    final out = <LegacyTableCheck>[];
    for (final e in _entries) {
      final table = legacyColumnOf(e.name);
      final t = LegacyTableCheck(table);
      final records = await _records(table, owner);
      for (final v in await _rowsOf(table, e, owner)) {
        if (v.ownerRef.isEmpty) t.unclaimed++;
        if (v.ownerRef != owner) continue;
        final rec = records.remove(v.sourceRef);
        // A Drift source gives every row as a map of its columns.
        final row = v.value! as Map<String, Object?>;
        final c = _convert(e, owner, row, rec);
        if (c.record == null) {
          if (rec != null) {
            t.differences[v.sourceRef] = 'record for a row that stays held';
          } else {
            // A held row must be in the protected area as it is now (a row
            // added or changed after the copy run is not).
            final hold = await db
                .customSelect(
                  'SELECT payload FROM legacy_holds WHERE owner_ref = ? '
                  'AND source_ref = ?',
                  variables: [
                    Variable.withString(owner),
                    Variable.withString(v.sourceRef),
                  ],
                )
                .getSingleOrNull();
            if (hold == null && await _over(table, e, row)) {
              t.held[v.sourceRef] = c.held!;
            } else if (hold == null) {
              t.differences[v.sourceRef] = 'held row not in the protected area';
            } else if (hold.read<String>('payload') !=
                legacyEncode(
                  LegacyEntryLists.heldOf(
                    v.sourceRef,
                    row,
                    legacyDecode(hold.read<String>('payload')),
                  ),
                )) {
              t.differences[v.sourceRef] = 'held row changed since the copy';
            } else {
              t.held[v.sourceRef] = c.held!;
            }
          }
          continue;
        }
        if (rec == null) {
          t.differences[v.sourceRef] = 'no record';
          continue;
        }
        final what = _compare(
          e,
          row,
          c.record!,
          rec,
          rowId: family == null ? null : row['id'] as String?,
          beside: _beside(table, row['id'], rec),
        );
        if (what == null) {
          t.equal++;
        } else {
          t.differences[v.sourceRef] = what;
        }
      }
      for (final ref in records.keys) {
        t.differences[ref] = 'record without an old row';
      }
      out.add(t);
    }
    return out;
  }

  /// Null when the record stands for exactly the old row.
  String? _compare(
    LegacyKindEntry e,
    Map<String, Object?> old,
    RegistryEnvelope want,
    QueryRow rec, {
    String? rowId,
    Map<String, Object?> beside = const {},
  }) {
    if (rec.read<String>('id') != want.id) return 'id differs';
    if (rec.read<String>('kind') != want.kind ||
        rec.read<int>('kind_version') != want.kindVersion) {
      return 'kind differs';
    }
    final Object? payload;
    try {
      payload = jsonDecode(rec.read<String>('payload'));
    } on FormatException {
      return 'payload not readable';
    }
    if (payload is! Map<String, Object?>) return 'payload not readable';
    final got = RegistryEnvelope(
      id: rec.read<String>('id'),
      ownerRef: rec.read<String>('owner_ref'),
      kind: want.kind,
      kindVersion: want.kindVersion,
      occurredAt: rec.read<int>('occurred_at'),
      recordedAt: rec.read<int>('recorded_at'),
      localDay: rec.read<String>('local_day'),
      utcOffsetMinutes: rec.read<int>('utc_offset_minutes'),
      source: want.source,
      revision: rec.read<int>('revision'),
      payload: payload,
    );
    final cols = legacyRowDifferences(
      e,
      old,
      got,
      deleted: rec.read<bool>('deleted'),
      rowId: rowId,
    );
    if (cols.isNotEmpty) return 'columns differ: ${cols.join(', ')}';
    // Every field of the record must be the one the row gives, exactly
    // (also the derived envelope fields and the fields set from the source).
    if (got.occurredAt != want.occurredAt ||
        got.recordedAt != want.recordedAt ||
        got.localDay != want.localDay ||
        got.utcOffsetMinutes != want.utcOffsetMinutes ||
        rec.read<String>('source') != want.source.name ||
        rec.read<bool>('deleted') != (want.deletedAt != null) ||
        got.revision != 1) {
      return 'envelope differs';
    }
    if (rec.read<String?>('form') !=
        recordFormOfTable(legacyColumnOf(e.name))!.form) {
      return 'form differs';
    }
    if (!legacyDeepEquals(payload, {...want.payload, ...beside})) {
      return 'payload differs';
    }
    return null;
  }
}

/// Outcome of a handover step.
enum LegacyHandoverStep { switched, rolledBack, refused }

final class LegacyHandoverOutcome {
  const LegacyHandoverOutcome(this.step, this.reason, [this.checks = const []]);
  final LegacyHandoverStep step;

  /// One line, refs and names only.
  final String reason;
  final List<LegacyTableCheck> checks;
}

/// One line of the handover log of an owner.
typedef LegacyHandoverMark = ({bool on, int at, String reason});

/// The handover mark per owner. Kept in `legacy_copy_runs` under run id
/// [runId] (store `handover`, name `on` or `off`, reason in `last_key`):
/// rows are only added, never changed; the newest row is the state.
///
/// Two marks (L2-229). The one of a [SingleStoreFamily]
/// (`handover/<family>`, [switchFamily]) is the one screens and writers go
/// by ([SingleStoreMarks]). The one of the whole old store ([switchOwner])
/// says that every mapped table was copied and equal; no screen goes by it.
class LegacyHandover {
  LegacyHandover(
    this.db, {
    required this.enabled,
    int Function()? nowMs,
    this.moneyOf = const {},
  }) : nowMs = nowMs ?? (() => DateTime.now().toUtc().millisecondsSinceEpoch);

  final AppDatabase db;

  /// `LIFEOS_LEGACY_HANDOVER` (tool/policy/build_settings.json).
  final bool enabled;
  final int Function() nowMs;
  final Map<String, LegacyMoneyOf> moneyOf;

  static const runId = SingleStoreMarks.runId;

  LegacyHandoverOutcome _refused(String why, [List<LegacyTableCheck>? c]) =>
      LegacyHandoverOutcome(LegacyHandoverStep.refused, why, c ?? const []);

  /// The log of [owner] in the order it was written (never by the clock).
  Future<List<LegacyHandoverMark>> log(
    String owner, {
    SingleStoreFamily? family,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT name, finished_at, last_key FROM legacy_copy_runs '
          'WHERE run_id = ? AND store = ? AND owner_ref = ? '
          'ORDER BY rowid',
          variables: [
            Variable.withString(runId),
            Variable.withString(SingleStoreMarks.storeOf(family)),
            Variable.withString(owner),
          ],
        )
        .get();
    return [
      for (final r in rows)
        (
          on: r.read<String>('name') == 'on',
          at: r.read<int>('finished_at'),
          reason: r.read<String?>('last_key') ?? '',
        ),
    ];
  }

  /// True when the newest mark of [owner] hands it over.
  Future<bool> isOn(String owner, {SingleStoreFamily? family}) async {
    final l = await log(owner, family: family);
    return l.isNotEmpty && l.last.on;
  }

  Future<void> _mark(
    String owner,
    bool on,
    String reason,
    SingleStoreFamily? family,
  ) async {
    final at = nowMs();
    final n = (await log(owner, family: family)).length;
    final store = SingleStoreMarks.storeOf(family);
    await db.customStatement(
      'INSERT INTO legacy_copy_runs (id, run_id, store, name, owner_ref, '
      'codec_version, last_key, finished_at) VALUES (?,?,?,?,?,1,?,?)',
      [
        '$store|$owner|$at|$n',
        runId,
        store,
        on ? 'on' : 'off',
        owner,
        reason,
        at,
      ],
    );
  }

  /// Hands [owner] over to the new store: a fresh full copy run over
  /// [sources] (the brain included) must be equal for the owner and for the
  /// unclaimed values; then, in one transaction (old Drift writes wait), the
  /// records are filled, the double read must be equal, and the mark is
  /// written. Any difference: nothing changes and it is named.
  Future<LegacyHandoverOutcome> switchOwner(
    String owner,
    List<LegacyCopySource> sources,
  ) => _switch(owner, sources, null);

  /// Hands [owner]'s rows of [family] over (L2-229): from the mark on its
  /// screens read the records and its writers write only them. Checked like
  /// [switchOwner], but only the family's own tables are filled and read
  /// twice, and every row of them must have become a record: one that cannot
  /// ([LegacyTableCheck.held]) leaves the family on the old store, whole.
  /// Rows without an owner hold it up only where the family's screens show
  /// them ([SingleStoreFamily.showsUnnamed]): the first account takes them
  /// first. The money screens never showed one to anybody; there they stay
  /// where they are and in the protected area.
  Future<LegacyHandoverOutcome> switchFamily(
    String owner,
    SingleStoreFamily family,
    List<LegacyCopySource> sources,
  ) => _switch(owner, sources, family);

  Future<LegacyHandoverOutcome> _switch(
    String owner,
    List<LegacyCopySource> sources,
    SingleStoreFamily? family,
  ) async {
    if (!enabled) return _refused('switched off');
    if (!isClaimedOwnerRef(owner)) return _refused('no claimed owner');
    if (await _earlierGuestWaits(owner, family)) {
      return _refused('records of an earlier guest wait for the account');
    }
    if (await isOn(owner, family: family)) {
      return _refused('already handed over');
    }
    if (!sources.any((s) => s.store == 'brain' && s.name == 'cells') ||
        !sources.any((s) => s.store == 'brain' && s.name == 'edges')) {
      return _refused('the run does not read the brain');
    }
    // A full run: every Drift table the map copies (the Hive boxes are
    // listed by `legacyCopySources`, the one list the app builds).
    for (final table in db.allTables) {
      final t = table.actualTableName;
      final e = legacyDriftEntry(t);
      if (e == null || e.outcome == LegacyOutcome.exempt) continue;
      if (!sources.any((s) => s.store == 'drift' && s.name == t)) {
        return _refused('the run does not read drift/$t');
      }
    }
    final open = await db
        .customSelect(
          "SELECT 1 FROM legacy_copy_runs WHERE store = '*' AND name = '*' "
          "AND owner_ref = '*' AND finished_at IS NULL LIMIT 1",
        )
        .get();
    // A cut run continued later is not fresh (contract Changes 02:20).
    if (open.isNotEmpty) return _refused('a cut copy run is still open');
    final first = LegacyDoubleRead(db, nowMs: nowMs, family: family);
    await first.nameUnnamed(owner);
    final startedUs = DateTime.now().toUtc().microsecondsSinceEpoch;
    final run = await LegacyCopier(
      db,
      nowMs: nowMs,
      moneyOf: moneyOf,
    ).run(sources);
    // A run another copy opened meanwhile and this one continued is not
    // fresh: its id is older than this call.
    final runUs = int.tryParse(run.runId.substring(1));
    if (runUs == null || runUs < startedUs) {
      return _refused('the copy run was not fresh');
    }
    for (final s in run.sources) {
      final why = s.differences[owner] ?? s.differences[''];
      if (why != null) return _refused('copy differs in ${s.store}/${s.name}');
      if (s.refused > 0) {
        return _refused('copy refused values of ${s.store}/${s.name}');
      }
    }
    try {
      return await db.transaction(() async {
        var read = first;
        if (family == SingleStoreFamily.moneyEntries) {
          // The first statement: from here on a writer waits for the mark.
          if (await isOn(owner, family: family)) {
            return _refused('already handed over');
          }
          read = LegacyDoubleRead(
            db,
            nowMs: nowMs,
            family: family,
            moneyDays: await MoneyDayList.read(db, owner, sources),
          );
          // The day's list asks for one day of many entries.
          await db.customStatement(SingleStoreRows.dayIndex);
        }
        await read.fill(owner);
        final checks = await read.check(owner);
        final bad = [
          for (final c in checks)
            for (final d in c.differences.entries) '${d.key}: ${d.value}',
        ];
        if (bad.isNotEmpty) throw _NotEqual(checks, bad.first);
        for (final c in checks) {
          if (_waitsForClaim(family, c)) {
            throw _NotEqual(checks, 'unclaimed rows of ${c.table} wait');
          }
          if (family != null && c.held.isNotEmpty) {
            throw _NotEqual(
              checks,
              'no record for ${c.held.keys.first}: ${c.held.values.first}',
            );
          }
        }
        // A guest of a phone without an account writes unnamed rows; one
        // that has named ones all the same (written while nobody could tell)
        // is not handed over: the two must not mix.
        final noAccount =
            owner == FinanceOwnerRefs.guest &&
            (family?.showsUnnamed ?? false) &&
            OwnedBox.ownsBare(ScopeService.guestScope);
        if (noAccount && checks.any((c) => c.equal > 0)) {
          throw _NotEqual(checks, 'unclaimed rows wait beside named ones');
        }
        final held = checks.fold<int>(0, (n, c) => n + c.held.length);
        await _mark(
          owner,
          true,
          '${noAccount ? SingleStoreMarks.beforeFirstAccount : ''}'
          'equal; rows kept as holds: $held',
          family,
        );
        return LegacyHandoverOutcome(
          LegacyHandoverStep.switched,
          'equal',
          checks,
        );
      });
    } on MoneyEntriesWait catch (e) {
      return _refused('money entries wait: ${e.reason}');
    } on _NotEqual catch (e) {
      return _refused(
        e.first.startsWith('unclaimed')
            ? '${e.first} for a claim'
            : 'double read differs: ${e.first}',
        e.checks,
      );
    }
  }

  /// Whether what an earlier guest wrote still stands under the guest's name
  /// while the phone has an account ([EarlierGuest]): a later guest stays on
  /// the old tables until [takeGuestRecords] has moved it.
  Future<bool> _earlierGuestWaits(
    String owner,
    SingleStoreFamily? family,
  ) async {
    if (owner != FinanceOwnerRefs.guest ||
        !(EarlierGuest.phoneHasAccount ?? true)) {
      return false;
    }
    for (final f in family == null ? SingleStoreFamily.values : [family]) {
      final reason = await SingleStoreMarks.reasonOf(db, owner, f);
      if (reason?.startsWith(SingleStoreMarks.beforeFirstAccount) ?? false) {
        return true;
      }
    }
    return false;
  }

  /// A row of a thing nobody owns is counted with the thing. One whose thing
  /// is not there at all was never shown to anybody: it stays where it is.
  static bool _waitsForClaim(SingleStoreFamily? family, LegacyTableCheck c) =>
      c.unclaimed > 0 &&
      (family == null ||
          (family.showsUnnamed && !OwnedRows.children.containsKey(c.table)));

  /// The protected copies follow the old rows [OwnedRows.adopt] gave to
  /// [owner]: a copy made while a row had no named owner is the account's
  /// with the row, else every later handover of anybody would wait for it.
  Future<void> holdsFollow(String owner) async {
    if (!isClaimedOwnerRef(owner)) return;
    final tables = {
      for (final t in [...OwnedRows.roots.keys, ...OwnedRows.children.keys])
        if (!OwnedRows.unclaimedStays.contains(t)) t,
    };
    final holds = LegacyHoldReader(db);
    final waiting = {
      for (final h in await holds.unclaimed())
        if (h.legacyStore == 'drift' &&
            tables.contains(legacyColumnOf(h.legacyName)))
          h.sourceRef: h,
    };
    for (final table in {
      for (final h in waiting.values) legacyColumnOf(h.legacyName),
    }) {
      final rows = DriftTableCopySource(db, table, legacyDriftEntry(table)!);
      String? after;
      while (true) {
        final page = await rows.read(after: after, limit: 500);
        for (final v in page.values) {
          final hold = waiting[v.sourceRef];
          if (hold != null && v.ownerRef == owner) {
            await holds.claim(hold.id, owner);
          }
        }
        if (page.done || page.lastKey == null) break;
        after = page.lastKey;
      }
    }
  }

  /// Gives [owner], the first account of the phone, what the guest wrote as
  /// records before there was one: the counterpart of [OwnedRows.adopt] for
  /// the families that show rows without a named owner. The records keep
  /// everything but their owner. Each family in one transaction: its records
  /// are the account's and its mark is on, or nothing changed and the next
  /// start tries again; whose they are does not wait for it ([EarlierGuest]:
  /// no later guest sees them or writes beside them). Once: the guest's mark
  /// goes off, so what a later guest writes stays theirs. Never asks the build
  /// switch. Returns how many records moved; fails when none did and a family
  /// had to wait.
  Future<int> takeGuestRecords(String owner) async {
    const guest = FinanceOwnerRefs.guest;
    if (owner == guest || !isClaimedOwnerRef(owner)) return 0;
    var moved = 0;
    (Object, StackTrace)? failed;
    for (final family in SingleStoreFamily.values) {
      if (!family.showsUnnamed) continue;
      try {
        moved += await _takeFamily(owner, family);
      } catch (e, st) {
        // One family that has to wait holds up no other.
        failed ??= (e, st);
      }
    }
    if (failed case (final e, final st) when moved == 0) {
      Error.throwWithStackTrace(e, st);
    }
    return moved;
  }

  Future<int> _takeFamily(String owner, SingleStoreFamily family) =>
      db.transaction(() async {
        const guest = FinanceOwnerRefs.guest;
        final reason = await SingleStoreMarks.reasonOf(db, guest, family);
        if (reason == null ||
            !reason.startsWith(SingleStoreMarks.beforeFirstAccount)) {
          return 0;
        }
        final forms = [...family.forms];
        final places = List.filled(forms.length, '?').join(', ');
        final any = await db
            .customSelect(
              'SELECT 1 FROM records WHERE owner_ref = ? '
              'AND form IN ($places) LIMIT 1',
              variables: [
                Variable.withString(guest),
                for (final f in forms) Variable.withString(f),
              ],
            )
            .get();
        await _mark(guest, false, 'the first account has them', family);
        // What an import kept beside the records goes with them.
        for (final table in family.tables) {
          final kept = EarlierGuest.keptPrefix(table);
          await db.customUpdate(
            'UPDATE legacy_holds SET owner_ref = ? WHERE owner_ref = ? '
            'AND substr(source_ref, 1, ?) = ?',
            variables: [
              Variable.withString(owner),
              Variable.withString(guest),
              Variable.withInt(kept.length),
              Variable.withString(kept),
            ],
            updates: {db.legacyHolds},
            updateKind: UpdateKind.update,
          );
        }
        if (any.isEmpty) return 0;
        if (!await isOn(owner, family: family)) {
          // Rows of its own the account has in the old tables come along, by
          // the same rule as in a handover.
          final read = LegacyDoubleRead(db, nowMs: nowMs, family: family);
          await read.nameUnnamed(owner);
          await read.fill(owner);
          for (final c in await read.check(owner)) {
            if (c.differences.isNotEmpty || c.held.isNotEmpty) {
              throw StateError('rows of ${c.table} cannot come along');
            }
          }
          await _mark(owner, true, 'taken over from the guest', family);
        }
        return db.customUpdate(
          'UPDATE records SET owner_ref = ? WHERE owner_ref = ? '
          'AND form IN ($places)',
          variables: [
            Variable.withString(owner),
            Variable.withString(guest),
            for (final f in forms) Variable.withString(f),
          ],
          updates: {db.records},
          updateKind: UpdateKind.update,
        );
      });

  /// The way back for [owner]: only before its first new write in the new
  /// store; after it a blind return is refused and every new record and
  /// the write journal stay.
  /// With [family]: that family's way back. Its records are untouched copies
  /// then and go, so that nothing reads a copy the old store has outgrown.
  Future<LegacyHandoverOutcome> rollback(
    String owner,
    String reason, {
    SingleStoreFamily? family,
  }) => db.transaction(() => _rollback(owner, reason, family));

  Future<LegacyHandoverOutcome> _rollback(
    String owner,
    String reason,
    SingleStoreFamily? family,
  ) async {
    if (await _earlierGuestWaits(owner, family) ||
        !await isOn(owner, family: family)) {
      return _refused('not handed over');
    }
    final forms = [...?family?.forms];
    final ofFamily = family == null
        ? ''
        : 'AND form IN (${List.filled(forms.length, '?').join(', ')}) ';
    final variables = [
      Variable.withString(owner),
      for (final f in forms) Variable.withString(f),
    ];
    final wrote = await db
        .customSelect(
          'SELECT 1 FROM records WHERE owner_ref = ? $ofFamily'
          "AND (revision > 1 OR substr(source_ref, 1, 4) = 'new/') LIMIT 1",
          variables: variables,
        )
        .get();
    if (wrote.isNotEmpty) {
      return _refused('new writes since the handover: no blind return');
    }
    if (family != null) {
      await db.customUpdate(
        'DELETE FROM records WHERE owner_ref = ? $ofFamily',
        variables: variables,
        updates: {db.records},
        updateKind: UpdateKind.delete,
      );
    }
    await _mark(owner, false, reason, family);
    return LegacyHandoverOutcome(LegacyHandoverStep.rolledBack, reason);
  }
}

class _NotEqual implements Exception {
  _NotEqual(this.checks, this.first);
  final List<LegacyTableCheck> checks;
  final String first;
}
