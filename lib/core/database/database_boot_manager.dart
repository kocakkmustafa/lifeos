import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/core/migration/migration_orchestrator.dart';
import 'package:lifeos/core/migration/migration_journal.dart';

enum DbBootStatus {
  idle,
  loading,
  migrating,
  success,
  failedKeyMissing,
  failedCipherMismatch,
  failedCorruption,
  failedMigration,
  failedNativeError,

  /// v2 L-098: Hive/anahtar katmanı açılamadı (şifreleme anahtarı okunamadı,
  /// kutu kilidi çözülemedi vb.). Kullanıcı verisi diskte BOZULMAMIŞ olarak
  /// durur — uygulama bilerek açılmaz, kurtarma ekranı gösterilir.
  failedStorageInit,
  failedUnknown,
}

/// Orchestrates the startup sequence for the encrypted database.
///
/// Boot sequence:
/// 1. Check if plaintext→encrypted migration is needed
/// 2. If yes, run [MigrationOrchestrator] (with journal-based crash recovery)
/// 3. Open the encrypted DB and verify with SELECT 1
class DatabaseBootManager {
  static DbBootStatus _status = DbBootStatus.idle;
  static Object? _lastError;
  static MigrationOrchestrator? _orchestrator;

  static DbBootStatus get status => _status;

  static final _opened = Completer<void>();

  /// Completes when the database has opened for the first time, also after a
  /// retry, however long it takes. Never completes with an error.
  static Future<void> get opened => _opened.future;
  static Object? get lastError => _lastError;

  /// The active migration orchestrator (non-null during migration).
  /// Use [orchestrator.progressStream] to drive the migration UI.
  static MigrationOrchestrator? get orchestrator => _orchestrator;

  /// Attempts to initialize the database.
  ///
  /// 1. Runs plaintext→encrypted migration if needed (resumable).
  /// 2. Opens the DB and verifies with SELECT 1.
  static Future<DbBootStatus> bootstrap(AppDatabase db) async {
    _status = DbBootStatus.loading;
    _lastError = null;
    if (kDebugMode) debugPrint('[Boot] DB Bootstrap started...');

    try {
      // ── Step 1: Run migration if needed ──
      if (await MigrationOrchestrator.needsMigration() ||
          await MigrationJournal.exists()) {
        _status = DbBootStatus.migrating;
        if (kDebugMode) debugPrint('[Boot] Migration needed — starting...');

        _orchestrator = MigrationOrchestrator();
        try {
          final didMigrate = await _orchestrator!.run();
          if (kDebugMode && didMigrate) {
            debugPrint('[Boot] Migration completed successfully.');
          }
        } on MigrationFailedException catch (e) {
          _lastError = e;
          _status = DbBootStatus.failedMigration;
          debugPrint('[Boot] Migration FAILED: $e');
          return _status;
        } finally {
          _orchestrator?.dispose();
          _orchestrator = null;
        }
      }

      // ── Step 2: Verify DB opens correctly ──
      await db.customSelect('SELECT 1').getSingle();

      // ── Step 3: Normalize onboarding state ──
      try {
        final onboardingRepo = OnboardingRepository(db);
        await onboardingRepo.normalize();
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[Boot] Onboarding normalize warning: $e');
        }
        // Non-fatal — continue boot
      }

      _status = DbBootStatus.success;
      if (!_opened.isCompleted) _opened.complete();
      if (kDebugMode) debugPrint('[Boot] DB Bootstrap success.');
      return _status;
    } catch (e) {
      _lastError = e;
      final errorStr = e.toString().toLowerCase();

      if (errorStr.contains('file is not a database') ||
          errorStr.contains('file is encrypted or is not a database')) {
        _status = DbBootStatus.failedCipherMismatch;
      } else if (errorStr.contains('io error') ||
          errorStr.contains('disk i/o error')) {
        _status = DbBootStatus.failedCorruption;
      } else if (errorStr.contains('sqlite3_key') ||
          errorStr.contains('not found')) {
        _status = DbBootStatus.failedNativeError;
      } else {
        _status = DbBootStatus.failedUnknown;
      }

      debugPrint('[Boot] DB Bootstrap FAILED: $_status | Error: $e');
      return _status;
    }
  }
}
