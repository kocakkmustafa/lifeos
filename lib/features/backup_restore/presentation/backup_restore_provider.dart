import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class BackupRestoreState {
  final bool isBusy;
  final RestoreMode mode;
  final BackupPreview? preview;
  final String? importPath;
  final String? importJson;
  final String? lastExportPath;
  final int? lastExportAtEpochMs;
  final String? error;

  const BackupRestoreState({
    required this.isBusy,
    required this.mode,
    required this.preview,
    required this.importPath,
    required this.importJson,
    required this.lastExportPath,
    required this.lastExportAtEpochMs,
    required this.error,
  });

  BackupRestoreState copyWith({
    bool? isBusy,
    RestoreMode? mode,
    BackupPreview? preview,
    String? importPath,
    String? importJson,
    String? lastExportPath,
    int? lastExportAtEpochMs,
    String? error,
  }) {
    return BackupRestoreState(
      isBusy: isBusy ?? this.isBusy,
      mode: mode ?? this.mode,
      preview: preview ?? this.preview,
      importPath: importPath ?? this.importPath,
      importJson: importJson ?? this.importJson,
      lastExportPath: lastExportPath ?? this.lastExportPath,
      lastExportAtEpochMs: lastExportAtEpochMs ?? this.lastExportAtEpochMs,
      error: error,
    );
  }
}

final backupRestoreControllerProvider =
    AsyncNotifierProvider<BackupRestoreController, BackupRestoreState>(
      BackupRestoreController.new,
    );

class BackupRestoreController extends AsyncNotifier<BackupRestoreState> {
  BackupOperation? _operation;

  @override
  BackupRestoreState build() {
    void reset() => state = AsyncValue.data(_emptyState());
    BackupLifecycle.changes.addListener(reset);
    ref.onDispose(() => BackupLifecycle.changes.removeListener(reset));
    ref.onDispose(() => _operation?.cancel());
    if (BackupLifecycle.isWiping) return _emptyState();
    final meta = HiveService.readScopedMeta();
    final lastPath = meta['lastBackupPath']?.toString();
    final lastAt = meta['lastBackupAtEpochMs'];
    final lastAtEpoch = lastAt is int ? lastAt : null;
    final initial = BackupRestoreState(
      isBusy: false,
      mode: RestoreMode.replace,
      preview: null,
      importPath: null,
      importJson: null,
      lastExportPath: lastPath,
      lastExportAtEpochMs: lastAtEpoch,
      error: null,
    );
    if (lastPath == null ||
        !HiveService.canResolveBackupHistoryPath(lastPath)) {
      return initial;
    }
    // Acquire the account lifetime before scheduling the asynchronous read.
    // Keeping build synchronous prevents a late build result from undoing a
    // synchronous scope/wipe reset in Riverpod.
    final operation = BackupLifecycle.begin();
    _operation = operation;
    unawaited(
      Future<void>.microtask(() => _refreshHistoryPath(lastPath, operation)),
    );
    return initial.copyWith(isBusy: true);
  }

  Future<void> _refreshHistoryPath(
    String path,
    BackupOperation operation,
  ) async {
    try {
      final resolved = await HiveService.resolveBackupHistoryPath(
        path,
        operation: operation,
      );
      operation.checkCurrent();
      final current = state.requireValue;
      state = AsyncValue.data(
        current.copyWith(isBusy: false, lastExportPath: resolved),
      );
    } on BackupOperationCancelled {
      // Scope/wipe/disposal already revoked publication of this account's data.
    } catch (_) {
      if (!operation.isCurrent) return;
      // History remains history when the file is missing or cannot be checked.
      // Loading its preview still reports the actual IO error to the user.
      state = AsyncValue.data(state.requireValue.copyWith(isBusy: false));
    } finally {
      operation.close();
      if (identical(_operation, operation)) _operation = null;
    }
  }

  BackupRestoreState _emptyState() => BackupRestoreState(
    isBusy: BackupLifecycle.isWiping,
    mode: RestoreMode.replace,
    preview: null,
    importPath: null,
    importJson: null,
    lastExportPath: null,
    lastExportAtEpochMs: null,
    error: null,
  );

  void setMode(RestoreMode mode) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(mode: mode));
  }

  Future<void> _operate(
    String failureMessage,
    Future<void> Function(BackupOperation operation, BackupRestoreState current)
    action,
  ) async {
    final current = state.asData?.value;
    if (current == null || current.isBusy || BackupLifecycle.isWiping) return;
    final operation = BackupLifecycle.begin();
    _operation = operation;
    state = AsyncValue.data(current.copyWith(isBusy: true, error: null));
    try {
      await action(operation, current);
    } on BackupOperationCancelled {
      // The lifecycle listener already erased the previous account's state.
    } catch (error) {
      if (!operation.isCurrent) return;
      state = AsyncValue.data(
        current.copyWith(isBusy: false, error: error.toString()),
      );
      await HiveService.appendLog({
        'level': 'error',
        'tag': 'backup',
        'message': failureMessage,
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'error': error.toString()},
      });
    } finally {
      operation.close();
      if (identical(_operation, operation)) _operation = null;
    }
  }

  Future<void> exportBackup() =>
      _operate('backup_export_failed', (operation, current) async {
        final path = await HiveService.exportBackupToFile(operation: operation);
        operation.checkCurrent();
        final now = DateTime.now().millisecondsSinceEpoch;
        await HiveService.updateScopedMeta({
          'lastBackupPath': path,
          'lastBackupAtEpochMs': now,
        });
        operation.checkCurrent();
        state = AsyncValue.data(
          current.copyWith(
            isBusy: false,
            lastExportPath: path,
            lastExportAtEpochMs: now,
            error: null,
          ),
        );
      });

  Future<void> loadPreviewFromPath(
    String path,
  ) => _operate('backup_preview_failed', (operation, current) async {
    final recordedPath = HiveService.readScopedMeta()['lastBackupPath']
        ?.toString();
    final resolvedPath = path == recordedPath || path == current.lastExportPath
        ? await HiveService.resolveBackupHistoryPath(path, operation: operation)
        : path;
    operation.checkCurrent();
    final file = File(resolvedPath);
    final json = await file.readAsString();
    operation.checkCurrent();
    final preview = await HiveService.previewBackupFromJson(json);
    operation.checkCurrent();
    state = AsyncValue.data(
      current.copyWith(
        isBusy: false,
        preview: preview,
        importPath: resolvedPath,
        importJson: json,
        error: null,
      ),
    );
  });

  Future<void> restore() => _operate('backup_restore_failed', (
    operation,
    current,
  ) async {
    if (current.importJson == null) {
      state = AsyncValue.data(
        current.copyWith(isBusy: false, error: 'No backup loaded'),
      );
      await HiveService.appendLog({
        'level': 'warn',
        'tag': 'backup',
        'message': 'backup_restore_missing_json',
        'timestamp': DateTime.now().toIso8601String(),
      });
      return;
    }
    if (current.mode == RestoreMode.merge) {
      state = AsyncValue.data(
        current.copyWith(
          isBusy: false,
          error: 'Merge restore is not available yet',
        ),
      );
      await HiveService.appendLog({
        'level': 'warn',
        'tag': 'backup',
        'message': 'backup_restore_merge_not_supported',
        'timestamp': DateTime.now().toIso8601String(),
      });
      return;
    }
    await HiveService.restoreBackupFromJson(
      current.importJson!,
      mode: current.mode,
      operation: operation,
    );
    operation.checkCurrent();
    await MigrationRunner.ensureUpToDate(checkCurrent: operation.checkCurrent);
    operation.checkCurrent();
    state = AsyncValue.data(current.copyWith(isBusy: false, error: null));
  });
}
