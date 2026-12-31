/// L2-067 — the Drift writes of the asset kind of the story slice (a thing,
/// its warranty date, one reminder). Called only inside the apply step of a
/// journaled gate write (`gatedStoryWrite` of the kind's writer), with the
/// owner the port took once; the asset family of L2-042 reads and restores
/// them for undo. L2-229: for an owner handed over to the record store they
/// go there, and only there.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/thing_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';

/// The thing or reminder is not the owner's (any more).
class AssetRowGone implements Exception {
  const AssetRowGone();
}

class AssetStoryWrites {
  AssetStoryWrites(this._db)
    : _rows = ThingRows(_db),
      _things = SingleStoreRows(_db, _db.physicalAssets),
      _reminders = SingleStoreRows(_db, _db.assetReminders);
  final AppDatabase _db;
  final ThingRows _rows;
  final SingleStoreRows<$PhysicalAssetsTable, PhysicalAssetData> _things;
  final SingleStoreRows<$AssetRemindersTable, AssetReminderData> _reminders;

  Future<bool> _moved(OwnerAtWrite o) => _things.holds(o.ownerRef);

  Future<void> _own(OwnerAtWrite o, String id) async {
    if (await _rows.thing(o, id) == null) throw const AssetRowGone();
  }

  Future<void> createThing(
    OwnerAtWrite o,
    String id, {
    required String name,
    required String kind,
    required DateTime now,
    String? purchaseDate,
    String? warrantyUntil,
  }) async {
    final moved = await _moved(o);
    final row = PhysicalAssetsCompanion.insert(
      id: id,
      ownerRef: Value(moved ? o.ownerRef : o.rowOwner),
      name: name,
      kind: Value(kind),
      purchaseDate: Value(purchaseDate),
      warrantyUntil: Value(warrantyUntil),
      createdAt: now,
      updatedAt: now,
    );
    if (moved) {
      await _things.insert(o.ownerRef, row);
    } else {
      await _db.into(_db.physicalAssets).insert(row);
    }
  }

  Future<void> setWarranty(
    OwnerAtWrite o,
    String assetId,
    String day,
    DateTime now,
  ) async {
    await _writeThing(
      o,
      assetId,
      PhysicalAssetsCompanion(warrantyUntil: Value(day), updatedAt: Value(now)),
    );
  }

  /// A new reminder [id], or ([create] false) the due of that reminder.
  Future<void> putReminder(
    OwnerAtWrite o, {
    required String id,
    required String assetId,
    required String kind,
    required DateTime now,
    required bool create,
    String? dueDate,
    double? dueKm,
  }) async {
    await _own(o, assetId);
    if (create) {
      final row = AssetRemindersCompanion.insert(
        id: id,
        assetId: assetId,
        kind: Value(kind),
        dueDate: Value(dueDate),
        dueMileageKm: Value(dueKm),
        createdAt: now,
        updatedAt: now,
      );
      if (await _moved(o)) {
        await _reminders.insert(o.ownerRef, row);
      } else {
        await _db.into(_db.assetReminders).insert(row);
      }
      return;
    }
    final due = AssetRemindersCompanion(
      dueDate: Value(dueDate),
      dueMileageKm: Value(dueKm),
      updatedAt: Value(now),
    );
    if (await _moved(o)) {
      final done = await _reminders.update(
        o.ownerRef,
        id,
        due,
        when: (r) => r.assetId == assetId,
      );
      if (!done) throw const AssetRowGone();
      return;
    }
    final n =
        await (updateOf(_db, o, _db.assetReminders)..where(
              (t) =>
                  t.id.equals(id) &
                  t.assetId.equals(assetId) &
                  t.deletedAt.isNull() &
                  o.owns(_db.assetReminders),
            ))
            .write(due);
    if (n != 1) throw const AssetRowGone();
  }

  Future<void> _writeThing(
    OwnerAtWrite o,
    String id,
    PhysicalAssetsCompanion change,
  ) async {
    await _own(o, id);
    if (await _moved(o)) {
      if (!await _things.update(o.ownerRef, id, change)) {
        throw const AssetRowGone();
      }
      return;
    }
    final n =
        await (updateOf(_db, o, _db.physicalAssets)
              ..where((t) => t.id.equals(id) & o.owns(_db.physicalAssets)))
            .write(change);
    if (n != 1) throw const AssetRowGone();
  }

  Future<void> _writeReminder(
    OwnerAtWrite o,
    String id,
    AssetRemindersCompanion change,
  ) async {
    if (await _moved(o)) {
      if (!await _reminders.update(o.ownerRef, id, change)) {
        throw const AssetRowGone();
      }
      return;
    }
    final n =
        await (updateOf(_db, o, _db.assetReminders)..where(
              (t) =>
                  t.id.equals(id) &
                  t.deletedAt.isNull() &
                  o.owns(_db.assetReminders),
            ))
            .write(change);
    if (n != 1) throw const AssetRowGone();
  }

  /// L2-080 — the told values of the owner's standing thing [id]; cost,
  /// serial number, mileage and the rest stay.
  Future<void> amendThing(
    OwnerAtWrite o,
    String id, {
    required String name,
    required String kind,
    required String? purchaseDate,
    required String? warrantyUntil,
    required DateTime now,
  }) => _writeThing(
    o,
    id,
    PhysicalAssetsCompanion(
      name: Value(name),
      kind: Value(kind),
      purchaseDate: Value(purchaseDate),
      warrantyUntil: Value(warrantyUntil),
      updatedAt: Value(now),
    ),
  );

  /// A maintenance record or a reminder of thing [id] stands.
  Future<bool> inUse(OwnerAtWrite o, String id) async =>
      (await _rows.servicesOf(o, id)).isNotEmpty ||
      (await _rows.reminders(o, of: id)).isNotEmpty;

  /// Marks the owner's standing thing [id] deleted.
  Future<void> removeThing(OwnerAtWrite o, String id, DateTime now) =>
      _writeThing(
        o,
        id,
        PhysicalAssetsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );

  /// Kind and due of the owner's standing reminder [id] of thing [assetId].
  Future<void> amendReminder(
    OwnerAtWrite o, {
    required String id,
    required String assetId,
    required String kind,
    required String? dueDate,
    required double? dueKm,
    required DateTime now,
  }) async {
    await _own(o, assetId);
    await _writeReminder(
      o,
      id,
      AssetRemindersCompanion(
        kind: Value(kind),
        dueDate: Value(dueDate),
        dueMileageKm: Value(dueKm),
        updatedAt: Value(now),
      ),
    );
  }

  /// Marks the owner's standing reminder [id] deleted.
  Future<void> removeReminder(OwnerAtWrite o, String id, DateTime now) =>
      _writeReminder(
        o,
        id,
        AssetRemindersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
}
