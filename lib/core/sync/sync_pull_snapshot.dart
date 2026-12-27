import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_sender.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';

/// What one pull has seen on the server.
final class SyncPullSnapshot {
  bool hadUnreadableEncryptedRows = false;
  bool waitsForUpdate = false; // rows of a newer app (L2-132)
  bool pullGoesOn = false; // after an interruption

  /// Bu çekimde uygulanan girdiler.
  final pulledEntries = <String>{};

  /// Şifreli tablodaki tüm kimlikler (diriltme koruması için).
  final remoteEncryptedIds = <String>{};

  /// The ids of the plain rows an older app version stored (L2-133).
  final plainIds = <String>{};

  /// Bu çekimin okuduğu sürümler: aynısı yeniden sorulmaz (L2-131).
  final pulledVersions = PulledVersions();

  /// Sunucuda tombstone olan kimlikler ("yeniden eşitle" için).
  final remoteTombstoneIds = <String>{};

  /// Whether the plain version of [at] says nothing new: this device has it, or
  /// the encrypted record is there and left neither a row nor a deletion here.
  /// Then it cannot be read yet, and the older version would be shown instead.
  /// A plain edit after a deletion is weighed against that deletion (L2-133).
  bool plainIsKnown(String kind, String id, int at) =>
      SyncConflicts.hasVersion(kind, id, at) ||
      (remoteEncryptedIds.contains(id) &&
          HiveService.readTombstone(id) == null &&
          (kind == 'tracker'
                  ? HiveService.readTracker(id)
                  : HiveService.readEntry(id)) ==
              null);
}
