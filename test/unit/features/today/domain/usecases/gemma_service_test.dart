import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/shared/ai/gemma_service.dart';

void main() {
  group('GemmaService', () {
    test('returns fallback when not initialized', () async {
      final gemma = GemmaService.instance;
      final response = await gemma.generate('Test prompt');
      expect(response, contains('AI şu an kullanılamıyor'));
    });

    test('generate never throws', () async {
      final gemma = GemmaService.instance;
      expect(() => gemma.generate(''), returnsNormally);
    });
  });
}
