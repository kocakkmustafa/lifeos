// L2-124: the ways out of a root this device cannot use. A key the server
// does not know is set aside, never deleted, so that pairing or the code can
// bring the account's root; a device without the root and without a code
// starts over with a new root of the next version, only when asked; a root
// brought by the recovery code is installed only when its claim names it.
// The server is the in-memory fake with the rules of the migrations.
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_root_fakes.dart' show sameBytes;
import '../../support/sync_root_versions_fakes.dart';

const _user = 'a1240000-0000-4000-8000-0000000000d1';

List<int> _bytes(int n) => List<int>.generate(32, (i) => (i * 7 + n) % 256);

final class _Cut implements Exception {
  const _Cut();
}

Future<void> _claim(VersionedRootServer server, int version, int n) async {
  final key = SecretKey(_bytes(n));
  server
    ..claims[version] = await syncRootKeyCheck(
      key,
      userId: _user,
      keyVersion: version,
    )
    ..verifiers[version] = await syncRootNextVerifier(
      key,
      userId: _user,
      keyVersion: version,
    );
}

void main() {
  late VersionedRootServer server;
  late VersionedKeyStore store;

  SyncRootGate gate() => SyncRootGate(server: server, store: store);

  setUp(() async {
    server = VersionedRootServer();
    store = VersionedKeyStore();
    await _claim(server, 1, 1);
    server.encryptedState = true;
  });

  group('setAsideConflict', () {
    test('a key the claim does not name is kept aside, never deleted; then '
        'the account root is received and used', () async {
      store
        ..keys[1] = _bytes(9)
        ..marker = 1;
      await expectLater(gate().root(_user), throwsA(isA<SyncRootConflict>()));
      // Without the way out the account's root cannot come in.
      await expectLater(
        gate().receive(_user, 1, SecretKey(_bytes(1))),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(sameBytes(store.keys[1]!, _bytes(9)), isTrue);

      expect(await gate().setAsideConflict(_user), isTrue);

      expect(sameBytes(store.aside[1]!, _bytes(9)), isTrue);
      expect(store.keys, isEmpty);
      expect(store.marker, isNull);
      expect(store.confirmed, isEmpty);
      await expectLater(
        gate().root(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      expect(await gate().receive(_user, 1, SecretKey(_bytes(1))), isTrue);
      final root = await gate().root(_user);
      expect(root.version, 1);
      expect(sameBytes(await root.key.extractBytes(), _bytes(1)), isTrue);
      expect(sameBytes(store.aside[1]!, _bytes(9)), isTrue);
      expect(server.inserts, 0, reason: 'no claim was sent');
    });

    test('without a conflict nothing is touched', () async {
      store
        ..keys[1] = _bytes(1)
        ..marker = 1;
      await gate().root(_user);
      final before = store.snapshot();

      expect(await gate().setAsideConflict(_user), isFalse);

      expect(store.snapshot(), before);
      expect(store.aside, isEmpty);
    });

    test('a key above the newest claim is set aside; the key the claim names '
        'stays and is used', () async {
      store
        ..keys[1] = _bytes(1)
        ..keys[2] = _bytes(8)
        ..marker = 2
        ..confirmed[1] = server.claims[1]!;
      await expectLater(gate().root(_user), throwsA(isA<SyncRootConflict>()));

      expect(await gate().setAsideConflict(_user), isTrue);

      expect(sameBytes(store.aside[2]!, _bytes(8)), isTrue);
      expect(store.aside.keys, [2]);
      final root = await gate().root(_user);
      expect(root.version, 1);
      expect(sameBytes(await root.key.extractBytes(), _bytes(1)), isTrue);
    });

    test('another key under a later version is set aside; the older key '
        'stays', () async {
      await _claim(server, 2, 2);
      store
        ..keys[1] = _bytes(1)
        ..keys[2] = _bytes(7)
        ..marker = 2;
      await expectLater(gate().root(_user), throwsA(isA<SyncRootConflict>()));

      expect(await gate().setAsideConflict(_user), isTrue);

      expect(store.aside.keys, [2]);
      expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
      expect(store.marker, isNull);
      expect(await gate().receive(_user, 2, SecretKey(_bytes(2))), isTrue);
      expect((await gate().root(_user)).version, 2);
      expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
    });

    for (final cut in [
      'setAside.copy',
      'setAside.confirmed',
      'setAside.marker',
      'setAside.key',
    ]) {
      test('a cut at $cut loses no key and a retry finishes', () async {
        store
          ..keys[1] = _bytes(9)
          ..marker = 1
          ..confirmed[1] = 'x' * 43;
        store.before = (step) async {
          if (step == cut) {
            store.before = null;
            throw const _Cut();
          }
        };
        await expectLater(gate().setAsideConflict(_user), throwsA(isA<_Cut>()));
        final kept = store.keys[1] ?? store.aside[1];
        expect(sameBytes(kept!, _bytes(9)), isTrue);

        expect(await gate().setAsideConflict(_user), isTrue);
        expect(sameBytes(store.aside[1]!, _bytes(9)), isTrue);
        expect(store.keys, isEmpty);
        expect(store.marker, isNull);
        expect(store.confirmed, isEmpty);
      });
    }
  });

  test('a set aside of a key above the claim cut after its marker is '
      'finished by the next try, and a new root then goes in', () async {
    await _claim(server, 1, 1);
    store
      ..keys[1] = _bytes(1)
      ..keys[2] = _bytes(8)
      ..marker = 2
      ..confirmed[1] = server.claims[1]!;
    store.before = (step) async {
      if (step == 'setAside.key') {
        store.before = null;
        throw const _Cut();
      }
    };
    await expectLater(gate().setAsideConflict(_user), throwsA(isA<_Cut>()));
    expect(store.keys.keys, containsAll([1, 2]));
    expect(store.marker, isNull);

    expect(await gate().setAsideConflict(_user), isTrue);

    expect(store.keys.keys, [1]);
    expect(sameBytes(store.aside[2]!, _bytes(8)), isTrue);
    expect((await gate().newRoot(_user)).version, 2);
  });

  test('a new root finishes a set aside that a cut stopped', () async {
    store
      ..keys[1] = _bytes(1)
      ..keys[2] = _bytes(8)
      ..marker = 1
      ..confirmed[1] = server.claims[1]!
      ..aside[2] = _bytes(8);

    expect((await gate().newRoot(_user)).version, 2);
    expect(sameBytes(store.aside[2]!, _bytes(8)), isTrue);
  });

  group('startOver', () {
    test('a device without the root starts over with the next version: no '
        'proof, nothing carried, the older records left as they are', () async {
      final root = await gate().startOver(_user);

      expect(root.version, 2);
      expect(server.startOvers, 1);
      expect(server.endedOthers, 1);
      expect(server.sealed[2], isNull);
      expect(store.marker, 2);
      expect(store.keys.keys, [2]);
      expect(
        server.claims[2],
        await syncRootKeyCheck(root.key, userId: _user, keyVersion: 2),
      );
      expect(store.confirmed[2], server.claims[2]);
      expect(store.pendings, isEmpty);
      // A next root with proof can follow it.
      expect((await gate().newRoot(_user)).version, 3);
    });

    test('a device that holds an older root keeps it and starts over above '
        'the newest one', () async {
      await _claim(server, 2, 2);
      store
        ..keys[1] = _bytes(1)
        ..marker = 1
        ..confirmed[1] = server.claims[1]!;

      final root = await gate().startOver(_user);

      expect(root.version, 3);
      expect(store.marker, 3);
      expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
      expect(store.keys.containsKey(2), isFalse);
    });

    test(
      'never for a device that holds the newest root: nothing is sent',
      () async {
        store
          ..keys[1] = _bytes(1)
          ..marker = 1;
        await expectLater(
          gate().startOver(_user),
          throwsA(
            isA<SyncRootStartOverNotAllowed>().having(
              (e) => e.holdsRoot,
              'holdsRoot',
              isTrue,
            ),
          ),
        );
        expect(server.inserts, 0);
        expect(server.claims.keys, [1]);
      },
    );

    test('never for an account without a claim', () async {
      server
        ..claims.clear()
        ..verifiers.clear();
      await expectLater(
        gate().startOver(_user),
        throwsA(
          isA<SyncRootStartOverNotAllowed>().having(
            (e) => e.holdsRoot,
            'holdsRoot',
            isFalse,
          ),
        ),
      );
      expect(server.inserts, 0);
    });

    test('never while this device holds a conflicting key', () async {
      store
        ..keys[1] = _bytes(9)
        ..marker = 1;
      await expectLater(
        gate().startOver(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(server.claims.keys, [1]);
      expect(sameBytes(store.keys[1]!, _bytes(9)), isTrue);
    });

    test('an answer that was lost: the retry installs the same root, no '
        'second one', () async {
      server.after = (step) async {
        if (step == 'insertClaim') {
          server.after = null;
          throw SyncServerRefused('timeout');
        }
      };
      await expectLater(
        gate().startOver(_user),
        throwsA(isA<SyncServerRefused>()),
      );
      expect(server.claims.keys, [1, 2]);
      expect(store.marker, isNull);

      final root = await gate().startOver(_user);

      expect(root.version, 2);
      expect(server.claims.keys, [1, 2]);
      expect(server.startOvers, 1);
      expect(store.marker, 2);
    });

    test('a refusal of the server leaves nothing installed; the pending key '
        'is used again by the retry', () async {
      server.before = (step) async {
        if (step == 'insertClaim') {
          server.before = null;
          throw SyncServerRefused('LS401');
        }
      };
      await expectLater(
        gate().startOver(_user),
        throwsA(
          isA<SyncServerRefused>().having((e) => e.code, 'code', 'LS401'),
        ),
      );
      expect(server.claims.keys, [1]);
      expect(store.marker, isNull);
      final pending = List.of(store.pendings[2]!);

      final root = await gate().startOver(_user);
      expect(sameBytes(await root.key.extractBytes(), pending), isTrue);
    });

    test('another device that took the version first wins: pairing', () async {
      server.before = (step) async {
        if (step == 'insertClaim') {
          server.before = null;
          await _claim(server, 2, 5);
        }
      };
      await expectLater(
        gate().startOver(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      expect(store.pendings, isEmpty);
      expect(store.keys, isEmpty);
      expect(server.startOvers, 0);
    });
  });

  group('take-back after a start over', () {
    late VersionedKeyStore other;

    /// This device holds root 1; another one starts over (2) and goes on (3).
    Future<void> startedOverElsewhere() async {
      store
        ..keys[1] = _bytes(1)
        ..marker = 1
        ..confirmed[1] = server.claims[1]!;
      other = VersionedKeyStore();
      final elsewhere = SyncRootGate(server: server, store: other);
      expect((await elsewhere.startOver(_user)).version, 2);
      expect((await elsewhere.newRoot(_user)).version, 3);
    }

    test('the device with the newest root before the start over takes the '
        'account back; the chain leads past the start over', () async {
      await startedOverElsewhere();
      expect(
        await gate().startedOverSince(_user),
        DateTime.utc(2026, 12, 24, 22, 2),
      );
      await expectLater(
        gate().root(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );

      final root = await gate().newRoot(_user);

      expect(root.version, 4);
      expect(server.takeBacks, 1);
      expect(server.proves[4], 1);
      expect(server.afterRestart.contains(4), isFalse);
      expect(store.marker, 4);
      expect(store.confirmed[4], server.claims[4]);
      expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
      expect(store.pendings, isEmpty);
      expect((await gate().root(_user)).version, 4);
      expect(await gate().startedOverSince(_user), isNull);
      // The device of the start over keeps its keys for what it wrote, and
      // needs pairing for the account's root.
      expect(other.keys.keys, containsAll([2, 3]));
      await expectLater(
        SyncRootGate(server: server, store: other).root(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      // A device that gets only the new root reads the roots before the
      // start over, not the ones of it.
      final third = VersionedKeyStore();
      expect(
        await SyncRootGate(
          server: server,
          store: third,
        ).receive(_user, 4, root.key),
        isTrue,
      );
      expect(third.keys.keys.toList()..sort(), [1, 4]);
      expect(sameBytes(third.keys[1]!, _bytes(1)), isTrue);
      // Another device with root 1 is not told of a start over taken back.
      final fourth = VersionedKeyStore()
        ..keys[1] = _bytes(1)
        ..marker = 1;
      expect(
        await SyncRootGate(
          server: server,
          store: fourth,
        ).startedOverSince(_user),
        isNull,
      );
    });

    test('a device whose root is older than the newest before the start over '
        'needs pairing; nothing is kept', () async {
      store
        ..keys[1] = _bytes(1)
        ..marker = 1
        ..confirmed[1] = server.claims[1]!;
      await _claim(server, 2, 2);
      other = VersionedKeyStore();
      expect(
        (await SyncRootGate(
          server: server,
          store: other,
        ).startOver(_user)).version,
        3,
      );
      final inserts = server.inserts;

      await expectLater(
        gate().newRoot(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );

      expect(server.inserts, inserts + 1);
      expect(server.claims.keys, [1, 2, 3]);
      expect(store.pendings, isEmpty);
      expect(store.marker, 1);
    });

    test('without a start over a device with an older root never takes the '
        'account', () async {
      store
        ..keys[1] = _bytes(1)
        ..marker = 1
        ..confirmed[1] = server.claims[1]!;
      await _claim(server, 2, 2);
      server.sealed[2] = 'S' * 80;

      await expectLater(
        gate().newRoot(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );

      expect(server.inserts, 0);
      expect(store.pendings, isEmpty);
    });

    test('a take-back whose answer was lost: the retry installs the same '
        'root, no second claim', () async {
      await startedOverElsewhere();
      server.after = (step) async {
        if (step == 'insertClaim') {
          server.after = null;
          throw const _Cut();
        }
      };
      await expectLater(gate().newRoot(_user), throwsA(isA<_Cut>()));
      expect(store.marker, 1);
      final inserts = server.inserts;

      final root = await gate().newRoot(_user);

      expect(root.version, 4);
      expect(server.inserts, inserts);
      expect(server.takeBacks, 1);
      expect(sameBytes(await root.key.extractBytes(), store.keys[4]!), isTrue);
    });

    test('a next root of the start over that comes first wins; the take-back '
        'leaves nothing', () async {
      await startedOverElsewhere();
      server.before = (step) async {
        if (step == 'insertClaim') {
          server.before = null;
          await SyncRootGate(server: server, store: other).newRoot(_user);
        }
      };

      await expectLater(
        gate().newRoot(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );

      expect(server.takeBacks, 0);
      expect(server.claims.keys.last, 4);
      expect(server.afterRestart.contains(4), isTrue);
      expect(store.pendings, isEmpty);
      expect(store.marker, 1);
    });
  });

  group('receive', () {
    test('the root the code brought is installed when the claim names it, '
        'the older ones come from the chain', () async {
      final one = SecretKey(_bytes(1));
      final two = SecretKey(_bytes(2));
      await _claim(server, 2, 2);
      server.sealed[2] = await syncRootSealPrevious(
        two,
        one,
        userId: _user,
        keyVersion: 2,
      );

      expect(await gate().receive(_user, 2, two), isTrue);

      expect(store.marker, 2);
      expect(store.confirmed[2], server.claims[2]);
      expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
      expect((await gate().root(_user)).version, 2);
    });

    test('a key the claim does not name is not kept', () async {
      expect(await gate().receive(_user, 1, SecretKey(_bytes(4))), isFalse);
      expect(store.snapshot()['keys'], isEmpty);
      expect(store.pendings, isEmpty);
      expect(await gate().receive(_user, 2, SecretKey(_bytes(4))), isFalse);
      expect(store.marker, isNull);
    });

    test('never over another key of that version', () async {
      store.keys[1] = _bytes(9);
      await expectLater(
        gate().receive(_user, 1, SecretKey(_bytes(1))),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(sameBytes(store.keys[1]!, _bytes(9)), isTrue);
    });

    test('an older root than the active one is kept as an older key', () async {
      await _claim(server, 2, 2);
      store
        ..keys[2] = _bytes(2)
        ..marker = 2
        ..confirmed[2] = server.claims[2]!;

      expect(await gate().receive(_user, 1, SecretKey(_bytes(1))), isTrue);

      expect(store.marker, 2);
      expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
    });
  });
}
