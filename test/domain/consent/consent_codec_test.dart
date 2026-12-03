import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/consent_codec.dart';

final _t = DateTime.utc(2026, 12, 3, 9, 30, 15);

void main() {
  test('tam kayıt gidiş-dönüş: tüm alanlar korunur', () {
    final s = ConsentSnapshot.empty
        .withGrant(
          ConsentPurpose.aiTransfer,
          at: _t,
          source: 'chat.disclosure',
          accountId: 'u1',
          aiScope: {AiDataClass.relationships, AiDataClass.finance},
        )
        .withGrant(ConsentPurpose.health, at: _t, source: 'settings.privacy')
        .withWithdrawal(ConsentPurpose.crashReport, at: _t, source: 'a');
    final back = ConsentCodec.decode(ConsentCodec.encode(s));
    expect(back, s);
    expect(back.entry(ConsentPurpose.aiTransfer)!.aiScope, {
      AiDataClass.finance,
      AiDataClass.relationships,
    });
    expect(back.entry(ConsentPurpose.crashReport)!.granted, isFalse);
  });

  test('kayıt içerik taşımaz: yalnız meta alanlar', () {
    final json =
        jsonDecode(
              ConsentCodec.encode(
                ConsentSnapshot.empty.withGrant(
                  ConsentPurpose.health,
                  at: _t,
                  source: 'x',
                ),
              ),
            )
            as Map<String, dynamic>;
    final e = (json['entries'] as List).single as Map<String, dynamic>;
    expect(e.keys.toSet(), {'p', 'granted', 'text', 'scope', 'at', 'src'});
  });

  group('kapalı-başarısız okuma', () {
    for (final raw in <Object?>[
      null,
      '',
      'bozuk',
      '[]',
      '{"v":2,"entries":[]}',
      '{"v":1}',
      '{"v":1,"entries":"x"}',
      42,
    ]) {
      test('$raw → boş', () {
        expect(ConsentCodec.decode(raw), ConsentSnapshot.empty);
      });
    }

    test('bozuk tek satır yalnız o izni düşürür', () {
      final good = jsonDecode(
        ConsentCodec.encode(
          ConsentSnapshot.empty.withGrant(
            ConsentPurpose.crashReport,
            at: _t,
            source: 'x',
          ),
        ),
      );
      (good['entries'] as List).addAll([
        {'p': 'ai_transfer', 'granted': 'evet'},
        {
          'p': 'bilinmeyen',
          'granted': true,
          'text': 'x',
          'scope': 1,
          'at': _t.toIso8601String(),
          'src': 'x',
        },
        'duz',
        {
          'p': 'health',
          'granted': true,
          'text': 'health-v1',
          'scope': 1,
          'at': 'dun',
          'src': 'x',
        },
        {
          'p': 'external_access',
          'granted': true,
          'text': 'external-v1',
          'scope': 1,
          'at': _t.toIso8601String(),
          'src': 'x',
          'ai': ['yok'],
        },
      ]);
      final s = ConsentCodec.decode(jsonEncode(good));
      expect(s.entries.map((e) => e.purpose), [ConsentPurpose.crashReport]);
    });
  });

  test('zaman UTC olarak yazılır ve okunur', () {
    final local = DateTime(2026, 12, 3, 12);
    final s = ConsentSnapshot.empty.withGrant(
      ConsentPurpose.crashReport,
      at: local,
      source: 'x',
    );
    final back = ConsentCodec.decode(ConsentCodec.encode(s));
    expect(back.entry(ConsentPurpose.crashReport)!.decidedAt.isUtc, isTrue);
    expect(back.entry(ConsentPurpose.crashReport)!.decidedAt, local.toUtc());
  });
}
