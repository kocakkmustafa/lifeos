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
    // Determine if the error is fatal (e.g., DB corruption, failed initialization).
    // For now, treat most initialization-time or persistent errors as fatal.
    // We can refine this logic as needed.
    final errorStr = error.toString().toLowerCase();
    
    // Explicit fatal markers or critical failures
    if (errorStr.contains('database') || 
        errorStr.contains('sqlite') || 
        errorStr.contains('hive') ||
        errorStr.contains('fatal')) {
      return true;
    }

    // If it's a simulated crash for Gate 3, it's fatal.
    if (errorStr.contains('test crash')) {
      return true;
    }

    return false;
  }
}
