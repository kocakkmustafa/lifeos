import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/core/services/sentry_privacy_gate.dart';

typedef SentryInit =
    Future<void> Function(FutureOr<void> Function(SentryFlutterOptions));

/// Rule 2026-10-23: native crash and hang capture follows the in-app
/// crash-reporting switch.
///
/// `beforeSend` only filters Dart-side events. The native iOS/Android
/// crash handlers write and upload their reports without passing through it;
/// the native part has the same filter of its own.
/// So Sentry, and with it every native handler, is started only after the
/// stored consent has been read as ON (after local storage opens), and it is
/// closed again when the user turns the switch off. With consent off nothing
/// is installed, so no native crash report can be recorded or sent. Errors
/// before consent is read are not reported; that trade-off is deliberate.
///
/// L2-148, L2-198: the SDK never starts the platforms' own handlers itself (see
/// `configureSentryPrivacyGates`). On Android and iOS it does not start the
/// native part at all: [apply] then asks the app's own `CrashReports`
/// (`CrashReports.kt`, `AppDelegate.swift`), which starts it with the text
/// filter among its options, sets the handler and makes no report after an OFF.
/// On macOS the SDK starts its native part, without the handler.
final class CrashReportingRuntime {
  CrashReportingRuntime._();

  static String _dsn = '';
  static String _environment = '';
  static bool _running = false;
  static Future<void> _queue = Future<void>.value();
  static bool _suspended = false;
  static int _suspensions = 0;

  @visibleForTesting
  static SentryInit? debugInit;
  @visibleForTesting
  static Future<void> Function()? debugClose;

  /// Tests only: null = Android and iOS have the app's own handler.
  @visibleForTesting
  static bool? debugHasPlatformReports;

  @visibleForTesting
  static const platformReports = MethodChannel('lifeos.crash_reports');

  /// Called once from `main` with the build's DSN. Empty DSN = never starts.
  static void configure({required String dsn, required String environment}) {
    _dsn = dsn;
    _environment = environment;
  }

  static bool get isRunning => _running;

  /// Applies [consent]: starts Sentry on the first ON, closes it on OFF.
  /// Calls are serialized, so a fast on/off/on ends in the last state.
  /// An ON asked for before or during a [suspend] is dropped.
  static Future<void> apply(bool consent) {
    // Nothing can run in a build without a DSN, so nobody waits in line.
    if (_dsn.isEmpty) return Future<void>.value();
    final asked = _suspensions;
    final next = _queue.then((_) {
      if (consent && (_suspended || asked != _suspensions)) return null;
      return _apply(consent);
    });
    _queue = next.catchError((Object _) {});
    return next;
  }

  /// Switches everything off and keeps it off until [resume]: a full erase of
  /// the device calls it before the stored consent goes. Never throws, and a
  /// plugin without an answer holds the erase no longer than [limit].
  static Future<void> suspend({
    Duration limit = const Duration(seconds: 5),
  }) async {
    _suspended = true;
    _suspensions++;
    try {
      await apply(false).timeout(limit, onTimeout: () {});
    } catch (e) {
      debugPrint('[CrashReporting] close failed: ${e.runtimeType}');
    }
  }

  /// Ends [suspend]. Starts nothing: the next [apply] decides again.
  static void resume() => _suspended = false;

  static Future<void> _apply(bool consent) async {
    if (consent && !_running) {
      await (debugInit ?? SentryFlutter.init)((options) {
        options.dsn = _dsn;
        options.environment = _environment;
        // Conservative sampling to keep quota low.
        options.tracesSampleRate = kReleaseMode ? 0.2 : 1.0;
        options.attachStacktrace = true;
        configureSentryPrivacyGates(options);
        options.autoInitializeNativeSdk = !_hasPlatformReports;
      });
      _running = true;
      await _setPlatformReports(true);
    } else if (!consent) {
      // Also when nothing runs here: the process, and with it the handler, can
      // stay when the app's screen and this Dart code are built anew.
      await _setPlatformReports(false);
      if (!_running) return;
      await (debugClose ?? Sentry.close)();
      _running = false;
    }
  }

  static bool get _hasPlatformReports =>
      debugHasPlatformReports ?? (Platform.isAndroid || Platform.isIOS);

  /// Never throws. The native part also sends what Dart reports, so without an
  /// answer to an ON nothing is sent in this run.
  static Future<void> _setPlatformReports(bool on) async {
    if (!_hasPlatformReports) return;
    try {
      await platformReports.invokeMethod<bool>('set', {
        'on': on,
        if (on) ...{'dsn': _dsn, 'environment': _environment},
      });
    } catch (e) {
      debugPrint('[CrashReporting] platform part failed: ${e.runtimeType}');
    }
  }

  @visibleForTesting
  static void debugReset() {
    _dsn = '';
    _environment = '';
    _running = false;
    _suspended = false;
    _queue = Future<void>.value();
    debugInit = null;
    debugClose = null;
    debugHasPlatformReports = null;
  }
}
