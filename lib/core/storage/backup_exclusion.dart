import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// LIFE-142: the plain JSON files in `Documents/lifeos_backups/` must not ride
/// along into the user's iCloud / Finder device backup, where the encrypted
/// database's key is not (a plain copy of the data would sit next to a
/// protected app).
///
/// iOS marks the folder with `NSURLIsExcludedFromBackupKey`; files inside
/// inherit it. Android needs nothing here: `allowBackup="false"` and the XML
/// rules already close the app's backup (AndroidManifest.xml).
///
/// This does NOT delete anything and does NOT change what is written. It only
/// sets a flag. Old iCloud backups taken before the flag cannot be reached
/// from the app.
class BackupExclusion {
  BackupExclusion._();

  static const MethodChannel _channel = MethodChannel(
    'lifeos.backup.exclusion',
  );

  /// Test seam: the same channel the app uses.
  @visibleForTesting
  static MethodChannel get debugChannel => _channel;

  static bool _isIos(String? operatingSystem) =>
      (operatingSystem ?? Platform.operatingSystem) == 'ios';

  /// Marks [documents]/lifeos_backups as excluded from the device backup.
  /// Returns true when the flag is set (or not needed on this platform /
  /// nothing to mark yet), false when iOS refused. Never throws: a failing
  /// flag must not block the user's own export; the caller logs the result.
  static Future<bool> applyTo(
    Directory documents, {
    String? operatingSystem,
  }) async {
    if (!_isIos(operatingSystem)) return true;
    final root = BackupLifecycle.managedDirectory(documents);
    if (p.basename(root.path) != 'lifeos_backups') return false;
    try {
      // Never follow a substituted link out of Documents.
      final type = await FileSystemEntity.type(root.path, followLinks: false);
      if (type == FileSystemEntityType.notFound) return true;
      if (type != FileSystemEntityType.directory) return false;
      final ok = await _channel.invokeMethod<bool>('exclude', {
        'path': root.path,
      });
      return ok == true;
    } on PlatformException catch (error) {
      debugPrint('[BackupExclusion] iOS refused: ${error.code}');
      return false;
    } on MissingPluginException {
      return false;
    } catch (error) {
      // Documented contract: never throws into the user's export.
      debugPrint('[BackupExclusion] unexpected: ${error.runtimeType}');
      return false;
    }
  }

  /// Read-back for the device test: true when the folder carries the flag.
  static Future<bool?> isApplied(
    Directory documents, {
    String? operatingSystem,
  }) async {
    if (!_isIos(operatingSystem)) return null;
    final root = BackupLifecycle.managedDirectory(documents);
    try {
      return await _channel.invokeMethod<bool>('isExcluded', {
        'path': root.path,
      });
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
