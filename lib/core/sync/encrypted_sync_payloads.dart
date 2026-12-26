/// Encrypted tombstones read from a pulled record (moved out of
/// `sync_service.dart`, which has a line limit). A tombstone is applied only
/// when its payload repeats its authenticated columns exactly.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';

/// The local tombstone of [record], or null when it is not a valid one.
Map<String, dynamic>? encryptedTombstoneOf(DecryptedSyncRecord record) {
  if (record.meta.recordType != 'tombstone' || record.meta.id.isEmpty) {
    return null;
  }
  final id = record.payload['id'];
  final entityType = record.payload['entityType'];
  final deletedAt = record.payload['deletedAtEpochMs'];
  final deviceId = record.payload['deviceId'];
  final metaDeletedAt = record.meta.deletedAt?.millisecondsSinceEpoch;
  final metaUpdatedAt = record.meta.updatedAt.millisecondsSinceEpoch;
  if (id != record.meta.id ||
      entityType is! String ||
      !kSupportedTombstoneEntityTypes.contains(entityType) ||
      deletedAt is! int ||
      deletedAt != metaUpdatedAt ||
      deletedAt != metaDeletedAt ||
      deviceId != record.meta.deviceId) {
    return null;
  }
  return <String, dynamic>{
    'id': id,
    'entityType': entityType,
    'deletedAtEpochMs': deletedAt,
    'deviceId': deviceId,
  };
}

const Set<String> kSupportedTombstoneEntityTypes = <String>{
  'tracker',
  'category',
  'entry',
  'tracker_entry',
  'category_entry',
  'plan',
  'tracker_plan',
  'category_plan',
};

/// [entityType] = [kSupportedTombstoneEntityTypes] üyesi.
String tombstonedBoxOf(String entityType) => switch (entityType) {
  'tracker' || 'category' => TrackerSyncGateWriter.trackers,
  'plan' || 'tracker_plan' || 'category_plan' => TrackerSyncGateWriter.plans,
  _ => TrackerSyncGateWriter.entries,
};

/// The record kind of a box of [TrackerSyncGateWriter].
String kindOfTrackerBox(String box) => switch (box) {
  TrackerSyncGateWriter.trackers => 'tracker',
  TrackerSyncGateWriter.plans => 'plan',
  _ => 'entry',
};

/// This device holds a deletion of [id] that is not older than the version
/// of the server: the record does not come back before the deletion is sent.
bool isDeletedHere(
  String id,
  int remoteUpdated,
  String remoteDeviceId,
  Map<String, dynamic> remote,
) {
  final mark = HiveService.readTombstone(id);
  if (mark == null) return false;
  return orderAgainst(
        EncryptedSyncVersion(
          updatedAt: DateTime.fromMillisecondsSinceEpoch(
            remoteUpdated,
            isUtc: true,
          ),
          deviceId: remoteDeviceId,
          payload: remote,
        ),
        mark,
        'deletedAtEpochMs',
      ) <=
      0;
}

/// Artı: [remote] yerel satırı yener (satır yoksa da); 0: aynı sürüm.
int orderAgainst(
  EncryptedSyncVersion remote,
  Map<String, dynamic>? local,
  String timestampKey,
) {
  if (local == null) return 1;
  // A damaged row has no time of its own: any version of the server wins.
  final stamp = local[timestampKey];
  final at = stamp is int ? stamp : 0;
  final current = EncryptedSyncVersion(
    updatedAt: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
    deviceId: local['deviceId'] as String? ?? '',
    payload: local,
  );
  return compareEncryptedSyncVersions(remote, current);
}
