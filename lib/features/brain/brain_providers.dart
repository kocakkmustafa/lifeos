import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/graph_rag.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// One storage owner per container; persistence overrides this owner, never
/// the public generation-bound handles. Invalidating a cache alone cannot
/// revoke a handle captured by an already-running AI operation.
final brainStoreProvider = Provider<BrainStore>((ref) {
  final store = BrainStore.memory();
  ref.onDispose(store.dispose);
  return store;
});

final brainSessionProvider =
    NotifierProvider<BrainSessionController, BrainSession>(
      BrainSessionController.new,
    );

class BrainSessionController extends Notifier<BrainSession> {
  @override
  BrainSession build() {
    final store = ref.watch(brainStoreProvider);
    void refreshOwner() {
      if (ref.mounted) state = store.session;
    }

    // Renew handles, retain device-local records. Old captured sessions remain
    // revoked even for A -> B -> A between frames.
    BackupLifecycle.changes.addListener(refreshOwner);
    ref.onDispose(() => BackupLifecycle.changes.removeListener(refreshOwner));
    return store.session;
  }

  Future<void> erase() async {
    final store = ref.read(brainStoreProvider);
    final pending = store.erase(); // Revokes synchronously, before any await.
    state = store.session; // Drops all private dependent caches while draining.
    try {
      await pending;
    } finally {
      if (ref.mounted) state = store.session;
    }
  }
}

/// Yapısal/zamansal grafik (hücre + kenar) deposu.
final brainRepositoryProvider = Provider<BrainRepository>(
  (ref) => ref.watch(brainSessionProvider).repository,
);

/// Anlamsal (vektör) arama indeksi.
final semanticIndexProvider = Provider<SemanticIndex>(
  (ref) => ref.watch(brainSessionProvider).index,
);

/// GraphRAG retrieval — repo + index üstüne kurulu, kişiye-özgü bağlam toplayıcı.
final graphRagRetrieverProvider = Provider<GraphRagRetriever>(
  (ref) => GraphRagRetriever(
    ref.watch(brainRepositoryProvider),
    ref.watch(semanticIndexProvider),
  ),
);
