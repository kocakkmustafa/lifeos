// K6-A — salt-okunur MCP: token biçimi, K3 kapsamı, özet, zarf.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';

final _now = DateTime(2026, 11, 2, 9);

Map<String, Object?> _snapshot(Set<McpCategory> categories) => buildMcpSnapshot(
  categories: categories,
  byKindDay: {
    'sleep': {'2026-11-01': 7, '2026-07-01': 6},
    'spending': {'2026-11-01': 85},
    'reading': {'2026-10-30': 20},
    'cycle_phase': {'2026-11-01': 2},
  },
  domains: const {
    'sleep': LifeDomain.health,
    'spending': LifeDomain.finance,
    'reading': LifeDomain.education,
    'cycle_phase': LifeDomain.health,
  },
  labels: const {
    'sleep': 'Uyku',
    'spending': 'Harcama',
    'reading': 'Okuma',
    'cycle_phase': 'Döngü fazı',
  },
  insights: const [
    CrossMetricInsight(
      metricA: 'sleep',
      metricB: 'spending',
      r: -0.61234,
      n: 14,
      verdict: CorrelationVerdict.strong,
      note: '',
    ),
    CrossMetricInsight(
      metricA: 'cycle_phase',
      metricB: 'sleep',
      r: 0.7,
      n: 14,
      verdict: CorrelationVerdict.strong,
      note: '',
    ),
  ],
  now: _now,
);

void main() {
  test('döngü bilgisi sağlık seçilse de özete girmez', () {
    final json = jsonEncode(_snapshot(McpCategory.values.toSet()));
    expect(json, contains('sleep'));
    expect(json, isNot(contains('cycle')));
  });

  group('token', () {
    test('üret → metin → ayrıştır aynı sırrı verir', () {
      final s = McpTokenSecret.generate(Random(1));
      expect(s.token, startsWith('lmcp_${s.tokenId}.'));
      expect(s.token.contains('='), isFalse);
      final back = McpTokenSecret.parse(s.token)!;
      expect(back.tokenId, s.tokenId);
      expect(back.key, s.key);
    });

    test('bozuk token ayrıştırılmaz', () {
      expect(McpTokenSecret.parse('lmcp_abc.def'), isNull);
      expect(McpTokenSecret.parse('Bearer xyz'), isNull);
      final s = McpTokenSecret.generate(Random(2));
      expect(McpTokenSecret.parse('${s.token}x'), isNull);
    });

    test('kayıt JSON gidiş-dönüşü; sır içermez', () {
      final s = McpTokenSecret.generate(Random(3));
      final r = McpTokenRecord(
        tokenId: s.tokenId,
        label: 'Claude',
        categories: {McpCategory.health, McpCategory.life},
        createdAt: _now,
        expiresAt: _now.add(const Duration(days: 30)),
      );
      final json = jsonEncode(r.toJson());
      expect(json.contains(base64Url.encode(s.key).substring(0, 20)), isFalse);
      final back = McpTokenRecord.fromJson(
        (jsonDecode(json) as Map).cast<String, Object?>(),
      );
      expect(back.categories, r.categories);
      expect(back.isActive(_now), isTrue);
      expect(back.revoked(_now).isActive(_now), isFalse);
      expect(back.isActive(_now.add(const Duration(days: 31))), isFalse);
    });
  });

  group('K3 kapsamı', () {
    test(
      'L2-175: the health area is closed, whatever the person turned on',
      () {
        const all = {'health', 'finance', 'relationships'};
        expect(kMcpHealthOpen, isFalse);
        expect(offeredMcpCategories(), isNot(contains(McpCategory.health)));
        expect(allowedMcpCategories(all), isNot(contains(McpCategory.health)));
        // Only the one switch closes it.
        expect(
          allowedMcpCategories(all, healthOpen: true),
          McpCategory.values.toSet(),
        );
      },
    );

    test('kapalı hassas kategori seçilemez', () {
      expect(allowedMcpCategories({'finance'}), {
        McpCategory.finance,
        McpCategory.education,
        McpCategory.life,
      });
    });

    test('kategori sonradan kapanırsa açık tokendan o an düşer', () {
      final r = McpTokenRecord(
        tokenId: '0' * 32,
        label: 'x',
        categories: {McpCategory.health, McpCategory.education},
        createdAt: _now,
        expiresAt: _now.add(const Duration(days: 7)),
      );
      expect(r.effectiveCategories(const {}), {McpCategory.education});
      // L2-175: a closed area falls out of a grant that named it.
      expect(r.effectiveCategories({'health'}), {McpCategory.education});
      final money = McpTokenRecord(
        tokenId: '0' * 32,
        label: 'x',
        categories: {McpCategory.finance, McpCategory.education},
        createdAt: _now,
        expiresAt: _now.add(const Duration(days: 7)),
      );
      expect(money.effectiveCategories({'finance'}), money.categories);
      expect(money.effectiveCategories(const {}), {McpCategory.education});
    });
  });

  group('özet', () {
    test('yalnız seçili kategori ve son 90 gün', () {
      final s = _snapshot({McpCategory.health});
      final metrics = s['metrics']! as Map;
      expect(metrics.keys, ['sleep']);
      final sleep = metrics['sleep'] as Map;
      expect(sleep['label'], 'Uyku');
      // L2-175: what the server asks of every metric.
      expect(sleep['origin'], kMcpOriginPerson);
      expect(sleep['days'], {'2026-11-01': 7.0});
      // İçgörünün bir ucu kapsam dışında (finans): girmez.
      expect(s['insights'], isEmpty);
    });

    test('iki uç da kapsamdaysa içgörü n/r/gecikmeyle girer', () {
      final s = _snapshot({McpCategory.health, McpCategory.finance});
      expect(s['insights'], [
        {'a': 'sleep', 'b': 'spending', 'r': -0.612, 'n': 14, 'lagDays': 0},
      ]);
      expect(s['categories'], ['finance', 'health']);
    });
  });

  group('zarf', () {
    test('mühürle → aç; yanlış anahtar ya da başka token açamaz', () async {
      final a = McpTokenSecret.generate(Random(4));
      final b = McpTokenSecret.generate(Random(5));
      final snap = _snapshot({McpCategory.health});
      final env = await McpEnvelope.seal(
        snapshot: snap,
        key: a.key,
        tokenId: a.tokenId,
      );
      expect(env.ciphertextB64.contains('Uyku'), isFalse);
      expect(await env.open(key: a.key, tokenId: a.tokenId), snap);
      await expectLater(
        env.open(key: b.key, tokenId: a.tokenId),
        throwsA(anything),
      );
      await expectLater(
        env.open(key: a.key, tokenId: b.tokenId),
        throwsA(anything),
      );
    });

    test('sunucuya giden özet anahtarın SHA-256\'sıdır', () {
      final s = McpTokenSecret.generate(Random(6));
      final h = McpEnvelope.keySha256Hex(s.key);
      expect(h, hasLength(64));
      expect(h, isNot(contains(base64Url.encode(s.key))));
    });
  });

  // Read here and not in the server's own tests: those may read no file of
  // the app.
  test('the server holds the same closed kinds and areas as the app', () {
    final server = File('supabase/functions/mcp/handler.ts').readAsStringSync();
    String block(String name) {
      final m = RegExp(
        'export const $name\\b[^=]*= new (?:Set|Map)\\(\\[(.*?)\\]\\);',
        dotAll: true,
      ).firstMatch(server);
      expect(m, isNotNull, reason: name);
      return m!.group(1)!;
    }

    Set<String> words(String name) => {
      for (final m in RegExp('"([a-z_]+)"').allMatches(block(name)))
        m.group(1)!,
    };
    expect(words('NEVER_SHARED'), {
      ...kMcpNeverShared,
      ...kMcpPlatformOnlyKinds,
    });
    final closed = {
      for (final c in McpCategory.values)
        if (!offeredMcpCategories().contains(c)) c,
    };
    expect(closed, {McpCategory.health});
    expect(words('CLOSED_AREAS'), {for (final c in closed) c.name});
    expect(
      {
        for (final m in RegExp(
          r'\["([a-z_]+)", "([a-z]+)"\]',
        ).allMatches(block('KIND_AREA')))
          m.group(1)!: m.group(2)!,
      },
      {
        for (final e in kMcpKindArea.entries)
          if (!closed.contains(e.value)) e.key: e.value.name,
      },
    );
  });
}
