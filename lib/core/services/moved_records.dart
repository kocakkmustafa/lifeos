/// L2-225 — which journal rows a guest left name a record that has become the
/// account's. Asked right after records move, and once more by the erase of
/// that account (`OwnerTraces`).
///
/// An id made anew for every record says it alone: the account has the record
/// and nobody else does (a reading of the health lists is found inside them). A day, a list or a brain cell can carry the same id
/// for a later guest; there the row must also be from before the move, the
/// guest must have touched the record at no later time, and what the guest did
/// last must not have been to delete it. What cannot be told stays.
library;

import 'package:drift/drift.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/guest_memory_job.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart'
    show legacyDriftEntry;
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/streak_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/repositories/write/person_card_writes.dart'
    show kPersonCardKind;
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart'
    show kVitalsRecordKind;
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart'
    show legacyColumnOf;
import 'package:lifeos/domain/registry/record_forms.dart';

/// Those of the brain ids that are a record of the owner now.
typedef BrainHeldBy =
    Future<Set<String>> Function(String ownerRef, Set<String> ids);

class MovedRecords {
  /// [_boxKeys]: every key of the open boxes with keys by scope.
  const MovedRecords(this._db, this._brainHeldBy, this._boxKeys);
  final AppDatabase _db;
  final Iterable<({String box, String key})> Function() _boxKeys;
  final BrainHeldBy _brainHeldBy;

  /// Kinds that never move from the guest to an account.
  static const _staying = {
    TrackerGateWriter.kind,
    TrackerEntryGateWriter.kind,
    TrackerPlanGateWriter.kind,
    LifestyleGateWriter.kind,
  };

  static const _brain = {BrainKinds.cell, BrainKinds.edge, BrainKinds.vector};

  /// Kinds whose record is one element of a list; the list is the key.
  static const _listed = {kBodyRecordKind, kVitalsRecordKind};

  /// Kinds whose record id names a day, a program or the person in place of a
  /// row, with the place it stands for.
  static const _named = <String, ({String table, String? key})>{
    Kinds042.healthDay: (table: 'health_daily_logs', key: 'date'),
    Kinds042.programRuns: (table: 'program_enrollments', key: 'program_id'),
    Kinds042.studyWeekPlan: (table: 'study_programs', key: null),
    Kinds042.educationProfile: (table: 'education_profiles', key: 'user_id'),
    Kinds044.dailyEntry: (table: 'daily_entries', key: 'date'),
    Kinds044.dailyAlignment: (table: 'daily_alignment_logs', key: 'date'),
    Kinds044.dailyStatus: (table: 'daily_status', key: 'date'),
  };

  /// An id that is a day, with or without a short word before it.
  static final _day = RegExp(r'^([A-Za-z_]+[_:-])?\d{4}-\d{2}-\d{2}$');

  /// The journal ids of those of [rows] that go with [scope]: rows of a guest
  /// by the rule above, rows without an owner when the account alone has a
  /// record they name.
  Future<Set<String>> rowsOf(String scope, List<JournalTrace> rows) async {
    final guests = [
      for (final r in rows)
        if (r.ownerRef == FinanceOwnerRefs.guest && !_staying.contains(r.kind))
          r,
    ];
    final unowned = [
      for (final r in rows)
        if (r.ownerRef == FinanceOwnerRefs.unclaimed) r,
    ];
    final stored = await _onlyOf(scope, {
      for (final r in [...guests, ...unowned]) ...r.records,
    });
    final gone = {
      for (final r in unowned)
        if (r.records.any(stored.own.difference(stored.others).contains))
          r.journalId,
    };
    if (guests.isEmpty || scope == ScopeService.guestScope) return gone;

    final own = <(String, String)>{};
    final guest = <(String, String)>{};
    final byKind = <String, Set<String>>{};
    for (final r in guests) {
      (byKind[r.kind] ??= {}).addAll(r.records);
    }
    for (final MapEntry(key: kind, value: ids) in byKind.entries) {
      final (:mine, :theirs) = await _holders(scope, kind, ids);
      own.addAll([for (final id in mine) (kind, id)]);
      guest.addAll([for (final id in theirs) (kind, id)]);
    }
    // Also what the account changed or deleted since.
    own.addAll(
      await DriftWriteJournalStore(
        _db,
      ).recordsNamedBy(FinanceOwnerRefs.forScope(scope)),
    );

    final times = {for (final k in byKind.keys) k: _movedAt(scope, k)};
    // The rows come oldest first: what the guest did last to a record.
    final last = <(String, String), JournalTrace>{};
    final deleted = <(String, String)>{};
    for (final r in guests) {
      for (final id in r.records) {
        last[(r.kind, id)] = r;
        if (!r.applied) continue;
        r.deletes ? deleted.add((r.kind, id)) : deleted.remove((r.kind, id));
      }
    }
    bool moved(String kind, String id) {
      final record = (kind, id);
      if (guest.contains(record)) return false;
      if (_named.containsKey(kind) ||
          _brain.contains(kind) ||
          kind == JournalGateWriter.kind ||
          _day.hasMatch(id)) {
        final at = times[kind];
        return own.contains(record) &&
            at != null &&
            last[record]!.ts <= at &&
            !deleted.contains(record);
      }
      return !stored.others.contains(id) &&
          (own.contains(record) || stored.movable.contains(id));
    }

    return gone..addAll([
      for (final r in guests)
        if (r.records.any((id) => moved(r.kind, id))) r.journalId,
    ]);
  }

  /// When records of [kind] became [scope]'s; null: not known.
  int? _movedAt(String scope, String kind) {
    if (_brain.contains(kind)) {
      final box = HiveService.aiMemoryFactsBox();
      final job = box == null ? null : GuestMemoryJob.read(box, scope);
      return job == null || job.answer == GuestMemoryAnswer.separate
          ? null
          : job.at.millisecondsSinceEpoch;
    }
    final meta = HiveService.readAppMeta();
    if (meta == null || GuestDataClaim.ownerOf(meta) != scope) return null;
    final field = switch (kind) {
      JournalGateWriter.kind => GuestDataClaim.journalUnit,
      StreakGateWriter.kind => GuestDataClaim.streakUnit,
      kHealthEntryKind => GuestDataClaim.healthUnit,
      _ when _named.containsKey(kind) => GuestDataClaim.ownerField,
      _ => null,
    };
    return field == null ? null : GuestDataClaim.claimedAt(meta, field);
  }

  /// Which records of [kind] stand with [scope], which with the guest.
  Future<({Set<String> mine, Set<String> theirs})> _holders(
    String scope,
    String kind,
    Set<String> ids,
  ) async {
    const guest = ScopeService.guestScope;
    if (_brain.contains(kind)) {
      return (
        mine: await _brainHeldBy(FinanceOwnerRefs.forScope(scope), ids),
        theirs: await _brainHeldBy(FinanceOwnerRefs.guest, ids),
      );
    }
    if (_named.containsKey(kind)) {
      return (
        mine: await _namedOf(kind, scope, ids),
        theirs: await _namedOf(kind, guest, ids),
      );
    }
    if (_listed.contains(kind)) {
      return BodyRecordHiveExecutor.holders(scope, ids);
    }
    if (kind == StreakGateWriter.kind) {
      return (mine: _streakDays(scope, ids), theirs: _streakDays(guest, ids));
    }
    if (!Hive.isBoxOpen('lifeos')) {
      return (mine: const <String>{}, theirs: const <String>{});
    }
    final main = Hive.box<dynamic>('lifeos');
    if (kind == JournalGateWriter.kind) {
      Set<String> having(String scope) =>
          main.containsKey(JournalStore.key(scope)) ? ids : const {};
      return (mine: having(scope), theirs: having(guest));
    }
    if (kind != kPersonCardKind) {
      return (mine: const <String>{}, theirs: const <String>{});
    }
    Set<String> cards(String scope) => {
      for (final c in PeopleCardKeys.read(main, scope))
        if (ids.contains(c['id'])) c['id']! as String,
    };
    return (mine: cards(scope), theirs: cards(guest));
  }

  static Set<String> _streakDays(String scope, Set<String> ids) => {
    for (final id in ids)
      if (HiveService.readTrackerRecordInScope('streak_days', scope, id) !=
          null)
        id,
  };

  /// Those of [ids] whose day, program or person [scope] has rows of.
  Future<Set<String>> _namedOf(
    String kind,
    String scope,
    Set<String> ids,
  ) async {
    final (:table, :key) = _named[kind]!;
    final mine = OwnedRows.condition(table, scope);
    if (key == null) {
      final rows = await _db
          .customSelect(
            'SELECT 1 FROM "$table" WHERE "scheduled_day" = ? AND $mine '
            'LIMIT 1',
            variables: [Variable.withString(Kinds042.weeklyBucket)],
          )
          .get();
      return rows.isEmpty ? const {} : ids;
    }
    final byKey = {for (final id in ids) _keyIn(id): id}..remove(null);
    return {
      for (final v in await _select(table, key, byKey.keys.cast(), mine))
        if (v.mine) byKey[v.id]!,
      // L2-229: rows that are records now.
      if (SingleStoreFamily.ofTable(table) != null)
        for (final v in await _recordsNamed(table, key, scope))
          if (byKey[v] case final String id) id,
    };
  }

  /// What the records of [scope] that stand for rows of [table] have in the
  /// place of its column [key].
  Future<List<String>> _recordsNamed(
    String table,
    String key,
    String scope,
  ) async {
    final target = legacyDriftEntry(
      table,
    )!.carries.entries.firstWhere((c) => legacyColumnOf(c.key) == key).value;
    return [
      for (final r
          in await _db
              .customSelect(
                "SELECT DISTINCT json_extract(payload, '\$.$target') AS v "
                'FROM records WHERE form = ? AND '
                '${OwnedRows.condition('records', scope)}',
                variables: [
                  Variable.withString(recordFormOfTable(table)!.form),
                ],
              )
              .get())
        if (r.data['v'] case final String v) v,
    ];
  }

  /// The day, program or person of an id like `daily_entries:guest/<day>`,
  /// `daily_status:<day>`.
  static String? _keyIn(String id) {
    try {
      return Uri.decodeComponent(
        id.substring(id.indexOf(':') + 1).split('/').last,
      );
    } on Object {
      return null; // a bad escape
    }
  }

  /// Those of [ids] that are the key of a box or a row: whose they are.
  /// `movable` leaves out the boxes whose records stay with the guest.
  Future<({Set<String> own, Set<String> others, Set<String> movable})> _onlyOf(
    String scope,
    Set<String> ids,
  ) async {
    final own = <String>{};
    final others = <String>{};
    final movable = <String>{};
    for (final (:box, :key) in _boxKeys()) {
      final at = key.indexOf('::');
      if (at < 0) continue;
      final id = key.substring(at + 2);
      if (!ids.contains(id)) continue;
      if (key.substring(0, at) != scope) {
        others.add(id);
        continue;
      }
      own.add(id);
      if (box == HealthEntryStore.boxName ||
          !HiveService.scopeKeyedBoxNames.contains(box)) {
        movable.add(id);
      }
    }
    for (final table in [
      ...financeRollbackTables,
      ...OwnedRows.roots.keys,
      ...OwnedRows.children.keys,
    ]) {
      final info = _db.allTables.firstWhere((t) => t.actualTableName == table);
      if (!info.$columns.any((c) => c.name == 'id')) continue;
      final ref = FinanceOwnerRefs.forScope(scope).replaceAll("'", "''");
      final mine = financeRollbackTables.contains(table)
          ? "\"owner_ref\" = '$ref'"
          : OwnedRows.condition(table, scope);
      for (final r in await _select(table, 'id', ids, mine)) {
        if (r.mine) movable.add(r.id);
        (r.mine ? own : others).add(r.id);
      }
    }
    // L2-229: a row that is a record now, by the id its screens know.
    final refs = {
      for (final family in SingleStoreFamily.values)
        for (final table in family.tables)
          for (final id in ids)
            for (final ref in SingleStoreRows.sourceRefsOf(table, id)) ref: id,
    };
    for (final r in await _select(
      'records',
      'source_ref',
      refs.keys,
      OwnedRows.condition('records', scope),
    )) {
      final id = refs[r.id]!;
      if (r.mine) movable.add(id);
      (r.mine ? own : others).add(id);
    }
    return (own: own, others: others, movable: movable);
  }

  /// The rows of [table] whose [key] is one of [ids], and whether [mine] holds.
  Future<List<({String id, bool mine})>> _select(
    String table,
    String key,
    Iterable<String> ids,
    String mine,
  ) async {
    final all = ids.toList();
    return [
      for (var i = 0; i < all.length; i += 500)
        for (final r
            in await _db
                .customSelect(
                  'SELECT CAST("$key" AS TEXT) AS i, ($mine) AS m '
                  'FROM "$table" WHERE "$key" IN '
                  '(${List.filled(all.skip(i).take(500).length, '?').join(', ')})',
                  variables: [
                    for (final id in all.skip(i).take(500))
                      Variable.withString(id),
                  ],
                )
                .get())
          (id: r.read<String>('i'), mine: r.read<bool>('m')),
    ];
  }
}
