/// L2-067 — the asset kind's port to the asset family of L2-042. It takes
/// the owner of the active scope once, refuses another owner and reads what
/// the asset screens read (not deleted, the owner's rows only). Its three
/// writes run inside the gate's transaction (the kind's writer calls them
/// from `gatedStoryWrite`); the journal kinds are those of the family, so an
/// undo puts the thing, or the reminder, back whole.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';

/// Another owner than the active one.
class AssetForeignOwner implements Exception {
  const AssetForeignOwner();
}

class GateAssetStoryPort implements AssetStoryPort {
  GateAssetStoryPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  OwnerAtWrite _ownerOf(String ownerRef) {
    final o = OwnerAtWrite(_scope());
    if (o.ownerRef != ownerRef) throw const AssetForeignOwner();
    return o;
  }

  Future<List<PhysicalAssetData>> _things(OwnerAtWrite o) => (selectOf(
    _db,
    o,
    _db.physicalAssets,
  )..where((t) => t.deletedAt.isNull() & o.owns(_db.physicalAssets))).get();

  @override
  Future<List<AssetThing>> things(String ownerRef) async => [
    for (final t in await _things(_ownerOf(ownerRef)))
      AssetThing(
        id: t.id,
        name: t.name,
        kind: t.kind,
        warrantyUntil: t.warrantyUntil,
      ),
  ];

  @override
  Future<List<AssetDue>> reminders(String ownerRef) async {
    final o = _ownerOf(ownerRef);
    final open = {for (final t in await _things(o)) t.id};
    final rows = await (selectOf(
      _db,
      o,
      _db.assetReminders,
    )..where((t) => t.deletedAt.isNull() & o.owns(_db.assetReminders))).get();
    return [
      for (final r in rows)
        if (open.contains(r.assetId))
          AssetDue(
            id: r.id,
            assetId: r.assetId,
            kind: r.kind,
            dueDate: r.dueDate,
            dueKm: r.dueMileageKm,
          ),
    ];
  }

  Future<PhysicalAssetData> _own(OwnerAtWrite o, String id) async {
    final t =
        await (selectOf(_db, o, _db.physicalAssets)..where(
              (t) =>
                  t.id.equals(id) &
                  t.deletedAt.isNull() &
                  o.owns(_db.physicalAssets),
            ))
            .getSingleOrNull();
    if (t == null) throw const AssetChanged();
    return t;
  }

  @override
  Future<void> createThing(
    String ownerRef,
    String id, {
    required String name,
    required String kind,
    String? purchaseDate,
    String? warrantyUntil,
  }) async {
    final o = _ownerOf(ownerRef);
    final now = _clock().toUtc();
    await _db
        .into(_db.physicalAssets)
        .insert(
          PhysicalAssetsCompanion.insert(
            id: id,
            ownerRef: Value(o.rowOwner),
            name: name,
            kind: Value(kind),
            purchaseDate: Value(purchaseDate),
            warrantyUntil: Value(warrantyUntil),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Future<void> setWarranty(String ownerRef, String assetId, String day) async {
    final o = _ownerOf(ownerRef);
    await _own(o, assetId);
    final n =
        await (updateOf(_db, o, _db.physicalAssets)
              ..where((t) => t.id.equals(assetId) & o.owns(_db.physicalAssets)))
            .write(
              PhysicalAssetsCompanion(
                warrantyUntil: Value(day),
                updatedAt: Value(_clock().toUtc()),
              ),
            );
    if (n != 1) throw const AssetChanged();
  }

  @override
  Future<void> putReminder(
    String ownerRef,
    AssetDue row, {
    required bool create,
  }) async {
    final o = _ownerOf(ownerRef);
    await _own(o, row.assetId);
    final now = _clock().toUtc();
    if (create) {
      await _db
          .into(_db.assetReminders)
          .insert(
            AssetRemindersCompanion.insert(
              id: row.id,
              assetId: row.assetId,
              kind: Value(row.kind),
              dueDate: Value(row.dueDate),
              dueMileageKm: Value(row.dueKm),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return;
    }
    final n =
        await (updateOf(_db, o, _db.assetReminders)..where(
              (t) =>
                  t.id.equals(row.id) &
                  t.assetId.equals(row.assetId) &
                  t.deletedAt.isNull() &
                  o.owns(_db.assetReminders),
            ))
            .write(
              AssetRemindersCompanion(
                dueDate: Value(row.dueDate),
                dueMileageKm: Value(row.dueKm),
                updatedAt: Value(now),
              ),
            );
    if (n != 1) throw const AssetChanged();
  }
}
