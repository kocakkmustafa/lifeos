// L2-124: a device that holds only the newest root key (paired after a new
// root, or opened by the recovery code) gets every older key back, so that the
// records written under them stay readable after the last device that held
// them is gone.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_root_fakes.dart' show sameBytes;
import '../../support/sync_root_versions_fakes.dart';

const _user = 'a1240000-0000-4000-8000-0000000000c1';

List<int> _bytes(int n) => List<int>.generate(32, (i) => (i * 11 + n) % 256);

Future<String> _check(List<int> key, int version) =>
    syncRootKeyCheck(SecretKey(key), userId: _user, keyVersion: version);

void main() {
  late VersionedRootServer server;

  SyncRootGate gate(VersionedKeyStore store) =>
      SyncRootGate(server: server, store: store);

  Future<VersionedKeyStore> holderOfFirst() async => VersionedKeyStore()
    ..keys[1] = _bytes(1)
    ..marker = 1
    ..confirmed[1] = await _check(_bytes(1), 1);

  /// A device that received only the root of [version] (as a pairing leaves
  /// it), confirmed by the server.
  Future<VersionedKeyStore> holderOnlyOf(
    VersionedKeyStore from,
    int version,
  ) async => VersionedKeyStore()
    ..keys[version] = List.of(from.keys[version]!)
    ..marker = version
    ..confirmed[version] = server.claims[version]!;

  setUp(() async {
    server = VersionedRootServer()
      ..claims[1] = await _check(_bytes(1), 1)
      ..verifiers[1] = await syncRootNextVerifier(
        SecretKey(_bytes(1)),
        userId: _user,
        keyVersion: 1,
      );
  });

  test('a device paired after a new root reads the records of the root '
      'before it: the older key comes back', () async {
    final old = await holderOfFirst();
    await gate(old).newRoot(_user);
    final paired = await holderOnlyOf(old, 2);

    final root = await gate(paired).root(_user);

    expect(root.version, 2);
    expect(paired.marker, 2, reason: 'the newest root stays the active one');
    expect(
      paired.keys[1],
      isNotNull,
      reason: 'records of version 1 stay readable',
    );
    expect(sameBytes(paired.keys[1]!, _bytes(1)), isTrue);
  });

  test('after several new roots every older key comes back, down to the '
      'first', () async {
    final old = await holderOfFirst();
    await gate(old).newRoot(_user);
    await gate(old).newRoot(_user);
    await gate(old).newRoot(_user);
    final paired = await holderOnlyOf(old, 4);

    await gate(paired).root(_user);

    expect(paired.keys.keys.toList()..sort(), [1, 2, 3, 4]);
    for (final v in [1, 2, 3]) {
      expect(sameBytes(paired.keys[v]!, old.keys[v]!), isTrue, reason: 'v$v');
    }
    expect(paired.marker, 4);
  });

  test('the new claim carries the root before it closed under the new key, '
      'never in the clear', () async {
    final old = await holderOfFirst();
    final root = await gate(old).newRoot(_user);
    final sealed = server.sealed[2];
    expect(sealed, isNotNull);
    final opened = await syncRootOpenPrevious(
      root.key,
      sealed!,
      userId: _user,
      keyVersion: 2,
    );
    expect(sameBytes(await opened.extractBytes(), _bytes(1)), isTrue);
    // Neither the raw key nor its base64 stands in what the server keeps.
    expect(sealed.contains(_b64(_bytes(1))), isFalse);
    expect(
      () => syncRootOpenPrevious(
        SecretKey(_bytes(9)),
        sealed,
        userId: _user,
        keyVersion: 2,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
      reason: 'only the holder of the new root opens it',
    );
    expect(
      () =>
          syncRootOpenPrevious(root.key, sealed, userId: _user, keyVersion: 3),
      throwsA(isA<SecretBoxAuthenticationError>()),
      reason: 'bound to its version',
    );
    expect(
      () => syncRootOpenPrevious(
        root.key,
        sealed,
        userId: 'a1240000-0000-4000-8000-0000000000c2',
        keyVersion: 2,
      ),
      throwsA(isA<SecretBoxAuthenticationError>()),
      reason: 'bound to its account',
    );
  });

  test(
    'a next claim without the root before it is refused by the server',
    () async {
      final old = await holderOfFirst();
      final next = SecretKey(_bytes(2));
      await expectLater(
        server.insertClaim(
          userId: _user,
          keyVersion: 2,
          keyCheck: await syncRootKeyCheck(next, userId: _user, keyVersion: 2),
          newRoot: true,
          nextVerifier: await syncRootNextVerifier(
            next,
            userId: _user,
            keyVersion: 2,
          ),
          previousProof: await syncRootNextProof(
            (await old.readActive(_user))!,
            userId: _user,
            keyVersion: 1,
          ),
        ),
        throwsA(
          isA<SyncServerRefused>().having((e) => e.code, 'code', '22023'),
        ),
      );
      expect(server.claims.keys, [1]);
    },
  );

  test('a link the server changed is never stored as a key; the newest root '
      'still works', () async {
    final old = await holderOfFirst();
    await gate(old).newRoot(_user);
    final s = server.sealed[2]!;
    server.sealed[2] =
        '${s.substring(0, s.length - 2)}${s.endsWith('A') ? 'BB' : 'AA'}';
    final paired = await holderOnlyOf(old, 2);

    final root = await gate(paired).root(_user);

    expect(root.version, 2);
    expect(paired.keys.keys, [2]);
  });

  test('a link that opens to another key than the claim of its version is '
      'never stored', () async {
    final old = await holderOfFirst();
    final root = await gate(old).newRoot(_user);
    // Closed with the right root, but around a key the server never accepted.
    server.sealed[2] = await syncRootSealPrevious(
      root.key,
      SecretKey(_bytes(7)),
      userId: _user,
      keyVersion: 2,
    );
    final paired = await holderOnlyOf(old, 2);

    await gate(paired).root(_user);

    expect(paired.keys.keys, [2]);
  });

  test(
    'a cut while the older keys come back: the next start finishes it',
    () async {
      final old = await holderOfFirst();
      await gate(old).newRoot(_user);
      await gate(old).newRoot(_user);
      final paired = await holderOnlyOf(old, 3);
      var cut = true;
      paired.before = (step) async {
        if (step == 'keepOlder' && cut) {
          cut = false;
          throw StateError('cut');
        }
      };
      await expectLater(gate(paired).root(_user), throwsStateError);
      expect(paired.marker, 3);

      await gate(paired).root(_user);

      expect(paired.keys.keys.toList()..sort(), [1, 2, 3]);
    },
  );

  test(
    'an older key item that cannot be read, a server that refuses or '
    'answers unclearly: the walk stops, the newest root still works',
    () async {
      final old = await holderOfFirst();
      await gate(old).newRoot(_user);
      await gate(old).newRoot(_user);

      final broken = await holderOnlyOf(old, 3)
        ..unreadable.add(2);
      expect((await gate(broken).root(_user)).version, 3);
      expect(broken.keys.keys, [3]);

      for (final error in <Object>[
        SyncServerRefused('42703'),
        const SyncRootAnswerUnclear(),
      ]) {
        final paired = await holderOnlyOf(old, 3);
        server.before = (step) async {
          if (step == 'readPreviousSealed') throw error;
        };
        expect((await gate(paired).root(_user)).version, 3, reason: '$error');
        expect(paired.keys.keys, [3]);
        server.before = null;
        // The next start finishes it.
        await gate(paired).root(_user);
        expect(paired.keys.keys.toList()..sort(), [1, 2, 3]);
      }
    },
  );

  test('a key this device already holds under an older version is never '
      'replaced', () async {
    final old = await holderOfFirst();
    await gate(old).newRoot(_user);
    final paired = await holderOnlyOf(old, 2);
    paired.keys[1] = _bytes(5);

    await gate(paired).root(_user);

    expect(sameBytes(paired.keys[1]!, _bytes(5)), isTrue);
  });

  group('before a pull', () {
    test('a device holding only the confirmed newest root gets the older key '
        'back, without any write to the server', () async {
      final old = await holderOfFirst();
      await gate(old).newRoot(_user);
      final paired = await holderOnlyOf(old, 2);
      final before = server.inserts;

      await gate(paired).fillOlderBeforePull(_user);

      expect(sameBytes(paired.keys[1]!, _bytes(1)), isTrue);
      expect(paired.marker, 2);
      expect(server.inserts, before, reason: 'it only reads the server');
    });

    test('a root not yet confirmed here, or not the newest one, is left to '
        'the push: nothing is stored, nothing is claimed', () async {
      final old = await holderOfFirst();
      await gate(old).newRoot(_user);
      final unconfirmed = await holderOnlyOf(old, 2)
        ..confirmed.remove(2);
      final before = server.inserts;

      await gate(unconfirmed).fillOlderBeforePull(_user);
      expect(unconfirmed.keys[1], isNull);

      // A third root made elsewhere: version 2 is no longer the newest.
      final stale = await holderOnlyOf(old, 2);
      await gate(old).newRoot(_user);
      await gate(stale).fillOlderBeforePull(_user);
      expect(stale.keys[1], isNull);
      expect(server.inserts, before + 1, reason: 'only the third root');
    });

    test('a device on the first root asks the server nothing', () async {
      final first = await holderOfFirst();
      final before = server.inserts;
      await gate(first).fillOlderBeforePull(_user);
      await gate(VersionedKeyStore()).fillOlderBeforePull(_user);
      expect(server.inserts, before);
      expect(first.marker, 1);
    });
  });
}

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');
