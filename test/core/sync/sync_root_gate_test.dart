// L2-123: one root key per account. Every case names what a device sees and
// what it must not do. Server and key store are fakes in memory; the real
// server with parallel sessions is tool/tests/test_sync_root_and_pairing.py.
import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

const _user = 'user-a';

/// One account on the server. [insertClaim] is atomic, as the primary key of
/// `sync_root_claims` makes it.
class FakeRootServer implements SyncRootServer {
  String? claim;
  String? origin;
  bool encryptedState = false;
  int inserts = 0;

  /// Called before an answer leaves the fake: a test can wait, fail or lose it.
  Future<void> Function(String step)? before;
  Future<void> Function(String step)? after;

  Future<void> _step(String step) async => before?.call(step);

  @override
  Future<String?> readClaim(String userId, int keyVersion) async {
    await _step('readClaim');
    final value = claim;
    await after?.call('readClaim');
    return value;
  }

  @override
  Future<bool> hasEncryptedState(String userId) async {
    await _step('hasEncryptedState');
    return encryptedState;
  }

  @override
  Future<void> insertClaim({
    required String userId,
    required int keyVersion,
    required String keyCheck,
    required bool newRoot,
  }) async {
    await _step('insertClaim');
    inserts++;
    if (claim != null) throw const SyncRootClaimTaken();
    if (newRoot && encryptedState) throw const SyncRootStateExists();
    claim = keyCheck;
    origin = newRoot ? 'new' : 'kept';
    await after?.call('insertClaim');
  }
}

/// The key store of one device, with the rules of [SyncKeyService].
class MemoryKeyStore implements SyncRootKeyStore {
  List<int>? active;
  List<int>? held;
  List<int>? pendingBytes;
  String? confirmed;
  bool marker = false;

  Map<String, Object?> snapshot() => {
    'active': active,
    'held': held,
    'pending': pendingBytes,
    'confirmed': confirmed,
    'marker': marker,
  };

  @override
  Future<SecretKey?> readActive(String userId) async =>
      marker && held != null ? SecretKey(held!) : null;

  @override
  Future<SecretKey?> readHeld(String userId, int version) async =>
      held == null ? null : SecretKey(held!);

  @override
  Future<SecretKey?> readPending(String userId, int version) async =>
      pendingBytes == null ? null : SecretKey(pendingBytes!);

  @override
  Future<SecretKey> pending(String userId, int version) async {
    pendingBytes ??= await (await AesGcm.with256bits().newSecretKey())
        .extractBytes();
    return SecretKey(pendingBytes!);
  }

  @override
  Future<void> deletePending(String userId, int version) async =>
      pendingBytes = null;

  @override
  Future<void> activate(String userId, int version, SecretKey key) async {
    final bytes = await key.extractBytes();
    if (held != null && !_same(held!, bytes)) {
      throw const SyncKeyUnavailableException();
    }
    held = bytes;
    marker = true;
  }

  @override
  Future<String?> readConfirmed(String userId, int version) async => confirmed;

  @override
  Future<void> writeConfirmed(String userId, int version, String check) async =>
      confirmed = check;
}

bool _same(List<int> a, List<int> b) =>
    a.length == b.length &&
    Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);

List<int> _bytes(int seed) =>
    List<int>.generate(32, (i) => (i * 7 + seed) % 256);

Future<String> _checkOf(List<int> bytes) => syncRootKeyCheck(
  SecretKey(bytes),
  userId: _user,
  keyVersion: SyncRootGate.keyVersion,
);

void main() {
  late FakeRootServer server;

  setUp(() => server = FakeRootServer());

  SyncRootGate gate(MemoryKeyStore store) =>
      SyncRootGate(server: server, store: store);

  group('a new root only when the server proves there is none', () {
    test('empty server: one key, claimed as new, then active', () async {
      final store = MemoryKeyStore();
      final key = await gate(store).rootKey(_user);
      final bytes = await key.extractBytes();
      expect(store.held, bytes);
      expect(store.marker, isTrue);
      expect(store.pendingBytes, isNull);
      expect(server.claim, await _checkOf(bytes));
      expect(server.origin, 'new');
    });

    test('a claim of another device: pairing, nothing written', () async {
      server.claim = await _checkOf(_bytes(1));
      final store = MemoryKeyStore();
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      expect(store.snapshot(), MemoryKeyStore().snapshot());
      expect(server.inserts, 0);
    });

    test('encrypted records or a wrapper without a claim: pairing', () async {
      server.encryptedState = true;
      final store = MemoryKeyStore();
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      expect(store.snapshot(), MemoryKeyStore().snapshot());
      expect(server.claim, isNull);
    });

    test('records appear between the look and the claim: the server refuses '
        'and the device asks for pairing', () async {
      server.before = (step) async {
        if (step == 'insertClaim') server.encryptedState = true;
      };
      final store = MemoryKeyStore();
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      expect(store.marker, isFalse);
      expect(store.held, isNull);
      expect(store.pendingBytes, isNull, reason: 'it never won');
      expect(server.claim, isNull);
    });

    test(
      'two new devices at the same moment: one root, the other pairs',
      () async {
        // Both look before either claims.
        var looked = 0;
        final both = Completer<void>();
        server.after = (step) async {
          if (step == 'readClaim' && ++looked == 2) both.complete();
          if (step == 'readClaim' && looked <= 2) await both.future;
        };
        final a = MemoryKeyStore();
        final b = MemoryKeyStore();
        final results = await Future.wait([
          gate(
            a,
          ).rootKey(_user).then<Object>((k) => k, onError: (Object e) => e),
          gate(
            b,
          ).rootKey(_user).then<Object>((k) => k, onError: (Object e) => e),
        ]);
        expect(results.whereType<SecretKey>(), hasLength(1));
        expect(results.whereType<SyncRootNeedsPairing>(), hasLength(1));
        final winner = results[0] is SecretKey ? a : b;
        final loser = identical(winner, a) ? b : a;
        expect(server.claim, await _checkOf(winner.held!));
        expect(loser.snapshot(), MemoryKeyStore().snapshot());
        expect(server.inserts, 2);
      },
    );
  });

  group('no network, half an answer, a server error: nothing replaced', () {
    for (final step in ['readClaim', 'hasEncryptedState', 'insertClaim']) {
      test('$step fails', () async {
        server.before = (s) async {
          if (s == step) throw const SocketExceptionLike();
        };
        final store = MemoryKeyStore();
        await expectLater(
          gate(store).rootKey(_user),
          throwsA(isA<SocketExceptionLike>()),
        );
        expect(store.marker, isFalse);
        expect(store.held, isNull);
        expect(server.claim, isNull);
      });
    }

    test('the claim is taken but cannot be read back: unclear, not '
        'installed', () async {
      var claimed = false;
      server.before = (step) async {
        if (step == 'insertClaim') {
          server.claim = 'claimed-by-another-device';
          claimed = true;
        } else if (step == 'readClaim' && claimed) {
          throw const SyncRootAnswerUnclear();
        }
      };
      final store = MemoryKeyStore();
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootAnswerUnclear>()),
      );
      expect(store.marker, isFalse);
      expect(store.held, isNull);
    });
  });

  group('a start after a crash in the middle', () {
    test(
      'the claim went out, its answer was lost: the same key next time',
      () async {
        final store = MemoryKeyStore();
        server.after = (step) async {
          if (step == 'insertClaim') throw TimeoutException('lost');
        };
        await expectLater(
          gate(store).rootKey(_user),
          throwsA(isA<TimeoutException>()),
        );
        final pending = store.pendingBytes;
        expect(pending, isNotNull);
        expect(store.marker, isFalse);
        server.after = null;

        final key = await gate(store).rootKey(_user);
        expect(await key.extractBytes(), pending);
        expect(store.held, pending);
        expect(store.pendingBytes, isNull);
        expect(server.inserts, 1, reason: 'the claim is read, not sent again');
      },
    );

    test('the claim never went out: it goes out with the same key', () async {
      final store = MemoryKeyStore();
      server.before = (step) async {
        if (step == 'insertClaim') throw TimeoutException('no network');
      };
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<TimeoutException>()),
      );
      final pending = store.pendingBytes;
      server.before = null;
      final key = await gate(store).rootKey(_user);
      expect(await key.extractBytes(), pending);
      expect(server.claim, await _checkOf(pending!));
    });

    test('another device won while this one was down: its pending key goes, '
        'pairing', () async {
      final store = MemoryKeyStore()..pendingBytes = _bytes(3);
      server.claim = await _checkOf(_bytes(4));
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      expect(store.marker, isFalse);
      expect(store.held, isNull);
    });

    test(
      'the key was written, the marker was not: the marker comes back',
      () async {
        final store = MemoryKeyStore()..held = _bytes(5);
        server.claim = await _checkOf(_bytes(5));
        final key = await gate(store).rootKey(_user);
        expect(await key.extractBytes(), _bytes(5));
        expect(store.marker, isTrue);
        expect(server.inserts, 0);
      },
    );
  });

  group('a device that already holds a key', () {
    test('the server names it: used, and later starts ask nothing', () async {
      final store = MemoryKeyStore()
        ..held = _bytes(6)
        ..marker = true;
      server.claim = await _checkOf(_bytes(6));
      await gate(store).rootKey(_user);
      var asked = 0;
      server.before = (_) async => asked++;
      await gate(store).rootKey(_user);
      expect(asked, 0);
    });

    test('the server names another key: conflict, the key stays', () async {
      final store = MemoryKeyStore()
        ..held = _bytes(7)
        ..marker = true;
      server.claim = await _checkOf(_bytes(8));
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(store.held, _bytes(7));
      expect(store.marker, isTrue);
      expect(store.confirmed, isNull);
    });

    test(
      'a key from before the claim: claimed as kept, also with records',
      () async {
        server.encryptedState = true;
        final store = MemoryKeyStore()
          ..held = _bytes(9)
          ..marker = true;
        await gate(store).rootKey(_user);
        expect(server.claim, await _checkOf(_bytes(9)));
        expect(server.origin, 'kept');
      },
    );

    test('two old devices with different keys: the second one stops', () async {
      final a = MemoryKeyStore()
        ..held = _bytes(10)
        ..marker = true;
      final b = MemoryKeyStore()
        ..held = _bytes(11)
        ..marker = true;
      await gate(a).rootKey(_user);
      await expectLater(
        gate(b).rootKey(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(b.held, _bytes(11));
    });

    test(
      'a confirmed key is never swapped by a different pending one',
      () async {
        final store = MemoryKeyStore()
          ..held = _bytes(12)
          ..marker = true
          ..pendingBytes = _bytes(13);
        server.claim = await _checkOf(_bytes(12));
        final key = await gate(store).rootKey(_user);
        expect(await key.extractBytes(), _bytes(12));
        expect(store.held, _bytes(12));
      },
    );
  });

  test('one device asking twice at once: one key, one claim', () async {
    final store = MemoryKeyStore();
    final keys = await Future.wait([
      gate(store).rootKey(_user),
      gate(store).rootKey(_user),
    ]);
    expect(await keys[0].extractBytes(), await keys[1].extractBytes());
    expect(server.inserts, 1);
  });

  test('the check value differs per key, account and version', () async {
    final a = await _checkOf(_bytes(1));
    expect(a, isNot(await _checkOf(_bytes(2))));
    expect(
      a,
      isNot(
        await syncRootKeyCheck(
          SecretKey(_bytes(1)),
          userId: 'user-b',
          keyVersion: 1,
        ),
      ),
    );
    expect(
      a,
      isNot(
        await syncRootKeyCheck(
          SecretKey(_bytes(1)),
          userId: _user,
          keyVersion: 2,
        ),
      ),
    );
    expect(a, hasLength(43));
  });
}

class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
}
