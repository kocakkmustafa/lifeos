/// L2-042 — the Drift writes of physical assets, their maintenance records
/// and reminders, each behind the write gate ([ownedGateWrite]).
///
/// An asset is one record with its records and reminders
/// ([Kinds042.asset]): its soft delete marks all of them in one write, and
/// its undo puts all of them back. A record or reminder of its own is its
/// own record. Owner rule: a create stamps the owner taken once; a change
/// touches only a row of that owner; a record or reminder only goes to an
/// asset of that owner. An id of another owner is never overwritten.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;

class AssetWrites {
  AssetWrites(this._db);
  final AppDatabase _db;

  Future<PhysicalAssetData?> _ownAsset(OwnerAtWrite owner, String id) =>
      (selectOf(_db, owner, _db.physicalAssets)
            ..where((t) => t.id.equals(id) & owner.owns(_db.physicalAssets)))
          .getSingleOrNull();

  /// Fails (nothing written) when row [id] of [table] exists for someone else.
  Future<void> _notForeign(TableInfo<Table, dynamic> table, String id) async {
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM "${table.actualTableName}" WHERE "id" = ? LIMIT 1',
          variables: [Variable.withString(id)],
          readsFrom: {table},
        )
        .get();
    if (rows.isNotEmpty) throw const NotOwnedRecord();
  }

  /// Creates asset [row] or writes it over the owner's asset of the same id
  /// (its `createdAt` kept). [NotOwnedRecord] for an id of someone else.
  Future<void> upsertAsset(
    OwnerAtWrite owner,
    PhysicalAssetsCompanion row, {
    WriteOp op = WriteOp.update,
  }) {
    final id = row.id.value;
    return ownedGateWrite<void>(
      _db,
      kind: Kinds042.asset,
      op: op,
      recordId: id,
      owner: owner,
      body: () async {
        final existing = await _ownAsset(owner, id);
        if (existing == null) await _notForeign(_db.physicalAssets, id);
        await _db
            .into(_db.physicalAssets)
            .insert(
              row.copyWith(
                ownerRef: Value(existing?.ownerRef ?? owner.rowOwner),
                createdAt: existing == null
                    ? row.createdAt
                    : Value(existing.createdAt),
              ),
              mode: InsertMode.insertOrReplace,
            );
      },
    );
  }

  /// Soft-deletes the asset with all its records and reminders.
  Future<bool> softDeleteAsset(OwnerAtWrite owner, String id, DateTime now) =>
      ownedOnly(
        ownedGateWrite<void>(
          _db,
          kind: Kinds042.asset,
          op: WriteOp.delete,
          recordId: id,
          owner: owner,
          body: () async {
            if (await _ownAsset(owner, id) == null) {
              throw const NotOwnedRecord();
            }
            await (updateOf(_db, owner, _db.physicalAssets)
                  ..where((t) => t.id.equals(id)))
                .write(PhysicalAssetsCompanion(deletedAt: Value(now)));
            await (updateOf(_db, owner, _db.assetMaintenanceRecords)
                  ..where((t) => t.assetId.equals(id)))
                .write(AssetMaintenanceRecordsCompanion(deletedAt: Value(now)));
            await (updateOf(_db, owner, _db.assetReminders)
                  ..where((t) => t.assetId.equals(id)))
                .write(AssetRemindersCompanion(deletedAt: Value(now)));
          },
        ),
      );

  /// Writes [change] over the owner's asset [id].
  Future<bool> updateAsset(
    OwnerAtWrite owner,
    String id,
    PhysicalAssetsCompanion change,
  ) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.asset,
      op: WriteOp.update,
      recordId: id,
      owner: owner,
      body: () async {
        final n =
            await (updateOf(_db, owner, _db.physicalAssets)..where(
                  (t) => t.id.equals(id) & owner.owns(_db.physicalAssets),
                ))
                .write(change);
        if (n != 1) throw const NotOwnedRecord();
      },
    ),
  );

  /// Inserts maintenance record [row] on an asset of [owner].
  Future<bool> insertRecord(
    OwnerAtWrite owner,
    AssetMaintenanceRecordsCompanion row,
  ) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.assetRecord,
      op: WriteOp.create,
      recordId: row.id.value,
      owner: owner,
      body: () async {
        if (await _ownAsset(owner, row.assetId.value) == null) {
          throw const NotOwnedRecord();
        }
        await _db.into(_db.assetMaintenanceRecords).insert(row);
      },
    ),
  );

  /// Writes [change] over the owner's maintenance record [id]; returns the
  /// row as it was before, or null (nothing written) for a missing or
  /// foreign id.
  Future<AssetMaintenanceRecordData?> updateRecord(
    OwnerAtWrite owner,
    String id,
    AssetMaintenanceRecordsCompanion change, {
    WriteOp op = WriteOp.update,
  }) async {
    try {
      return await ownedGateWrite<AssetMaintenanceRecordData>(
        _db,
        kind: Kinds042.assetRecord,
        op: op,
        recordId: id,
        owner: owner,
        body: () async {
          final own = owner.owns(_db.assetMaintenanceRecords);
          final before = await (selectOf(
            _db,
            owner,
            _db.assetMaintenanceRecords,
          )..where((t) => t.id.equals(id) & own)).getSingleOrNull();
          if (before == null) throw const NotOwnedRecord();
          await (updateOf(
            _db,
            owner,
            _db.assetMaintenanceRecords,
          )..where((t) => t.id.equals(id))).write(change);
          return before;
        },
      );
    } on NotOwnedRecord {
      return null;
    }
  }

  /// Creates reminder [row] on an asset of [owner], or writes it over the
  /// owner's reminder of the same id (its `createdAt` kept).
  Future<void> upsertReminder(
    OwnerAtWrite owner,
    AssetRemindersCompanion row, {
    WriteOp op = WriteOp.update,
  }) {
    final id = row.id.value;
    return ownedGateWrite<void>(
      _db,
      kind: Kinds042.assetReminder,
      op: op,
      recordId: id,
      owner: owner,
      body: () async {
        if (await _ownAsset(owner, row.assetId.value) == null) {
          throw const NotOwnedRecord();
        }
        final existing =
            await (selectOf(_db, owner, _db.assetReminders)..where(
                  (t) => t.id.equals(id) & owner.owns(_db.assetReminders),
                ))
                .getSingleOrNull();
        if (existing == null) await _notForeign(_db.assetReminders, id);
        await _db
            .into(_db.assetReminders)
            .insert(
              existing == null
                  ? row
                  : row.copyWith(createdAt: Value(existing.createdAt)),
              mode: InsertMode.insertOrReplace,
            );
      },
    );
  }

  /// Writes [change] over the owner's reminder [id].
  Future<bool> updateReminder(
    OwnerAtWrite owner,
    String id,
    AssetRemindersCompanion change, {
    WriteOp op = WriteOp.update,
  }) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.assetReminder,
      op: op,
      recordId: id,
      owner: owner,
      body: () async {
        final n =
            await (updateOf(_db, owner, _db.assetReminders)..where(
                  (t) => t.id.equals(id) & owner.owns(_db.assetReminders),
                ))
                .write(change);
        if (n != 1) throw const NotOwnedRecord();
      },
    ),
  );
}
