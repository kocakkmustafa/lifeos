// K6-A istemci akışı. L2-167: erişim yalnız bir istemci isteğinin onayıyla
// verilir (kod akışı); onay, ret, yenile, iptal; sunucu yokken hiçbir şey
// kalmaz; tekrar ikinci kayıt açmaz; başka hesabın bağlantısı bitirilmez.
import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_code_grant.dart';
import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

class _Grant {
  _Grant(
    this.request,
    this.record,
    this.codeSha,
    this.keySha,
    this.wrapped,
    this.envelope,
  );
  final McpAuthorizeRequest request;
  final McpTokenRecord record;
  final String codeSha;
  final String keySha;
  final String wrapped;
  final McpEnvelope envelope;
}

class _Remote implements McpRemote {
  final grants = <_Grant>[];
  final refreshed = <String, (Set<McpCategory>, McpEnvelope)>{};
  final revoked = <String>[];
  Object? failNext;

  /// Runs while the server takes an approval; once.
  Future<void> Function()? whileTaking;

  @override
  bool get available => true;

  @override
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  }) async => clientId == 'known-client'
      ? McpClientFacts(
          name: 'Known',
          country: 'US',
          terms: Uri.parse('https://client.example/terms'),
          training: McpTraining.choice,
        )
      : null;

  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
    required McpEnvelope envelope,
  }) async {
    final f = failNext;
    failNext = null;
    if (f != null) throw f;
    grants.add(
      _Grant(request, record, codeSha256, keySha256, wrappedKey, envelope),
    );
    final during = whileTaking;
    whileTaking = null;
    await during?.call();
  }

  @override
  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  }) async => refreshed[tokenId] = (categories, envelope);

  @override
  Future<void> revoke(String tokenId) async => revoked.add(tokenId);

  @override
  Future<List<McpAccessEntry>> accessLog(String tokenId) async => const [];
}

class _Vault implements McpKeyVault {
  final keys = <String, List<int>>{};

  /// Runs while a key is written; once.
  void Function()? whileWriting;
  @override
  Future<List<int>?> read(String tokenId) async => keys[tokenId];
  @override
  Future<void> write(String tokenId, List<int> key) async {
    keys[tokenId] = key;
    final during = whileWriting;
    whileWriting = null;
    during?.call();
  }

  @override
  Future<void> delete(String tokenId) async => keys.remove(tokenId);
}

class _BrokenVault extends _Vault {
  @override
  Future<void> write(String tokenId, List<int> key) async =>
      throw StateError('locked');
}

final _now = DateTime(2026, 11, 2, 9);
const _resource = 'https://fixture.invalid/functions/v1/mcp';

Future<Map<String, Object?>> _snap(Set<McpCategory> scope, int days) async => {
  'categories': [for (final c in scope) c.name]..sort(),
  'days': days,
};

McpAuthorizeRequest _request({
  String state = 'st-1',
  String scope = '',
  String challenge = 'A',
}) => parseMcpAuthorizeRequest(
  Uri.parse(
    'https://links.yulalab.com/lifeos/auth/mcp/authorize'
    '?response_type=code&client_id=known-client'
    '&redirect_uri=${Uri.encodeComponent('https://client.example/cb?x=1')}'
    '&code_challenge=${challenge * 43}&code_challenge_method=S256'
    '&state=$state&resource=${Uri.encodeComponent(_resource)}'
    '${scope.isEmpty ? '' : '&scope=${Uri.encodeComponent(scope)}'}',
  ),
  resource: _resource,
).$1!;

McpConnectService _service(
  _Remote remote,
  _Vault vault, {
  bool Function()? consent,
  bool Function()? adult,
  String? Function()? account,
}) => McpConnectService(
  consentGranted: consent ?? () => true,
  isAdult: adult ?? () => true,
  accountId: account ?? () => 'owner-a',
  remote: remote,
  vault: vault,
  clock: () => _now,
  random: Random(7),
);

Future<McpApproval> _approve(
  McpConnectService s, {
  McpAuthorizeRequest? request,
  Set<McpCategory> categories = const {McpCategory.life},
  int period = 30,
  Set<String> enabled = const {},
  McpSnapshotSource snapshot = _snap,
}) => s.approve(
  request: request ?? _request(),
  clientName: 'Known',
  categories: categories,
  periodDays: period,
  enabledSensitive: enabled,
  snapshot: snapshot,
);

/// The summary of the records after the erase.
Future<Map<String, Object?>> _later(Set<McpCategory> scope, int days) async => {
  'later': true,
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    BackupLifecycle.debugResetForTesting();
  });

  group('the data of the device is erased', () {
    // The erase of a test takes nothing itself: what is gone after it, the
    // service did not leave.
    Future<void> erase() => BackupLifecycle.wipe(() async {});

    Future<void> nothingLeft(_Vault vault) async {
      expect(vault.keys, isEmpty);
      expect(await const McpTokenStore().list(), isEmpty);
    }

    Future<void> approvedAnew(
      McpConnectService s,
      _Remote remote,
      _Vault vault,
    ) async {
      final again = await _approve(s, snapshot: _later);
      expect(remote.grants, hasLength(2));
      final g = remote.grants.last;
      final code = again.redirect.queryParameters['code']!;
      expect(g.codeSha, McpCodeGrant.codeSha256Hex(code));
      expect(g.codeSha, isNot(remote.grants.first.codeSha));
      final key = vault.keys[g.record.tokenId]!;
      expect(await g.envelope.open(key: key, tokenId: g.record.tokenId), {
        'later': true,
      });
      expect(
        (await const McpTokenStore().list()).single.tokenId,
        g.record.tokenId,
      );
    }

    test('while the server takes the approval: ended there, nothing kept, and '
        'the same request is approved anew', () async {
      final remote = _Remote()..whileTaking = erase;
      final vault = _Vault();
      final s = _service(remote, vault);
      await expectLater(_approve(s), throwsA(isA<BackupOperationCancelled>()));
      await nothingLeft(vault);
      expect(remote.revoked, [remote.grants.single.record.tokenId]);
      await approvedAnew(s, remote, vault);
    });

    test(
      'an erase that still runs when the server answers: the same',
      () async {
        final end = Completer<void>();
        late final Future<void> wiped;
        final remote = _Remote();
        remote.whileTaking = () async {
          wiped = BackupLifecycle.wipe(() => end.future);
        };
        final vault = _Vault();
        final s = _service(remote, vault);
        await expectLater(
          _approve(s),
          throwsA(isA<BackupOperationCancelled>()),
        );
        await nothingLeft(vault);
        expect(remote.revoked, hasLength(1));
        // Not before the erase is over.
        await expectLater(
          _approve(s),
          throwsA(isA<BackupOperationCancelled>()),
        );
        expect(remote.grants, hasLength(1));
        end.complete();
        await wiped;
        await approvedAnew(s, remote, vault);
      },
    );

    test('while the connection is kept here: the erase waits until it is '
        'taken back', () async {
      late final Future<void> wiped;
      var keysAtErase = -1;
      var listedAtErase = -1;
      final vault = _Vault();
      vault.whileWriting = () => wiped = BackupLifecycle.wipe(() async {
        keysAtErase = vault.keys.length;
        listedAtErase = (await const McpTokenStore().list()).length;
      });
      final remote = _Remote();
      final s = _service(remote, vault);
      await expectLater(_approve(s), throwsA(isA<BackupOperationCancelled>()));
      await wiped;
      expect((keysAtErase, listedAtErase), (0, 0));
      await nothingLeft(vault);
      expect(remote.revoked, hasLength(1));
      await approvedAnew(s, remote, vault);
    });

    test('before the server is asked: it is not asked', () async {
      final remote = _Remote();
      final vault = _Vault();
      await expectLater(
        _approve(
          _service(remote, vault),
          snapshot: (scope, days) async {
            await erase();
            return _snap(scope, days);
          },
        ),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(remote.grants, isEmpty);
      await nothingLeft(vault);
    });

    test('after an approval: its held answer is not given again', () async {
      final remote = _Remote();
      final s = _service(remote, _Vault());
      final first = await _approve(s);
      await erase();
      final again = await _approve(s, snapshot: _later);
      expect(again.redirect, isNot(first.redirect));
      expect(remote.grants, hasLength(2));
    });

    test('with the sign-out of the account: another session is not asked to '
        'end it', () async {
      String? account = 'owner-a';
      final remote = _Remote();
      remote.whileTaking = () async {
        account = null;
        await erase();
      };
      final vault = _Vault();
      await expectLater(
        _approve(_service(remote, vault, account: () => account)),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(remote.revoked, isEmpty);
      await nothingLeft(vault);
    });

    test('a refresh does not send a summary read before it', () async {
      final remote = _Remote();
      final s = _service(remote, _Vault());
      await _approve(s);
      await s.refreshAll(
        enabledSensitive: const {},
        snapshot: (scope, days) async {
          await erase();
          return _snap(scope, days);
        },
      );
      expect(remote.refreshed, isEmpty);
    });
  });

  test('onay: sunucuya kodun özeti, mühürlü anahtar ve şifreli özet; istemciye '
      'kod ve state', () async {
    final remote = _Remote();
    final vault = _Vault();
    final approval = await _approve(
      _service(remote, vault),
      categories: {McpCategory.health, McpCategory.education},
      period: 7,
    );
    final g = remote.grants.single;
    // Sağlık K3'te kapalı: kapsamdan düşer.
    expect(g.record.categories, {McpCategory.education});
    expect(g.record.label, 'Known');
    expect(g.record.ownerId, 'owner-a');
    expect(g.record.expiresAt, _now.add(kMcpGrantLifetime));
    final back = approval.redirect;
    expect(back.host, 'client.example');
    expect(back.queryParameters['x'], '1');
    expect(back.queryParameters['state'], 'st-1');
    final code = back.queryParameters['code']!;
    expect(code, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    expect(g.codeSha, McpCodeGrant.codeSha256Hex(code));
    expect(g.wrapped, matches(RegExp(r'^[A-Za-z0-9+/]{80}$')));
    final key = vault.keys[g.record.tokenId]!;
    expect(g.keySha, McpEnvelope.keySha256Hex(key));
    expect(await g.envelope.open(key: key, tokenId: g.record.tokenId), {
      'categories': ['education'],
      'days': 7,
    });
    // Kod ve anahtar cihazın kayıt listesinde yok.
    final prefs = await SharedPreferences.getInstance();
    final kept = prefs.getString(McpTokenStore.prefsKey)!;
    expect(kept.contains(code), isFalse);
    expect(
      (await const McpTokenStore().list()).single.tokenId,
      g.record.tokenId,
    );
  });

  test(
    'tekrar: aynı istek ikinci kez onaylanınca ikinci kayıt yok, aynı yanıt',
    () async {
      final remote = _Remote();
      final s = _service(remote, _Vault());
      final first = _approve(s);
      final second = _approve(s); // çift dokunuş
      expect((await first).redirect, (await second).redirect);
      final third = await _approve(s); // yanıt kayboldu, yeniden
      expect(third.redirect, (await first).redirect);
      expect(remote.grants, hasLength(1));
      expect(await const McpTokenStore().list(), hasLength(1));
      // Başka bir istek (başka state) ayrı bir onaydır.
      await _approve(s, request: _request(state: 'st-2'));
      expect(remote.grants, hasLength(2));
    },
  );

  test('another account never gets the answer held for the first', () async {
    final remote = _Remote();
    var account = 'owner-a';
    final s = _service(remote, _Vault(), account: () => account);
    final first = await _approve(s);
    account = 'owner-b';
    final second = await _approve(s);
    expect(second.redirect, isNot(first.redirect));
    expect(second.record.ownerId, 'owner-b');
    expect(remote.grants, hasLength(2));
  });

  test('a request shown to one account is not approved for another', () async {
    final remote = _Remote();
    final s = _service(remote, _Vault(), account: () => 'owner-b');
    await expectLater(
      s.approve(
        request: _request(),
        clientName: 'Known',
        categories: const {McpCategory.life},
        periodDays: 30,
        enabledSensitive: const {},
        snapshot: _snap,
        expectedOwner: 'owner-a',
      ),
      throwsA(isA<McpNotOwner>()),
    );
    expect(remote.grants, isEmpty);
  });

  test('a held answer is not given again once the consent is gone', () async {
    final remote = _Remote();
    var granted = true;
    final s = _service(remote, _Vault(), consent: () => granted);
    await _approve(s);
    granted = false;
    await expectLater(_approve(s), throwsA(isA<McpConsentRequired>()));
  });

  test(
    'kept nowhere here: the server ends the grant, no code goes out',
    () async {
      final remote = _Remote();
      final s = _service(remote, _BrokenVault());
      await expectLater(_approve(s), throwsStateError);
      expect(remote.revoked, [remote.grants.single.record.tokenId]);
      expect(await const McpTokenStore().list(), isEmpty);
    },
  );

  test('L2-175: no refresh without the adult answer', () async {
    final remote = _Remote();
    final vault = _Vault();
    await _approve(_service(remote, vault));
    var made = 0;
    await _service(remote, vault, adult: () => false).refreshAll(
      enabledSensitive: const {},
      snapshot: (scope, d) async {
        made++;
        return _snap(scope, d);
      },
    );
    expect(made, 0);
  });

  test('a refresh sends the period that was approved, no more', () async {
    final remote = _Remote();
    final s = _service(remote, _Vault());
    await _approve(s, period: 30);
    final days = <int>[];
    await s.refreshAll(
      enabledSensitive: const {},
      snapshot: (scope, d) async {
        days.add(d);
        return _snap(scope, d);
      },
    );
    expect(days, [30]);
    final stored = (await const McpTokenStore().list()).single;
    expect(stored.periodDays, 30);
    expect(McpTokenRecord.fromJson(stored.toJson()).periodDays, 30);
    // A record written before it has a period gets the narrowest.
    final old = stored.toJson()..remove('periodDays');
    expect(McpTokenRecord.fromJson(old).periodDays, kMcpNarrowestPeriodDays);
  });

  test('sunucu reddederse hiçbir şey kalmaz ve yeniden denenebilir', () async {
    final remote = _Remote()..failNext = StateError('down');
    final vault = _Vault();
    final s = _service(remote, vault);
    await expectLater(_approve(s), throwsStateError);
    expect(vault.keys, isEmpty);
    expect(await const McpTokenStore().list(), isEmpty);
    await _approve(s);
    expect(remote.grants, hasLength(1));
  });

  test('istemcinin adını verdiği alanlar dışında kapsam yok', () async {
    final remote = _Remote();
    await _approve(
      _service(remote, _Vault()),
      request: _request(scope: 'read:life'),
      categories: {McpCategory.life, McpCategory.education},
    );
    expect(remote.grants.single.record.categories, {McpCategory.life});
  });

  test(
    'ret: istemci access_denied alır, sunucuya ve depoya bir şey gitmez',
    () async {
      final remote = _Remote();
      final s = _service(remote, _Vault());
      final back = s.deny(_request());
      expect(back.queryParameters['error'], 'access_denied');
      expect(back.queryParameters['state'], 'st-1');
      expect(back.queryParameters.containsKey('code'), isFalse);
      expect(remote.grants, isEmpty);
      expect(await const McpTokenStore().list(), isEmpty);
    },
  );

  test('yenile: K3 kapanan kategori açık bağlantıdan o an düşer', () async {
    final remote = _Remote();
    final s = _service(remote, _Vault());
    await _approve(
      s,
      categories: {McpCategory.finance, McpCategory.life},
      enabled: const {'finance'},
    );
    final id = remote.grants.single.record.tokenId;
    await s.refreshAll(enabledSensitive: const {}, snapshot: _snap);
    expect(remote.refreshed[id]!.$1, {McpCategory.life});
  });

  test('iptal: anahtar silinir, kayıt iptal olur, sunucuya gider', () async {
    final remote = _Remote();
    final vault = _Vault();
    final s = _service(remote, vault);
    await _approve(s);
    final id = remote.grants.single.record.tokenId;
    await s.revoke(id);
    expect(vault.keys, isEmpty);
    expect(remote.revoked, [id]);
    final r = (await const McpTokenStore().list()).single;
    expect(r.isActive(_now), isFalse);
    await s.refreshAll(enabledSensitive: const {}, snapshot: _snap);
    expect(remote.refreshed, isEmpty);
  });

  test('başka hesap: bağlantı listelenmez, bitirilemez, yenilenmez', () async {
    final remote = _Remote();
    final vault = _Vault();
    var account = 'owner-a';
    final s = _service(remote, vault, account: () => account);
    await _approve(s);
    final id = remote.grants.single.record.tokenId;
    account = 'owner-b';
    expect(await s.list(), isEmpty);
    await expectLater(s.revoke(id), throwsA(isA<McpNotOwner>()));
    expect(await s.revokeAll(), 0);
    await s.refreshAll(enabledSensitive: const {}, snapshot: _snap);
    expect(remote.revoked, isEmpty);
    expect(remote.refreshed, isEmpty);
    expect(vault.keys, contains(id));
    // Oturum yokken de.
    account = '';
    expect(await s.list(), isEmpty);
    // Sahibi görür ve bitirir.
    account = 'owner-a';
    expect((await s.list()).single.tokenId, id);
    await s.revoke(id);
    expect(remote.revoked, [id]);
  });

  test('oturum yokken onay yok', () async {
    final remote = _Remote();
    await expectLater(
      _approve(_service(remote, _Vault(), account: () => null)),
      throwsA(isA<McpUnavailable>()),
    );
    expect(remote.grants, isEmpty);
  });

  test('sunucu yokken onaylanamaz ve hiçbir şey saklanmaz', () async {
    final vault = _Vault();
    final s = McpConnectService(
      consentGranted: () => true,
      isAdult: () => true,
      accountId: () => 'owner-a',
      remote: const DisabledMcpRemote(),
      vault: vault,
    );
    await expectLater(_approve(s), throwsA(isA<McpUnavailable>()));
    await expectLater(
      s.clientFacts(_request()),
      throwsA(isA<McpUnavailable>()),
    );
    expect(vault.keys, isEmpty);
    expect(await const McpTokenStore().list(), isEmpty);
  });

  test(
    'L2-175: the health area is refused also when its memory is on',
    () async {
      final remote = _Remote();
      await expectLater(
        _approve(
          _service(remote, _Vault()),
          categories: {McpCategory.health},
          enabled: {'health'},
        ),
        throwsArgumentError,
      );
      expect(remote.grants, isEmpty);
    },
  );

  test('boş kapsam ya da desteklenmeyen dönem reddedilir', () async {
    final s = _service(_Remote(), _Vault());
    await expectLater(
      _approve(s, categories: {McpCategory.health}),
      throwsArgumentError,
    );
    await expectLater(_approve(s, period: 14), throwsArgumentError);
  });

  test('yayın bayrağı varsayılan kapalı', () {
    expect(McpConfig.enabled, isFalse);
  });

  test('hedef adresi sunucunun adıyla aynı; https olmadan yok', () {
    expect(mcpResource('https://project.example'), _resourceOf('project'));
    expect(mcpResource('https://project.example/'), _resourceOf('project'));
    expect(mcpResource('http://project.example'), isNull);
    expect(mcpResource(''), isNull);
  });

  group('R4 rıza kapısı (LIFE-155)', () {
    test(
      'izin kapalıyken onay ve istemci sorusu sunucuya HİÇ gitmez',
      () async {
        final remote = _Remote();
        final vault = _Vault();
        final s = _service(remote, vault, consent: () => false);
        await expectLater(
          _approve(s, snapshot: (_, _) async => fail('özet bile kurulmamalı')),
          throwsA(isA<McpConsentRequired>()),
        );
        await expectLater(
          s.clientFacts(_request()),
          throwsA(isA<McpConsentRequired>()),
        );
        expect(remote.grants, isEmpty);
        expect(vault.keys, isEmpty);
        expect(await const McpTokenStore().list(), isEmpty);
      },
    );

    test('izin kapalıyken yenile sunucuya gitmez', () async {
      final remote = _Remote();
      var granted = true;
      final s = _service(remote, _Vault(), consent: () => granted);
      await _approve(s);
      granted = false;
      await s.refreshAll(
        enabledSensitive: const {},
        snapshot: (_, _) async => fail('özet kurulmamalı'),
      );
      expect(remote.refreshed, isEmpty);
    });

    test(
      'izin kapalıyken de iptal çalışır; revokeAll hepsini iptal eder',
      () async {
        final remote = _Remote();
        final vault = _Vault();
        var granted = true;
        final s = _service(remote, vault, consent: () => granted);
        for (final st in ['a', 'b']) {
          await _approve(s, request: _request(state: st));
        }
        granted = false; // R4 geri çekildi
        expect(await s.revokeAll(), 0);
        expect(remote.revoked, hasLength(2));
        expect(vault.keys, isEmpty, reason: 'anahtarlar cihazdan silindi');
        final stored = await const McpTokenStore().list();
        expect(stored.every((r) => r.revokedAt != null), isTrue);
        expect(await s.revokeAll(), 0);
        expect(remote.revoked, hasLength(2));
      },
    );
  });
}

String _resourceOf(String name) => 'https://$name.example/functions/v1/mcp';
