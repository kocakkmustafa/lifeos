/// L2-229 — the standing things of one owner with their services and
/// reminders, for every screen, notice and question that reads them: from the
/// record store once the owner was handed over, else from the old tables.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';

class ThingRows {
  ThingRows(this._db)
    : _things = SingleStoreRows(_db, _db.physicalAssets),
      _services = SingleStoreRows(_db, _db.assetMaintenanceRecords),
      _reminders = SingleStoreRows(_db, _db.assetReminders);

  final AppDatabase _db;
  final SingleStoreRows<$PhysicalAssetsTable, PhysicalAssetData> _things;
  final SingleStoreRows<
    $AssetMaintenanceRecordsTable,
    AssetMaintenanceRecordData
  >
  _services;
  final SingleStoreRows<$AssetRemindersTable, AssetReminderData> _reminders;

  /// Every thing, by its name with [byName].
  Future<List<PhysicalAssetData>> things(
    OwnerAtWrite o, {
    bool byName = false,
  }) async {
    if (await _things.holds(o.ownerRef)) {
      return _things.active(o.ownerRef, by: byName ? 'name' : null);
    }
    final rows = selectOf(_db, o, _db.physicalAssets)
      ..where((t) => t.deletedAt.isNull());
    if (byName) rows.orderBy([(t) => OrderingTerm(expression: t.name)]);
    return rows.get();
  }

  Future<PhysicalAssetData?> thing(OwnerAtWrite o, String id) async {
    if (await _things.holds(o.ownerRef)) {
      final row = await _things.byId(o.ownerRef, id);
      return row?.deletedAt == null ? row : null;
    }
    return (selectOf(
      _db,
      o,
      _db.physicalAssets,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// The services and costs of the thing [thingId], newest day first; with
  /// [day] only those of that day.
  Future<List<AssetMaintenanceRecordData>> servicesOf(
    OwnerAtWrite o,
    String thingId, {
    String? day,
  }) async {
    if (await _services.holds(o.ownerRef)) {
      return _services.active(
        o.ownerRef,
        of: thingId,
        day: day,
        by: 'date',
        descending: true,
      );
    }
    final rows = selectOf(_db, o, _db.assetMaintenanceRecords)
      ..where((t) => t.assetId.equals(thingId) & t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      ]);
    if (day != null) rows.where((t) => t.date.equals(day));
    return rows.get();
  }

  /// Every reminder, or those of the thing [of].
  Future<List<AssetReminderData>> reminders(
    OwnerAtWrite o, {
    String? of,
  }) async {
    if (await _reminders.holds(o.ownerRef)) {
      return _reminders.active(o.ownerRef, of: of);
    }
    final rows = selectOf(_db, o, _db.assetReminders)
      ..where((t) => t.deletedAt.isNull());
    if (of != null) rows.where((t) => t.assetId.equals(of));
    return rows.get();
  }
}
