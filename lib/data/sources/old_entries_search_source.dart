/// L2-093 — the money and health entries a person saved, read for the search
/// where the screens read them: the movements of `finance_transactions`
/// (owner column equal to the owner, not deleted), the day logs of
/// `health_daily_logs` (the signed-in owner's rows as the health screens
/// read them, not deleted) and the day entries of `health_daily_entries`
/// (keys of the signed-in scope only, an entry whose erasure began left
/// out). Each becomes a [RecordRow] of its kind that
/// exists only in memory; the stores are only read: nothing is written,
/// moved, adopted or deleted, and no box is opened that is not open.
library;

import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart'
    show SingleStoreRefused;
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart'
    show kHealthEntryPhotoText, kHealthEntryTextOnly;
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Source ref prefix of an old health day entry (never filled into the
/// record table: the box is a protected source of the copy).
const String kOldHealthSourcePrefix = 'hive/health_daily_entries/';

/// Tracker types of the day entries whose metric the record table names
/// otherwise (`TrackerTypes.hydrationMl`, `TrackerTypes.sleepTstMin`; the
/// data layer does not read the feature that holds them, a test keeps them
/// equal). Sleep is kept in minutes and named in hours.
const String kOldWaterType = 'hydration_ml';
const String kOldSleepType = 'sleep_tst_min';

final RegExp _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Every Drift table the search reads besides the record table (this
/// reader's and `old_tables_search_source.dart`'s); a test keeps it whole.
const Set<String> kOldSearchedTables = {
  'finance_transactions',
  'health_daily_logs',
  'study_daily_logs',
  'assets',
  'portfolio_snapshots',
  'finance_budgets',
  'finance_goals',
  'subscriptions',
  'physical_assets',
  'asset_maintenance_records',
  'asset_reminders',
  'long_term_goals',
  'goal_progress_logs',
  'routines',
  'routine_logs',
  'program_enrollments',
  'courses',
};

/// Source ref of the old row [id] of [table], as the copy of the old store
/// names it in the record table (L2-047): a row filled there is found as
/// its record, not twice.
String oldDriftSourceRef(String table, String id) =>
    'drift/$table/${legacyEncode([id])}';

/// Number columns of a day log, each its own measurement: metric and unit
/// as the record table names them. Zero is "not recorded".
const List<(String, String, String)> _dayLogMetrics = [
  ('water_ml', 'water_ml', 'ml'),
  ('sleep_hours', 'sleep_hours', 'h'),
  ('calories_consumed', 'calories', 'kcal'),
  ('protein', 'protein_g', 'g'),
  ('carbs', 'carbs_g', 'g'),
  ('fats', 'fats_g', 'g'),
  ('cardio_minutes', 'cardio_minutes', 'min'),
];

/// Writes drift reported on the old tables the search reads, per database:
/// a row changed in place without a new change time still moves the stamp.
/// Counted from the first search on (before it, the index holds nothing).
final Expando<_Changes> _changes = Expando('old search changes');

final class _Changes {
  _Changes(AppDatabase db, Set<String> tables) {
    _sub = db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            for (final t in db.allTables)
              if (tables.contains(t.actualTableName)) t,
          ]),
        )
        .listen((_) => count++);
  }
  late final StreamSubscription<Set<TableUpdate>> _sub;
  int count = 0;
}

/// The number of writes drift reported on [tables] of [db] so far.
int oldTableChanges(AppDatabase db, Set<String> tables) =>
    (_changes[db] ??= _Changes(db, tables)).count;

/// Ends the count of [db]'s writes (the index over [db] is thrown away). A
/// later search starts a new count, and its stamp differs from every older
/// one, so nothing stale is kept.
Future<void> closeOldTableChanges(AppDatabase db) async {
  final changes = _changes[db];
  if (changes == null) return;
  _changes[db] = null;
  await changes._sub.cancel();
}

/// Whether [db]'s writes are counted now.
@visibleForTesting
bool oldTableChangesOpen(AppDatabase db) => _changes[db] != null;

/// Sleep minutes in hours, to the hundredth (450 -> 7.5, 400 -> 6.67).
num _hours(num minutes) => (minutes / 60 * 100).round() / 100;

/// Ref prefix of a money row of the finance day box without its movement
/// (r7). No screen of this version lists such a row: the opened record is
/// the place it is shown.
const String kOldMoneyDayRefPrefix = 'moneyday:';

class OldEntriesSearchSource implements SearchRecordSource {
  OldEntriesSearchSource(
    this._db, {
    String Function()? scope,
    Box<Map>? Function()? healthBox,
    List<Map<String, dynamic>> Function(String owner)? financeDays,
  }) : _scope = scope ?? ScopeService.currentScope,
       _healthBox = healthBox ?? _openHealthBox,
       _financeDays = financeDays ?? readFinanceDayRowsOf;

  final AppDatabase _db;
  final String Function() _scope;
  final Box<Map>? Function() _healthBox;

  /// The rows of the finance day box under [owner]'s envelope (r7): money
  /// an earlier version kept there; the money summaries count them.
  final List<Map<String, dynamic>> Function(String owner) _financeDays;

  static Box<Map>? _openHealthBox() => Hive.isBoxOpen(HealthEntryStore.boxName)
      ? Hive.box<Map>(HealthEntryStore.boxName)
      : null;

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (owner.isEmpty) return const [];
    // Unreadable erasures: nothing whose erasure may have begun is shown.
    if (_erasing(owner) == null) return const [];
    // The health box shows the signed-in scope only: read before the money
    // await, so an account switch cannot fall between check and read.
    final health = _healthOf(owner);
    final financeDays = _financeDays(owner);
    final logs = _dayLogCondition(owner);
    final money = await _moneyMoved(owner)
        ? const <RecordRow>[]
        : await _moneyOf(owner, financeDays);
    final days = logs == null
        ? const <RecordRow>[]
        : await _dayLogsOf(owner, logs);
    return [...money, ...days, ...health];
  }

  /// A cheap stamp (L2-093 d): reading and hashing every old row at each
  /// search cost about 0.8 s on 20,000 movements and 5,000 day entries. Per
  /// table it takes the number of the owner's rows, their newest creation,
  /// change and deletion time and the sum of their change times (an edit of
  /// an older row moves it); per day entry the fields its document is made
  /// of, in memory; and the ids whose erasure began.
  @override
  Future<String> stampOf(String owner) async {
    if (owner.isEmpty) return 'old|-';
    final health = _healthStamp(owner);
    final dayStamp = _financeDayStamp(owner);
    final erasing = _erasing(owner)?.toList()?..sort();
    final logs = _dayLogCondition(owner);
    final moved = await _moneyMoved(owner);
    final money = moved
        ? 'records'
        : await _tableStamp('finance_transactions', 'owner_ref = ?', [
            Variable.withString(owner),
          ]);
    final days = logs == null
        ? '-'
        : await _tableStamp('health_daily_logs', logs, const []);
    final changes = oldTableChanges(_db, kOldSearchedTables);
    return 'old|$changes|$money|${moved ? '-' : dayStamp}|$days|$health|'
        '${erasing?.join(',') ?? '?'}';
  }

  /// Whether [owner]'s money entries are records now: the record search finds
  /// each once, and what still stands in the two old stores is read by no
  /// screen. Not to be known: nothing of them is shown.
  Future<bool> _moneyMoved(String owner) async {
    try {
      return await MoneyEntryRows.holdsIn(_db, owner);
    } on SingleStoreRefused {
      return true;
    }
  }

  /// The finance day rows of [owner], hashed over the fields their document
  /// is built from (and the state of a manual write).
  String _financeDayStamp(String owner) {
    var hash = 0xcbf29ce484222325;
    final rows = _financeDays(owner);
    for (final r in rows) {
      for (final f in const ['id', 'date', 'type', 'amount', 'category']) {
        for (final unit in '${r[f]}'.codeUnits) {
          hash = (hash ^ unit) * 0x100000001b3;
        }
        hash = (hash ^ 0x1f) * 0x100000001b3;
      }
      for (final unit in '${r['note']}\u0000${r[_manualKey]}'.codeUnits) {
        hash = (hash ^ unit) * 0x100000001b3;
      }
    }
    return '${rows.length},$hash';
  }

  Future<String> _tableStamp(
    String table,
    String where,
    List<Variable<Object>> vars,
  ) async {
    final r = await _db
        .customSelect(
          'SELECT COUNT(*) AS n, MAX(created_at) AS c, MAX(updated_at) AS u, '
          'SUM(updated_at) AS s, MAX(deleted_at) AS d FROM $table '
          'WHERE $where',
          variables: vars,
        )
        .getSingle();
    return [
      for (final c in const ['n', 'c', 'u', 's', 'd']) r.data[c],
    ].join(',');
  }

  String _healthStamp(String owner) {
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return '-';
    final box = _healthBox();
    if (box == null) return '-';
    // FNV-1a, 64 bit, over the fields a day entry's document is built from.
    var hash = 0xcbf29ce484222325;
    var n = 0;
    for (final key in HealthEntryStore.keysOf(box, scope)) {
      final e = box.get(key);
      n++;
      for (final f in const [
        'id',
        'date',
        'trackerType',
        'value',
        'unit',
        'module',
        'createdAt',
      ]) {
        for (final unit in '${e?[f]}'.codeUnits) {
          hash = (hash ^ unit) * 0x100000001b3;
        }
        hash = (hash ^ 0x1f) * 0x100000001b3;
      }
      for (final unit in (_photoText(e?['meta']) ?? '').codeUnits) {
        hash = (hash ^ unit) * 0x100000001b3;
      }
      hash = (hash ^ 0x1f) * 0x100000001b3;
    }
    return '$n,$hash';
  }

  Future<List<RecordRow>> _moneyOf(
    String owner,
    List<Map<String, dynamic>> financeDays,
  ) async {
    final erasing = _erasing(owner) ?? const <String>{};
    final rows = await _db
        .customSelect(
          'SELECT id, date, type, amount, category, note, created_at '
          'FROM finance_transactions WHERE owner_ref = ? '
          'AND deleted_at IS NULL ORDER BY id',
          variables: [Variable.withString(owner)],
          readsFrom: {_db.financeTransactions},
        )
        .get();
    final out = <RecordRow>[];
    for (final r in rows) {
      final id = r.read<String>('id');
      if (erasing.contains(id)) continue;
      final date = r.read<String>('date');
      final day = date.length >= 10 ? date.substring(0, 10) : date;
      if (!_day.hasMatch(day)) continue;
      final amount = r.read<double>('amount');
      // A broken amount would break the whole search: that row is left out.
      if (!amount.isFinite) continue;
      final at = r.read<DateTime>('created_at').millisecondsSinceEpoch;
      out.add(
        _row(
          id: '$kOldMoneyRefPrefix$id',
          owner: owner,
          sourceRef: oldDriftSourceRef('finance_transactions', id),
          kind: kKindMovement,
          day: day,
          at: at,
          payload: {
            'amount': amount,
            'txType': r.read<String>('type'),
            'category': r.read<String>('category'),
            'note': r.read<String>('note'),
          },
        ),
      );
    }
    if (financeDays.isEmpty) return out;
    // A day row with the id of a movement is that movement's copy (an
    // earlier version wrote both): the movement decides, also when it was
    // deleted. Only a row without its movement is read.
    final known = {
      for (final r
          in await _db
              .customSelect(
                'SELECT id FROM finance_transactions WHERE owner_ref = ?',
                variables: [Variable.withString(owner)],
                readsFrom: {_db.financeTransactions},
              )
              .get())
        r.read<String>('id'),
    };
    for (final e in financeDays) {
      final id = e['id'];
      if (id is! String || id.isEmpty) continue;
      if (known.contains(id) || erasing.contains(id)) continue;
      // A manual write counts once it is complete (or superseded by an
      // edit); one not confirmed yet, cancelled or unreadable is no record.
      if (e.containsKey(_manualKey)) {
        final manual = e[_manualKey];
        if (manual is! Map ||
            (manual['state'] != 'complete' &&
                manual['state'] != 'superseded')) {
          continue;
        }
      }
      final date = e['date'];
      if (date is! String || date.length < 10) continue;
      final day = date.substring(0, 10);
      if (!_day.hasMatch(day)) continue;
      final amount = e['amount'];
      if (amount is! num || !amount.isFinite) continue;
      final created = DateTime.tryParse('${e['createdAt']}');
      out.add(
        _row(
          id: '$kOldMoneyDayRefPrefix$id',
          owner: owner,
          sourceRef: 'finance_daily_entries/$id',
          kind: kKindMovement,
          day: day,
          at: created?.millisecondsSinceEpoch ?? 0,
          payload: {
            'amount': amount,
            if (e['type'] case final String t) 'txType': t,
            if (e['category'] case final String c) 'category': c,
            if (e['note'] case final String n) 'note': n,
          },
        ),
      );
    }
    return out;
  }

  /// The condition of the day logs the health screens show [owner], or null
  /// when [owner] is not the signed-in one (they are read for it only).
  String? _dayLogCondition(String owner) {
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return null;
    return OwnedRows.condition('health_daily_logs', scope, shown: true);
  }

  Future<List<RecordRow>> _dayLogsOf(String owner, String own) async {
    final rows = await _db
        .customSelect(
          'SELECT id, date, water_ml, sleep_hours, calories_consumed, '
          'protein, carbs, fats, cardio_minutes, created_at '
          'FROM health_daily_logs WHERE $own AND deleted_at IS NULL '
          'ORDER BY id',
          readsFrom: {_db.healthDailyLogs},
        )
        .get();
    final out = <RecordRow>[];
    for (final r in rows) {
      final id = r.read<String>('id');
      final date = r.read<String>('date');
      final day = date.length >= 10 ? date.substring(0, 10) : date;
      if (!_day.hasMatch(day)) continue;
      final at = r.read<DateTime>('created_at').millisecondsSinceEpoch;
      for (final (column, metric, unit) in _dayLogMetrics) {
        final v = r.data[column];
        if (v is! num || !v.isFinite || v == 0) continue;
        out.add(
          _row(
            id: '${kOldHealthRefPrefix}log:$id:$metric',
            owner: owner,
            sourceRef: oldDriftSourceRef('health_daily_logs', id),
            kind: kKindMeasurement,
            day: day,
            at: at,
            payload: {'metric': metric, 'unit': unit, 'value': v},
          ),
        );
      }
    }
    return out;
  }

  List<RecordRow> _healthOf(String owner) {
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return const [];
    final box = _healthBox();
    if (box == null) return const [];
    final out = <RecordRow>[];
    // keysOf leaves out other scopes and entries whose erasure began.
    for (final key in HealthEntryStore.keysOf(box, scope)) {
      final raw = box.get(key);
      if (raw == null) continue;
      final row = _healthRow(owner, Map<String, Object?>.from(raw));
      if (row != null) out.add(row);
    }
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }

  /// A day entry of the person (`DailyEntry`); a day summary of the phone's
  /// health app (no tracker type) is a copy of the phone's data, not an
  /// entry, and is not read.
  RecordRow? _healthRow(String owner, Map<String, Object?> e) {
    final id = e['id'];
    final type = e['trackerType'];
    final value = e['value'];
    final module = e['module'] ?? 'health';
    if (id is! String || id.isEmpty || type is! String || type.isEmpty) {
      return null;
    }
    if (value is! num || !value.isFinite || module != 'health') return null;
    final date = DateTime.tryParse('${e['date']}');
    if (date == null) return null;
    final day =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final created = DateTime.tryParse('${e['createdAt']}') ?? date;
    final unit = e['unit'];
    final text = _photoText(e['meta']);
    if (type == kHealthEntryTextOnly && text == null) return null;
    final payload = switch (type) {
      // Holds words only; its number says nothing.
      kHealthEntryTextOnly => <String, Object?>{},
      kOldWaterType => {'metric': 'water_ml', 'unit': 'ml', 'value': value},
      kOldSleepType => {
        'metric': 'sleep_hours',
        'unit': 'h',
        'value': _hours(value),
      },
      _ => {
        'metric': type,
        if (unit is String && unit.isNotEmpty) 'unit': unit,
        'value': value,
      },
    };
    return _row(
      id: '$kOldHealthRefPrefix$id',
      owner: owner,
      sourceRef: '$kOldHealthSourcePrefix$id',
      kind: kKindMeasurement,
      day: day,
      at: created.millisecondsSinceEpoch,
      payload: {...payload, 'note': ?text},
    );
  }

  /// L2-094: the confirmed text of a photo kept with a day entry.
  static String? _photoText(Object? meta) {
    final text = meta is Map ? meta[kHealthEntryPhotoText] : null;
    return text is String && text.trim().isNotEmpty ? text : null;
  }

  /// Where a manual money write keeps its state in a finance day row.
  static const String _manualKey = '_manualFinanceV1';

  /// Ids whose erasure began and did not end, for the signed-in owner; null
  /// while they cannot be read.
  Set<String>? _erasing(String owner) {
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return const {};
    final pending = CaptureEraseIntents.pendingNow(scope);
    return pending == null ? null : {for (final x in pending) ?x.entryId};
  }

  static RecordRow _row({
    required String id,
    required String owner,
    required String sourceRef,
    required String kind,
    required String day,
    required int at,
    required Map<String, Object?> payload,
  }) => RecordRow(
    id: id,
    ownerRef: owner,
    sourceRef: sourceRef,
    kind: kind,
    kindVersion: 2,
    occurredAt: at,
    recordedAt: at,
    localDay: day,
    utcOffsetMinutes: 0,
    source: RegistrySource.userStated.name,
    revision: 1,
    deleted: false,
    payload: jsonEncode(payload),
  );
}
