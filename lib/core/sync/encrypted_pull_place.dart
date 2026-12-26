import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_pull_refusals.dart';

/// Hesap kapsamlı meta anahtarı: yarıda kalan çekimin uyguladığı son
/// `change_seq`. Çekim bitince boşalır; sonraki çekim yine baştan başlar.
const String kEncryptedPullAfterMetaKey = 'encryptedPullAfter';

/// What the pages before that place refused; empty with it.
const String kEncryptedPullRefusedMetaKey = 'encryptedPullRefused';

/// Where an interrupted encrypted pull goes on, in the open account.
abstract final class EncryptedPullPlace {
  static int read() {
    final saved = HiveService.readScopedMeta()[kEncryptedPullAfterMetaKey];
    return saved is int ? saved : 0;
  }

  /// Rows of a pull that could not be read: how many and which, no content.
  static Future<void> logSkipped(List<String> ids) => HiveService.appendLog({
    'level': 'warn',
    'tag': 'encrypted_sync',
    'message': 'undecryptable_rows_skipped',
    'timestamp': DateTime.now().toIso8601String(),
    'data': {'count': ids.length, 'ids': ids},
  });

  static Future<void> keep(int change, SyncPullRefusals refused) =>
      HiveService.updateScopedMeta({
        kEncryptedPullAfterMetaKey: change,
        kEncryptedPullRefusedMetaKey: refused.toMeta(),
      });

  /// The refusals a pull that goes on at [after] starts with.
  static SyncPullRefusals refusedBefore(int after) => after == 0
      ? SyncPullRefusals()
      : SyncPullRefusals.fromMeta(
          HiveService.readScopedMeta()[kEncryptedPullRefusedMetaKey],
        );

  /// The pull is complete up to [lastChange]; [all]: what it refused.
  static Future<void> finish(int lastChange, SyncPullRefusals all) {
    return HiveService.updateScopedMeta({
      kEncryptedPullAfterMetaKey: null,
      kEncryptedPullRefusedMetaKey: null,
      // An unreadable row was not seen: once it can be read, its version is
      // still one that another device wrote since.
      if (all.unreadable == 0) kSyncSeenChangeMetaKey: lastChange,
      kSyncPullRefusalsMetaKey: all.toMeta(),
    });
  }
}
