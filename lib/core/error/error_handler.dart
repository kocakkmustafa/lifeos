import 'package:flutter/foundation.dart';
import 'package:lifeos/core/error/global_error_notifier.dart';

/// Centralized error handling service.
class ErrorHandler {
  static void handle(Object error, StackTrace? stack) {
    if (kDebugMode) {
      debugPrint('🛑 [ErrorHandler] Captured Error: $error');
      debugPrint(stack?.toString());
    }

    // In a real app, we would log this to a service like Sentry or Firebase Crashlytics.
    // Here we use the existing AppHealthLogger indirectly or just print.

    final isFatal = _isFatal(error);
    if (isFatal) {
      GlobalErrorNotifier.notifyFatal();
    }
  }

  static bool _isFatal(Object error) {
    final errorStr = error.toString().toLowerCase();

    // These are transient startup errors, NOT fatal:
    if (errorStr.contains('box not found') ||
        errorStr.contains('hive.openbox') ||
        errorStr.contains('_isinitialized') ||
        errorStr.contains('supabase')) {
      return false;
    }

    // Truly fatal: DB corruption, SQLite errors. "database is locked" passes on
    // its own; the fatal screen would offer erasing for it (L2-013-R1).
    if (errorStr.contains('sqlite') && errorStr.contains('corrupt') ||
        errorStr.contains('fatal')) {
      return true;
    }

    // Simulated crash for testing
    if (errorStr.contains('test crash')) {
      return true;
    }

    return false;
  }
}
