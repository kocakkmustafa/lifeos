import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';

/// Composition-root erasure bridge. Public Riverpod enumeration also reaches
/// initialized family instances and file-private draft providers, not just a
/// hand-maintained list of the screens that happened to be audited.
final class PrivateDataErasure implements PrivateDataResource {
  PrivateDataErasure(this._container);
  final ProviderContainer _container;

  @override
  Future<void> closeForErasure() async {
    // LIFE-229A: her kapatma ayrı yalıtılır; biri fırlatsa da öbürleri kapanır.
    // İlk hata en sonda yeniden fırlatılır (kapanış tam değildi).
    Object? firstError;
    StackTrace? firstStack;
    Future<void> isolated(Future<void> Function() close) async {
      try {
        await close();
      } catch (error, stack) {
        if (firstError == null) {
          firstError = error;
          firstStack = stack;
        }
      }
    }

    if (_container.read(brainStoreProvider.exists)) {
      await isolated(() => _container.read(brainStoreProvider).close());
    }
    await isolated(
      () async => _container.read(brainPersistenceOwnerProvider)?.close(),
    );
    if (_container.read(appDatabaseProvider.exists)) {
      await isolated(() => _container.read(appDatabaseProvider).close());
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError!, firstStack!);
    }
  }

  Future<void> reopenBrain() async {
    await _container.read(brainPersistenceOwnerProvider)?.reopen();
  }

  @override
  Future<void> reopenAfterErasure() => reopenBrain();

  @override
  void invalidatePrivateState({Set<ProviderOrFamily> preserve = const {}}) {
    final active = _container.allProviders().toList();
    for (final reference in active) {
      // Resource identity survives a logical reset and owns the *new* open DB.
      // Everything derived from it, including storage-mode honesty, refreshes.
      if (reference.provider == brainPersistenceOwnerProvider ||
          reference.provider == privateDataErasureProvider ||
          preserve.contains(reference.provider)) {
        continue;
      }
      reference.container.invalidate(reference.provider);
    }
  }
}

final privateDataErasureProvider = Provider<PrivateDataErasure>((ref) {
  final erasure = PrivateDataErasure(ref.container);
  PrivateDataResources.register(erasure);
  ref.onDispose(() => PrivateDataResources.unregister(erasure));
  return erasure;
});
