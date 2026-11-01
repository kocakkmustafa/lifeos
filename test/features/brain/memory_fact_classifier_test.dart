// DEFTER L-029(a) sözleşmesi: kategori/güven UYDURULMAZ — ya gerçekten
// hesaplanır ya da hiç iddia edilmez.
//
// Ekranın önizleme balonu her zaman sabit "%72 güvenle 'yaşam' kategorisi"
// diyordu; gerçek yazım `confidence = 1.0, category = null` idi. Yani var
// olmayan bir yetenek gösteriliyordu.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/memory_fact_classifier.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

class _FakeAi extends LocalAiServiceStub {
  const _FakeAi(this._available, this._out);
  final bool _available;
  final Map<String, Object?> _out;

  @override
  Future<bool> isAvailable() async => _available;

  @override
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  ) async => _out;
}

class _ThrowingAi extends LocalAiServiceStub {
  const _ThrowingAi();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  ) async => throw StateError('model patladı');
}

class _UnavailableWithError extends LocalAiServiceStub {
  const _UnavailableWithError();
  @override
  Future<bool> isAvailable() async =>
      throw StateError('synthetic availability failure');
}

void main() {
  test('availability failure keeps user statement without category', () async {
    final result = await const MemoryFactClassifier(
      _UnavailableWithError(),
    ).classify('SYNTHETIC fact');
    expect(result.category, isNull);
    expect(result.confidence, 1.0);
  });
  for (final invalid in [
    null,
    '0.9',
    double.nan,
    double.infinity,
    double.negativeInfinity,
  ]) {
    test(
      'invalid confidence $invalid cannot claim a classified fact',
      () async {
        final result = await MemoryFactClassifier(
          _FakeAi(true, {'category': 'health', 'confidence': invalid}),
        ).classify('SYNTHETIC fact');
        expect(result.category, isNull);
        expect(result.confidence, 1.0);
      },
    );
  }
  for (final category in MemoryFactClassifier.categories) {
    test('schema accepted category $category preserves confidence', () async {
      final result = await MemoryFactClassifier(
        _FakeAi(true, {'category': category, 'confidence': 0.6}),
      ).classify('SYNTHETIC fact');
      expect(result.category, category);
      expect(result.confidence, 0.6);
    });
  }

  test(
    'AI yokken kategori İDDİA EDİLMEZ (güven 1.0 — beyan kesindir)',
    () async {
      const c = MemoryFactClassifier(LocalAiServiceStub());
      final r = await c.classify('Kahveyi sütsüz içerim');

      expect(r.category, isNull);
      expect(r.confidence, 1.0);
    },
  );

  test('geçerli çıktı → gerçek kategori + gerçek güven', () async {
    const c = MemoryFactClassifier(
      _FakeAi(true, {'category': 'health', 'confidence': 0.62}),
    );
    final r = await c.classify('Laktoz intoleransım var');

    expect(r.category, 'health');
    expect(r.confidence, closeTo(0.62, 1e-9));
  });

  test('şema dışı kategori UYDURMA sayılır ve reddedilir', () async {
    const c = MemoryFactClassifier(
      _FakeAi(true, {'category': 'astroloji', 'confidence': 0.99}),
    );
    final r = await c.classify('Terazi burcuyum');

    expect(r.category, isNull, reason: 'serbest metin kategori kabul edilmez');
    expect(r.confidence, 1.0);
  });

  test('güven aralık dışıysa kırpılır', () async {
    const c = MemoryFactClassifier(
      _FakeAi(true, {'category': 'finance', 'confidence': 7.5}),
    );
    final r = await c.classify('Her ay 5000 TL biriktiriyorum');

    expect(r.category, 'finance');
    expect(r.confidence, 1.0);
  });

  test('model patlarsa kayıt yine mümkün — sadece kategorisiz', () async {
    const c = MemoryFactClassifier(_ThrowingAi());
    final r = await c.classify('Sabahları koşarım');

    expect(r.category, isNull);
    expect(r.confidence, 1.0);
  });

  test('boş içerik AI\'ı hiç çağırmaz', () async {
    const c = MemoryFactClassifier(_ThrowingAi()); // çağrılırsa patlar
    final r = await c.classify('   ');

    expect(r.category, isNull);
  });
}
