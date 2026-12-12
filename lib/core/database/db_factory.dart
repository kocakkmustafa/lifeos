import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/encrypted_db_migrator.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encrypted_migration_guard.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';

import 'package:lifeos/core/error/error_handler.dart';

/// Current Drift schema version (AppDatabase.schemaVersion); lives here so the
/// pre-open migration guard can know the target without importing Drift.
const appSchemaVersion = 24;

/// Single point of DB construction for the entire app.
/// Returns a [LazyDatabase] that opens the encrypted SQLCipher DB.
LazyDatabase createAppDatabase({required DbInstanceRegistration registration}) {
  return OpenFailureTolerantLazyDatabase(() async {
    return _openDatabaseWithRetry(registration);
  });
}

/// Açılış sonucu: `opened` yalnız açıcı bir yürütücü döndürdüyse true; `error`
/// açıcının fırlattığı hatanın KENDİSİdir.
class _OpenOutcome {
  bool opened = false;
  Object? error;
}

/// LIFE-229 A bulgusu: drift `LazyDatabase.close()` açılışı başarısız olmuş
/// örneği kapatırken önbellekli açılış hatasını yeniden fırlatır (anahtarı
/// yitik telefonda `LocalDataKeyMissingException`, geçici depo hatasında
/// `PlatformException`). Sıfırlama (`PrivateDataResources.closeAll`) ve sağlayıcı
/// yok edilirken kapatma bu yüzden düşüyordu.
///
/// Burada YALNIZ şu durum yutulur: hiç yürütücü açılmadı (`opened == false`) VE
/// fırlayan, açıcının kendi hatasıyla AYNI nesne. Kapatılacak açık kaynak yoktur.
/// Açılmış bir veri tabanının kapatma hatası ve başka her hata yine fırlar.
///
/// YENİ-11: [GuardedLazyDatabase]i genişletir; göç koruması (`ensureOpen`
/// sonrası yedeği bitirme ya da başarısız açılışta geri alma) korunur. Açıcı
/// hiç yürütücü açmadan düştüyse kapatma yutulur, kapatılacak tutamak yoktur;
/// koruma bu durumda yedeği hemen geri koyar.
class OpenFailureTolerantLazyDatabase extends GuardedLazyDatabase {
  OpenFailureTolerantLazyDatabase(DatabaseOpener opener)
    : this._(opener, _OpenOutcome());

  OpenFailureTolerantLazyDatabase._(DatabaseOpener opener, this._outcome)
    : super(() async {
        try {
          final executor = await opener();
          _outcome.opened = true;
          return executor;
        } catch (error) {
          _outcome.error = error;
          rethrow;
        }
      });

  final _OpenOutcome _outcome;

  @override
  Future<void> close() async {
    try {
      await super.close();
    } catch (error) {
      if (!_outcome.opened && identical(error, _outcome.error)) return;
      rethrow;
    }
  }
}

Future<QueryExecutor> _openDatabaseWithRetry(
  DbInstanceRegistration registration,
) async {
  int attempts = 0;
  const maxAttempts = 2;

  while (attempts < maxAttempts) {
    attempts++;
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final plaintextFile = File(p.join(dbFolder.path, 'lifeos_drift.sqlite'));
      final encryptedFile = File(
        p.join(dbFolder.path, FinanceRollbackPoint.mainFileName),
      );

      // 1. Get or generate encryption key. LIFE-142: a non-empty encrypted file
      // with no recorded key must never get a freshly minted key.
      final key = await EncryptionKeyManager.getOrGenerateKey(
        encryptedDataPresent:
            encryptedFile.existsSync() && encryptedFile.lengthSync() > 0,
      );

      // 2. Perform plaintext → encrypted migration if needed
      final migrator = EncryptedDbMigrator(
        plaintextFile: plaintextFile,
        encryptedFile: encryptedFile,
        encryptionKey: key,
      );
      await migrator.migrateIfNeeded();

      // 2b. lifeos-03: before the v22 finance owner migration first runs,
      // take and verify an encrypted rollback point with no connection open.
      // If it cannot be made, do not open (and so not migrate): fail closed.
      FinanceRollbackPoint.ensureBeforeOwnerMigration(
        mainDb: encryptedFile,
        key: key,
      );

      // 2c. YENI-11: generic encrypted backup + quick_check/foreign_key_check
      // before ANY schema upgrade; finished by GuardedLazyDatabase.ensureOpen.
      EncryptedMigrationGuard.pending = EncryptedMigrationGuard.prepare(
        mainDb: encryptedFile,
        key: key,
        targetVersion: appSchemaVersion,
      );

      // 3. Set temp directory for SQLite
      final cachebase = (await getTemporaryDirectory()).path;
      sqlite3.tempDirectory = cachebase;

      // 4. Register this instance with the guard
      registration.onOpen();

      // 5. Open the encrypted database
      try {
        return NativeDatabase.createInBackground(
          encryptedFile,
          setup: (db) {
            // SQLite3MultipleCiphers (sqlite3mc) — select the SQLCipher scheme and
            // its v4 KDF/page layout BEFORE the key so existing stock-SQLCipher-v4
            // databases (written by the old sqlcipher_flutter_libs stack) open
            // transparently. These pragmas are a no-op on a plain SQLite build.
            db.execute("PRAGMA cipher = 'sqlcipher'");
            db.execute('PRAGMA legacy = 4');

            // Apply encryption key (escaped to prevent SQL injection in PRAGMA).
            db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");

            // Verify encryption in debug mode. Under sqlite3mc, `PRAGMA cipher`
            // echoes the active scheme (non-empty ⇒ encryption engaged). sqlite3
            // 3.x rows are column-name maps, so read the first value positionally
            // via `rows` (List<List<Object?>>) rather than Row's String index.
            if (kDebugMode) {
              final rows = db.select('PRAGMA cipher').rows;
              final scheme = (rows.isNotEmpty && rows.first.isNotEmpty)
                  ? rows.first.first?.toString()
                  : null;
              if (scheme != null && scheme.isNotEmpty) {
                debugPrint('[DB] SQLCipher (sqlite3mc) active: $scheme');
              } else {
                debugPrint('[DB] WARNING: SQLCipher NOT active!');
              }
            }

            // WAL mode for better concurrent performance
            db.execute('PRAGMA journal_mode = WAL');
            // FK enforcement at connection level
            db.execute('PRAGMA foreign_keys = ON');
          },
        );
      } catch (_) {
        registration.rollbackOpen();
        rethrow;
      }
    } on LocalDataKeyMissingException {
      // Retrying cannot help and must not hide the real cause from the
      // recovery screen. Nothing was written (no key, no file change).
      rethrow;
    } catch (e, s) {
      if (attempts >= maxAttempts) {
        // Report to ErrorHandler (which will trigger GlobalErrorNotifier if fatal)
        ErrorHandler.handle(e, s);
        rethrow;
      }
      if (kDebugMode) {
        debugPrint(
          '[DB] Open failed (attempt $attempts). Retrying... Error: $e',
        );
      }
      // Brief delay before retry
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }
  throw Exception('Database opening failed after $maxAttempts attempts');
}
