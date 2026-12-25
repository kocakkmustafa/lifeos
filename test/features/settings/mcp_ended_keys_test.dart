// L2-168: the key of an external connection leaves the device when the
// connection ends (its time ran out, or it was revoked), at start and before
// each list; an open one keeps its key, and the record stays for its log.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

const _resource = 'https://fixture.invalid/functions/v1/mcp';

class _Remote implements McpRemote {
  final revoked = <String>[];
  @override
  bool get available => true;
  @override
  Future<String?> clientName({
    required String clientId,
    required String redirectUri,
  }) async => 'Known';
  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
    required McpEnvelope envelope,
  }) async {}
  @override
  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  }) async {}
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

class _LockedVault extends _Vault {
  @override
  Future<List<int>?> read(String tokenId) async => throw StateError('locked');
}

McpAuthorizeRequest _request(String state) => parseMcpAuthorizeRequest(
  Uri.parse(
    'https://links.yulalab.com/lifeos/auth/mcp/authorize'
    '?response_type=code&client_id=known-client'
    '&redirect_uri=${Uri.encodeComponent('https://client.example/cb')}'
    '&code_challenge=${'A' * 43}&code_challenge_method=S256'
    '&state=$state&resource=${Uri.encodeComponent(_resource)}',
  ),
  resource: _resource,
).$1!;

Future<Map<String, Object?>> _snap(Set<McpCategory> scope, int days) async => {
  'metrics': <String, Object?>{},
};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  var now = DateTime(2026, 11, 2, 9);
  var owner = 'owner-a';
  McpConnectService service(_Remote remote, McpKeyVault vault) =>
      McpConnectService(
        remote: remote,
        vault: vault,
        consentGranted: () => true,
        accountId: () => owner,
        clock: () => now,
        random: Random(3),
      );

  Future<String> approve(McpConnectService s, String state) async =>
      (await s.approve(
        request: _request(state),
        clientName: 'Known',
        categories: const {McpCategory.life},
        periodDays: 7,
        enabledSensitive: const {},
        snapshot: _snap,
      )).record.tokenId;

  test('an ended connection loses its key, an open one keeps it', () async {
    now = DateTime(2026, 11, 2, 9);
    owner = 'owner-a';
    final remote = _Remote();
    final vault = _Vault();
    final s = service(remote, vault);
    final old = await approve(s, 'old');
    final gone = await approve(s, 'revoked');
    owner = 'owner-b';
    final other = await approve(s, 'other-account');
    owner = 'owner-a';
    await s.revoke(gone);
    expect(vault.keys.keys, unorderedEquals([old, other]));

    // Still inside the lifetime: nothing goes.
    now = now.add(kMcpGrantLifetime - const Duration(seconds: 1));
    final fresh = await approve(s, 'fresh');
    expect(await s.dropEndedKeys(), 0);
    expect(vault.keys.keys, unorderedEquals([old, other, fresh]));

    // The lifetime of the first two is over: listing drops both keys, also
    // that of the other account (not listed), and keeps the fresh one.
    now = now.add(const Duration(seconds: 1));
    final listed = await s.list();
    expect(vault.keys.keys, [fresh]);
    // The records stay for their log.
    expect(listed.map((r) => r.tokenId), containsAll([old, gone, fresh]));
    expect(listed.map((r) => r.tokenId), isNot(contains(other)));
    // A second pass finds nothing more.
    expect(await s.dropEndedKeys(), 0);
  });

  test('a locked key store does not hide the list', () async {
    now = DateTime(2026, 11, 2, 9);
    owner = 'owner-a';
    final vault = _Vault();
    final id = await approve(service(_Remote(), vault), 'a');
    now = now.add(kMcpGrantLifetime);
    final locked = _LockedVault()..keys.addAll(vault.keys);
    final listed = await service(_Remote(), locked).list();
    expect(listed.single.tokenId, id);
  });

  test('the app drops ended keys at start', () {
    // The composition root calls it once, before anything is shown.
    final main = File('lib/main.dart').readAsStringSync();
    expect(
      RegExp(
        r'container\s*\.read\(mcpConnectServiceProvider\)\s*\.dropEndedKeys\(\)',
      ).hasMatch(main),
      isTrue,
    );
  });
}
