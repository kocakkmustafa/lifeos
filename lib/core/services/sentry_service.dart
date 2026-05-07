import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Thin wrapper around Sentry initialization.
///
/// LifeOS treats crash reporting as opt-in by environment: if no
/// `SENTRY_DSN` is provided at build time via `--dart-define`, Sentry is
/// fully disabled and the app runs as a normal `runZonedGuarded` would.
///
/// Privacy posture:
/// - PII is **not** sent (`sendDefaultPii = false`).
/// - Health, finance and journal data are scoped per-user in Hive and
///   never end up in error context — repositories must not include
///   raw values in exception messages.
/// - Replay/profiling are off in this version.
class SentryService {
  SentryService._();

  static const String _dsnFromEnv =
      String.fromEnvironment('SENTRY_DSN', defaultValue: '');

  static const String _envFromBuild = String.fromEnvironment(
    'SENTRY_ENVIRONMENT',
    defaultValue: kReleaseMode ? 'production' : 'development',
  );

  static bool get isEnabled => _dsnFromEnv.isNotEmpty;

  /// Initialize Sentry and run [appRunner] inside a Sentry-aware zone.
  /// When the DSN is empty (typical for local dev), Sentry is skipped and
  /// [appRunner] runs directly.
  static Future<void> init(FutureOr<void> Function() appRunner) async {
    if (!isEnabled) {
      await appRunner();
      return;
    }
    await SentryFlutter.init(
      (options) {
        options.dsn = _dsnFromEnv;
        options.environment = _envFromBuild;
        options.tracesSampleRate = 0.1;
        options.sendDefaultPii = false;
        options.attachStacktrace = true;
        options.beforeSend = _scrubBeforeSend;
        options.debug = false;
      },
      appRunner: appRunner,
    );
  }

  /// Forward a caught error to Sentry. Safe to call when Sentry is disabled.
  static Future<void> capture(
    Object error, {
    StackTrace? stackTrace,
    String? hint,
  }) async {
    if (!isEnabled) return;
    await Sentry.captureException(
      error,
      stackTrace: stackTrace,
      hint: hint == null ? null : Hint.withMap({'context': hint}),
    );
  }

  /// Drop or scrub sensitive fields before sending the event.
  /// We clear the request body, user identifier, and reduce breadcrumbs
  /// to a minimal shape that cannot carry user content.
  static FutureOr<SentryEvent?> _scrubBeforeSend(SentryEvent event, Hint hint) {
    event.request = null;
    event.user = null;
    final breadcrumbs = event.breadcrumbs;
    if (breadcrumbs != null) {
      event.breadcrumbs = breadcrumbs
          .map((b) => Breadcrumb(
                message: b.message,
                category: b.category,
                level: b.level,
                type: b.type,
                timestamp: b.timestamp,
                // Drop free-form data — may contain user values.
              ))
          .toList();
    }
    return event;
  }
}
