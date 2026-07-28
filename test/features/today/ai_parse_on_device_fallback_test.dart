// v2 F1 (denetim 2026-07-29) — AI Günlük'ün cihaz-içi yedeği.
//
// Bulgu: Plus-paywall'lı "AI Günlük Girişi" mağaza build'inde HİÇBİR ZAMAN
// çalışmıyordu — bulut derleme-zamanı kapalı (doğru) ama cihaz-içi yedek
// yoktu; ödeyen kullanıcı her denemede "bulut kapalı" görüyordu.
//
// Sözleşme: bulut kapalıyken (testlerin de doğal hâli — AiConfig dart-define
// olmadan isConfigured=false):
//   1. Model HAZIRSA şema-bağlı cihaz-içi çıkarım ÇALIŞIR,
//   2. model yoksa dürüst cloudDisabled fırlar (ekran kurulum yönergesi gösterir),
//   3. şema-dışı/patlayan çıkarım UYDURMAZ — düşük güvenli boş sonuçla manuel
//      onaya düşer.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

class _FakeLocalAi extends Fake implements LocalAiService {
  _FakeLocalAi({required this.available, this.output, this.throwOnExtract = false});

  final bool available;
  final Map<String, Object?>? output;
  final bool throwOnExtract;
  String? lastPrompt;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<Map<String, Object?>> extractStructured(
      String prompt, Map<String, Object?> schema) async {
    lastPrompt = prompt;
    if (throwOnExtract) throw StateError('model çöktü');
    return output!;
  }
}

void main() {
  final input = AiInput(
    rawText: '2 saat matematik çalıştım',
    sourceType: 'text',
    createdAt: DateTime(2026, 7, 29),
    localId: 'test-1',
  );

  test('model hazırsa cihaz-içi çıkarım ÇALIŞIR (bulut kapalıyken)', () async {
    final ai = _FakeLocalAi(available: true, output: {
      'confidence': 0.9,
      'actions': [
        {
          'type': 'education_log',
          'date': '2026-07-29',
          'course_name': 'matematik',
          'minutes_studied': 120,
        },
      ],
    });
    final service = AiParseService(localAi: ai);

    final result = await service.parse(input);

    expect(result.confidence, 0.9);
    expect(result.actions, hasLength(1));
    expect(result.actions.single.type, 'education_log');
    expect(result.actions.single.minutesStudied, 120);
    expect(ai.lastPrompt, contains('never invent values'),
        reason: 'uydurma-yasağı istemin parçası olmalı');
  });

  test('model YOKSA dürüst cloudDisabled fırlar', () async {
    final service = AiParseService(localAi: _FakeLocalAi(available: false));

    await expectLater(
      service.parse(input),
      throwsA(isA<AiParseException>()
          .having((e) => e.isCloudDisabled, 'isCloudDisabled', isTrue)),
    );
  });

  test('localAi hiç verilmemişse (eski davranış) cloudDisabled fırlar',
      () async {
    const service = AiParseService();
    await expectLater(
      service.parse(input),
      throwsA(isA<AiParseException>()
          .having((e) => e.isCloudDisabled, 'isCloudDisabled', isTrue)),
    );
  });

  test('çıkarım patlarsa UYDURULMAZ — düşük güvenli boş sonuç (manuel onay)',
      () async {
    final service = AiParseService(
        localAi: _FakeLocalAi(available: true, throwOnExtract: true));

    final result = await service.parse(input);

    expect(result.confidence, 0.0);
    expect(result.actions, isEmpty);
    expect(result.needsConfirmation, isTrue);
  });
}
