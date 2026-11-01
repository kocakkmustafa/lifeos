import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The single authoritative list of on-disk files this app's local
/// databases can create — main Drift DB, its historical plaintext-migration
/// leftover, and the separate encrypted Brain DB (`lib/features/brain`).
///
/// Both [SecureWipeService] (corruption recovery, boot-time) and the
/// account-deletion flow (LIFEOS-P0-03, running-app-time) delete this same
/// list rather than each keeping their own — a hand-maintained list drifting
/// out of sync as the app grows is exactly the bug `HiveService
/// .clearAllUserData` had (DEFTER L-145): `SecureWipeService` had never been
/// updated for `brain.sqlite` (added later) or for the `.backup` file
/// `EncryptedDbMigrator` leaves behind after a plaintext→encrypted
/// migration.
class DatabaseFileWipe {
  DatabaseFileWipe._();

  static const List<String> fileNames = [
    'lifeos_drift.sqlite',
    'lifeos_drift.sqlite.backup',
    'lifeos_encrypted.sqlite',
    'lifeos_encrypted.sqlite-shm',
    'lifeos_encrypted.sqlite-wal',
    // lifeos-03 encrypted pre-v22 rollback point (FinanceRollbackPoint).
    'lifeos_encrypted.pre-v22.sqlite',
    'lifeos_encrypted.pre-v22.sqlite.tmp',
    'brain.sqlite',
    'brain.sqlite-shm',
    'brain.sqlite-wal',
  ];

  /// Deletes every file in [fileNames] that exists under [documentsDir]
  /// (defaults to the real app documents directory). Callers are
  /// responsible for closing any live connection to these files first —
  /// this only removes bytes from disk. Returns how many files were
  /// actually present and deleted.
  static Future<int> deleteAll({Directory? documentsDir}) async {
    final dbFolder = documentsDir ?? await getApplicationDocumentsDirectory();
    var deleted = 0;
    for (final fileName in fileNames) {
      final file = File(p.join(dbFolder.path, fileName));
      if (await file.exists()) {
        await file.delete();
        deleted++;
      }
    }
    return deleted;
  }
}
