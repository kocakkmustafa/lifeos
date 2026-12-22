import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/health/logging_policy.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';

/// Crash-reporting (Sentry) opt-in toggle — default OFF until the user
/// explicitly enables it. ON means the R3 consent record is current AND the
/// local flag is set ([crashReportingAllowed], LIFE-155); the record is the
/// consent evidence, the flag in app_meta is the actuator. Enforced both at
/// event time (`beforeSend`/`beforeSendTransaction`) and at init time via
/// `enableAutoSessionTracking` (see `sentry_privacy_gate.dart`).
final crashReportingEnabledProvider =
    NotifierProvider<CrashReportingEnabledNotifier, bool>(
      CrashReportingEnabledNotifier.new,
    );

class CrashReportingEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    // Rebuilds whenever a consent decision is recorded.
    ref.watch(consentSnapshotProvider);
    ref.watch(consentAccountIdProvider); // sahip değişimi
    try {
      return crashReportingAllowed();
    } catch (_) {
      return false;
    }
  }

  /// The toggle is the R3 consent action: ON records a grant (text version,
  /// time, screen), OFF records the withdrawal. The consent service then sets
  /// the local flag and starts / closes the native handlers. If the record
  /// cannot be stored nothing changes (reporting stays as it was).
  Future<void> setEnabled(bool value) async {
    // Compared with the last request, not only with the state: a quick
    // "on, off" must not drop the "off" while the "on" is still being saved.
    if (_requested.isEmpty ? state == value : _requested.last == value) return;
    _requested.add(value);
    try {
      await _apply(value);
    } finally {
      _requested.removeAt(0);
    }
  }

  /// Decisions in progress, oldest first (the consent service runs them in
  /// this order).
  final _requested = <bool>[];

  Future<void> _apply(bool value) async {
    final service = ref.read(consentServiceProvider);
    final result = value
        ? await service.grant(
            ConsentPurpose.crashReport,
            source: 'settings.privacy',
          )
        : await service.withdraw(
            ConsentPurpose.crashReport,
            source: 'settings.privacy',
          );
    if (!result.changed || !ref.mounted) return;
    state = crashReportingAllowed();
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
