import 'package:flutter/foundation.dart';
import 'package:lifeos/core/error/global_error_notifier.dart';

/// Centralized error handling service.
class ErrorHandler {
  /// Sentry DSN, injected at build time via `--dart-define=SENTRY_DSN=...`.
  /// When empty (v1.0 default), Sentry forwarding is disabled.
  /// To enable in v1.1+: add `sentry_flutter` to pubspec, follow docs/SENTRY_SETUP.md.
  static const String _sentryDsn =
      String.fromEnvironment('SENTRY_DSN', defaultValue: '');

  static bool get _sentryEnabled => _sentryDsn.isNotEmpty;

  static void handle(Object error, StackTrace? stack) {
    if (kDebugMode) {
      debugPrint('🛑 [ErrorHandler] Captured Error: $error');
      debugPrint(stack?.toString());
    }

    // Forward to crash tracking when configured. The hook is intentionally
    // no-op in v1.0 so app ships without a Sentry dependency. See
    // docs/SENTRY_SETUP.md for the v1.1+ activation flow.
    if (_sentryEnabled) {
      // ignore: dead_code
      _forwardToSentry(error, stack);
    }

    final isFatal = _isFatal(error);
    if (isFatal) {
      GlobalErrorNotifier.notifyFatal();
    }
  }

  /// v1.1+ entry point: replace this body with `Sentry.captureException(...)`
  /// after adding `sentry_flutter` to pubspec and initializing in main.dart.
  // ignore: unused_element
  static void _forwardToSentry(Object error, StackTrace? stack) {
    // Intentionally empty: v1.0 ships without Sentry SDK to keep binary size lean.
    // Activation steps live in docs/SENTRY_SETUP.md.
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

    // Truly fatal: DB corruption, SQLite errors
    if (errorStr.contains('database is locked') ||
        errorStr.contains('sqlite') && errorStr.contains('corrupt') ||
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
