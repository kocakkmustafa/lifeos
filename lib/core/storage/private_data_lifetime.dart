import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Captured by a repository/controller, never reacquired after an await.
/// Short local IO leases drain before erasure; network/model work holds none.
final class PrivateDataLifetime {
  PrivateDataLifetime() : _revision = BackupLifecycle.erasureRevision;

  final int _revision;
  bool _disposed = false;

  bool get isCurrent =>
      !_disposed &&
      !BackupLifecycle.isWiping &&
      _revision == BackupLifecycle.erasureRevision;

  void checkCurrent() {
    if (!isCurrent) throw const BackupOperationCancelled();
  }

  void dispose() => _disposed = true;

  Future<T> run<T>(Future<T> Function() action) async {
    checkCurrent();
    return BackupLifecycle.run((operation) async {
      checkCurrent();
      final result = await action();
      checkCurrent();
      return result;
    });
  }
}

/// Recovery can run before a Riverpod container exists. Registered running-app
/// resources still have to close before recovery unlinks their database files.
abstract interface class PrivateDataResource {
  Future<void> closeForErasure();
  Future<void> reopenAfterErasure();
  void invalidatePrivateState();
}

abstract final class PrivateDataResources {
  static final _resources = <PrivateDataResource>{};

  static void register(PrivateDataResource resource) =>
      _resources.add(resource);
  static void unregister(PrivateDataResource resource) =>
      _resources.remove(resource);

  /// LIFE-229A: bir kaynağın kapatma hatası öbürlerinin kapanmasını engellemez.
  /// Her kaynak denenir; ilk hata EN SONDA yeniden fırlatılır (çağıran, kapanışın
  /// tam olmadığını bilir: dışa aktarma/geri yükleme eskisi gibi durur, sıfırlama
  /// hatayı kendisi yalıtır ve dosya silmeye devam eder).
  static Future<void> closeAll() async {
    Object? firstError;
    StackTrace? firstStack;
    for (final resource in _resources.toList()) {
      try {
        await resource.closeForErasure();
      } catch (error, stack) {
        if (firstError == null) {
          firstError = error;
          firstStack = stack;
        }
      }
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStack!);
    }
  }

  static void invalidateAll() {
    for (final resource in _resources.toList()) {
      resource.invalidatePrivateState();
    }
  }

  static Future<void> reopenAll() async {
    for (final resource in _resources.toList()) {
      await resource.reopenAfterErasure();
    }
  }
}
