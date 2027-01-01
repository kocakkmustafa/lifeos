/// L2-043 — writer families of finance and import (contract
/// `requests/L2-038.md` section 5). Only the L2-043 session edits this file.
///
/// Each family reads and restores ONE row of its table by id, as plain JSON
/// (the data class's own `toJson`/`fromJson`). The gate calls `read` inside
/// its transaction before and after the writer's change and `restore` only
/// for an undo; owner checks stay in the writers and in the undo's owner key.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart'
    show FinanceImportRuns, financeImportTxId, financeImportIdPrefix;
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// Kinds of the finance family (journal column `kind`).
abstract final class FinanceKinds {
  static const transaction = 'finance_tx';
  static const budget = 'finance_budget';
  static const goal = 'finance_goal';
  static const asset = 'finance_asset';
  static const subscription = 'finance_subscription';
  static const profile = 'finance_profile';

  /// One import run: all its transactions in one row of the journal.
  static const importBatch = 'finance_import';

  /// Record id of a finance profile (primary key owner + user); both parts
  /// encoded, so no two keys share one id.
  static String profileId(String ownerRef, String userId) =>
      'finance_profiles:${_pair(ownerRef, userId)}';

  /// Record id of one import run of one owner.
  static String importId(String ownerRef, String batchId) =>
      'finance_import:${_pair(ownerRef, batchId)}';

  static String _pair(String a, String b) =>
      '${Uri.encodeComponent(a)}/${Uri.encodeComponent(b)}';

  /// The two parts of an id after [prefix], or null.
  static (String, String)? parsePair(String id, String prefix) {
    if (!id.startsWith(prefix)) return null;
    final parts = id.substring(prefix.length).split('/');
    if (parts.length != 2) return null;
    try {
      final a = Uri.decodeComponent(parts[0]);
      final b = Uri.decodeComponent(parts[1]);
      return a.isEmpty || b.isEmpty ? null : (a, b);
    } on ArgumentError {
      return null;
    }
  }

  /// Id of the [index]-th transaction of an import run (fixed by the run).
  static String importTxId(String batchId, int index) =>
      financeImportTxId(batchId, index);
}

List<TxFamily> families043(AppDatabase db) => [
  _RowFamily<$FinanceTransactionsTable, FinanceTransactionData>(
    FinanceKinds.transaction,
    db,
    db.financeTransactions,
    FinanceTransactionData.fromJson,
  ),
  _MovedRowFamily<$FinanceBudgetsTable, FinanceBudgetData>(
    FinanceKinds.budget,
    db,
    db.financeBudgets,
    FinanceBudgetData.fromJson,
  ),
  _MovedRowFamily<$FinanceGoalsTable, FinanceGoalData>(
    FinanceKinds.goal,
    db,
    db.financeGoals,
    FinanceGoalData.fromJson,
  ),
  _MovedRowFamily<$AssetsTable, AssetData>(
    FinanceKinds.asset,
    db,
    db.assets,
    AssetData.fromJson,
  ),
  _MovedRowFamily<$SubscriptionsTable, SubscriptionData>(
    FinanceKinds.subscription,
    db,
    db.subscriptions,
    SubscriptionData.fromJson,
  ),
  _ProfileFamily(db),
  _ImportBatchFamily(db),
  _ImportRunFamily(db),
];

/// One row of a table with a text `id` primary key.
class _RowFamily<T extends Table, D extends Insertable<D>> implements TxFamily {
  _RowFamily(this.kind, this._db, this._table, this._fromJson);

  @override
  final String kind;
  final AppDatabase _db;
  final TableInfo<T, D> _table;
  final D Function(Map<String, dynamic> json) _fromJson;

  GeneratedColumn<String> get _id =>
      _table.columnsByName['id']! as GeneratedColumn<String>;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final row = await (_db.select(
      _table,
    )..where((_) => _id.equals(recordId))).getSingleOrNull();
    return row == null ? null : (row as DataClass).toJson();
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_db.delete(_table)..where((_) => _id.equals(recordId))).go();
    if (state != null) {
      await _db.into(_table).insert(_fromJson(Map.of(state)));
    }
  }
}

/// A row that is a record once its owner was handed over (L2-229). Its state
/// has the same form in both stores, so a write made before the handover can
/// still be undone after it, in the store that counts now.
class _MovedRowFamily<T extends Table, D extends Insertable<D>>
    extends _RowFamily<T, D>
    implements OwnedTxFamily {
  _MovedRowFamily(super.kind, super._db, super._table, super._fromJson);

  late final SingleStoreRows<T, D> _records = SingleStoreRows(_db, _table);

  @override
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId) async {
    if (!await _records.holds(ownerRef)) return read(recordId);
    final row = await _records.byId(ownerRef, recordId);
    return row == null ? null : (row as DataClass).toJson();
  }

  @override
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  ) async {
    if (!await _records.holds(ownerRef)) return restore(recordId, state);
    await _records.put(
      ownerRef,
      recordId,
      state == null ? null : _fromJson(Map.of(state)),
    );
  }
}

/// `finance_profiles` has the key (owner_ref, user_id).
class _ProfileFamily implements TxFamily {
  _ProfileFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => FinanceKinds.profile;

  static (String, String)? _key(String recordId) =>
      FinanceKinds.parsePair(recordId, 'finance_profiles:');

  SimpleSelectStatement<$FinanceProfilesTable, FinanceProfileData> _select(
    (String, String) key,
  ) =>
      _db.select(_db.financeProfiles)
        ..where((t) => t.ownerRef.equals(key.$1) & t.userId.equals(key.$2));

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final key = _key(recordId);
    if (key == null) return null;
    return (await _select(key).getSingleOrNull())?.toJson();
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    final key = _key(recordId);
    if (key == null) throw ArgumentError.value(recordId, 'recordId');
    await (_db.delete(
      _db.financeProfiles,
    )..where((t) => t.ownerRef.equals(key.$1) & t.userId.equals(key.$2))).go();
    if (state != null) {
      await _db
          .into(_db.financeProfiles)
          .insert(FinanceProfileData.fromJson(Map.of(state)));
    }
  }
}

/// All transactions of one import run (ids `imp-<batch>-<n>`), as one state:
/// `{"rows": [...]}` ordered by id, or null when the run left no row. Undo of
/// the run removes exactly its rows (or puts back their prior values).
class _ImportBatchFamily implements TxFamily {
  _ImportBatchFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => FinanceKinds.importBatch;

  /// Rows of exactly this run and this owner: `imp-<batch>-<n>` with a
  /// number at the end, never a row of a run whose id only starts with the
  /// batch, never a row of another owner.
  Future<List<FinanceTransactionData>> _rows(String recordId) async {
    final key = FinanceKinds.parsePair(recordId, 'finance_import:');
    if (key == null) return const [];
    final (owner, batch) = key;
    final prefix = '$financeImportIdPrefix$batch-';
    final digits = RegExp(r'^[0-9]+$');
    final candidates =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(owner))
              ..where((t) => t.id.like('${_escape(prefix)}%', escapeChar: r'\'))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    return [
      for (final r in candidates)
        if (r.id.startsWith(prefix) &&
            digits.hasMatch(r.id.substring(prefix.length)))
          r,
    ];
  }

  static String _escape(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final rows = await _rows(recordId);
    if (rows.isEmpty) return null;
    return {
      // The run's owner (its rows are read by it), checked by the gate.
      kTxOwnerField: FinanceKinds.parsePair(recordId, 'finance_import:')!.$1,
      'rows': [for (final r in rows) r.toJson()],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (FinanceKinds.parsePair(recordId, 'finance_import:') == null) {
      throw ArgumentError.value(recordId, 'recordId');
    }
    for (final r in await _rows(recordId)) {
      await (_db.delete(
        _db.financeTransactions,
      )..where((t) => t.id.equals(r.id))).go();
    }
    final rows = state?['rows'];
    if (rows is List) {
      for (final r in rows) {
        await _db
            .into(_db.financeTransactions)
            .insert(
              FinanceTransactionData.fromJson(
                Map<String, dynamic>.from(r as Map),
              ),
            );
      }
    }
  }
}

/// All rows of one keyed import run of one owner (ids `imr-<batch>-<row>`),
/// as one state `{"rows": [...]}` ordered by id, or null when the run left no
/// row. Undo of the run removes exactly its rows (or puts back their prior
/// values); rows the run skipped because the owner held them are never its.
class _ImportRunFamily implements TxFamily {
  _ImportRunFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => FinanceImportRuns.kind;

  Future<List<FinanceTransactionData>> _rows(String recordId) async {
    final key = FinanceImportRuns.parseRunId(recordId);
    if (key == null) return const [];
    final (owner, batch) = key;
    // Batch and row ids are letters and digits: no LIKE wildcard inside.
    final prefix = '${FinanceImportRuns.idPrefix}$batch-';
    final candidates =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(owner))
              ..where((t) => t.id.like('$prefix%'))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    return [
      for (final r in candidates)
        if (FinanceImportRuns.parseTxId(r.id)?.$1 == batch) r,
    ];
  }

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final rows = await _rows(recordId);
    if (rows.isEmpty) return null;
    return {
      kTxOwnerField: FinanceImportRuns.parseRunId(recordId)!.$1,
      'rows': [for (final r in rows) r.toJson()],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (FinanceImportRuns.parseRunId(recordId) == null) {
      throw ArgumentError.value(recordId, 'recordId');
    }
    for (final r in await _rows(recordId)) {
      await (_db.delete(
        _db.financeTransactions,
      )..where((t) => t.id.equals(r.id))).go();
    }
    final rows = state?['rows'];
    if (rows is List) {
      for (final r in rows) {
        await _db
            .into(_db.financeTransactions)
            .insert(
              FinanceTransactionData.fromJson(
                Map<String, dynamic>.from(r as Map),
              ),
            );
      }
    }
  }
}
