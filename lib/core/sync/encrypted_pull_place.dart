import 'package:lifeos/core/storage/hive_service.dart';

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

  /// null: the pull is complete.
  static Future<void> keep(int? change) =>
      HiveService.updateScopedMeta({kEncryptedPullAfterMetaKey: change});
}
