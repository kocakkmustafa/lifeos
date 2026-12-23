import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/core/services/sentry_privacy_gate.dart';

typedef SentryInit =
    Future<void> Function(FutureOr<void> Function(SentryFlutterOptions));

/// Owner rule 2026-10-23: native crash and hang capture follows the in-app
/// crash-reporting switch.
///
/// `beforeSend` only filters Dart-side events. The native iOS/Android
/// crash handlers write and upload their reports without passing through it.
/// So Sentry, and with it every native handler, is started only after the
/// stored consent has been read as ON (after local storage opens), and it is
/// closed again when the user turns the switch off. With consent off nothing
/// is installed, so no native crash report can be recorded or sent. Errors
/// before consent is read are not reported; that trade-off is deliberate.
///
/// L2-148: the platform handlers whose reports carry an unfiltered error text
/// are off even with consent ON (see `configureSentryPrivacyGates`).
final class CrashReportingRuntime {
  CrashReportingRuntime._();

  static String _dsn = '';
  static String _environment = '';
  static bool _running = false;
  static Future<void> _queue = Future<void>.value();

  @visibleForTesting
  static SentryInit? debugInit;
  @visibleForTesting
  static Future<void> Function()? debugClose;

  /// Called once from `main` with the build's DSN. Empty DSN = never starts.
  static void configure({required String dsn, required String environment}) {
    _dsn = dsn;
    _environment = environment;
  }

  static bool get isRunning => _running;

  /// Applies [consent]: starts Sentry on the first ON, closes it on OFF.
  /// Calls are serialized, so a fast on/off/on ends in the last state.
  static Future<void> apply(bool consent) {
    final next = _queue.then((_) => _apply(consent));
    _queue = next.catchError((Object _) {});
    return next;
  }

  static Future<void> _apply(bool consent) async {
    if (_dsn.isEmpty) return;
    if (consent && !_running) {
      await (debugInit ?? SentryFlutter.init)((options) {
        options.dsn = _dsn;
        options.environment = _environment;
        // Conservative sampling to keep quota low.
        options.tracesSampleRate = kReleaseMode ? 0.2 : 1.0;
        options.attachStacktrace = true;
        configureSentryPrivacyGates(options);
      });
      _running = true;
    } else if (!consent && _running) {
      await (debugClose ?? Sentry.close)();
      _running = false;
    }
  }

  @visibleForTesting
  static void debugReset() {
    _dsn = '';
    _environment = '';
    _running = false;
    _queue = Future<void>.value();
    debugInit = null;
    debugClose = null;
  }
}
