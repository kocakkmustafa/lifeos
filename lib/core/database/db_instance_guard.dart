import 'package:flutter/foundation.dart';

/// Tracks reservations for the canonical app database, not every SQLite
/// connection (migration helpers and Brain databases are intentionally separate).
///
/// In debug mode: triggers assertion failure on second open.
/// In release mode: logs error but does not crash.
///
/// Call [onOpen] when a DB connection is opened.
/// Call [onClose] when a DB connection is closed.
/// Call [reset] only in tests.
class DbInstanceGuard {
  static int _openCount = 0;

  /// Current number of registered canonical database instances.
  static int get openCount => _openCount;

  /// Called when a new DB connection is being opened.
  static void onOpen() {
    final nextCount = _openCount + 1;
    if (nextCount > 1) {
      final message =
          '[DB GUARD] CRITICAL: Multiple DB instances detected! '
          'Count: $nextCount. This causes Drift warnings and data races.';
      if (kDebugMode) {
        debugPrint(message);
        assert(false, message);
      } else {
        // In release, log but don't crash
        debugPrint(message);
      }
    }
    // A rejected debug acquisition must not leave a ghost registration.
    _openCount = nextCount;
    if (_openCount == 1) {
      if (kDebugMode) {
        debugPrint('[DB GUARD] DB instance opened. Count: $_openCount');
      }
    }
  }

  /// Called when a DB connection is closed.
  static void onClose() {
    _openCount--;
    if (kDebugMode) {
      debugPrint('[DB GUARD] DB instance closed. Count: $_openCount');
    }
    if (_openCount < 0) {
      _openCount = 0;
      if (kDebugMode) {
        debugPrint('[DB GUARD] WARNING: Close called more times than open.');
      }
    }
  }

  /// Reset counter — only for use in tests.
  @visibleForTesting
  static void reset() {
    _openCount = 0;
  }
}

/// One lazy app database owns one registration. A test/migration connection
/// without a registration can never decrement another database's count.
class DbInstanceRegistration {
  bool _registered = false;
  bool _disposed = false;

  void onOpen() {
    if (_disposed) throw StateError('Database registration is closed.');
    if (_registered) return;
    DbInstanceGuard.onOpen();
    _registered = true;
  }

  /// Factory construction failed before returning an executor. Retrying the
  /// same owner is allowed; only its own reservation is rolled back.
  void rollbackOpen() {
    if (!_registered) return;
    DbInstanceGuard.onClose();
    _registered = false;
  }

  /// Call only after the owning executor has completed close successfully.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    rollbackOpen();
  }
}
