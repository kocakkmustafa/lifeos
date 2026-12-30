import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_read_place.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/encrypted_sync_sender.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';

/// What one pull has seen on the server.
final class SyncPullSnapshot {
  bool hadUnreadableEncryptedRows = false;
  bool waitsForUpdate = false; // rows of a newer app (L2-132)
  bool pullGoesOn = false; // after an interruption

  /// Where this pull began; null: it reads everything.
  EncryptedReadPlace? place;
  bool placeForgotten = false; // until this run is complete

  /// Up to where the next run knows everything; null: it reads everything.
  int? readUpTo;

  /// Whether [remoteEncryptedIds] are all ids of the server, not only those
  /// that arrived.
  bool hasAllIds = true;

  /// The ids that arrived in this pull, also of rows that were refused.
  final arrived = <String>{};

  /// The records that got their version from a plain row in this pull.
  final fromPlain = <String>{};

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

  /// Before [page] is applied. Rows that were refused stay ahead of the place.
  void sawPage(EncryptedSyncPage page) {
    final ids = [
      ...page.records.map((r) => r.meta.id),
      ...page.failedRowIds,
      ...page.newerFormat.keys,
    ];
    remoteEncryptedIds.addAll(ids);
    arrived.addAll(ids);
    final refused = page.firstRefused;
    if (refused != null) _firstRefused ??= refused;
  }

  int? _firstRefused;

  /// The pull is complete up to [lastChange]. [refusedBefore]: an earlier part
  /// of it refused rows whose numbers are not known here.
  void pullEnded(int lastChange, {required bool refusedBefore}) {
    final refused = _firstRefused;
    readUpTo = refusedBefore
        ? place?.after
        : refused == null
        ? lastChange
        : refused - 1;
  }

  /// Whether the server has [record] as it is here, as far as this run did not
  /// read it: known from the last complete run and untouched since.
  bool isKnownThere(SyncSendRecord record) =>
      !arrived.contains(record.id) &&
      !fromPlain.contains(record.id) &&
      (place?.has(record) ?? false);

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
