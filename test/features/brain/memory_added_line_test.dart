// FK4 / K3 — "hafızaya eklendi · geri al" durumu.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';

void main() {
  test('yeni olgular gösterilir; geri alınan satırdan düşer', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    const a = MemoryFact(id: 'derived:a', content: 'a', addedAt: '');
    const b = MemoryFact(id: 'derived:b', content: 'b', addedAt: '');
    expect(c.read(recentlyDerivedFactsProvider), isEmpty);
    c.read(recentlyDerivedFactsProvider.notifier).show([a, b]);
    c.read(recentlyDerivedFactsProvider.notifier).dismiss('derived:a');
    expect(c.read(recentlyDerivedFactsProvider).map((f) => f.id), [
      'derived:b',
    ]);
  });
}
