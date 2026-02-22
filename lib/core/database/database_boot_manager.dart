import 'package:flutter/foundation.dart';
import '../../data/database/app_database.dart';
import 'encryption_key_manager.dart';

enum DbBootStatus {
  idle,
  loading,
  success,
  failedKeyMissing,
  failedCipherMismatch,
  failedCorruption,
  failedNativeError,
  failedUnknown,
}

/// Orchestrates the startup sequence for the encrypted database.
class DatabaseBootManager {
  static DbBootStatus _status = DbBootStatus.idle;
  static Object? _lastError;

  static DbBootStatus get status => _status;
  static Object? get lastError => _lastError;

  /// Attempts to initialize the database and catches specific failure modes.
  static Future<DbBootStatus> bootstrap(AppDatabase db) async {
    _status = DbBootStatus.loading;
    if (kDebugMode) debugPrint('[Boot] DB Bootstrap started...');

    try {
      // Trigger a simple query to force the LazyDatabase to open
      await db.customSelect('SELECT 1').getSingle();
      
      _status = DbBootStatus.success;
      if (kDebugMode) debugPrint('[Boot] DB Bootstrap success.');
      return _status;
    } catch (e) {
      _lastError = e;
      final errorStr = e.toString().toLowerCase();
      
      if (errorStr.contains('file is not a database') || errorStr.contains('file is encrypted or is not a database')) {
        _status = DbBootStatus.failedCipherMismatch;
      } else if (errorStr.contains('io error') || errorStr.contains('disk i/o error')) {
        _status = DbBootStatus.failedCorruption;
      } else if (errorStr.contains('sqlite3_key') || errorStr.contains('not found')) {
        // Technically SQLCipher might be missing or key function failed
        _status = DbBootStatus.failedNativeError;
      } else {
        _status = DbBootStatus.failedUnknown;
      }
      
      debugPrint('[Boot] DB Bootstrap FAILED: $_status | Error: $e');
      return _status;
    }
  }
}
