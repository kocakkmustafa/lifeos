/// L2-042 — the Drift writes of physical assets, their maintenance records
/// and reminders, each behind the write gate ([ownedGateWrite]).
///
/// An asset is one record with its records and reminders
/// ([Kinds042.asset]): its soft delete marks all of them in one write, and
/// its undo puts all of them back. A record or reminder of its own is its
/// own record. Owner rule: a create stamps the owner taken once; a change
/// touches only a row of that owner; a record or reminder only goes to an
/// asset of that owner. An id of another owner is never overwritten.
///
/// L2-229: for an owner handed over to the record store the same writes go
/// there, and only there; asked inside each write.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;

class AssetWrites {
  AssetWrites(this._db)
    : _assets = SingleStoreRows(_db, _db.physicalAssets),
      _records = SingleStoreRows(_db, _db.assetMaintenanceRecords),
      _reminders = SingleStoreRows(_db, _db.assetReminders);
  final AppDatabase _db;
  final SingleStoreRows<$PhysicalAssetsTable, PhysicalAssetData> _assets;
  final SingleStoreRows<
    $AssetMaintenanceRecordsTable,
    AssetMaintenanceRecordData
  >
  _records;
  final SingleStoreRows<$AssetRemindersTable, AssetReminderData> _reminders;

  Future<bool> _moved(OwnerAtWrite owner) => _assets.holds(owner.ownerRef);

  Future<PhysicalAssetData?> _ownAsset(OwnerAtWrite owner, String id) async =>
      await _moved(owner)
      ? _assets.byId(owner.ownerRef, id)
      : (selectOf(_db, owner, _db.physicalAssets)
              ..where((t) => t.id.equals(id) & owner.owns(_db.physicalAssets)))
            .getSingleOrNull();

  /// Fails (nothing written) when row [id] of [table] exists for someone
  /// else, in the table or among the [records].
  Future<void> _notForeign(
    OwnerAtWrite owner,
    TableInfo<Table, dynamic> table,
    SingleStoreRows<Table, dynamic> records,
    String id,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM "${table.actualTableName}" WHERE "id" = ? AND NOT '
          '${OwnedRows.condition(table.actualTableName, owner.scope)} LIMIT 1',
          variables: [Variable.withString(id)],
          readsFrom: {table},
        )
        .get();
    if (rows.isNotEmpty || await records.othersHold(owner.ownerRef, id)) {
      throw const NotOwnedRecord();
    }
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
        if (existing == null) {
          await _notForeign(owner, _db.physicalAssets, _assets, id);
        }
        if (await _moved(owner)) {
          await _assets.replace(
            owner.ownerRef,
            row.copyWith(
              ownerRef: Value(owner.ownerRef),
              createdAt: existing == null
                  ? row.createdAt
                  : Value(existing.createdAt),
            ),
          );
          return;
        }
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
            if (await _moved(owner)) return _softDeleteMoved(owner, id, now);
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

  Future<void> _softDeleteMoved(
    OwnerAtWrite owner,
    String id,
    DateTime now,
  ) async {
    final o = owner.ownerRef;
    await _assets.update(
      o,
      id,
      PhysicalAssetsCompanion(deletedAt: Value(now)),
      deletedToo: true,
    );
    for (final r in await _records.active(o, of: id, deletedToo: true)) {
      await _records.update(
        o,
        r.id,
        AssetMaintenanceRecordsCompanion(deletedAt: Value(now)),
        deletedToo: true,
      );
    }
    for (final r in await _reminders.active(o, of: id, deletedToo: true)) {
      await _reminders.update(
        o,
        r.id,
        AssetRemindersCompanion(deletedAt: Value(now)),
        deletedToo: true,
      );
    }
  }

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
        if (await _moved(owner)) {
          if (!await _assets.update(
            owner.ownerRef,
            id,
            change,
            deletedToo: true,
          )) {
            throw const NotOwnedRecord();
          }
          return;
        }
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
        if (await _moved(owner)) {
          await _records.insert(owner.ownerRef, row);
          return;
        }
        await _db.into(_db.assetMaintenanceRecords).insert(row);
      },
    ),
  );

  /// Like [insertRecord], for a row from a file: one that no record of
  /// [owner] can hold (a day before 1970) is not refused but kept in the old
  /// store, unchanged, and answered with false (L2-229). No screen shows it.
  Future<bool> insertOrKeepRecord(
    OwnerAtWrite owner,
    AssetMaintenanceRecordsCompanion row,
  ) async {
    final kept = await _db.transaction(() async {
      if (await recordRefusal(owner, row) == null) return false;
      if (await _ownAsset(owner, row.assetId.value) == null) {
        throw const NotOwnedRecord();
      }
      await _records.keepAside(owner.ownerRef, row);
      return true;
    });
    if (kept) return false;
    if (!await insertRecord(owner, row)) throw const NotOwnedRecord();
    return true;
  }

  /// Why [row] cannot be added for [owner]; null = it can.
  Future<String?> recordRefusal(
    OwnerAtWrite owner,
    AssetMaintenanceRecordsCompanion row,
  ) async =>
      await _moved(owner) ? _records.refusalOf(owner.ownerRef, row) : null;

  /// The maintenance records of [owner] that were kept in the old store.
  Future<List<AssetMaintenanceRecordData>> keptRecords(
    OwnerAtWrite owner,
  ) async => await _moved(owner)
      ? [
          for (final r in await _records.leftBehind(owner.ownerRef))
            await _db.assetMaintenanceRecords.map(r),
        ]
      : const [];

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
          if (await _moved(owner)) {
            final before = await _records.byId(owner.ownerRef, id);
            if (before == null) throw const NotOwnedRecord();
            await _records.update(owner.ownerRef, id, change, deletedToo: true);
            return before;
          }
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
        final moved = await _moved(owner);
        final existing = moved
            ? await _reminders.byId(owner.ownerRef, id)
            : await (selectOf(_db, owner, _db.assetReminders)..where(
                    (t) => t.id.equals(id) & owner.owns(_db.assetReminders),
                  ))
                  .getSingleOrNull();
        if (existing == null) {
          await _notForeign(owner, _db.assetReminders, _reminders, id);
        }
        final kept = existing == null
            ? row
            : row.copyWith(createdAt: Value(existing.createdAt));
        if (moved) {
          await _reminders.replace(owner.ownerRef, kept);
          return;
        }
        await _db
            .into(_db.assetReminders)
            .insert(kept, mode: InsertMode.insertOrReplace);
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
        if (await _moved(owner)) {
          if (!await _reminders.update(
            owner.ownerRef,
            id,
            change,
            deletedToo: true,
          )) {
            throw const NotOwnedRecord();
          }
          return;
        }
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
