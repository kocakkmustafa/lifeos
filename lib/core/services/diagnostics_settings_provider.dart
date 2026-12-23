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
    // Only what is stored, never a request that is still being saved.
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
    // Per account: another account's pending decision says nothing about ours.
    final account = ref.read(consentAccountIdProvider);
    final pending = _requested.where((r) => r.$1 == account).lastOrNull?.$2;
    var wanted = value;
    if (pending == null) {
      if (state == value) return;
    } else if (pending == value) {
      // The switch still shows "off" while an "on" is being saved: the second
      // tap undoes it. Any other repeat asks for nothing new; an "off" never
      // turns into a grant.
      if (!value || state) return;
      wanted = false;
    }
    _requested.add((account, wanted));
    try {
      await _apply(wanted);
    } finally {
      _requested.removeAt(0);
      if (ref.mounted) ref.invalidateSelf();
    }
  }

  /// Decisions in progress, oldest first (the consent service runs them in
  /// this order).
  final _requested = <(String?, bool)>[];

  Future<void> _apply(bool value) async {
    final service = ref.read(consentServiceProvider);
    value
        ? await service.grant(
            ConsentPurpose.crashReport,
            source: 'settings.privacy',
          )
        : await service.withdraw(
            ConsentPurpose.crashReport,
            source: 'settings.privacy',
          );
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
