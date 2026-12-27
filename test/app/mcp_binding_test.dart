// L2-167: the approval of a client's request through the real binding of the
// start (consentOverrides -> mcpRemoteOverride -> SupabaseMcpRemote) and a
// real Supabase client whose network is a fake: what leaves the phone, once,
// for the signed-in owner only.
import 'dart:convert';

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/app/di/consent_providers.dart' as di;
import 'package:lifeos/app/di/mcp_providers.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

import '../helpers/consent_fixtures.dart';

const _resource = 'https://fixture.invalid/functions/v1/mcp';
const _ownerA = '16700000-0000-4000-8000-00000000000a';
const _ownerB = '16700000-0000-4000-8000-00000000000b';

McpAuthorizeRequest _request() => parseMcpAuthorizeRequest(
  Uri.parse(
    '/lifeos/auth/mcp/authorize?response_type=code&client_id=known-client'
    '&redirect_uri=https%3A%2F%2Fclient.example%2Fcb'
    '&code_challenge=${'A' * 43}&code_challenge_method=S256&state=s1'
    '&resource=${Uri.encodeComponent(_resource)}',
  ),
  resource: _resource,
).$1!;

/// A session for [user], made at run time (no token text in the source).
String _session(String user) {
  String part(Map<String, Object> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  final exp = DateTime.now().add(const Duration(hours: 1));
  final access = [
    part({'alg': 'HS256', 'typ': 'JWT'}),
    part({'sub': user, 'exp': exp.millisecondsSinceEpoch ~/ 1000}),
    'sig-part',
  ].join('.');
  return jsonEncode({
    'access_token': access,
    'token_type': 'bearer',
    'expires_in': 3600,
    'refresh_token': 'refresh-part',
    'user': {
      'id': user,
      'aud': 'authenticated',
      'app_metadata': <String, Object>{},
      'user_metadata': <String, Object>{},
      'created_at': '2026-12-24T00:00:00Z',
      'is_anonymous': false,
    },
  });
}

class _Net {
  final calls = <(String, Map<String, dynamic>)>[];

  /// L2-169: false is a phone without a connection.
  bool online = true;

  /// L2-175: what the server says of the client.
  Object? facts = {
    'name': 'Known Client',
    'country': 'US',
    'termsUrl': 'https://client.example/terms',
    'training': 'choice',
  };
  SupabaseClient client() => SupabaseClient(
    'https://fixture.invalid',
    'anon-part',
    httpClient: MockClient((req) async {
      if (!online) throw http.ClientException('offline', req.url);
      final name = req.url.pathSegments.last;
      calls.add((name, jsonDecode(req.body) as Map<String, dynamic>));
      return switch (name) {
        'mcp_client_facts' => http.Response(
          jsonEncode(facts),
          200,
          headers: {'content-type': 'application/json'},
          request: req,
        ),
        _ => http.Response('', 204, request: req),
      };
    }),
  );
}

Future<ProviderContainer> _container({
  required SupabaseClient client,
  required String account,
  bool enabled = true,
  bool binding = true,
  bool adult = true,
}) async {
  final container = ProviderContainer(
    overrides: [
      mcpIsAdultProvider.overrideWithValue(() => adult),
      // The start's own list; its server side for external access is the
      // same mcpRemoteOverride, given here with the test's switch and client.
      ..._startWithoutMcp(),
      consentStoreProvider.overrideWithValue(
        InMemoryConsentStore(
          initial: consentFixture(
            granted: {ConsentPurpose.externalAccess},
            accountId: account,
          ),
        ),
      ),
      consentAccountIdProvider.overrideWithValue(account),
      if (binding) mcpRemoteOverride(enabled: enabled, client: () => client),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<McpApproval> _approve(ProviderContainer c) => c
    .read(mcpConnectServiceProvider)
    .approve(
      request: _request(),
      clientName: 'Known Client',
      categories: {McpCategory.life},
      periodDays: 7,
      enabledSensitive: const {},
      snapshot: (scope, days) async => {'metrics': <String, Object>{}},
    );

// An override names the provider it replaces in its text.
bool _isMcpBinding(Override o) => '$o'.startsWith('$mcpRemoteProvider.');

List<Override> _startWithoutMcp() => [
  for (final o in di.consentOverrides)
    if (!_isMcpBinding(o)) o,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('L2-169: a revocation made offline is sent by the start binding when '
      'the app comes back, for its own account', () async {
    final net = _Net();
    final client = net.client();
    addTearDown(client.dispose);
    await client.auth.setInitialSession(_session(_ownerA));
    final c = await _container(client: client, account: _ownerA);
    final service = c.read(mcpConnectServiceProvider);
    final id = (await _approve(c)).record.tokenId;

    net.online = false;
    expect(await service.revoke(id), isFalse);
    expect((await const McpTokenStore().list()).single.revokePending, isTrue);

    // The start: the account is signed in, still offline. Nothing is lost.
    bindPendingMcpRevokes(c);
    addTearDown(unbindPendingMcpRevokes);
    await pumpEventQueue();
    expect(net.calls.where((x) => x.$1 == 'mcp_revoke'), isEmpty);
    expect((await const McpTokenStore().list()).single.revokePending, isTrue);

    // Back online, the app comes back to the front: sent once.
    net.online = true;
    final binding = TestWidgetsFlutterBinding.instance;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpEventQueue();
    expect(net.calls.where((x) => x.$1 == 'mcp_revoke').map((x) => x.$2), [
      {'p_token_id': id},
    ]);
    expect((await const McpTokenStore().list()).single.revokePending, isFalse);
  });

  test(
    'L2-169: another account signed in sends nothing of the first',
    () async {
      final net = _Net();
      final client = net.client();
      addTearDown(client.dispose);
      await client.auth.setInitialSession(_session(_ownerA));
      final a = await _container(client: client, account: _ownerA);
      final id = (await _approve(a)).record.tokenId;
      net.online = false;
      await a.read(mcpConnectServiceProvider).revoke(id);
      net.online = true;

      await client.auth.setInitialSession(_session(_ownerB));
      final b = await _container(client: client, account: _ownerB);
      bindPendingMcpRevokes(b);
      addTearDown(unbindPendingMcpRevokes);
      await pumpEventQueue();
      expect(net.calls.where((x) => x.$1 == 'mcp_revoke'), isEmpty);
      expect((await const McpTokenStore().list()).single.revokePending, isTrue);
    },
  );

  test('L2-169: the start binds the sending of waiting revocations', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('bindPendingMcpRevokes(container);'));
  });

  test('the start binds the server side; off with the release switch', () {
    // Red without the line in consentOverrides.
    expect(di.consentOverrides.where(_isMcpBinding), hasLength(1));
    final off = ProviderContainer(overrides: [...di.consentOverrides]);
    addTearDown(off.dispose);
    // The build's switch is off: nothing can leave the phone.
    expect(off.read(mcpRemoteProvider), isA<DisabledMcpRemote>());
    expect(off.read(mcpRemoteProvider).available, isFalse);
  });

  test('approve: one call names the client, one grant leaves, once; the code '
      'goes only to the client', () async {
    final net = _Net();
    final client = net.client();
    addTearDown(client.dispose);
    await client.auth.setInitialSession(_session(_ownerA));
    final c = await _container(client: client, account: _ownerA);
    final service = c.read(mcpConnectServiceProvider);

    final facts = (await service.clientFacts(_request()))!;
    expect(facts.name, 'Known Client');
    expect(facts.country, 'US');
    expect(facts.terms, Uri.parse('https://client.example/terms'));
    expect(facts.training, McpTraining.choice);
    expect(net.calls.single.$1, 'mcp_client_facts');
    expect(net.calls.single.$2, {
      'p_client_id': 'known-client',
      'p_redirect_uri': 'https://client.example/cb',
    });

    final approval = await _approve(c);
    final grant = net.calls.last;
    expect(grant.$1, 'mcp_authorize');
    final code = approval.redirect.queryParameters['code']!;
    expect(grant.$2['p_client_id'], 'known-client');
    expect(grant.$2['p_redirect_uri'], 'https://client.example/cb');
    expect(grant.$2['p_resource'], _resource);
    expect(grant.$2['p_categories'], ['life']);
    expect(grant.$2['p_challenge_method'], 'S256');
    expect(grant.$2['p_code_challenge'], 'A' * 43);
    expect(grant.$2['p_code_sha256'], matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(grant.$2['p_wrapped_key'], matches(RegExp(r'^[A-Za-z0-9+/]{80}$')));
    // Neither the code nor the key travels to the server.
    expect(jsonEncode(grant.$2).contains(code), isFalse);
    expect(approval.redirect.queryParameters['state'], 's1');

    // Retry of the same request: no second grant, the same answer.
    final again = await _approve(c);
    expect(again.redirect, approval.redirect);
    expect(net.calls.where((x) => x.$1 == 'mcp_authorize'), hasLength(1));
    expect(await c.read(mcpTokensProvider.future), hasLength(1));

    // Revoke goes out for the owner.
    await service.revoke(approval.record.tokenId);
    expect(net.calls.last.$1, 'mcp_revoke');
    expect(net.calls.last.$2, {'p_token_id': approval.record.tokenId});
  });

  test('another owner: the session of another account sends nothing', () async {
    final net = _Net();
    final client = net.client();
    addTearDown(client.dispose);
    // The app's account is B, the client's session is A.
    await client.auth.setInitialSession(_session(_ownerA));
    final c = await _container(client: client, account: _ownerB);
    await expectLater(_approve(c), throwsA(isA<McpUnavailable>()));
    await expectLater(
      c.read(mcpConnectServiceProvider).clientFacts(_request()),
      throwsA(isA<McpUnavailable>()),
    );
    expect(net.calls, isEmpty);
    expect(await const McpTokenStore().list(), isEmpty);
  });

  test('L2-175: a client without its country, its terms or its answer on '
      'training is not offered', () async {
    final net = _Net();
    final client = net.client();
    addTearDown(client.dispose);
    await client.auth.setInitialSession(_session(_ownerA));
    final c = await _container(client: client, account: _ownerA);
    final whole = net.facts! as Map<String, String>;
    for (final bad in <Object?>[
      null,
      'Known Client',
      for (final k in whole.keys) {...whole}..remove(k),
      {...whole, 'name': ' '},
      {...whole, 'country': 'ZZ'},
      {...whole, 'country': 'us'},
      {...whole, 'termsUrl': 'http://client.example/terms'},
      {...whole, 'termsUrl': 'https://a@client.example/terms'},
      {...whole, 'termsUrl': 'https://'},
      {...whole, 'training': 'perhaps'},
    ]) {
      net.facts = bad;
      expect(
        await c.read(mcpConnectServiceProvider).clientFacts(_request()),
        isNull,
        reason: '$bad',
      );
    }
  });

  test('L2-175: without the adult answer nothing is asked and nothing '
      'approved', () async {
    final net = _Net();
    final client = net.client();
    addTearDown(client.dispose);
    await client.auth.setInitialSession(_session(_ownerA));
    final c = await _container(client: client, account: _ownerA, adult: false);
    await expectLater(
      c.read(mcpConnectServiceProvider).clientFacts(_request()),
      throwsA(isA<McpUnavailable>()),
    );
    await expectLater(_approve(c), throwsA(isA<McpUnavailable>()));
    expect(net.calls, isEmpty);
  });

  test('no session: nothing is sent', () async {
    final net = _Net();
    final client = net.client();
    addTearDown(client.dispose);
    final c = await _container(client: client, account: _ownerA);
    await expectLater(_approve(c), throwsA(isA<McpUnavailable>()));
    expect(net.calls, isEmpty);
  });

  test('without the binding the approval cannot be given at all', () async {
    final net = _Net();
    final client = net.client();
    addTearDown(client.dispose);
    await client.auth.setInitialSession(_session(_ownerA));
    final c = await _container(
      client: client,
      account: _ownerA,
      enabled: false,
    );
    await expectLater(_approve(c), throwsA(isA<McpUnavailable>()));
    expect(net.calls, isEmpty);
  });
}
