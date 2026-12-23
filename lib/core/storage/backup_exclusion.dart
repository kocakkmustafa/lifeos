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
/// inherit it. L2-026: the readable main database of versions before the
/// encryption, and the copy they set aside, get the same flag. Android needs
/// nothing here: `allowBackup="false"` and the XML rules, which leave out every
/// storage area of the app, close backup and device transfer.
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

  /// Readable files next to the folder (see AppDelegate.swift, same list).
  static const List<String> _openDatabaseFiles = [
    'lifeos_drift.sqlite',
    'lifeos_drift.sqlite-wal',
    'lifeos_drift.sqlite-shm',
    'lifeos_drift.sqlite.backup',
  ];

  static bool _isIos(String? operatingSystem) =>
      (operatingSystem ?? Platform.operatingSystem) == 'ios';

  /// Marks [documents]/lifeos_backups as excluded from the device backup.
  /// Returns true when the flag is set (or not needed on this platform /
  /// nothing to mark yet), false when iOS refused. Never throws: a failing
  /// flag must not block the user's own export.
  static Future<bool> applyTo(
    Directory documents, {
    String? operatingSystem,
  }) async {
    if (!_isIos(operatingSystem)) return true;
    final root = BackupLifecycle.managedDirectory(documents);
    if (p.basename(root.path) != 'lifeos_backups') return false;
    var done = await _exclude(root.path, FileSystemEntityType.directory);
    for (final name in _openDatabaseFiles) {
      final path = p.join(documents.path, name);
      done = await _exclude(path, FileSystemEntityType.file) && done;
    }
    return done;
  }

  /// L2-026: the app's two data folders (databases, boxes, copies made by a
  /// migration or a restore) stay out of the iOS device backup. Preferences
  /// and the widget's shared values lie elsewhere and are not covered. The native
  /// side knows the two data folders itself and repeats this whenever the app
  /// goes to the background, because a file that is made new can lose the flag.
  static Future<bool> applyToAppData({String? operatingSystem}) async {
    if (!_isIos(operatingSystem)) return true;
    return _invoke('excludeAppData');
  }

  static Future<bool> _exclude(String path, FileSystemEntityType kind) async {
    try {
      // Never follow a substituted link out of Documents.
      final type = await FileSystemEntity.type(path, followLinks: false);
      if (type == FileSystemEntityType.notFound) return true;
      if (type != kind) return false;
    } on FileSystemException {
      return false;
    }
    return _invoke('exclude', {'path': path});
  }

  static Future<bool> _invoke(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<bool>(method, arguments) == true;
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
