// LIFE-093 — AI Günlük'ün telefonda model YOKTUR; yalnız açık onaylı ağ geçidi.
//
// Eski sözleşme (v2 F1, 2026-07-29) bulut kapalıyken cihaz-içi modele
// düşüyordu; model kaldırıldı. Yeni sözleşme:
//   1. Ağ geçidi yoksa `parse()` dürüst cloudDisabled fırlatır (ekran "bu
//      özellik şu an kapalı" gösterir),
//   2. ağ geçidi varsa `parse()` HİÇBİR ŞEY göndermeden consent_required
//      fırlatır — metin yalnız kullanıcı onayıyla (`parseApproved`) çıkar,
//   3. `parseApproved` ağ geçidi yokken 'disabled' fırlatır.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

import '../../helpers/synthetic_ai_gateway.dart';

Matcher _gatewayError(String code) =>
    isA<AiGatewayException>().having((e) => e.code, 'code', code);

void main() {
  final input = AiInput(
    rawText: '2 saat matematik çalıştım',
    sourceType: 'text',
    createdAt: DateTime(2026, 7, 29),
    localId: 'test-1',
  );

  const extracted = {
    'confidence': 0.9,
    'actions': [
      {
        'type': 'education_log',
        'date': '2026-07-29',
        'course_name': 'matematik',
        'minutes_studied': 120,
      },
    ],
  };

  Future<AiTextGrant> approve(AiGatewayClient gateway) => gateway.prepare(
    AiTextTask.journalExtract,
    input.gatewayText,
    approve: (_) async => true,
  );

  test('ağ geçidi yokken parse() dürüst cloudDisabled fırlatır', () async {
    const service = AiParseService();

    expect(service.requiresSharing, isFalse);
    await expectLater(
      service.parse(input),
      throwsA(
        isA<AiParseException>().having(
          (e) => e.isCloudDisabled,
          'isCloudDisabled',
          isTrue,
        ),
      ),
    );
  });

  test(
    'ağ geçidi varken parse() hiçbir şey göndermeden consent_required fırlatır',
    () async {
      final posts = <Map<String, dynamic>>[];
      final service = AiParseService(
        gateway: syntheticAiGateway(result: (_) => extracted, posts: posts),
      );

      expect(service.requiresSharing, isTrue);
      await expectLater(
        service.parse(input),
        throwsA(_gatewayError('consent_required')),
      );
      expect(posts, isEmpty, reason: 'onaysız metin cihazdan çıkmamalı');
    },
  );

  test('ağ geçidi yokken parseApproved "disabled" fırlatır', () async {
    // Onay, başka bir (çalışan) ağ geçidinden alınmış olsa bile ağ geçidi
    // olmayan servis hiçbir yere göndermez.
    final grant = await approve(syntheticAiGateway(result: (_) => extracted));
    const service = AiParseService();

    await expectLater(
      service.parseApproved(input, grant),
      throwsA(_gatewayError('disabled')),
    );
  });

  test(
    'onaylı parseApproved yalnız onaylanan metni gönderir ve sonucu çözer',
    () async {
      final posts = <Map<String, dynamic>>[];
      final gateway = syntheticAiGateway(
        result: (_) => extracted,
        posts: posts,
      );
      final service = AiParseService(gateway: gateway);
      final grant = await approve(gateway);

      service.checkApproved(input, grant);
      final result = await service.parseApproved(input, grant);

      expect(result.confidence, 0.9);
      expect(result.actions, hasLength(1));
      expect(result.actions.single.type, 'education_log');
      expect(result.actions.single.minutesStudied, 120);
      expect(posts, hasLength(1));
      expect(posts.single.toString(), contains('2 saat matematik çalıştım'));
    },
  );

  test(
    'ağ geçidi harita olmayan sonuç dönerse parseApproved "unavailable" fırlatır',
    () async {
      final gateway = syntheticAiGateway(result: (_) => 'not-a-map');
      final service = AiParseService(gateway: gateway);
      final grant = await approve(gateway);

      await expectLater(
        service.parseApproved(input, grant),
        throwsA(_gatewayError('unavailable')),
      );
    },
  );
}
