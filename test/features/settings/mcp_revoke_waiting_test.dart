// L2-169: a revocation made without a connection ends the access on the phone
// at once, says so on the screen, survives a restart and is sent later for
// the account that made it and for no other. An approval the consent was
// withdrawn from while the server took it ends at once.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/features/settings/mcp_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// A server that can be out of reach, and that knows who asked.
class _Remote implements McpRemote {
  _Remote(this.session);

  final String? Function() session;
  bool online = true;
  final revoked = <(String, String?)>[];
  final authorized = <String>[];
  void Function()? whileAuthorizing;
  Completer<void>? gate;

  @override
  bool get available => true;

  @override
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  }) async => McpClientFacts(
    name: 'Known',
    country: 'US',
    terms: Uri.parse('https://client.example/terms'),
    training: McpTraining.choice,
  );

  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
    required McpEnvelope envelope,
  }) async {
    authorized.add(record.tokenId);
    whileAuthorizing?.call();
  }

  @override
  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  }) async {}

  @override
  Future<void> revoke(String tokenId) async {
    // The request carries the session of the moment it leaves.
    final asking = session();
    if (gate != null) await gate!.future;
    if (!online) throw const McpUnavailable();
    revoked.add((tokenId, asking));
  }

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

const _resource = 'https://fixture.invalid/functions/v1/mcp';
var _clock = DateTime(2026, 11, 2, 9);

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

McpConnectService _service(
  _Remote remote,
  _Vault vault, {
  required String? Function() account,
  bool Function()? consent,
  McpTokenStore store = const McpTokenStore(),
}) => McpConnectService(
  remote: remote,
  vault: vault,
  consentGranted: consent ?? () => true,
  isAdult: () => true,
  accountId: account,
  clock: () => _clock,
  random: Random(11),
  store: store,
);

/// The real list, with a write that can be held halfway, and one that fails.
class _HeldStore extends McpTokenStore {
  Completer<void>? hold;
  bool broken = false;

  @override
  Future<void> saveAll(List<McpTokenRecord> records) async {
    if (broken) throw StateError('MCP token list was not saved');
    final h = hold;
    if (h != null) {
      hold = null;
      await h.future;
    }
    await super.saveAll(records);
  }
}

Future<String> _connect(McpConnectService s, String state) async {
  final a = await s.approve(
    request: _request(state),
    clientName: 'Known',
    categories: const {McpCategory.life},
    periodDays: 30,
    enabledSensitive: const {},
    snapshot: (_, _) async => {'life': 1},
  );
  return a.record.tokenId;
}

Future<McpTokenRecord> _stored(String id) async =>
    (await const McpTokenStore().list()).singleWhere((r) => r.tokenId == id);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _clock = DateTime(2026, 11, 2, 9);
  });

  test('offline: ended on the phone at once, kept as waiting, sent after a '
      'restart once the server is reached', () async {
    String? account = 'owner-a';
    final remote = _Remote(() => account);
    final vault = _Vault();
    final s = _service(remote, vault, account: () => account);
    final id = await _connect(s, 'a');
    expect(vault.keys, contains(id));

    remote.online = false;
    expect(await s.revoke(id), isFalse);
    expect(vault.keys, isEmpty, reason: 'the key leaves the phone at once');
    final waiting = await _stored(id);
    expect(waiting.isActive(_clock), isFalse);
    expect(waiting.revokePending, isTrue);
    expect(remote.revoked, isEmpty);
    // Still out of reach: it keeps waiting, and is not marked as sent.
    expect(await s.sendPendingRevokes(), 1);
    expect((await _stored(id)).revokePending, isTrue);

    // A restart: a new service reads the same records.
    remote.online = true;
    final again = _service(remote, _Vault(), account: () => account);
    expect((await again.list()).single.revokePending, isFalse);
    expect(remote.revoked, [(id, 'owner-a')]);
    expect(await again.sendPendingRevokes(), 0);
    expect(remote.revoked, hasLength(1), reason: 'sent once');
    expect((await _stored(id)).revokedAt, waiting.revokedAt);
  });

  test(
    'sent for the account that made it, never with another session',
    () async {
      String? account = 'owner-a';
      final remote = _Remote(() => account);
      final s = _service(remote, _Vault(), account: () => account);
      final id = await _connect(s, 'a');
      remote.online = false;
      expect(await s.revoke(id), isFalse);
      remote.online = true;

      account = 'owner-b';
      expect(await s.sendPendingRevokes(), 0);
      expect(await s.list(), isEmpty);
      account = null;
      expect(await s.sendPendingRevokes(), 0);
      expect(remote.revoked, isEmpty, reason: 'not with B, not without one');
      expect((await _stored(id)).revokePending, isTrue);

      account = 'owner-a';
      expect(await s.sendPendingRevokes(), 0);
      expect(remote.revoked, [(id, 'owner-a')]);
      expect((await _stored(id)).revokePending, isFalse);
    },
  );

  test('the account changes while it is being sent: kept, not sent', () async {
    String? account = 'owner-a';
    final remote = _Remote(() => account);
    final s = _service(remote, _Vault(), account: () => account);
    final first = await _connect(s, 'a');
    final second = await _connect(s, 'b');
    remote.online = false;
    await s.revoke(first);
    await s.revoke(second);
    remote.online = true;
    // The first send is held; the session changes before the second.
    remote.gate = Completer<void>();
    final sending = s.sendPendingRevokes();
    await Future<void>.delayed(Duration.zero);
    account = 'owner-b';
    remote.gate!.complete();
    remote.gate = null;
    expect(await sending, 1);
    expect(remote.revoked.map((r) => r.$2), everyElement(isNot('owner-b')));
    expect((await _stored(second)).revokePending, isTrue);
  });

  test('a revocation while an approval is being written is not lost', () async {
    String? account = 'owner-a';
    final remote = _Remote(() => account);
    final store = _HeldStore();
    final s = _service(remote, _Vault(), account: () => account, store: store);
    final first = await _connect(s, 'a');
    // The second approval's write is held after it read the list.
    final held = Completer<void>();
    store.hold = held;
    final second = _connect(s, 'b');
    await pumpEventQueue();
    remote.online = false;
    final revoking = s.revoke(first);
    await pumpEventQueue();
    held.complete();
    final secondId = await second;
    expect(await revoking, isFalse);
    expect((await _stored(first)).revokePending, isTrue);
    expect((await _stored(first)).isActive(_clock), isFalse);
    expect((await _stored(secondId)).isActive(_clock), isTrue);
  });

  test('the list cannot be written: the key goes and the server is asked '
      'all the same', () async {
    String? account = 'owner-a';
    final remote = _Remote(() => account);
    final vault = _Vault();
    final store = _HeldStore();
    final s = _service(remote, vault, account: () => account, store: store);
    final id = await _connect(s, 'a');
    store.broken = true;
    expect(await s.revoke(id), isTrue);
    expect(vault.keys, isEmpty);
    expect(remote.revoked, [(id, 'owner-a')]);
    // Neither kept nor sent: said, not hidden.
    remote.online = false;
    final other = await (() async {
      store.broken = false;
      final o = await _connect(s, 'b');
      store.broken = true;
      return o;
    })();
    await expectLater(s.revoke(other), throwsA(isA<StateError>()));
    expect(vault.keys, isEmpty, reason: 'the key left before the failure');
  });

  test('two accounts send their own at the same time', () async {
    String? account = 'owner-a';
    final remote = _Remote(() => account);
    final s = _service(remote, _Vault(), account: () => account);
    final a = await _connect(s, 'a');
    account = 'owner-b';
    final b = await _connect(s, 'b');
    remote.online = false;
    await s.revoke(b);
    account = 'owner-a';
    await s.revoke(a);
    remote.online = true;
    remote.gate = Completer<void>();
    final sendingA = s.sendPendingRevokes();
    // A's request is on its way when B signs in and sends its own.
    await pumpEventQueue();
    account = 'owner-b';
    final sendingB = s.sendPendingRevokes();
    remote.gate!.complete();
    remote.gate = null;
    await Future.wait([sendingA, sendingB]);
    expect(remote.revoked, unorderedEquals([(a, 'owner-a'), (b, 'owner-b')]));
  });

  test('two sends at the same time ask the server once', () async {
    String? account = 'owner-a';
    final remote = _Remote(() => account);
    final s = _service(remote, _Vault(), account: () => account);
    final id = await _connect(s, 'a');
    remote.online = false;
    await s.revoke(id);
    remote.online = true;
    remote.gate = Completer<void>();
    final one = s.sendPendingRevokes();
    final two = s.sendPendingRevokes();
    remote.gate!.complete();
    remote.gate = null;
    expect(await Future.wait([one, two]), [0, 0]);
    expect(remote.revoked, [(id, 'owner-a')]);
  });

  test(
    'long past its end the server closed it itself: no longer sent',
    () async {
      String? account = 'owner-a';
      final remote = _Remote(() => account);
      final s = _service(remote, _Vault(), account: () => account);
      final id = await _connect(s, 'a');
      remote.online = false;
      await s.revoke(id);
      remote.online = true;
      final record = await _stored(id);
      _clock = record.expiresAt.add(kMcpRevokeWaitEnd);
      expect(await s.sendPendingRevokes(), 0);
      expect(remote.revoked, [
        (id, 'owner-a'),
      ], reason: 'still within the wait');
      remote.revoked.clear();

      final other = await _connect(s, 'b');
      remote.online = false;
      await s.revoke(other);
      remote.online = true;
      _clock = (await _stored(
        other,
      )).expiresAt.add(kMcpRevokeWaitEnd).add(const Duration(seconds: 1));
      expect(await s.sendPendingRevokes(), 0);
      expect(remote.revoked, isEmpty);
      expect((await _stored(other)).revokePending, isFalse);
    },
  );

  test('withdrawing the consent offline: every connection ends here and '
      'waits; nothing is lost', () async {
    String? account = 'owner-a';
    var granted = true;
    final remote = _Remote(() => account);
    final vault = _Vault();
    final s = _service(
      remote,
      vault,
      account: () => account,
      consent: () => granted,
    );
    final ids = [await _connect(s, 'a'), await _connect(s, 'b')];
    granted = false;
    remote.online = false;
    expect(await s.revokeAll(), 2);
    expect(vault.keys, isEmpty);
    for (final id in ids) {
      final r = await _stored(id);
      expect(r.isActive(_clock) || !r.revokePending, isFalse);
    }
    remote.online = true;
    expect(await s.sendPendingRevokes(), 0);
    expect(remote.revoked.map((r) => r.$1), unorderedEquals(ids));
  });

  test('consent withdrawn while the server took the approval: ended at once, '
      'the client gets no code', () async {
    String? account = 'owner-a';
    var granted = true;
    final remote = _Remote(() => account);
    final vault = _Vault();
    final s = _service(
      remote,
      vault,
      account: () => account,
      consent: () => granted,
    );
    remote.whileAuthorizing = () => granted = false;
    await expectLater(_connect(s, 'a'), throwsA(isA<McpConsentRequired>()));
    final id = remote.authorized.single;
    expect(remote.revoked, [(id, 'owner-a')]);
    expect(vault.keys, isEmpty);
    final r = await _stored(id);
    expect(r.revokedAt, isNotNull);
    expect(r.revokePending, isFalse);

    // The same without a connection: it waits.
    granted = true;
    remote.whileAuthorizing = () {
      granted = false;
      remote.online = false;
    };
    await expectLater(_connect(s, 'b'), throwsA(isA<McpConsentRequired>()));
    final waiting = await _stored(remote.authorized.last);
    expect(waiting.revokePending, isTrue);
    expect(waiting.isActive(_clock), isFalse);
  });

  test('the account changed while the server took the approval: ended here, '
      'sent only for the account that approved', () async {
    String? account = 'owner-a';
    final remote = _Remote(() => account);
    final vault = _Vault();
    final s = _service(remote, vault, account: () => account);
    remote.whileAuthorizing = () => account = 'owner-b';
    await expectLater(_connect(s, 'a'), throwsA(isA<McpConsentRequired>()));
    final id = remote.authorized.single;
    expect(remote.revoked, isEmpty);
    expect(vault.keys, isEmpty);
    expect((await _stored(id)).revokePending, isTrue);
    remote.whileAuthorizing = null;
    account = 'owner-a';
    expect(await s.sendPendingRevokes(), 0);
    expect(remote.revoked, [(id, 'owner-a')]);
  });

  test('the waiting mark is stored and read back; never without an end', () {
    final r = McpTokenRecord(
      tokenId: 'a' * 32,
      label: 'Known',
      categories: const {McpCategory.life},
      createdAt: _clock,
      expiresAt: _clock.add(kMcpGrantLifetime),
      ownerId: 'owner-a',
    );
    expect(r.toJson().containsKey('revokePending'), isFalse);
    final waiting = r.revoked(_clock, pending: true);
    expect(McpTokenRecord.fromJson(waiting.toJson()).revokePending, isTrue);
    expect(
      McpTokenRecord.fromJson({
        ...r.toJson(),
        'revokePending': true,
      }).revokePending,
      isFalse,
    );
  });

  testWidgets('the screen says it honestly: ended here, waiting for the '
      'server', (tester) async {
    SharedPreferences.setMockInitialValues({});
    _clock = DateTime.now();
    String? account = 'owner-a';
    final remote = _Remote(() => account)..online = false;
    await const McpTokenStore().saveAll([
      McpTokenRecord(
        tokenId: 'a' * 32,
        label: 'Mine',
        categories: const {McpCategory.life},
        createdAt: _clock,
        expiresAt: _clock.add(kMcpGrantLifetime),
        ownerId: 'owner-a',
      ),
    ]);
    tester.view.physicalSize = const Size(402, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mcpResourceProvider.overrideWithValue(_resource),
          mcpConnectServiceProvider.overrideWith(
            (ref) => _service(remote, _Vault(), account: () => account),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: McpConnectScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    const waiting =
        'Ended on this phone. The server will be told as soon as it can be '
        'reached.';
    await tester.tap(find.text('Revoke'));
    await tester.pumpAndSettle();
    expect(find.text('Revoke'), findsNothing);
    expect(find.text(waiting), findsOneWidget, reason: 'the snack bar');
    expect(find.textContaining(waiting), findsNWidgets(2));
    expect(find.textContaining('Revoked'), findsNothing);
  });
}
