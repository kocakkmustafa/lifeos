// L2-123, version 2 from L2-124: a pairing is good once and its steps come in
// one order. The server fake keeps the rules of sync_pairing_sessions
// (test/support/sync_pairing_fakes.dart). The same rules with parallel
// sessions on a real database: tool/tests/test_sync_root_and_pairing.py. A
// server that swaps keys: sync_pairing_swap_test.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_pairing_fakes.dart';
import '../../support/sync_root_fakes.dart';

const _user = 'user-a';
const _other = 'user-b';

/// A phone that stops (a crash) the first time it stores its active key.
class _CrashOnceStore extends MemoryKeyStore {
  bool crash = true;

  @override
  Future<void> activate(String userId, int version, SecretKey key) async {
    if (crash) {
      crash = false;
      throw StateError('crash');
    }
    return super.activate(userId, version, key);
  }
}

List<int> _root(int seed) =>
    List<int>.generate(32, (i) => (i * 13 + seed) % 256);

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

void main() {
  late DateTime now;
  late FakeRootServer rootServer;
  late FakePairingServer server;
  late MemoryKeyStore oldPhone;
  late MemoryKeyStore newPhone;

  SyncPairing pairing(MemoryKeyStore store) => SyncPairing(
    server: server,
    rootServer: rootServer,
    store: store,
    clock: () => now,
    checkCurrent: () {},
  );

  setUp(() async {
    now = DateTime.utc(2026, 12, 23, 12);
    rootServer = FakeRootServer();
    server = FakePairingServer(() => now);
    oldPhone = MemoryKeyStore()
      ..held = _root(1)
      ..marker = true;
    rootServer.claim = await syncRootKeyCheck(
      SecretKey(_root(1)),
      userId: _user,
      keyVersion: 1,
    );
    newPhone = MemoryKeyStore();
  });

  Future<PairingOffer> answerOf(
    PairingRequest request, {
    MemoryKeyStore? store,
  }) => pairing(store ?? oldPhone).answer(
    userId: _user,
    sessionId: request.sessionId,
    ownDeviceId: 'old-phone',
  );

  /// The new phone asks, the old one answers, the new one opens its key and
  /// the old one sees it: both can show their code.
  Future<(PairingRequest, PairingOffer)> askAndShow() async {
    final request = await pairing(
      newPhone,
    ).request(userId: _user, deviceId: 'new-phone');
    final offer = await answerOf(request);
    expect(await pairing(newPhone).complete(request), PairingProgress.compare);
    expect(await pairing(oldPhone).look(offer, userId: _user), isTrue);
    return (request, offer);
  }

  Future<void> yes(PairingOffer offer, {MemoryKeyStore? store, String? code}) =>
      pairing(store ?? oldPhone).approve(
        offer,
        userId: _user,
        confirmedCode: code ?? offer.comparisonCode ?? '',
      );

  Matcher refused(PairingRefusal reason) =>
      throwsA(isA<PairingRefused>().having((e) => e.reason, 'reason', reason));

  test('the whole round: both phones show the same code, the new one gets '
      'the one root', () async {
    final request = await pairing(
      newPhone,
    ).request(userId: _user, deviceId: 'new-phone');
    expect(request.comparisonCode, isNull, reason: 'no code before an answer');
    final created = server.rows[request.sessionId]!;
    expect(created['requester_public_key_b64'], isNull);
    expect(created['requester_commitment_b64'], hasLength(43));
    expect(await pairing(newPhone).complete(request), PairingProgress.waiting);
    expect(
      created['requester_public_key_b64'],
      isNull,
      reason: 'the key stays closed while nobody answered',
    );
    final offer = await answerOf(request);
    expect(offer.comparisonCode, isNull);
    expect(await pairing(oldPhone).look(offer, userId: _user), isFalse);
    expect(await pairing(newPhone).complete(request), PairingProgress.compare);
    expect(await pairing(oldPhone).look(offer, userId: _user), isTrue);
    expect(offer.comparisonCode, request.comparisonCode);
    expect(offer.comparisonCode, matches(RegExp(r'^\d{4} \d{4}$')));
    expect(offer.requesterDeviceId, 'new-phone');
    expect(await pairing(newPhone).complete(request), PairingProgress.compare);
    await yes(offer);
    expect(await pairing(newPhone).complete(request), PairingProgress.paired);
    expect(newPhone.held, _root(1));
    expect(newPhone.marker, isTrue);
    expect(newPhone.confirmed, rootServer.claim);
    final row = server.rows[request.sessionId]!;
    expect(row['consumed_at'], isNotNull);
    expect(
      row['approved_wrapper_b64'],
      isNull,
      reason: 'the sealed key is gone',
    );
    // The new phone now syncs with the confirmed root, without a claim.
    final key = await SyncRootGate(
      server: rootServer,
      store: newPhone,
    ).rootKey(_user);
    expect(await key.extractBytes(), _root(1));
    expect(rootServer.inserts, 0);
  });

  test('the code is made of both keys: another answer, another code', () {
    String code(String approver) => pairingComparisonCode(
      userId: _user,
      sessionId: 's',
      requesterPublicKeyB64: 'k',
      approverPublicKeyB64: approver,
    );
    expect(code('a'), isNot(code('b')));
    expect(
      pairingCommitment(userId: _user, requesterPublicKeyB64: 'k'),
      isNot(pairingCommitment(userId: _other, requesterPublicKeyB64: 'k')),
    );
  });

  group('version 1', () {
    Map<String, Object?> versionOne() => server.put({
      'pairing_version': 1,
      'requester_public_key_b64': 'A' * 43,
      'requester_key_digest_b64': 'D' * 43,
    });

    test('an old phone does not answer a request of version 1', () async {
      final row = versionOne();
      await expectLater(
        pairing(oldPhone).answer(
          userId: _user,
          sessionId: row['id']! as String,
          ownDeviceId: 'old-phone',
        ),
        refused(PairingRefusal.unclear),
      );
      expect(row['approver_public_key_b64'], isNull);
    });

    test('a new phone does not take a request that became version 1', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      server.onRead = (row) => row..['pairing_version'] = 1;
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.unclear),
      );
    });

    test('a server that answers a new request as version 1: refused', () async {
      final created = SyncPairing(
        server: _VersionOneServer(server),
        rootServer: rootServer,
        store: newPhone,
        clock: () => now,
        checkCurrent: () {},
      ).request(userId: _user, deviceId: 'new-phone');
      await expectLater(created, refused(PairingRefusal.unclear));
    });

    test('a sealed message of version 1 does not open', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      server.onRead = (row) {
        final text = row['approved_wrapper_b64'] as String?;
        if (text == null) return row;
        final bytes = base64Url.decode(base64Url.normalize(text));
        return row..['approved_wrapper_b64'] = _b64([1, ...bytes.sublist(1)]);
      };
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.changed),
      );
      expect(newPhone.held, isNull);
    });
  });

  group('the order of the steps', () {
    test('a key on the row that this phone did not open: refused', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      final attacker = await X25519().newKeyPair();
      final key = _b64((await attacker.extractPublicKey()).bytes);
      server.rows[request.sessionId]!['requester_public_key_b64'] = key;
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.changed),
      );
    });

    test('an old phone does not answer a request whose key is open', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      server.rows[request.sessionId]!['requester_public_key_b64'] = 'A' * 43;
      await expectLater(answerOf(request), refused(PairingRefusal.changed));
      expect(server.rows[request.sessionId]!['answered_at'], isNull);
    });

    test('the answer changes after the key was opened: refused', () async {
      final (request, _) = await askAndShow();
      final other = await X25519().newKeyPair();
      server.rows[request.sessionId]!['approver_public_key_b64'] = _b64(
        (await other.extractPublicKey()).bytes,
      );
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.changed),
      );
    });

    test('a lost answer to the reveal: the next look goes on', () async {
      server = _LoseRevealOnce(() => now);
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      final offer = await answerOf(request);
      await expectLater(
        pairing(newPhone).complete(request),
        throwsA(isA<SocketException>()),
      );
      expect(
        server.rows[request.sessionId]!['requester_public_key_b64'],
        isNotNull,
      );
      expect(
        await pairing(newPhone).complete(request),
        PairingProgress.compare,
      );
      expect(await pairing(oldPhone).look(offer, userId: _user), isTrue);
      expect(offer.comparisonCode, request.comparisonCode);
    });

    test('a key that does not fit the commitment: the old phone refuses '
        'it', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      final offer = await answerOf(request);
      final other = await X25519().newKeyPair();
      final bytes = (await other.extractPublicKey()).bytes;
      // A server that does not keep its own rule.
      server.rows[request.sessionId]!
        ..['requester_public_key_b64'] = _b64(bytes)
        ..['requester_key_digest_b64'] = pairingKeyDigest(bytes);
      await expectLater(
        pairing(oldPhone).look(offer, userId: _user),
        refused(PairingRefusal.changed),
      );
      expect(offer.comparisonCode, isNull);
      await expectLater(yes(offer), refused(PairingRefusal.notConfirmed));
      expect(server.rows[request.sessionId]!['approved_at'], isNull);
    });

    test(
      'a digest that does not fit the key: refused on the old phone',
      () async {
        final (request, offer) = await askAndShow();
        server.rows[request.sessionId]!['requester_key_digest_b64'] = 'x' * 43;
        await expectLater(yes(offer), refused(PairingRefusal.changed));
        expect(server.rows[request.sessionId]!['approved_at'], isNull);
      },
    );

    test('no yes before the code was shown', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      final offer = await answerOf(request);
      await expectLater(
        yes(offer, code: '0000 0000'),
        refused(PairingRefusal.notConfirmed),
      );
      expect(server.rows[request.sessionId]!['approved_at'], isNull);
    });
  });

  group('used', () {
    test('sent again after success: refused, nothing changes', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      await pairing(newPhone).complete(request);
      final before = newPhone.snapshot();
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.repeated),
      );
      expect(newPhone.snapshot(), before);
      // A new request of a phone that holds the key is refused too.
      await expectLater(
        pairing(newPhone).request(userId: _user, deviceId: 'new-phone'),
        refused(PairingRefusal.repeated),
      );
    });

    test('answered by two old phones at the same time: one wins', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      final second = MemoryKeyStore()
        ..held = _root(1)
        ..marker = true;
      final results = await Future.wait([
        answerOf(request).then<Object?>((o) => o, onError: (Object e) => e),
        answerOf(
          request,
          store: second,
        ).then<Object?>((o) => o, onError: (Object e) => e),
      ]);
      expect(results.whereType<PairingOffer>(), hasLength(1));
      expect(
        results.whereType<PairingRefused>().single.reason,
        PairingRefusal.used,
      );
    });

    test(
      'used by another session of the account first: refused, no key',
      () async {
        final (request, offer) = await askAndShow();
        await yes(offer);
        await server.consume(request.sessionId);
        await expectLater(
          pairing(newPhone).complete(request),
          refused(PairingRefusal.used),
        );
        expect(newPhone.snapshot(), MemoryKeyStore().snapshot());
      },
    );

    test('used between the reading and the using: refused, no key', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      var reads = 0;
      server.onRead = (row) {
        if (++reads == 1) {
          // Another device of the account uses it right after this read.
          server.rows[request.sessionId]!
            ..['consumed_at'] = now.toIso8601String()
            ..['approved_wrapper_b64'] = null;
        }
        return row;
      };
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.used),
      );
      expect(newPhone.held, isNull);
    });

    test('an approved request cannot be answered or approved again', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      await expectLater(answerOf(request), refused(PairingRefusal.used));
      await expectLater(yes(offer), refused(PairingRefusal.used));
    });
  });

  group('a crash or a sign-out on the way', () {
    test('a crash right after the use: the next start has the root', () async {
      newPhone = _CrashOnceStore();
      final (request, offer) = await askAndShow();
      await yes(offer);
      await expectLater(
        pairing(newPhone).complete(request),
        throwsA(isA<StateError>()),
      );
      expect(server.rows[request.sessionId]!['consumed_at'], isNotNull);
      final key = await SyncRootGate(
        server: rootServer,
        store: newPhone,
      ).rootKey(_user);
      expect(await key.extractBytes(), _root(1));
      expect(newPhone.marker, isTrue);
      expect(newPhone.pendingBytes, isNull);
    });

    test('a lost answer to the use: the next poll installs the key', () async {
      server = _LoseUseOnce(() => now);
      final (request, offer) = await askAndShow();
      await yes(offer);
      await expectLater(
        pairing(newPhone).complete(request),
        throwsA(isA<SocketException>()),
      );
      expect(server.rows[request.sessionId]!['consumed_at'], isNotNull);
      expect(await pairing(newPhone).complete(request), PairingProgress.paired);
      expect(newPhone.held, _root(1));
      expect(newPhone.confirmed, rootServer.claim);
      expect(newPhone.pendingBytes, isNull);
    });

    test('two polls at once, the answer of the first use lost: the second '
        'installs the key', () async {
      server = _LoseUseOnce(() => now);
      final (request, offer) = await askAndShow();
      await yes(offer);
      final results = await Future.wait([
        pairing(
          newPhone,
        ).complete(request).then<Object?>((p) => p, onError: (Object e) => e),
        pairing(
          newPhone,
        ).complete(request).then<Object?>((p) => p, onError: (Object e) => e),
      ]);
      expect(results.first, isA<SocketException>());
      expect(results.last, PairingProgress.paired);
      expect(newPhone.held, _root(1));
      expect(newPhone.pendingBytes, isNull);
    });

    test('two polls at once after a crash of the first: the pending key '
        'stays', () async {
      newPhone = _CrashOnceStore();
      final (request, offer) = await askAndShow();
      await yes(offer);
      final results = await Future.wait([
        pairing(
          newPhone,
        ).complete(request).then<Object?>((p) => p, onError: (Object e) => e),
        pairing(
          newPhone,
        ).complete(request).then<Object?>((p) => p, onError: (Object e) => e),
      ]);
      expect(results.first, isA<StateError>());
      expect(
        results.last,
        isA<PairingRefused>().having(
          (e) => e.reason,
          'reason',
          PairingRefusal.repeated,
        ),
      );
      expect(newPhone.pendingBytes, _root(1));
      final key = await SyncRootGate(
        server: rootServer,
        store: newPhone,
      ).rootKey(_user);
      expect(await key.extractBytes(), _root(1));
    });

    test('a request that cannot be used leaves no pending key', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      rootServer.before = (step) async {
        if (step == 'readClaim') {
          server.rows[request.sessionId]!['consumed_at'] = now
              .toIso8601String();
        }
      };
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.used),
      );
      expect(newPhone.snapshot(), MemoryKeyStore().snapshot());
    });

    test('signed out while the key comes: nothing is stored', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      var current = true;
      rootServer.after = (step) async {
        if (step == 'readClaim') current = false;
      };
      await expectLater(
        SyncPairing(
          server: server,
          rootServer: rootServer,
          store: newPhone,
          clock: () => now,
          checkCurrent: () {
            if (!current) throw StateError('account changed');
          },
        ).complete(request),
        throwsA(isA<StateError>()),
      );
      expect(newPhone.snapshot(), MemoryKeyStore().snapshot());
      expect(server.rows[request.sessionId]!['consumed_at'], isNull);
    });
  });

  test('the use waits for a root decision of the same phone', () async {
    final (request, offer) = await askAndShow();
    await yes(offer);
    final hold = Completer<void>();
    var reads = 0;
    rootServer.before = (step) async {
      if (step == 'readClaim' && ++reads == 1) await hold.future;
    };
    final decision = SyncRootGate(
      server: rootServer,
      store: newPhone,
    ).rootKey(_user).then<Object?>((_) => null, onError: (Object e) => e);
    final completing = pairing(newPhone).complete(request);
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(reads, 2, reason: 'both asked the server');
    expect(newPhone.pendingBytes, isNull, reason: 'it waits for the turn');
    expect(server.rows[request.sessionId]!['consumed_at'], isNull);
    hold.complete();
    expect(await decision, isA<SyncRootNeedsPairing>());
    expect(await completing, PairingProgress.paired);
    expect(newPhone.held, _root(1));
  });

  group('expired', () {
    test('ended before the answer: nothing is answered', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      now = now.add(const Duration(minutes: 10));
      await expectLater(answerOf(request), refused(PairingRefusal.expired));
      expect(server.rows[request.sessionId]!['answered_at'], isNull);
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.expired),
      );
    });

    test('ended on the server while the answer was sent: expired', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      server.onWrite = (_) => now = now.add(const Duration(minutes: 11));
      await expectLater(answerOf(request), refused(PairingRefusal.expired));
    });

    test('ended on the server while the key was opened: expired', () async {
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      await answerOf(request);
      server.onWrite = (_) => now = now.add(const Duration(minutes: 11));
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.expired),
      );
      expect(request.comparisonCode, isNull);
    });

    test('ended before the yes: nothing is sealed', () async {
      final (_, offer) = await askAndShow();
      now = now.add(const Duration(minutes: 10));
      await expectLater(yes(offer), refused(PairingRefusal.expired));
      expect(server.rows[offer.sessionId]!['approved_wrapper_b64'], isNull);
    });

    test(
      'ended on the server while the yes was sealed: expired, not used',
      () async {
        final (_, offer) = await askAndShow();
        server.onWrite = (_) => now = now.add(const Duration(minutes: 11));
        await expectLater(yes(offer), refused(PairingRefusal.expired));
        expect(server.rows[offer.sessionId]!['approved_wrapper_b64'], isNull);
      },
    );

    test('ended while the old phone asked the server for its root: nothing is '
        'sealed', () async {
      final (_, offer) = await askAndShow();
      rootServer.before = (step) async {
        if (step == 'readClaim') now = now.add(const Duration(minutes: 11));
      };
      oldPhone.confirmed = null;
      await expectLater(yes(offer), refused(PairingRefusal.expired));
      expect(server.rows[offer.sessionId]!['approved_wrapper_b64'], isNull);
    });

    test('ended on the server just before the use: expired, not used, '
        'no key', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      server.onWrite = (_) => now = now.add(const Duration(minutes: 11));
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.expired),
      );
      expect(newPhone.snapshot(), MemoryKeyStore().snapshot());
    });

    test('ended after the yes: the new phone does not take the key', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      now = now.add(const Duration(minutes: 11));
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.expired),
      );
      expect(newPhone.held, isNull);
    });
  });

  group('changed', () {
    test(
      'the opened key changed between showing and yes: nothing is sealed',
      () async {
        final (_, offer) = await askAndShow();
        final attacker = await X25519().newKeyPair();
        final bytes = (await attacker.extractPublicKey()).bytes;
        server.rows[offer.sessionId]!
          ..['requester_public_key_b64'] = _b64(bytes)
          ..['requester_key_digest_b64'] = pairingKeyDigest(bytes);
        await expectLater(yes(offer), refused(PairingRefusal.changed));
        expect(server.rows[offer.sessionId]!['approved_at'], isNull);
      },
    );

    test('the commitment changed after the answer: refused', () async {
      final (request, offer) = await askAndShow();
      server.rows[request.sessionId]!['requester_commitment_b64'] = 'K' * 43;
      await expectLater(yes(offer), refused(PairingRefusal.changed));
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.changed),
      );
    });

    test('the person did not confirm the code: nothing is sealed', () async {
      final (_, offer) = await askAndShow();
      await expectLater(
        yes(offer, code: '0000 0000'),
        refused(PairingRefusal.notConfirmed),
      );
      expect(server.rows[offer.sessionId]!['approved_at'], isNull);
    });

    for (final (what, change)
        in <(String, Map<String, Object?> Function(Map<String, Object?>))>[
          (
            'a byte of the sealed key',
            (row) {
              final text = row['approved_wrapper_b64']! as String;
              final last = text[text.length - 2] == 'A' ? 'B' : 'A';
              return row
                ..['approved_wrapper_b64'] =
                    text.substring(0, text.length - 2) +
                    last +
                    text.substring(text.length - 1);
            },
          ),
          (
            'the approver key',
            (row) => row..['approver_public_key_b64'] = 'B' * 43,
          ),
          (
            'the approver name',
            (row) => row..['approver_device_id'] = 'someone-else',
          ),
          (
            'a sealed message of another request',
            (row) => row..['approved_wrapper_b64'] = _replayed,
          ),
          (
            'the form of the message',
            (row) => row..['approved_wrapper_b64'] = 'Ag',
          ),
        ]) {
      test('$what changed on the way: refused, no key', () async {
        final (request, offer) = await askAndShow();
        await yes(offer);
        _replayed = await _sealedOfAnotherRequest(
          pairing,
          server,
          oldPhone,
          newPhone,
        );
        server.onRead = change;
        await expectLater(
          pairing(newPhone).complete(request),
          refused(PairingRefusal.changed),
        );
        expect(newPhone.held, isNull);
        expect(
          server.rows[request.sessionId]!['consumed_at'],
          isNull,
          reason: 'nothing is used before the key is checked',
        );
      });
    }

    test('a key that is not the root of the account: refused', () async {
      // An old phone that holds another key (it never was the account's root,
      // or a session token was used to answer): its key never gets in.
      final liarCheck = await syncRootKeyCheck(
        SecretKey(_root(2)),
        userId: _user,
        keyVersion: 1,
      );
      final liar = MemoryKeyStore()
        ..held = _root(2)
        ..marker = true
        ..confirmed = liarCheck;
      // L2-124: its own root gate asks the server which root is the newest,
      // so an honest server already stops it before it answers.
      final request = await pairing(
        newPhone,
      ).request(userId: _user, deviceId: 'new-phone');
      await expectLater(
        answerOf(request, store: liar),
        throwsA(isA<SyncRootConflict>()),
      );
      // A server that lies to the old phone (or a changed app): the new phone
      // still refuses the key, by the claim it reads itself.
      final lying = SyncPairing(
        server: server,
        rootServer: FakeRootServer()..claim = liarCheck,
        store: liar,
        clock: () => now,
        checkCurrent: () {},
      );
      final offer = await lying.answer(
        userId: _user,
        sessionId: request.sessionId,
        ownDeviceId: 'old-phone',
      );
      await pairing(newPhone).complete(request);
      await lying.look(offer, userId: _user);
      await lying.approve(
        offer,
        userId: _user,
        confirmedCode: offer.comparisonCode ?? '',
      );
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.changed),
      );
      expect(newPhone.held, isNull);
    });
  });

  group('foreign', () {
    test('a request of another account cannot be seen or answered', () async {
      final (_, offer) = await askAndShow();
      server.caller = _other;
      await expectLater(
        pairing(oldPhone).answer(
          userId: _other,
          sessionId: offer.sessionId,
          ownDeviceId: 'old-phone',
        ),
        refused(PairingRefusal.foreign),
      );
      await expectLater(
        pairing(
          oldPhone,
        ).approve(offer, userId: _other, confirmedCode: offer.comparisonCode!),
        refused(PairingRefusal.foreign),
      );
    });

    test('a row that names another account is refused', () async {
      final (_, offer) = await askAndShow();
      server.onRead = (row) => row..['user_id'] = _other;
      await expectLater(yes(offer), refused(PairingRefusal.foreign));
    });
  });

  test('a phone does not answer its own request', () async {
    final request = await pairing(
      newPhone,
    ).request(userId: _user, deviceId: 'old-phone');
    await expectLater(answerOf(request), refused(PairingRefusal.changed));
  });

  test('an old phone without the confirmed root does not answer', () async {
    final request = await pairing(
      newPhone,
    ).request(userId: _user, deviceId: 'new-phone');
    await expectLater(
      answerOf(request, store: MemoryKeyStore()),
      throwsA(isA<SyncRootNeedsPairing>()),
    );
    expect(server.rows[request.sessionId]!['answered_at'], isNull);
  });

  test('nothing secret in what can be printed', () async {
    final (request, offer) = await askAndShow();
    await yes(offer);
    final row = (await server.read(request.sessionId))!;
    final sealed = row.sealedB64!;
    final texts = [
      request.toString(),
      offer.toString(),
      row.toString(),
      const PairingRefused(PairingRefusal.changed).toString(),
      const SyncRootNeedsPairing().toString(),
      const SyncRootConflict().toString(),
    ];
    for (final t in texts) {
      expect(t, isNot(contains(sealed)));
      expect(t, isNot(contains(request.comparisonCode!)));
      expect(t, isNot(contains(base64Encode(_root(1)))));
      expect(t, isNot(contains(request.sessionId)));
      expect(t, isNot(contains(row.requesterPublicKeyB64!)));
    }
  });

  test('the pairing code never writes to logs, the clipboard or notices', () {
    // Source guard: these files must not print, log, copy or notify.
    for (final path in [
      'lib/core/sync/sync_pairing.dart',
      'lib/core/sync/sync_root_gate.dart',
    ]) {
      final source = File(path).readAsStringSync();
      for (final word in [
        'print(',
        'debugPrint',
        'log(',
        'appendLog',
        'appendSyncLog',
        'Clipboard',
        'Notification',
        'Sentry',
        'recordError',
        'developer',
      ]) {
        expect(source, isNot(contains(word)), reason: '$path: $word');
      }
    }
  });
}

String _replayed = '';

/// A server that stores the opened key and then loses its answer, once.
final class _LoseRevealOnce extends FakePairingServer {
  _LoseRevealOnce(super.clock);

  bool _lose = true;

  @override
  Future<bool> reveal({
    required String id,
    required String approverPublicKeyB64,
    required String publicKeyB64,
    required String digestB64,
  }) async {
    final done = await super.reveal(
      id: id,
      approverPublicKeyB64: approverPublicKeyB64,
      publicKeyB64: publicKeyB64,
      digestB64: digestB64,
    );
    if (_lose) {
      _lose = false;
      throw const SocketException('lost');
    }
    return done;
  }
}

/// A server that uses the request and then loses its answer, once.
final class _LoseUseOnce extends FakePairingServer {
  _LoseUseOnce(super.clock);

  bool _lose = true;

  @override
  Future<bool> consume(String id) async {
    final done = await super.consume(id);
    if (_lose) {
      _lose = false;
      throw const SocketException('lost');
    }
    return done;
  }
}

/// A server that answers a new request as if it were of version 1.
final class _VersionOneServer implements SyncPairingServer {
  _VersionOneServer(this._inner);

  final FakePairingServer _inner;

  @override
  Future<List<PairingSessionRow>> openRequests(String userId) =>
      _inner.openRequests(userId);

  @override
  Future<PairingSessionRow> create({
    required String userId,
    required String requesterDeviceId,
    required String commitmentB64,
  }) async {
    final row = await _inner.create(
      userId: userId,
      requesterDeviceId: requesterDeviceId,
      commitmentB64: commitmentB64,
    );
    return PairingSessionRow.fromRow(
      Map.of(_inner.rows[row.id]!)..['pairing_version'] = 1,
    );
  }

  @override
  Future<PairingSessionRow?> read(String id) => _inner.read(id);

  @override
  Future<bool> answer({
    required String id,
    required String approverDeviceId,
    required String approverPublicKeyB64,
  }) => _inner.answer(
    id: id,
    approverDeviceId: approverDeviceId,
    approverPublicKeyB64: approverPublicKeyB64,
  );

  @override
  Future<bool> reveal({
    required String id,
    required String approverPublicKeyB64,
    required String publicKeyB64,
    required String digestB64,
  }) => _inner.reveal(
    id: id,
    approverPublicKeyB64: approverPublicKeyB64,
    publicKeyB64: publicKeyB64,
    digestB64: digestB64,
  );

  @override
  Future<bool> approve({required String id, required String sealedB64}) =>
      _inner.approve(id: id, sealedB64: sealedB64);

  @override
  Future<bool> consume(String id) => _inner.consume(id);
}

/// A sealed message that the same old phone made for another request of the
/// same new phone: replaying it into this request must not open.
Future<String> _sealedOfAnotherRequest(
  SyncPairing Function(MemoryKeyStore) pairing,
  FakePairingServer server,
  MemoryKeyStore oldPhone,
  MemoryKeyStore newPhone,
) async {
  final other = await pairing(
    newPhone,
  ).request(userId: _user, deviceId: 'new-phone');
  final offer = await pairing(
    oldPhone,
  ).answer(userId: _user, sessionId: other.sessionId, ownDeviceId: 'old-phone');
  await pairing(newPhone).complete(other);
  await pairing(oldPhone).look(offer, userId: _user);
  await pairing(
    oldPhone,
  ).approve(offer, userId: _user, confirmedCode: offer.comparisonCode!);
  return server.rows[other.sessionId]!['approved_wrapper_b64']! as String;
}
