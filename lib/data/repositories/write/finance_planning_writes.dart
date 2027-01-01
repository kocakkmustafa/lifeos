/// L2-043 — the Drift writes of finance planning rows (budgets, goals,
/// portfolio holdings, recurring items), each behind the write gate
/// ([financeGateWrite]): the row and its journal row in one transaction.
///
/// Owner rule (A/1) as before: a create stamps the captured owner; an edit,
/// advance or delete only touches an ACTIVE row (delete: any row) of the
/// same owner. A missing, foreign or unclaimed id changes nothing and leaves
/// no journal row. The caller captures the owner once and passes it.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/finance_gate_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;

class FinancePlanningWrites {
  FinancePlanningWrites(this._db);
  final AppDatabase _db;

  static GeneratedColumn<C> _col<C extends Object>(
    TableInfo<Table, dynamic> table,
    String name,
  ) => table.columnsByName[name]! as GeneratedColumn<C>;

  /// Inserts a new row [id] for [ownerRef].
  Future<void> create<T extends Table, D>(
    String kind,
    TableInfo<T, D> table,
    String id,
    String ownerRef,
    Insertable<D> row, {
    void Function()? check,
  }) => financeGateWrite<void>(
    kind: kind,
    op: WriteOp.create,
    recordId: id,
    ownerRef: ownerRef,
    body: () async {
      check?.call();
      // L2-229: an owner whose rows are records writes only those.
      final moved = SingleStoreRows(_db, table);
      if (await moved.holds(ownerRef)) {
        await moved.insert(ownerRef, row);
        return;
      }
      await _db.into(table).insert(row);
    },
  );

  /// Writes [row] over this owner's ACTIVE row [id]. False (nothing written,
  /// no journal row) for a deleted, foreign, unclaimed or missing id.
  Future<bool> editActive<T extends Table, D>(
    String kind,
    TableInfo<T, D> table,
    String id,
    String ownerRef,
    Insertable<D> row, {
    void Function()? check,
  }) async {
    final idColumn = _col<String>(table, 'id');
    final ownerColumn = _col<String>(table, 'owner_ref');
    final deletedColumn = _col<DateTime>(table, 'deleted_at');
    try {
      await financeGateWrite<void>(
        kind: kind,
        op: WriteOp.update,
        recordId: id,
        ownerRef: ownerRef,
        body: () async {
          check?.call();
          final moved = SingleStoreRows(_db, table);
          if (await moved.holds(ownerRef)) {
            if (!await moved.update(ownerRef, id, row)) {
              throw const _NotOwned();
            }
            return;
          }
          final updated =
              await (_db.update(table)..where(
                    (_) =>
                        idColumn.equals(id) &
                        ownerColumn.equals(ownerRef) &
                        deletedColumn.isNull(),
                  ))
                  .write(row);
          // Rolls the transaction back: no journal row for a denial.
          if (updated != 1) throw const _NotOwned();
        },
      );
      return true;
    } on _NotOwned {
      return false;
    } on FinanceForeignRecord {
      return false;
    }
  }

  /// Writes the tombstone over this owner's row [id]; a missing, foreign or
  /// unclaimed id is a silent no-op without a journal row.
  Future<void> softDelete<T extends Table, D>(
    String kind,
    TableInfo<T, D> table,
    String id,
    String ownerRef,
    Insertable<D> tombstone, {
    void Function()? check,
  }) async {
    final idColumn = _col<String>(table, 'id');
    final ownerColumn = _col<String>(table, 'owner_ref');
    try {
      await financeGateWrite<void>(
        kind: kind,
        op: WriteOp.delete,
        recordId: id,
        ownerRef: ownerRef,
        body: () async {
          check?.call();
          final moved = SingleStoreRows(_db, table);
          if (await moved.holds(ownerRef)) {
            if (!await moved.update(
              ownerRef,
              id,
              tombstone,
              deletedToo: true,
            )) {
              throw const _NotOwned();
            }
            return;
          }
          final updated =
              await (_db.update(table)..where(
                    (_) => idColumn.equals(id) & ownerColumn.equals(ownerRef),
                  ))
                  .write(tombstone);
          if (updated != 1) throw const _NotOwned();
        },
      );
    } on _NotOwned {
      return;
    } on FinanceForeignRecord {
      return;
    }
  }
}

final class _NotOwned implements Exception {
  const _NotOwned();
}
