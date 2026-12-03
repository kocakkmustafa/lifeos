// K6-A istemci akışı: kur, yenile, iptal; sunucu yokken hiçbir şey kalmaz.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

class _Remote implements McpRemote {
  final registered = <String, (McpTokenRecord, String, McpEnvelope)>{};
  final refreshed = <String, (Set<McpCategory>, McpEnvelope)>{};
  final revoked = <String>[];

  @override
  bool get available => true;

  @override
  Future<void> register({
    required McpTokenRecord record,
    required String keySha256,
    required McpEnvelope envelope,
  }) async => registered[record.tokenId] = (record, keySha256, envelope);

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
  @override
  Future<List<int>?> read(String tokenId) async => keys[tokenId];
  @override
  Future<void> write(String tokenId, List<int> key) async =>
      keys[tokenId] = key;
  @override
  Future<void> delete(String tokenId) async => keys.remove(tokenId);
}

final _now = DateTime(2026, 11, 2, 9);

Future<Map<String, Object?>> _snap(Set<McpCategory> scope) async => {
  'categories': [for (final c in scope) c.name]..sort(),
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('kur: sunucuya yalnız özet ve şifreli zarf; anahtar cihazda', () async {
    final remote = _Remote();
    final vault = _Vault();
    final service = McpConnectService(
      consentGranted: () => true,
      remote: remote,
      vault: vault,
      clock: () => _now,
    );
    final token = await service.connect(
      label: ' Claude ',
      categories: {McpCategory.health, McpCategory.education},
      days: 30,
      enabledSensitive: const {}, // sağlık K3'te kapalı
      snapshot: _snap,
    );
    final secret = McpTokenSecret.parse(token)!;
    final (record, keySha, envelope) = remote.registered[secret.tokenId]!;
    expect(record.label, 'Claude');
    expect(record.categories, {McpCategory.education});
    expect(record.expiresAt, _now.add(const Duration(days: 30)));
    expect(keySha, McpEnvelope.keySha256Hex(secret.key));
    expect(await envelope.open(key: secret.key, tokenId: secret.tokenId), {
      'categories': ['education'],
    });
    expect(vault.keys[secret.tokenId], secret.key);
    final stored = await const McpTokenStore().list();
    expect(stored.single.tokenId, secret.tokenId);
    // Token metni cihazda saklanmaz.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(McpTokenStore.prefsKey)!.contains(token), isFalse);
  });

  test('yenile: K3 kapanan kategori açık tokendan o an düşer', () async {
    final remote = _Remote();
    final service = McpConnectService(
      consentGranted: () => true,
      remote: remote,
      vault: _Vault(),
      clock: () => _now,
    );
    final token = await service.connect(
      label: 'x',
      categories: {McpCategory.finance, McpCategory.life},
      days: 7,
      enabledSensitive: const {'finance'},
      snapshot: _snap,
    );
    final id = McpTokenSecret.parse(token)!.tokenId;
    await service.refreshAll(enabledSensitive: const {}, snapshot: _snap);
    expect(remote.refreshed[id]!.$1, {McpCategory.life});
  });

  test('iptal: anahtar silinir, kayıt iptal olur, sunucuya gider', () async {
    final remote = _Remote();
    final vault = _Vault();
    final service = McpConnectService(
      consentGranted: () => true,
      remote: remote,
      vault: vault,
      clock: () => _now,
    );
    final id = McpTokenSecret.parse(
      await service.connect(
        label: 'x',
        categories: {McpCategory.life},
        days: 7,
        enabledSensitive: const {},
        snapshot: _snap,
      ),
    )!.tokenId;
    await service.revoke(id);
    expect(vault.keys, isEmpty);
    expect(remote.revoked, [id]);
    final r = (await const McpTokenStore().list()).single;
    expect(r.isActive(_now), isFalse);
    // İptal edilmiş token yenilenmez.
    await service.refreshAll(enabledSensitive: const {}, snapshot: _snap);
    expect(remote.refreshed, isEmpty);
  });

  test('sunucu yokken kurulamaz ve hiçbir şey saklanmaz', () async {
    final vault = _Vault();
    final service = McpConnectService(
      consentGranted: () => true,
      remote: const DisabledMcpRemote(),
      vault: vault,
    );
    await expectLater(
      service.connect(
        label: 'x',
        categories: {McpCategory.life},
        days: 7,
        enabledSensitive: const {},
        snapshot: _snap,
      ),
      throwsA(isA<McpUnavailable>()),
    );
    expect(vault.keys, isEmpty);
    expect(await const McpTokenStore().list(), isEmpty);
  });

  test('boş kapsam ya da desteklenmeyen süre reddedilir', () async {
    final service = McpConnectService(
      remote: _Remote(),
      vault: _Vault(),
      consentGranted: () => true,
    );
    await expectLater(
      service.connect(
        label: 'x',
        categories: {McpCategory.health},
        days: 30,
        enabledSensitive: const {},
        snapshot: _snap,
      ),
      throwsArgumentError,
    );
    await expectLater(
      service.connect(
        label: 'x',
        categories: {McpCategory.life},
        days: 14,
        enabledSensitive: const {},
        snapshot: _snap,
      ),
      throwsArgumentError,
    );
  });

  test('yayın bayrağı varsayılan kapalı', () {
    expect(McpConfig.enabled, isFalse);
  });

  group('R4 rıza kapısı (LIFE-155)', () {
    test('izin kapalıyken kur sunucuya ve depoya HİÇ gitmez', () async {
      final remote = _Remote();
      final vault = _Vault();
      final service = McpConnectService(
        consentGranted: () => false,
        remote: remote,
        vault: vault,
        clock: () => _now,
      );
      await expectLater(
        service.connect(
          label: 'x',
          categories: {McpCategory.education},
          days: 30,
          enabledSensitive: const {},
          snapshot: (_) async => fail('özet bile kurulmamalı'),
        ),
        throwsA(isA<McpConsentRequired>()),
      );
      expect(remote.registered, isEmpty);
      expect(vault.keys, isEmpty);
      expect(await const McpTokenStore().list(), isEmpty);
    });

    test('izin kapalıyken yenile sunucuya gitmez', () async {
      final remote = _Remote();
      final vault = _Vault();
      var granted = true;
      final service = McpConnectService(
        consentGranted: () => granted,
        remote: remote,
        vault: vault,
        clock: () => _now,
      );
      await service.connect(
        label: 'x',
        categories: {McpCategory.education},
        days: 30,
        enabledSensitive: const {},
        snapshot: _snap,
      );
      granted = false;
      await service.refreshAll(
        enabledSensitive: const {},
        snapshot: (_) async => fail('özet kurulmamalı'),
      );
      expect(remote.refreshed, isEmpty);
    });

    test(
      'izin kapalıyken de iptal çalışır; revokeAll hepsini iptal eder',
      () async {
        final remote = _Remote();
        final vault = _Vault();
        var granted = true;
        final service = McpConnectService(
          consentGranted: () => granted,
          remote: remote,
          vault: vault,
          clock: () => _now,
        );
        for (final label in ['a', 'b']) {
          await service.connect(
            label: label,
            categories: {McpCategory.education},
            days: 30,
            enabledSensitive: const {},
            snapshot: _snap,
          );
        }
        granted = false; // R4 geri çekildi
        expect(await service.revokeAll(), 0);
        expect(remote.revoked, hasLength(2));
        expect(vault.keys, isEmpty, reason: 'anahtarlar cihazdan silindi');
        final stored = await const McpTokenStore().list();
        expect(stored.every((r) => r.revokedAt != null), isTrue);
        // İkinci çağrı yeni iptal üretmez.
        expect(await service.revokeAll(), 0);
        expect(remote.revoked, hasLength(2));
      },
    );
  });
}
