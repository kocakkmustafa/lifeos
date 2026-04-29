import 'package:flutter/foundation.dart';

/// Runtime guard ensuring only ONE NativeDatabase instance exists app-wide.
///
/// In debug mode: triggers assertion failure on second open.
/// In release mode: logs error but does not crash.
///
/// Call [onOpen] when a DB connection is opened.
/// Call [onClose] when a DB connection is closed.
/// Call [reset] only in tests.
class DbInstanceGuard {
  static int _openCount = 0;

  /// Current number of open DB instances.
  static int get openCount => _openCount;

  /// Called when a new DB connection is being opened.
  static void onOpen() {
    _openCount++;
    if (_openCount > 1) {
      final message = '[DB GUARD] CRITICAL: Multiple DB instances detected! '
          'Count: $_openCount. This causes Drift warnings and data races.';
      if (kDebugMode) {
        debugPrint(message);
        assert(false, message);
      } else {
        // In release, log but don't crash
        debugPrint(message);
      }
    } else {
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
