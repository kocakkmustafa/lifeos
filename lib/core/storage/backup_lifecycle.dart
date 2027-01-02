import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/core/services/scope_service.dart';

/// A backup operation lost its account/device lifetime. Unlike an ordinary
/// export IO error, this must also abort the restore taking a safety export.
final class BackupOperationCancelled implements Exception {
  const BackupOperationCancelled();

  @override
  String toString() => 'Backup operation is no longer current';
}

final class BackupOperation {
  BackupOperation._(this._revision);

  final int _revision;
  final _finished = Completer<void>();
  bool _cancelled = false;

  bool get isCurrent =>
      !_cancelled &&
      !_finished.isCompleted &&
      !BackupLifecycle.isWiping &&
      _revision == BackupLifecycle.revision;

  void checkCurrent() {
    if (!isCurrent) throw const BackupOperationCancelled();
  }

  /// Revokes publication without releasing the wipe's drain barrier early.
  void cancel() => _cancelled = true;

  void close() {
    if (_finished.isCompleted) return;
    BackupLifecycle._active.remove(this);
    _finished.complete();
  }
}

/// Owns backup lifetimes independently of a screen/provider instance. Wipes
/// invalidate first, drain existing readers/writers, and only then delete.
/// A nested safety export shares the restore's operation rather than waiting
/// for itself on a second queue.
abstract final class BackupLifecycle {
  static final _changes = ValueNotifier<int>(0);
  static final _erasureChanges = ValueNotifier<int>(0);
  static final _active = <BackupOperation>{};
  static var _revision = 0;
  static var _pendingWipes = 0;
  static var _listening = false;
  static Future<void> _wipeTail = Future<void>.value();

  static void _listenToScope() {
    if (_listening) return;
    _listening = true;
    ScopeService.changes.addListener(_invalidate);
  }

  static void _invalidate() {
    _revision++;
    _changes.value++;
  }

  static int get revision {
    _listenToScope();
    return _revision;
  }

  static Listenable get changes {
    _listenToScope();
    return _changes;
  }

  static bool get isWiping => _pendingWipes != 0;

  /// The scope of every pending wipe; null erases the whole phone.
  static final _wipedScopes = <String?>[];

  /// Whether a pending wipe takes the data of [scope]: its own, or all.
  static bool erases(String scope) =>
      _wipedScopes.any((wiped) => wiped == null || wiped == scope);

  static var _restores = 0;
  static var _restoreRevision = 0;

  /// Whether a backup file is being put in place of the records now.
  static bool get isRestoring => _restores != 0;

  /// Another number with every restore that began. A sync run compares it: what
  /// it has read and sent says nothing about the rows of the file.
  static int get restoreRevision => _restoreRevision;

  /// [run] for the restore of a backup file: a sync run that is going on ends,
  /// and none starts before the restore is over.
  static Future<T> restore<T>(
    Future<T> Function(BackupOperation operation) action, {
    BackupOperation? operation,
  }) async {
    _restores++;
    _restoreRevision++;
    try {
      return await run(action, operation: operation);
    } finally {
      _restores--;
    }
  }

  /// Explicit erasure only. Ordinary account changes retain device-local data.
  static int get erasureRevision => _erasureChanges.value;
  static ValueListenable<int> get erasureChanges => _erasureChanges;

  /// Testler arası sızıntıyı keser: önceki testin (ölü) sağlayıcı kapsamından
  /// kalan açık işlemler sonraki testin silmesini sonsuza dek bekletir.
  @visibleForTesting
  static void debugResetForTesting() {
    _active.clear();
    _pendingWipes = 0;
    _wipedScopes.clear();
    _restores = 0;
    _wipeTail = Future<void>.value();
  }

  static BackupOperation begin() {
    _listenToScope();
    if (isWiping) throw const BackupOperationCancelled();
    final operation = BackupOperation._(_revision);
    _active.add(operation);
    return operation;
  }

  static Future<T> run<T>(
    Future<T> Function(BackupOperation operation) action, {
    BackupOperation? operation,
  }) async {
    final lease = operation ?? begin();
    try {
      lease.checkCurrent();
      final result = await action(lease);
      lease.checkCurrent();
      return result;
    } finally {
      if (operation == null) lease.close();
    }
  }

  /// [scope]: only the data of this account (or of the guest area) goes.
  static Future<T> wipe<T>(Future<T> Function() action, {String? scope}) {
    _listenToScope();
    // Synchronous, including guest -> guest and two queued wipe requests.
    _pendingWipes++;
    _wipedScopes.add(scope);
    _erasureChanges.value++;
    _invalidate();
    final previous = _wipeTail;
    final draining = _active.map((op) => op._finished.future).toList();
    final result = () async {
      try {
        await previous;
        await Future.wait(draining);
        return await action();
      } finally {
        _pendingWipes--;
        _wipedScopes.remove(scope);
        _erasureChanges.value++;
        _changes.value++;
      }
    }();
    // A failed wipe must not prevent a later explicit retry from running.
    _wipeTail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  static Directory managedDirectory(Directory documents) =>
      Directory(p.join(documents.path, 'lifeos_backups'));

  /// L2-026: readable main database that older versions set aside after its
  /// rows had been copied into the encrypted one.
  static File openDatabaseCopy(Directory documents) =>
      File(p.join(documents.path, 'lifeos_drift.sqlite.backup'));

  /// The readable main database itself, its write-ahead log first: a deletion
  /// that is cut short then still leaves a file that is found again.
  static List<File> openDatabaseSource(Directory documents) => [
    for (final suffix in ['-wal', '-shm', ''])
      File(p.join(documents.path, 'lifeos_drift.sqlite$suffix')),
  ];

  /// Only mobile exports belong to the app. macOS output is an explicit user
  /// file in Documents/Downloads/HOME and is never selected for deletion.
  /// An injected directory lets tests exercise cleanup without a mobile host.
  ///
  /// [withDatabaseCopy] false leaves [openDatabaseCopy] alone.
  static Future<void> deleteManagedFiles({
    Directory? documentsDir,
    bool withDatabaseCopy = true,
  }) async {
    if (documentsDir == null && !Platform.isIOS && !Platform.isAndroid) return;
    final documents = documentsDir ?? await getApplicationDocumentsDirectory();
    try {
      await _deleteBackupFolder(managedDirectory(documents));
    } finally {
      final copy = openDatabaseCopy(documents);
      if (withDatabaseCopy && await FileSystemEntity.isFile(copy.path)) {
        await copy.delete();
      }
    }
  }

  static Future<void> _deleteBackupFolder(Directory root) async {
    final type = await FileSystemEntity.type(root.path, followLinks: false);
    if (type == FileSystemEntityType.notFound) return;
    if (type == FileSystemEntityType.link) {
      // Never follow a substituted root into a user-owned directory.
      await Link(root.path).delete();
    } else if (type == FileSystemEntityType.directory) {
      await root.delete(recursive: true);
    } else {
      throw FileSystemException(
        'Managed backup directory is not a directory',
        root.path,
      );
    }
  }
}
