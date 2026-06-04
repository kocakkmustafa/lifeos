import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/graph_rag.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// Beyin bileşenlerinin DI bağlantısı (Riverpod).
///
/// Şimdilik **in-memory** implementasyonlar (test + erken MVP). Faz 2-kalıcı'da
/// Drift(sqlite3mc) + ObjectBox-HNSW implementasyonlarıyla DI'da (app/di)
/// override edilir → bu provider'ları OKUYAN üst-katman kod HİÇ değişmez.
/// (healthPlatformServiceProvider / localAiServiceProvider ile aynı desen.)

/// Yapısal/zamansal grafik (hücre + kenar) deposu.
final brainRepositoryProvider = Provider<BrainRepository>(
  (ref) => InMemoryBrainRepository(),
);

/// Anlamsal (vektör) arama indeksi.
final semanticIndexProvider = Provider<SemanticIndex>(
  (ref) => InMemorySemanticIndex(),
);

/// GraphRAG retrieval — repo + index üstüne kurulu, kişiye-özgü bağlam toplayıcı.
final graphRagRetrieverProvider = Provider<GraphRagRetriever>(
  (ref) => GraphRagRetriever(
    ref.watch(brainRepositoryProvider),
    ref.watch(semanticIndexProvider),
  ),
);
