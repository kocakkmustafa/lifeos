// L2-167: the form of a client's request; everything wrong is refused before
// anything is shown, and never answered by a redirect.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/crypto/mcp_code_grant.dart';
import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';

const _resource = 'https://fixture.invalid/functions/v1/mcp';

Map<String, String> _good() => {
  'response_type': 'code',
  'client_id': 'known-client',
  'redirect_uri': 'https://client.example/cb',
  'code_challenge': 'A' * 43,
  'code_challenge_method': 'S256',
  'state': 'xyz',
  'resource': _resource,
};

(McpAuthorizeRequest?, McpRequestRefusal?) _parse(Map<String, String> q) =>
    parseMcpAuthorizeRequest(
      Uri.https('links.yulalab.com', kMcpAuthorizeLinkPath, q),
      resource: _resource,
    );

void main() {
  test('the right request is read whole', () {
    final (r, refusal) = _parse({..._good(), 'scope': 'read:life read:health'});
    expect(refusal, isNull);
    expect(r!.clientId, 'known-client');
    expect(r.redirectUri.toString(), 'https://client.example/cb');
    expect(r.returnHost, 'client.example');
    expect(r.askedCategories, {McpCategory.life, McpCategory.health});
    expect(r.state, 'xyz');
    expect('$r', isNot(contains('xyz')), reason: 'state never in a log');
    // The loopback address of a desktop client, with its port.
    final (local, _) = _parse({
      ..._good(),
      'redirect_uri': 'http://127.0.0.1:4100/cb',
    });
    expect(local!.returnHost, '127.0.0.1:4100');
  });

  test('every wrong part is refused', () {
    final wrong = <String, Map<String, String>>{
      'no code flow': {..._good(), 'response_type': 'token'},
      'plain challenge': {..._good(), 'code_challenge_method': 'plain'},
      'no challenge': {..._good()}..remove('code_challenge'),
      'short challenge': {..._good(), 'code_challenge': 'A' * 42},
      'bad client': {..._good(), 'client_id': 'a b'},
      'no return': {..._good()}..remove('redirect_uri'),
      'http return': {..._good(), 'redirect_uri': 'http://client.example/cb'},
      'loopback without port': {
        ..._good(),
        'redirect_uri': 'http://127.0.0.1/cb',
      },
      'custom scheme': {..._good(), 'redirect_uri': 'evil://cb'},
      'user info': {..._good(), 'redirect_uri': 'https://a@client.example/cb'},
      'fragment': {..._good(), 'redirect_uri': 'https://client.example/cb#x'},
      'long return': {
        ..._good(),
        'redirect_uri': 'https://client.example/${'a' * 500}',
      },
      'unknown scope': {..._good(), 'scope': 'read:life write:life'},
      'long state': {..._good(), 'state': 's' * 501},
    };
    for (final e in wrong.entries) {
      expect(_parse(e.value), (
        null,
        McpRequestRefusal.malformed,
      ), reason: e.key);
    }
    expect(_parse({..._good(), 'resource': 'https://other.invalid/mcp'}), (
      null,
      McpRequestRefusal.wrongTarget,
    ));
    expect(_parse({..._good()}..remove('resource')).$1, isNull);
    // A name sent twice.
    final twice = Uri.parse(
      'https://links.yulalab.com$kMcpAuthorizeLinkPath?'
      '${Uri(queryParameters: _good()).query}&client_id=other-client',
    );
    expect(parseMcpAuthorizeRequest(twice, resource: _resource).$1, isNull);
  });

  test('the answer keeps the return address and gives the state back', () {
    final (r, _) = _parse({
      ..._good(),
      'redirect_uri': 'https://client.example/cb?keep=1',
    });
    final back = r!.answer({'code': 'c0de'});
    expect(back.scheme, 'https');
    expect(back.host, 'client.example');
    expect(back.path, '/cb');
    expect(back.queryParameters, {'keep': '1', 'code': 'c0de', 'state': 'xyz'});
    final (noState, _) = _parse({..._good()}..remove('state'));
    expect(noState!.answer({'error': 'access_denied'}).queryParameters, {
      'error': 'access_denied',
    });
  });

  test('only our host and path are the approval link', () {
    expect(
      isMcpAuthorizeLink(
        Uri.parse('https://links.yulalab.com/lifeos/auth/mcp/authorize?a=1'),
      ),
      isTrue,
    );
    expect(
      isMcpAuthorizeLink(Uri.parse('/lifeos/auth/mcp/authorize?a=1')),
      isTrue,
    );
    for (final no in [
      'https://evil.example/lifeos/auth/mcp/authorize',
      'https://links.yulalab.com:444/lifeos/auth/mcp/authorize',
      'https://x@links.yulalab.com/lifeos/auth/mcp/authorize',
      'http://links.yulalab.com/lifeos/auth/mcp/authorize',
      'https://links.yulalab.com/lifeos/auth/mcp/authorize/x',
      'https://links.yulalab.com/lifeos/auth/mcp/authorize#f',
      'https://links.yulalab.com/lifeos/auth/confirm',
    ]) {
      expect(isMcpAuthorizeLink(Uri.parse(no)), isFalse, reason: no);
    }
  });

  group('code grant: the same bytes as the server opens', () {
    final grant =
        jsonDecode(
              File(
                'supabase/functions/mcp/testdata/code_grant.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final sample =
        jsonDecode(
              File(
                'supabase/functions/mcp/testdata/dart_envelope.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;

    test('the sealed key of the shared example', () async {
      final token = McpTokenSecret.parse(sample['token'] as String)!;
      final wrapped = await McpCodeGrant.wrapKey(
        code: grant['code'] as String,
        tokenId: token.tokenId,
        key: token.key,
        nonce: List.filled(12, 7),
      );
      expect(wrapped, (grant['wrappedKey'] as List).join());
      expect(
        McpCodeGrant.challengeOf(grant['codeVerifier'] as String),
        grant['codeChallenge'],
      );
    });

    test('a new code and its digest have the server\'s form', () async {
      final code = McpCodeGrant.newCode();
      expect(code, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
      expect(McpCodeGrant.newCode(), isNot(code));
      expect(
        McpCodeGrant.codeSha256Hex(code),
        matches(RegExp(r'^[0-9a-f]{64}$')),
      );
      final key = List.generate(32, (i) => i);
      final a = await McpCodeGrant.wrapKey(code: code, tokenId: 't', key: key);
      final b = await McpCodeGrant.wrapKey(code: code, tokenId: 't', key: key);
      expect(a, matches(RegExp(r'^[A-Za-z0-9+/]{80}$')));
      expect(a, isNot(b), reason: 'a new nonce each time');
      expect(McpEnvelope.keySha256Hex(key), hasLength(64));
    });
  });
}
