import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Service responsible for preparing encrypted database backups.
class EncryptedBackupService {
  /// Prepares the encrypted database file for export.
  /// NOTE: This currently just returns the path to the live encrypted DB.
  /// Future implementation will include creating a detached copy.
  static Future<File?> prepareExportFile() async {
    // Delegate to createDetachedCopy to avoid returning the live DB file,
    // which could be corrupted if written to during export.
    return createDetachedCopy();
  }

  /// Creates a detached copy of the encrypted database for safe export.
  static Future<File?> createDetachedCopy() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final source = File(p.join(dbFolder.path, 'lifeos_encrypted.sqlite'));
      if (!await source.exists()) return null;

      final exportDir = Directory(p.join(dbFolder.path, 'exports'));
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final exportFile = File(p.join(exportDir.path, 'lifeos_backup_$timestamp.sqlite'));
      await source.copy(exportFile.path);

      if (kDebugMode) {
        debugPrint('[Backup] Created detached copy: ${exportFile.path}');
      }
      return exportFile;
    } catch (e) {
      debugPrint('[Backup] ERROR creating detached copy: $e');
      return null;
    }
  }

  /// Lists all available backup files.
  static Future<List<File>> listBackups() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final exportDir = Directory(p.join(dbFolder.path, 'exports'));
      if (!await exportDir.exists()) return [];

      return exportDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.sqlite'))
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));
    } catch (e) {
      debugPrint('[Backup] ERROR listing backups: $e');
      return [];
    }
  }

  /// Deletes old backups, keeping only the most recent [keep] copies.
  static Future<void> pruneBackups({int keep = 5}) async {
    final backups = await listBackups();
    if (backups.length <= keep) return;

    for (final old in backups.skip(keep)) {
      try {
        await old.delete();
        debugPrint('[Backup] Pruned old backup: ${old.path}');
      } catch (_) {}
    }
  }
}
