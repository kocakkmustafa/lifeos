import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';

/// Account meta key of [SyncPullRefusals].
const String kSyncPullRefusalsMetaKey = 'syncPullRefusals';

/// L2-132: how many rows of the last pull were not applied, per answer. Only
/// numbers and kinds; the rows stay on the server.
final class SyncPullRefusals {
  SyncPullRefusals([
    Map<String, int>? newerFormat,
    this.unreadable = 0,
    this.notYours = false,
  ]) : newerFormat = newerFormat ?? {};

  factory SyncPullRefusals.read() {
    final raw = HiveService.readScopedMeta()[kSyncPullRefusalsMetaKey];
    if (raw is! Map) return SyncPullRefusals();
    final newer = raw['newerFormat'];
    final unreadable = raw['unreadable'];
    return SyncPullRefusals(
      {
        if (newer is Map)
          for (final e in newer.entries)
            if (e.key is String && e.value is int)
              e.key as String: e.value as int,
      },
      unreadable is int ? unreadable : 0,
      raw['notYours'] == true,
    );
  }

  /// Per kind; a kind this app does not know counts as [otherKind].
  final Map<String, int> newerFormat;
  int unreadable;

  /// The server answered with a row of another account: the whole pull ended
  /// there. Gone with the next complete pull.
  final bool notYours;

  static const String otherKind = 'other';

  int get newerFormatCount => newerFormat.values.fold(0, (sum, n) => sum + n);

  int get count => newerFormatCount + unreadable + (notYours ? 1 : 0);

  static Future<void> recordNotYours() {
    final last = SyncPullRefusals.read();
    return HiveService.updateScopedMeta({
      kSyncPullRefusalsMetaKey: SyncPullRefusals(
        last.newerFormat,
        last.unreadable,
        true,
      ).toMeta(),
    });
  }

  void addPage(EncryptedSyncPage page) {
    unreadable += page.failedRowIds.length;
    for (final kind in page.newerFormat.values) {
      final known = SyncRecordFormat.knownVersions.containsKey(kind);
      newerFormat.update(
        known ? kind : otherKind,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
  }

  /// A pull that went on after an interruption saw only the later rows: never
  /// fewer than the pull before it counted.
  SyncPullRefusals atLeast(SyncPullRefusals other) {
    int larger(int a, int b) => a > b ? a : b;
    return SyncPullRefusals({
      for (final kind in {...newerFormat.keys, ...other.newerFormat.keys})
        kind: larger(newerFormat[kind] ?? 0, other.newerFormat[kind] ?? 0),
    }, larger(unreadable, other.unreadable));
  }

  Map<String, Object> toMeta() => {
    'newerFormat': newerFormat,
    'unreadable': unreadable,
    if (notYours) 'notYours': true,
  };
}
