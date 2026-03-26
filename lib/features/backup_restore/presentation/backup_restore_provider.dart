import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/storage/backup_models.dart';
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
        BackupRestoreController.new);

class BackupRestoreController extends AsyncNotifier<BackupRestoreState> {
  @override
  Future<BackupRestoreState> build() async {
    final meta = HiveService.readScopedMeta();
    final lastPath = meta['lastBackupPath']?.toString();
    final lastAt = meta['lastBackupAtEpochMs'];
    final lastAtEpoch = lastAt is int ? lastAt : null;
    return BackupRestoreState(
      isBusy: false,
      mode: RestoreMode.replace,
      preview: null,
      importPath: null,
      importJson: null,
      lastExportPath: lastPath,
      lastExportAtEpochMs: lastAtEpoch,
      error: null,
    );
  }

  void setMode(RestoreMode mode) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(mode: mode));
  }

  Future<void> exportBackup() async {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(isBusy: true, error: null));
    try {
      final path = await HiveService.exportBackupToFile();
      final now = DateTime.now().millisecondsSinceEpoch;
      await HiveService.updateScopedMeta({
        'lastBackupPath': path,
        'lastBackupAtEpochMs': now,
      });
      state = AsyncValue.data(
        current.copyWith(
          isBusy: false,
          lastExportPath: path,
          lastExportAtEpochMs: now,
          error: null,
        ),
      );
    } catch (error) {
      state = AsyncValue.data(
        current.copyWith(isBusy: false, error: error.toString()),
      );
      await HiveService.appendLog({
        'level': 'error',
        'tag': 'backup',
        'message': 'backup_export_failed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'error': error.toString()},
      });
    }
  }

  Future<void> loadPreviewFromPath(String path) async {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(isBusy: true, error: null));
    try {
      final file = File(path);
      final json = await file.readAsString();
      final preview = await HiveService.previewBackupFromJson(json);
      state = AsyncValue.data(
        current.copyWith(
          isBusy: false,
          preview: preview,
          importPath: path,
          importJson: json,
          error: null,
        ),
      );
    } catch (error) {
      state = AsyncValue.data(
        current.copyWith(isBusy: false, error: error.toString()),
      );
      await HiveService.appendLog({
        'level': 'error',
        'tag': 'backup',
        'message': 'backup_preview_failed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'error': error.toString(), 'path': path},
      });
    }
  }

  Future<void> restore() async {
    final current = state.asData?.value;
    if (current == null) return;
    if (current.importJson == null) {
      state = AsyncValue.data(
        current.copyWith(error: 'No backup loaded'),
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
        current.copyWith(error: 'Merge restore is not available yet'),
      );
      await HiveService.appendLog({
        'level': 'warn',
        'tag': 'backup',
        'message': 'backup_restore_merge_not_supported',
        'timestamp': DateTime.now().toIso8601String(),
      });
      return;
    }
    state = AsyncValue.data(current.copyWith(isBusy: true, error: null));
    try {
      await HiveService.restoreBackupFromJson(
        current.importJson!,
        mode: current.mode,
      );
      await MigrationRunner.ensureUpToDate();
      state = AsyncValue.data(
        current.copyWith(isBusy: false, error: null),
      );
    } catch (error) {
      state = AsyncValue.data(
        current.copyWith(isBusy: false, error: error.toString()),
      );
      await HiveService.appendLog({
        'level': 'error',
        'tag': 'backup',
        'message': 'backup_restore_failed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'error': error.toString()},
      });
    }
  }
}
