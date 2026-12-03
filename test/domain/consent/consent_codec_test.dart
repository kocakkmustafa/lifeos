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
    expect(back.entry(ConsentPurpose.aiTransfer, accountId: 'u1')!.aiScope, {
      AiDataClass.finance,
      AiDataClass.relationships,
    });
    expect(back.entry(ConsentPurpose.crashReport)!.granted, isFalse);
  });

  test(
    'günlük gidiş-dönüş: tüm olaylar sırasıyla ve metin sürümüyle (T11d)',
    () {
      var s = ConsentSnapshot.empty;
      for (var i = 0; i < 5; i++) {
        s = s.withGrant(
          ConsentPurpose.crashReport,
          at: _t.add(Duration(minutes: i)),
          source: 'g$i',
          accountId: 'u1',
        );
        s = s.withWithdrawal(
          ConsentPurpose.crashReport,
          at: _t.add(Duration(minutes: i, seconds: 30)),
          source: 'w$i',
          accountId: 'u1',
        );
      }
      final json = jsonDecode(ConsentCodec.encode(s)) as Map<String, dynamic>;
      expect(json['v'], 2);
      expect(json['log'], hasLength(10));
      for (final e in (json['log'] as List).cast<Map<String, dynamic>>()) {
        expect(e['text'], ConsentPurpose.crashReport.textVersion);
        expect(e['scope'], ConsentPurpose.crashReport.scopeVersion);
      }
      final back = ConsentCodec.decode(jsonEncode(json));
      expect(back, s);
      expect(back.log.map((e) => e.source), [
        for (var i = 0; i < 5; i++) ...['g$i', 'w$i'],
      ]);
    },
  );

  test('eski metin sürümlü olay gidiş-dönüşte sürümünü korur (T11d)', () {
    final old = ConsentEntry(
      purpose: ConsentPurpose.crashReport,
      granted: true,
      textVersion: 'crash-v0',
      scopeVersion: 7,
      decidedAt: _t,
      source: 'eski',
      accountId: 'u1',
    );
    final back = ConsentCodec.decode(
      ConsentCodec.encode(ConsentSnapshot([old])),
    );
    final e = back.entry(ConsentPurpose.crashReport, accountId: 'u1')!;
    expect(e.textVersion, 'crash-v0');
    expect(e.scopeVersion, 7);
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
    final e = (json['log'] as List).single as Map<String, dynamic>;
    expect(e.keys.toSet(), {'p', 'granted', 'text', 'scope', 'at', 'src'});
  });

  group('v1 göçü (izin başına tek kayıt → olay günlüğü)', () {
    Map<String, dynamic> row(
      String p, {
      bool granted = true,
      String? acct,
      String? text,
    }) => {
      'p': p,
      'granted': granted,
      'text': text ?? 'x-v1',
      'scope': 1,
      'at': _t.toIso8601String(),
      'src': 'eski',
      'acct': ?acct,
    };

    test('her v1 satırı bir olay sayılır; hesap kaydı geçerli kalır', () {
      final s = ConsentCodec.decode(
        jsonEncode({
          'v': 1,
          'entries': [
            row('crash_report', acct: 'u1', text: 'crash-v1'),
            row('health', granted: false, acct: 'u1', text: 'health-v1'),
          ],
        }),
      );
      expect(s.log, hasLength(2));
      expect(s.isGranted(ConsentPurpose.crashReport, accountId: 'u1'), isTrue);
      expect(
        s.status(ConsentPurpose.health, accountId: 'u1'),
        ConsentStatus.withdrawn,
      );
    });

    test('v1 hesapsız (acct yok) satır hiçbir hesap için AÇIK sayılmaz', () {
      final s = ConsentCodec.decode(
        jsonEncode({
          'v': 1,
          'entries': [row('crash_report', text: 'crash-v1')],
        }),
      );
      expect(s.log, hasLength(1));
      expect(s.isGranted(ConsentPurpose.crashReport, accountId: 'u1'), isFalse);
      expect(s.isGranted(ConsentPurpose.crashReport), isFalse);
    });

    test('v1 okunur, sonraki yazım v2 olur ve içerik aynı kalır', () {
      final v1 = jsonEncode({
        'v': 1,
        'entries': [row('crash_report', acct: 'u1', text: 'crash-v1')],
      });
      final s = ConsentCodec.decode(v1);
      final out = jsonDecode(ConsentCodec.encode(s)) as Map<String, dynamic>;
      expect(out['v'], 2);
      expect(ConsentCodec.decode(jsonEncode(out)), s);
    });

    test('eski uygulama simülasyonu: v2 metni v1 kuralıyla okunamaz → boş', () {
      // v1 okuyucusu yalnız v == 1 kabul ederdi; v2 "bilinmeyen sürüm"dür.
      final v2 = jsonDecode(
        ConsentCodec.encode(
          ConsentSnapshot.empty.withGrant(
            ConsentPurpose.crashReport,
            at: _t,
            source: 'x',
            accountId: 'u1',
          ),
        ),
      );
      expect(v2['v'], isNot(ConsentCodec.legacySchema));
      expect(v2.containsKey('entries'), isFalse);
    });
  });

  group('kapalı-başarısız okuma', () {
    for (final raw in <Object?>[
      null,
      '',
      'bozuk',
      '[]',
      '{"v":3,"log":[]}',
      '{"v":2}',
      '{"v":2,"log":"x"}',
      '{"v":2,"entries":[]}',
      '{"v":1}',
      '{"v":1,"entries":"x"}',
      '{"v":1,"log":[]}',
      42,
    ]) {
      test('$raw → boş', () {
        expect(ConsentCodec.decode(raw), ConsentSnapshot.empty);
      });
    }

    test('v2: çözülemeyen bir geri çekme satırı eski verilmeyi DİRİLTMEZ '
        '(bütün kayıt boş = kapalı)', () {
      final s = ConsentSnapshot.empty
          .withGrant(
            ConsentPurpose.crashReport,
            at: _t,
            source: 'ver',
            accountId: 'u1',
          )
          .withWithdrawal(
            ConsentPurpose.crashReport,
            at: _t.add(const Duration(minutes: 1)),
            source: 'cek',
            accountId: 'u1',
          );
      final json = jsonDecode(ConsentCodec.encode(s));
      // Geri çekme satırı bozulur (zaman ayrıştırılamaz).
      (json['log'] as List).last['at'] = 'bozuk';
      final back = ConsentCodec.decode(jsonEncode(json));
      expect(back, ConsentSnapshot.empty);
      expect(
        back.isGranted(ConsentPurpose.crashReport, accountId: 'u1'),
        isFalse,
      );
    });

    test('v1: bozuk tek satır yalnız o izni düşürür', () {
      final v1 = jsonEncode({
        'v': 1,
        'entries': [
          {
            'p': 'crash_report',
            'granted': true,
            'text': 'crash-v1',
            'scope': 1,
            'at': _t.toIso8601String(),
            'src': 'x',
            'acct': 'u1',
          },
          {'p': 'health', 'granted': 'evet'},
        ],
      });
      final s = ConsentCodec.decode(v1);
      expect(s.entries.map((e) => e.purpose), [ConsentPurpose.crashReport]);
    });

    test('v2: tek bozuk satır bütün kaydı geçersiz kılar', () {
      final good = jsonDecode(
        ConsentCodec.encode(
          ConsentSnapshot.empty.withGrant(
            ConsentPurpose.crashReport,
            at: _t,
            source: 'x',
          ),
        ),
      );
      (good['log'] as List).addAll([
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
      expect(s, ConsentSnapshot.empty);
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
