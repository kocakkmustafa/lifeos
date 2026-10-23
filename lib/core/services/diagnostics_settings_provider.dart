import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/health/logging_policy.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';

/// Crash-reporting (Sentry) opt-in toggle — default OFF until the user
/// explicitly enables it. Persisted in app_meta; enforced both at event time
/// (`beforeSend`/`beforeSendTransaction`) and at init time via
/// `enableAutoSessionTracking` (see `sentry_privacy_gate.dart`).
final crashReportingEnabledProvider =
    NotifierProvider<CrashReportingEnabledNotifier, bool>(
      CrashReportingEnabledNotifier.new,
    );

class CrashReportingEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    try {
      return HiveService.readCrashReportingEnabled();
    } catch (_) {
      return false;
    }
  }

  Future<void> setEnabled(bool value) async {
    if (state == value) return;
    await HiveService.writeCrashReportingEnabled(value);
    state = value;
    // Native crash handlers follow the switch: start on ON, close on OFF.
    await CrashReportingRuntime.apply(value);
  }
}

final diagnosticsVerbosityProvider =
    NotifierProvider<DiagnosticsVerbosityNotifier, LogVerbosity>(
      DiagnosticsVerbosityNotifier.new,
    );

class DiagnosticsVerbosityNotifier extends Notifier<LogVerbosity> {
  @override
  LogVerbosity build() {
    try {
      return HiveService.readDiagnosticsVerbosity();
    } catch (_) {
      return LogVerbosity.normal;
    }
  }

  Future<void> setVerbosity(LogVerbosity value) async {
    if (state == value) return;
    if (value == LogVerbosity.quiet && state != LogVerbosity.quiet) {
      await HiveService.appendLog({
        'level': 'info',
        'tag': 'diagnostics',
        'message': 'diagnostics_verbosity_changed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'verbosity': value.name},
      });
    }
    await HiveService.writeDiagnosticsVerbosity(value);
    state = value;
    if (value != LogVerbosity.quiet) {
      await HiveService.appendLog({
        'level': 'info',
        'tag': 'diagnostics',
        'message': 'diagnostics_verbosity_changed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'verbosity': value.name},
      });
    }
  }
}
