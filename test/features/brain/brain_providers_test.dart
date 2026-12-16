import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/graph_rag.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

void main() {
  test('beyin DI bağlanır + tipler çözülür', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);

    expect(c.read(brainRepositoryProvider), isA<BrainRepository>());
    expect(c.read(semanticIndexProvider), isA<SemanticIndex>());
    expect(c.read(graphRagRetrieverProvider), isA<GraphRagRetriever>());
  });

  test('aynı container içinde repo singleton (cache)', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(
      identical(
        c.read(brainRepositoryProvider),
        c.read(brainRepositoryProvider),
      ),
      isTrue,
    );
  });
}
