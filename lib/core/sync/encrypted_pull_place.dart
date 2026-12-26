import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_pull_refusals.dart';

/// Hesap kapsamlı meta anahtarı: yarıda kalan çekimin uyguladığı son
/// `change_seq`. Çekim bitince boşalır; sonraki çekim yine baştan başlar.
const String kEncryptedPullAfterMetaKey = 'encryptedPullAfter';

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

  static Future<void> keep(int change) =>
      HiveService.updateScopedMeta({kEncryptedPullAfterMetaKey: change});

  /// The pull is complete up to [lastChange]. [whole] false: it went on after
  /// an interruption and saw only the rest of the refused rows.
  static Future<void> finish(
    int lastChange,
    SyncPullRefusals refused, {
    required bool whole,
  }) {
    final all = whole ? refused : refused.atLeast(SyncPullRefusals.read());
    return HiveService.updateScopedMeta({
      kEncryptedPullAfterMetaKey: null,
      // An unreadable row was not seen: once it can be read, its version is
      // still one that another device wrote since.
      if (all.unreadable == 0) kSyncSeenChangeMetaKey: lastChange,
      kSyncPullRefusalsMetaKey: all.toMeta(),
    });
  }
}
