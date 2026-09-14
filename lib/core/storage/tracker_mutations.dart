import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Serializes local activation and permanent erasure; never queue network IO.
abstract final class TrackerMutations {
  static Future<void> _tail = Future<void>.value();

  static Future<T> run<T>(Future<T> Function(BackupOperation lease) action) {
    final revision = BackupLifecycle.revision;
    final result = _tail.then((_) {
      if (BackupLifecycle.isWiping || BackupLifecycle.revision != revision) {
        throw const BackupOperationCancelled();
      }
      return BackupLifecycle.run(action);
    });
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
