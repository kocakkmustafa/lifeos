import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/diagnostics/diagnostics_bundle.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class DiagnosticsState {
  final bool isBusy;
  final String? lastPath;
  final AppFailure? error;

  const DiagnosticsState({
    required this.isBusy,
    required this.lastPath,
    required this.error,
  });

  DiagnosticsState copyWith({
    bool? isBusy,
    String? lastPath,
    AppFailure? error,
  }) {
    return DiagnosticsState(
      isBusy: isBusy ?? this.isBusy,
      lastPath: lastPath ?? this.lastPath,
      error: error,
    );
  }
}

/// Test seam: bundle üretici. Varsayılan davranış [buildDiagnosticsBundle].
final diagnosticsBundleBuilderProvider =
    Provider<Future<DiagnosticsBundle> Function()>(
      (ref) =>
          () => buildDiagnosticsBundle(),
    );

/// Test seam: dışa aktarma yolu. Varsayılan davranış [diagnosticsExportPath].
final diagnosticsExportPathProvider = Provider<String? Function()>(
  (ref) => diagnosticsExportPath,
);

final diagnosticsProvider =
    NotifierProvider<DiagnosticsController, DiagnosticsState>(
      DiagnosticsController.new,
    );

class DiagnosticsController extends Notifier<DiagnosticsState> {
  @override
  DiagnosticsState build() {
    return const DiagnosticsState(isBusy: false, lastPath: null, error: null);
  }

  Future<String?> exportBundle() async {
    if (state.isBusy) return null;
    state = state.copyWith(isBusy: true, error: null);
    try {
      final bundle = await ref.read(diagnosticsBundleBuilderProvider)();
      final path = ref.read(diagnosticsExportPathProvider)();
      if (path == null) {
        await HiveService.appendLog({
          'level': 'error',
          'tag': 'diagnostics',
          'message': 'diagnostics_bundle_failed',
          'timestamp': DateTime.now().toIso8601String(),
          'data': {'error': 'export_not_supported'},
        });
        state = state.copyWith(
          isBusy: false,
          error: const ValidationFailure(
            cause: 'Export supported on macOS for now.',
          ),
        );
        return null;
      }
      final file = File(path);
      await file.writeAsString(bundle.toJson());
      await HiveService.appendLog({
        'level': 'info',
        'tag': 'diagnostics',
        'message': 'diagnostics_bundle_exported',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'path': path,
          'countLogs': (bundle.data['healthLogs']?['count'] ?? 0),
          'countConflicts': (bundle.data['conflictAudits']?['count'] ?? 0),
        },
      });
      state = state.copyWith(isBusy: false, lastPath: path);
      return path;
    } catch (error, stackTrace) {
      await HiveService.appendLog({
        'level': 'error',
        'tag': 'diagnostics',
        'message': 'diagnostics_bundle_failed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'error': error.toString()},
      });
      if (kDebugMode) {
        debugPrint('Diagnostics export failed: $error');
        debugPrint(stackTrace.toString());
      }
      state = state.copyWith(
        isBusy: false,
        error: appFailureFrom(error, stackTrace),
      );
      return null;
    }
  }
}
