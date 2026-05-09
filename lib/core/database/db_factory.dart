import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';

import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/encrypted_db_migrator.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';

import 'package:lifeos/core/error/error_handler.dart';

/// Single point of DB construction for the entire app.
/// Returns a [LazyDatabase] that opens the encrypted SQLCipher DB.
LazyDatabase createAppDatabase() {
  return LazyDatabase(() async {
    return _openDatabaseWithRetry();
  });
}

Future<QueryExecutor> _openDatabaseWithRetry() async {
  int attempts = 0;
  const maxAttempts = 2;

  while (attempts < maxAttempts) {
    attempts++;
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final plaintextFile = File(p.join(dbFolder.path, 'lifeos_drift.sqlite'));
      final encryptedFile =
          File(p.join(dbFolder.path, 'lifeos_encrypted.sqlite'));

      if (Platform.isAndroid) {
        await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
      }

      // 1. Get or generate encryption key
      final key = await EncryptionKeyManager.getOrGenerateKey();

      // 2. Perform plaintext → encrypted migration if needed
      final migrator = EncryptedDbMigrator(
        plaintextFile: plaintextFile,
        encryptedFile: encryptedFile,
        encryptionKey: key,
      );
      await migrator.migrateIfNeeded();

      // 3. Set temp directory for SQLite
      final cachebase = (await getTemporaryDirectory()).path;
      sqlite3.tempDirectory = cachebase;

      // 4. Register this instance with the guard
      DbInstanceGuard.onOpen();

      // 5. Open the encrypted database
      return NativeDatabase.createInBackground(
        encryptedFile,
        setup: (db) {
          // Apply encryption key (escaped to prevent SQL injection in PRAGMA).
          db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");

          // Verify encryption in debug mode
          if (kDebugMode) {
            final result = db.select('PRAGMA cipher_version');
            if (result.isNotEmpty && result.first.isNotEmpty) {
              debugPrint('[DB] SQLCipher active: ${result.first[0]}');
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
    } catch (e, s) {
      if (attempts >= maxAttempts) {
        // Report to ErrorHandler (which will trigger GlobalErrorNotifier if fatal)
        ErrorHandler.handle(e, s);
        rethrow;
      }
      if (kDebugMode) {
        debugPrint('[DB] Open failed (attempt $attempts). Retrying... Error: $e');
      }
      // Brief delay before retry
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }
  throw Exception('Database opening failed after $maxAttempts attempts');
}
