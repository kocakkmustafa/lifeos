/// L2-067 — the asset kind's port to the asset family of L2-042. It takes
/// the owner of the active scope once, refuses another owner and reads what
/// the asset screens read (not deleted, the owner's rows only). Its three
/// writes run inside the gate's transaction (the kind's writer calls them
/// from `gatedStoryWrite`); the journal kinds are those of the family, so an
/// undo puts the thing, or the reminder, back whole.
library;

import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/thing_rows.dart';
import 'package:lifeos/data/repositories/write/asset_story_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';

/// Another owner than the active one.
class AssetForeignOwner implements Exception {
  const AssetForeignOwner();
}

class GateAssetStoryPort implements AssetStoryPort, AssetRowStory {
  GateAssetStoryPort(
    AppDatabase db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _rows = ThingRows(db),
       _writes = AssetStoryWrites(db),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final ThingRows _rows;
  final AssetStoryWrites _writes;
  final String Function() _scope;
  final DateTime Function() _clock;

  OwnerAtWrite _ownerOf(String ownerRef) {
    final o = OwnerAtWrite(_scope());
    if (o.ownerRef != ownerRef) throw const AssetForeignOwner();
    return o;
  }

  @override
  Future<List<AssetThing>> things(String ownerRef) async => [
    for (final t in await _rows.things(_ownerOf(ownerRef)))
      AssetThing(
        id: t.id,
        name: t.name,
        kind: t.kind,
        warrantyUntil: t.warrantyUntil,
        purchaseDate: t.purchaseDate,
      ),
  ];

  @override
  Future<List<AssetDue>> reminders(String ownerRef) async {
    final o = _ownerOf(ownerRef);
    final open = {for (final t in await _rows.things(o)) t.id};
    return [
      for (final r in await _rows.reminders(o))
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

  @override
  Future<void> createThing(
    String ownerRef,
    String id, {
    required String name,
    required String kind,
    String? purchaseDate,
    String? warrantyUntil,
  }) => _writes.createThing(
    _ownerOf(ownerRef),
    id,
    name: name,
    kind: kind,
    now: _clock().toUtc(),
    purchaseDate: purchaseDate,
    warrantyUntil: warrantyUntil,
  );

  @override
  Future<void> setWarranty(String ownerRef, String assetId, String day) =>
      _writes.setWarranty(_ownerOf(ownerRef), assetId, day, _clock().toUtc());

  @override
  Future<void> putReminder(
    String ownerRef,
    AssetDue row, {
    required bool create,
  }) => _writes.putReminder(
    _ownerOf(ownerRef),
    id: row.id,
    assetId: row.assetId,
    kind: row.kind,
    now: _clock().toUtc(),
    create: create,
    dueDate: row.dueDate,
    dueKm: row.dueKm,
  );

  @override
  Future<void> amendThing(String ownerRef, AssetThing row) =>
      _writes.amendThing(
        _ownerOf(ownerRef),
        row.id,
        name: row.name,
        kind: row.kind,
        purchaseDate: row.purchaseDate,
        warrantyUntil: row.warrantyUntil,
        now: _clock().toUtc(),
      );

  @override
  Future<bool> thingInUse(String ownerRef, String id) =>
      _writes.inUse(_ownerOf(ownerRef), id);

  @override
  Future<void> removeThing(String ownerRef, String id) async {
    final o = _ownerOf(ownerRef);
    if (await _writes.inUse(o, id)) throw const AssetInUse();
    await _writes.removeThing(o, id, _clock().toUtc());
  }

  @override
  Future<void> amendReminder(String ownerRef, AssetDue row) =>
      _writes.amendReminder(
        _ownerOf(ownerRef),
        id: row.id,
        assetId: row.assetId,
        kind: row.kind,
        dueDate: row.dueDate,
        dueKm: row.dueKm,
        now: _clock().toUtc(),
      );

  @override
  Future<void> removeReminder(String ownerRef, String id) =>
      _writes.removeReminder(_ownerOf(ownerRef), id, _clock().toUtc());
}
