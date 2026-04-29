import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/health/logging_policy.dart';
import 'package:lifeos/core/storage/hive_service.dart';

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
