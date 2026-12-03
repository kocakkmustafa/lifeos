import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/privacy/ai_gateway_consent_remote.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/domain/consent/consent.dart';

const _json = {'content-type': 'application/json; charset=utf-8'};

const _policy = {
  'policyVersion': 'p1',
  'provider': 'synthetic',
  'model': 'fixture',
  'consentVersion': 'ai-text-v2',
  'dailyRequests': 20,
  'maxInputBytes': 1000,
};

class _Wire {
  final requests = <http.Request>[];
  int status = 200;
  String body = '{}';

  MockClient get client => MockClient((r) async {
    requests.add(r);
    if (r.method == 'GET') {
      return http.Response(jsonEncode(_policy), 200, headers: _json);
    }
    if (r.method == 'POST') {
      final b = jsonDecode(r.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'id': b['id'],
          'result': {'ok': true},
        }),
        200,
        headers: _json,
      );
    }
    return http.Response(body, status, headers: _json);
  });

  List<String> get methods => [for (final r in requests) r.method];
}

AiGatewayClient _gateway(
  _Wire wire, {
  required bool Function() allowed,
  bool Function(AiTextTask)? perTask,
}) {
  final epoch = Object();
  return AiGatewayClient(
    enabled: true,
    endpoint: Uri.https('fixture.invalid', '/gateway'),
    publishableKey: 'public-fixture',
    client: wire.client,
    session: () => const AiGatewaySession('u', 's', 'synthetic-token'),
    epoch: () => epoch,
    isWiping: () => false,
    consentAllows: (task, account) {
      expect(account, 'u', reason: 'kapı oturumdaki hesabı alır');
      return perTask != null ? perTask(task) : allowed();
    },
  );
}

void main() {
  test('istemci rıza metni sürümü ile R1 kayıt sürümü aynı', () {
    expect(
      ConsentPurpose.aiTransfer.textVersion,
      AiGatewayClient.consentVersion,
    );
  });

  group('R1 kapalıyken kullanıcı metni taşıyan ağ çağrısı 0', () {
    test(
      'prepare: ilk istekten ÖNCE reddedilir (GET dahil hiçbir çağrı yok)',
      () async {
        final wire = _Wire();
        final gateway = _gateway(wire, allowed: () => false);
        var asked = false;
        await expectLater(
          gateway.prepare(
            AiTextTask.ask,
            'merhaba',
            approve: (_) async {
              asked = true;
              return true;
            },
          ),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              'consent_off',
            ),
          ),
        );
        expect(wire.requests, isEmpty);
        expect(asked, isFalse, reason: 'onay penceresi bile açılmaz');
      },
    );

    test('execute: onaydan sonra izin geri çekilirse POST gitmez', () async {
      final wire = _Wire();
      var allowed = true;
      final gateway = _gateway(wire, allowed: () => allowed);
      final grant = await gateway.prepare(
        AiTextTask.ask,
        'merhaba',
        approve: (_) async => true,
      );
      expect(wire.methods, ['GET']);
      allowed = false; // onay penceresi ile gönderme arasında geri çekme
      await expectLater(
        () => gateway.execute(grant, AiTextTask.ask, 'merhaba'),
        throwsA(
          isA<AiGatewayException>().having(
            (e) => e.code,
            'code',
            'consent_off',
          ),
        ),
      );
      expect(wire.methods, ['GET'], reason: 'POST yok');
    });

    test('izin açıkken POST gider (pozitif kontrol)', () async {
      final wire = _Wire();
      final gateway = _gateway(wire, allowed: () => true);
      final grant = await gateway.prepare(
        AiTextTask.ask,
        'merhaba',
        approve: (_) async => true,
      );
      await gateway.execute(grant, AiTextTask.ask, 'merhaba');
      expect(wire.methods, ['GET', 'POST']);
    });

    test('kapı görev başınadır: ask açık, çıkarım kapalı', () async {
      final wire = _Wire();
      final gateway = _gateway(
        wire,
        allowed: () => true,
        perTask: (t) => t == AiTextTask.ask,
      );
      await expectLater(
        gateway.prepare(
          AiTextTask.journalExtract,
          'x',
          approve: (_) async => true,
        ),
        throwsA(isA<AiGatewayException>()),
      );
      expect(wire.requests, isEmpty);
      await gateway.prepare(AiTextTask.ask, 'x', approve: (_) async => true);
      expect(wire.methods, ['GET']);
    });

    test(
      'rıza yönetimi ve üstbilgi yoklaması kullanıcı içeriği taşımaz: kapıya takılmaz',
      () async {
        final wire = _Wire();
        final gateway = _gateway(wire, allowed: () => false);
        expect(await gateway.checkAvailable(), isTrue);
        await gateway.putConsent(['normal'], account: 'u');
        await gateway.deleteConsent(account: 'u');
        expect(wire.methods, ['GET', 'PUT', 'DELETE']);
      },
    );
  });

  group('sunucu sözleşmesi: PUT / DELETE', () {
    test(
      'PUT gövdesi yalnız {consentVersion, scope}; Authorization ve apikey var',
      () async {
        final wire = _Wire();
        final gateway = _gateway(wire, allowed: () => true);
        await gateway.putConsent(['normal', 'health', 'finance'], account: 'u');
        final r = wire.requests.single;
        expect(r.method, 'PUT');
        expect(jsonDecode(r.body), {
          'consentVersion': 'ai-text-v2',
          'scope': ['normal', 'health', 'finance'],
        });
        expect(r.headers['Authorization'], 'Bearer synthetic-token');
        expect(r.headers['apikey'], 'public-fixture');
      },
    );

    test('DELETE gövdesiz', () async {
      final wire = _Wire();
      await _gateway(wire, allowed: () => true).deleteConsent(account: 'u');
      final r = wire.requests.single;
      expect(r.method, 'DELETE');
      expect(r.body, isEmpty);
    });

    test('normal içermeyen kapsam istemcide reddedilir, ağ yok', () async {
      final wire = _Wire();
      final gateway = _gateway(wire, allowed: () => true);
      expect(
        () => gateway.putConsent(['health'], account: 'u'),
        throwsArgumentError,
      );
      expect(() => gateway.putConsent([], account: 'u'), throwsArgumentError);
      expect(wire.requests, isEmpty);
    });

    test(
      'sunucu hatası ConsentRemote üzerinden hata olarak yükselir',
      () async {
        final wire = _Wire()..status = 401;
        final remote = AiGatewayConsentRemote(
          _gateway(wire, allowed: () => true),
        );
        await expectLater(
          remote.put(
            consentVersion: 'ai-text-v2',
            scope: ['normal'],
            account: 'u',
          ),
          throwsA(
            isA<AiGatewayException>().having(
              (e) => e.code,
              'code',
              'signed_out',
            ),
          ),
        );
      },
    );

    test('ConsentRemote yanlış metin sürümünü göndermez', () async {
      final wire = _Wire();
      final remote = AiGatewayConsentRemote(
        _gateway(wire, allowed: () => true),
      );
      await expectLater(
        remote.put(consentVersion: 'baska', scope: ['normal'], account: 'u'),
        throwsA(isA<ConsentRemoteFailure>()),
      );
      expect(wire.requests, isEmpty);
    });
    test(
      'oturum başka hesaba geçtiyse PUT ve DELETE hiç ağa gitmez (owner_changed)',
      () async {
        final wire = _Wire();
        final gateway = _gateway(wire, allowed: () => true);
        for (final call in <Future<void> Function()>[
          () => gateway.putConsent(['normal'], account: 'baska-hesap'),
          () => gateway.deleteConsent(account: 'baska-hesap'),
        ]) {
          await expectLater(
            call(),
            throwsA(
              isA<AiGatewayException>().having(
                (e) => e.code,
                'code',
                'owner_changed',
              ),
            ),
          );
        }
        expect(wire.requests, isEmpty);
      },
    );
  });
}
