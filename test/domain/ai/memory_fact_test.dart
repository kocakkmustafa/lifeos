import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';

void main() {
  group('MemoryFact serialisation', () {
    test('round-trips through toMap / fromMap', () {
      final original = const MemoryFact(
        id: 'abc',
        content: 'Allergic to peanuts.',
        category: 'health',
        confidence: 0.9,
        addedAt: '2026-05-12T10:00:00Z',
        lastUsedAt: '2026-05-12T11:00:00Z',
        deleted: false,
      );
      final round = MemoryFact.fromMap(original.toMap());
      expect(round.id, 'abc');
      expect(round.content, 'Allergic to peanuts.');
      expect(round.category, 'health');
      expect(round.confidence, closeTo(0.9, 1e-9));
      expect(round.addedAt, '2026-05-12T10:00:00Z');
      expect(round.lastUsedAt, '2026-05-12T11:00:00Z');
      expect(round.deleted, false);
    });

    test('handles missing optional fields gracefully', () {
      final raw = <dynamic, dynamic>{
        'id': 'x',
        'content': 'Prefers AM workouts.',
        'addedAt': '2026-05-12T00:00:00Z',
      };
      final fact = MemoryFact.fromMap(raw);
      expect(fact.category, isNull);
      expect(fact.confidence, 1.0);
      expect(fact.lastUsedAt, isNull);
      expect(fact.deleted, false);
    });

    test('copyWith keeps id and addedAt immutable', () {
      const original = MemoryFact(
        id: 'a',
        content: 'old',
        addedAt: '2026-01-01T00:00:00Z',
      );
      final updated = original.copyWith(content: 'new', deleted: true);
      expect(updated.id, 'a');
      expect(updated.addedAt, '2026-01-01T00:00:00Z');
      expect(updated.content, 'new');
      expect(updated.deleted, isTrue);
    });

    test('confidence values out of bounds remain unaltered by copyWith', () {
      // copyWith intentionally trusts callers — clamping is the service's job.
      const original = MemoryFact(
        id: 'a',
        content: 'x',
        addedAt: '2026-05-01T00:00:00Z',
        confidence: 0.5,
      );
      final reduced = original.copyWith(confidence: 0.1);
      expect(reduced.confidence, 0.1);
    });
  });
}
