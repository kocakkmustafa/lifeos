// L2-123: one root key per account. Every case names what a device sees and
// what it must not do. Server and key store are fakes in memory; the real
// server with parallel sessions is tool/tests/test_sync_root_and_pairing.py.
import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_root_fakes.dart';

const _user = 'user-a';

List<int> _bytes(int seed) =>
    List<int>.generate(32, (i) => (i * 7 + seed) % 256);

Future<String> _checkOf(List<int> bytes) => syncRootKeyCheck(
  SecretKey(bytes),
  userId: _user,
  keyVersion: SyncRootGate.keyVersion,
);

/// One `encrypted_sync_records` row of the account, sealed under [bytes].
Future<Map<String, dynamic>> _recordUnder(
  List<int> bytes, {
  String userId = _user,
}) => EncryptedSyncRowCodec.toRow(
  payload: {'title': 'synthetic'},
  key: SecretKey(bytes),
  context: SyncRecordContext(
    userId: userId,
    recordType: 'tracker',
    id: '30000000-0000-4000-8000-000000000001',
    schemaVersion: 1,
    keyVersion: SyncRootGate.keyVersion,
    updatedAt: DateTime.utc(2026, 12, 1),
  ),
  deviceId: 'old-device',
);

/// Counts key store writes that ran outside the runner of the gate.
class _GuardedStore extends MemoryKeyStore {
  _GuardedStore(this._inside);

  final bool Function() _inside;
  int writes = 0;
  int outside = 0;

  void _count() {
    writes++;
    if (!_inside()) outside++;
  }

  @override
  Future<SecretKey> pending(String userId, int version) {
    _count();
    return super.pending(userId, version);
  }

  @override
  Future<void> deletePending(String userId, int version) {
    _count();
    return super.deletePending(userId, version);
  }

  @override
  Future<void> activate(String userId, int version, SecretKey key) {
    _count();
    return super.activate(userId, version, key);
  }

  @override
  Future<void> writeConfirmed(String userId, int version, String check) {
    _count();
    return super.writeConfirmed(userId, version, check);
  }
}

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
    test('the server names it: used, and later starts only look which root '
        'is the newest', () async {
      final store = MemoryKeyStore()
        ..held = _bytes(6)
        ..marker = true;
      server.claim = await _checkOf(_bytes(6));
      await gate(store).rootKey(_user);
      final asked = <String>[];
      server.before = (step) async => asked.add(step);
      await gate(store).rootKey(_user);
      // L2-124: one look, so that a root made on another device is never
      // written past; nothing is claimed or read beyond it.
      expect(asked, ['readClaim']);
      expect(server.inserts, 0);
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
        server.record = await _recordUnder(_bytes(9));
        final store = MemoryKeyStore()
          ..held = _bytes(9)
          ..marker = true;
        await gate(store).rootKey(_user);
        expect(server.claim, await _checkOf(_bytes(9)));
        expect(server.origin, 'kept');
      },
    );

    test('a key from before the claim that cannot open the records: '
        'conflict, no claim, nothing written', () async {
      server.record = await _recordUnder(_bytes(20));
      final store = MemoryKeyStore()
        ..held = _bytes(21)
        ..marker = true;
      final before = store.snapshot();
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(server.claim, isNull);
      expect(server.inserts, 0);
      expect(store.snapshot(), before);
    });

    test(
      'a record of another account under the same key is no proof',
      () async {
        // Sealed for another account: it opens under its own name only.
        server.record = await _recordUnder(_bytes(22), userId: 'user-b');
        final store = MemoryKeyStore()
          ..held = _bytes(22)
          ..marker = true;
        await expectLater(
          gate(store).rootKey(_user),
          throwsA(isA<SyncRootConflict>()),
        );
        expect(server.claim, isNull);
      },
    );

    test('a record of another account renamed by the server to this one: '
        'it does not open, conflict', () async {
      final record = await _recordUnder(_bytes(25), userId: 'user-b');
      server.record = {...record, 'user_id': _user};
      final store = MemoryKeyStore()
        ..held = _bytes(25)
        ..marker = true;
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(server.claim, isNull);
    });

    test('a recovery wrapper without any record: no proof, conflict', () async {
      server.encryptedState = true;
      final store = MemoryKeyStore()
        ..held = _bytes(23)
        ..marker = true;
      await expectLater(
        gate(store).rootKey(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(server.claim, isNull);
      expect(store.confirmed, isNull);
    });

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

  group('the account changes while the server answers', () {
    test('signed out after the claim went out: no key is stored', () async {
      var current = true;
      server.after = (step) async {
        if (step == 'insertClaim') current = false;
      };
      final store = MemoryKeyStore();
      await expectLater(
        SyncRootGate(
          server: server,
          store: store,
          checkCurrent: () {
            if (!current) throw StateError('account changed');
          },
        ).rootKey(_user),
        throwsA(isA<StateError>()),
      );
      expect(store.held, isNull);
      expect(store.marker, isFalse);
      expect(store.confirmed, isNull);
    });

    test('every key write runs inside the given runner', () async {
      var inside = false;
      final store = _GuardedStore(() => inside);
      await SyncRootGate(
        server: server,
        store: store,
        runWrite: <T>(write) async {
          inside = true;
          try {
            return await write();
          } finally {
            inside = false;
          }
        },
      ).rootKey(_user);
      expect(store.writes, greaterThanOrEqualTo(4));
      expect(store.outside, 0);
    });

    test('signed out while a kept key is checked: marker and check stay '
        'unwritten', () async {
      var current = true;
      server.claim = await _checkOf(_bytes(24));
      server.after = (step) async {
        if (step == 'readClaim') current = false;
      };
      final store = MemoryKeyStore()..held = _bytes(24);
      await expectLater(
        SyncRootGate(
          server: server,
          store: store,
          checkCurrent: () {
            if (!current) throw StateError('account changed');
          },
        ).rootKey(_user),
        throwsA(isA<StateError>()),
      );
      expect(store.marker, isFalse);
      expect(store.confirmed, isNull);
    });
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
