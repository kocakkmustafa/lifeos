// L2-123: a pairing is good once. The server fake keeps the rules of
// sync_pairing_sessions (20261203100000): approve once, use once, end after ten
// minutes, one account sees only its own rows. The same rules with parallel
// sessions on a real database: tool/tests/test_sync_root_and_pairing.py.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_root_fakes.dart';

const _user = 'user-a';
const _other = 'user-b';

class FakePairingServer implements SyncPairingServer {
  FakePairingServer(this.clock);

  final DateTime Function() clock;
  final Map<String, Map<String, Object?>> rows = {};

  /// The account the requests come from (row level security).
  String caller = _user;
  int _next = 0;

  /// Lets a test change what the server answers.
  Map<String, Object?> Function(Map<String, Object?> row)? onRead;

  /// Runs when an approval or a use reaches the server, before its rules.
  void Function()? onWrite;

  @override
  Future<PairingSessionRow> create({
    required String userId,
    required String requesterDeviceId,
    required String publicKeyB64,
    required String digestB64,
  }) async {
    if (userId != caller) throw StateError('row level security');
    final now = clock().toUtc();
    final id = 'session-${++_next}';
    rows[id] = {
      'id': id,
      'user_id': userId,
      'requester_device_id': requesterDeviceId,
      'requester_public_key_b64': publicKeyB64,
      'requester_key_digest_b64': digestB64,
      'created_at': now.toIso8601String(),
      'expires_at': now.add(const Duration(minutes: 10)).toIso8601String(),
      'approver_device_id': null,
      'approver_public_key_b64': null,
      'approved_wrapper_b64': null,
      'approved_at': null,
      'consumed_at': null,
    };
    return PairingSessionRow.fromRow(rows[id]);
  }

  @override
  Future<PairingSessionRow?> read(String id) async {
    final row = rows[id];
    if (row == null || row['user_id'] != caller) return null;
    return PairingSessionRow.fromRow(
      onRead == null ? row : onRead!(Map.of(row)),
    );
  }

  bool _live(Map<String, Object?> row) =>
      row['consumed_at'] == null &&
      clock().isBefore(DateTime.parse(row['expires_at']! as String));

  @override
  Future<bool> approve({
    required String id,
    required String approverDeviceId,
    required String approverPublicKeyB64,
    required String sealedB64,
  }) async {
    onWrite?.call();
    final row = rows[id];
    if (row == null || row['user_id'] != caller) return false;
    if (!_live(row) || row['approved_at'] != null) return false;
    row
      ..['approver_device_id'] = approverDeviceId
      ..['approver_public_key_b64'] = approverPublicKeyB64
      ..['approved_wrapper_b64'] = sealedB64
      ..['approved_at'] = clock().toUtc().toIso8601String();
    return true;
  }

  @override
  Future<bool> consume(String id) async {
    onWrite?.call();
    final row = rows[id];
    if (row == null || row['user_id'] != caller) return false;
    if (!_live(row) || row['approved_at'] == null) return false;
    row
      ..['consumed_at'] = clock().toUtc().toIso8601String()
      ..['approved_wrapper_b64'] = null;
    return true;
  }
}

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

  Future<(PairingRequest, PairingOffer)> askAndShow() async {
    final request = await pairing(
      newPhone,
    ).request(userId: _user, deviceId: 'new-phone');
    final offer = await pairing(oldPhone).inspect(
      userId: _user,
      sessionId: request.sessionId,
      ownDeviceId: 'old-phone',
    );
    return (request, offer);
  }

  Future<void> yes(PairingOffer offer, {MemoryKeyStore? store, String? code}) =>
      pairing(store ?? oldPhone).approve(
        offer,
        userId: _user,
        ownDeviceId: 'old-phone',
        confirmedCode: code ?? offer.comparisonCode,
      );

  Matcher refused(PairingRefusal reason) =>
      throwsA(isA<PairingRefused>().having((e) => e.reason, 'reason', reason));

  test('the whole round: both phones show the same code, the new one gets '
      'the one root', () async {
    final (request, offer) = await askAndShow();
    expect(offer.comparisonCode, request.comparisonCode);
    expect(offer.comparisonCode, matches(RegExp(r'^\d{4} \d{4}$')));
    expect(offer.requesterDeviceId, 'new-phone');
    expect(await pairing(newPhone).complete(request), isFalse, reason: 'waits');
    await yes(offer);
    expect(await pairing(newPhone).complete(request), isTrue);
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

    test(
      'approved twice by two old phones at the same time: one wins',
      () async {
        final (_, offer) = await askAndShow();
        final second = MemoryKeyStore()
          ..held = _root(1)
          ..marker = true;
        final results = await Future.wait([
          yes(offer).then<Object?>((_) => null, onError: (Object e) => e),
          yes(
            offer,
            store: second,
          ).then<Object?>((_) => null, onError: (Object e) => e),
        ]);
        expect(results.where((r) => r == null), hasLength(1));
        expect(
          results.whereType<PairingRefused>().single.reason,
          PairingRefusal.used,
        );
      },
    );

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

    test('an approved request cannot be shown and approved again', () async {
      final (_, offer) = await askAndShow();
      await yes(offer);
      await expectLater(
        pairing(oldPhone).inspect(
          userId: _user,
          sessionId: offer.sessionId,
          ownDeviceId: 'old-phone',
        ),
        refused(PairingRefusal.used),
      );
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
    expect(await completing, isTrue);
    expect(newPhone.held, _root(1));
  });

  group('expired', () {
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
        server.onWrite = () => now = now.add(const Duration(minutes: 11));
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
      await expectLater(yes(offer), refused(PairingRefusal.expired));
      expect(server.rows[offer.sessionId]!['approved_wrapper_b64'], isNull);
    });

    test('ended on the server just before the use: expired, not used, '
        'no key', () async {
      final (request, offer) = await askAndShow();
      await yes(offer);
      server.onWrite = () => now = now.add(const Duration(minutes: 11));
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
      'the request changed between showing and yes: nothing is sealed',
      () async {
        final (_, offer) = await askAndShow();
        final attacker = await X25519().newKeyPair();
        final bytes = (await attacker.extractPublicKey()).bytes;
        server.rows[offer.sessionId]!
          ..['requester_public_key_b64'] = base64Url
              .encode(bytes)
              .replaceAll('=', '')
          ..['requester_key_digest_b64'] = pairingKeyDigest(bytes);
        await expectLater(yes(offer), refused(PairingRefusal.changed));
        expect(server.rows[offer.sessionId]!['approved_at'], isNull);
      },
    );

    test('the person did not confirm the code: nothing is sealed', () async {
      final (_, offer) = await askAndShow();
      await expectLater(
        yes(offer, code: '0000 0000'),
        refused(PairingRefusal.notConfirmed),
      );
      expect(server.rows[offer.sessionId]!['approved_at'], isNull);
    });

    test(
      'a digest that does not fit the key: refused on the old phone',
      () async {
        final request = await pairing(
          newPhone,
        ).request(userId: _user, deviceId: 'new-phone');
        // The request was written so from the start (no change after showing).
        server.rows[request.sessionId]!['requester_key_digest_b64'] = 'x' * 43;
        final offer = await pairing(oldPhone).inspect(
          userId: _user,
          sessionId: request.sessionId,
          ownDeviceId: 'old-phone',
        );
        await expectLater(yes(offer), refused(PairingRefusal.changed));
        expect(server.rows[request.sessionId]!['approved_at'], isNull);
      },
    );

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
            (row) => row..['approved_wrapper_b64'] = 'AQ',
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
      final (request, offer) = await askAndShow();
      final liar = MemoryKeyStore()
        ..held = _root(2)
        ..marker = true
        ..confirmed = await syncRootKeyCheck(
          SecretKey(_root(2)),
          userId: _user,
          keyVersion: 1,
        );
      await yes(offer, store: liar);
      await expectLater(
        pairing(newPhone).complete(request),
        refused(PairingRefusal.changed),
      );
      expect(newPhone.held, isNull);
    });
  });

  group('foreign', () {
    test('a request of another account cannot be seen or approved', () async {
      final (_, offer) = await askAndShow();
      server.caller = _other;
      await expectLater(
        pairing(oldPhone).inspect(
          userId: _other,
          sessionId: offer.sessionId,
          ownDeviceId: 'old-phone',
        ),
        refused(PairingRefusal.foreign),
      );
      await expectLater(
        pairing(oldPhone).approve(
          offer,
          userId: _other,
          ownDeviceId: 'old-phone',
          confirmedCode: offer.comparisonCode,
        ),
        refused(PairingRefusal.foreign),
      );
    });

    test('a row that names another account is refused', () async {
      final (_, offer) = await askAndShow();
      server.onRead = (row) => row..['user_id'] = _other;
      await expectLater(yes(offer), refused(PairingRefusal.foreign));
    });

    test('the code of the same request differs for another account', () {
      expect(
        pairingComparisonCode(
          userId: _user,
          sessionId: 's',
          requesterPublicKeyB64: 'k',
        ),
        isNot(
          pairingComparisonCode(
            userId: _other,
            sessionId: 's',
            requesterPublicKeyB64: 'k',
          ),
        ),
      );
    });
  });

  test('a phone does not approve its own request', () async {
    final request = await pairing(
      newPhone,
    ).request(userId: _user, deviceId: 'old-phone');
    await expectLater(
      pairing(oldPhone).inspect(
        userId: _user,
        sessionId: request.sessionId,
        ownDeviceId: 'old-phone',
      ),
      refused(PairingRefusal.changed),
    );
  });

  test('an old phone without the confirmed root sends nothing', () async {
    final (_, offer) = await askAndShow();
    final empty = MemoryKeyStore();
    await expectLater(
      yes(offer, store: empty),
      throwsA(isA<SyncRootNeedsPairing>()),
    );
    expect(server.rows[offer.sessionId]!['approved_at'], isNull);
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
      expect(t, isNot(contains(request.comparisonCode)));
      expect(t, isNot(contains(base64Encode(_root(1)))));
      expect(t, isNot(contains(request.sessionId)));
    }
  });

  test('the pairing code never writes to logs, the clipboard or notices', () {
    // Source guard: these files must not print, log, copy or notify.
    for (final path in [
      'lib/core/sync/sync_pairing.dart',
      'lib/core/sync/sync_root_gate.dart',
    ]) {
      final source = _read(path);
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
  final offer = await pairing(oldPhone).inspect(
    userId: _user,
    sessionId: other.sessionId,
    ownDeviceId: 'old-phone',
  );
  await pairing(oldPhone).approve(
    offer,
    userId: _user,
    ownDeviceId: 'old-phone',
    confirmedCode: offer.comparisonCode,
  );
  return server.rows[other.sessionId]!['approved_wrapper_b64']! as String;
}

String _read(String path) => File(path).readAsStringSync();
