// L2-124: a new root key replaces the one before it in one step that only one
// device can win; a cut at every step leaves the old root or the new one; the
// older keys stay for the records written under them.
import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_pairing_fakes.dart';
import '../../support/sync_root_fakes.dart' show sameBytes;
import '../../support/sync_root_versions_fakes.dart';

const _user = 'a1240000-0000-4000-8000-0000000000a1';

List<int> _bytes(int n) => List<int>.generate(32, (i) => (i * 7 + n) % 256);

Future<String> _check(List<int> key, int version) =>
    syncRootKeyCheck(SecretKey(key), userId: _user, keyVersion: version);

final class _Cut implements Exception {
  const _Cut();
}

void main() {
  late VersionedRootServer server;

  SyncRootGate gate(VersionedKeyStore store) =>
      SyncRootGate(server: server, store: store);

  /// A device that holds the first root, confirmed by the server.
  Future<VersionedKeyStore> holderOfFirst() async {
    final store = VersionedKeyStore()
      ..keys[1] = _bytes(1)
      ..marker = 1
      ..confirmed[1] = await _check(_bytes(1), 1);
    return store;
  }

  setUp(() async {
    server = VersionedRootServer()
      ..claims[1] = await _check(_bytes(1), 1)
      ..verifiers[1] = await syncRootNextVerifier(
        SecretKey(_bytes(1)),
        userId: _user,
        keyVersion: 1,
      );
  });

  test('a new root: the next version, proven by the root before it, active '
      'in one step; the old key stays for the old records', () async {
    final store = await holderOfFirst();
    final root = await gate(store).newRoot(_user);
    expect(root.version, 2);
    final key = await root.key.extractBytes();
    expect(sameBytes(key, _bytes(1)), isFalse);
    expect(server.claims[2], await _check(key, 2));
    expect(server.endedOthers, 1, reason: 'the other sign-ins end with it');
    expect(
      server.verifiers[2],
      await syncRootNextVerifier(root.key, userId: _user, keyVersion: 2),
      reason: 'the root after it can be proven too',
    );
    expect(store.marker, 2);
    expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
    expect(sameBytes(store.keys[2]!, key), isTrue);
    expect(store.pendings, isEmpty);
    expect(store.confirmed[2], server.claims[2]);
    // Later starts use the new root, and the one after it follows the chain.
    expect((await gate(store).root(_user)).version, 2);
    expect((await gate(store).newRoot(_user)).version, 3);
    expect(store.keys.keys, [1, 2, 3]);
  });

  test('a device without the root before cannot prove it: refused, nothing '
      'changes', () async {
    // A device whose key is not the account's root never gets this far (its
    // gate stops at the conflict); a server that lets it is refused by the
    // proof.
    server.verifiers[1] = await syncRootNextVerifier(
      SecretKey(_bytes(9)),
      userId: _user,
      keyVersion: 1,
    );
    final store = await holderOfFirst();
    await expectLater(
      gate(store).newRoot(_user),
      throwsA(isA<SyncServerRefused>().having((e) => e.code, 'code', '28000')),
    );
    expect(server.claims.keys, [1]);
    expect(store.marker, 1);
    expect(store.keys.keys, [1]);
  });

  test('two devices at the same moment: one new root, the other pairs and '
      'keeps its old key', () async {
    final first = await holderOfFirst();
    final second = await holderOfFirst();
    // Both look at the server before either sends its claim.
    final looked = Completer<void>();
    var waiting = 0;
    server.before = (step) async {
      if (step != 'insertClaim') return;
      if (++waiting == 2) looked.complete();
      await looked.future;
    };
    final results = await Future.wait<Object>([
      for (final store in [first, second])
        gate(store).newRoot(_user).then<Object>((r) => r, onError: (e) => e),
    ]);
    expect(results.whereType<SyncRoot>(), hasLength(1));
    expect(results.whereType<SyncRootNeedsPairing>(), hasLength(1));
    expect(server.claims.keys, [1, 2]);
    final loser = results.first is SyncRoot ? second : first;
    final winner = results.first is SyncRoot ? first : second;
    expect(loser.marker, 1);
    expect(loser.keys.keys, [1]);
    expect(loser.pendings, isEmpty, reason: 'its key never comes back');
    expect(winner.marker, 2);
    expect(server.claims[2], await _check(winner.keys[2]!, 2));
  });

  group('a cut at every step leaves the old root or the new one', () {
    // Each step of a new root, as the device or the server meets it.
    const steps = [
      'pending',
      'server:insertClaim',
      'answer:insertClaim',
      'promote.key',
      'promote.marker',
      'writeConfirmed',
      'deletePending',
    ];
    for (final step in steps) {
      test(step, () async {
        final store = await holderOfFirst();
        var cut = true;
        Future<void> cutAt(String name) async {
          if (cut && name == step) throw const _Cut();
        }

        store.before = cutAt;
        server.before = (name) => cutAt('server:$name');
        server.after = (name) => cutAt('answer:$name');
        await expectLater(gate(store).newRoot(_user), throwsA(isA<_Cut>()));
        cut = false;

        // Old or new, never a mixture: the active key is the claim of its
        // version, and the newest claim is held by this device or by nobody
        // else (no other key could have written under it).
        final active = store.marker!;
        expect(
          await _check(store.keys[active]!, active),
          server.claims[active],
        );
        expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
        if (server.claims.containsKey(2)) {
          final own = store.keys[2] ?? store.pendings[2];
          expect(own, isNotNull, reason: 'the new root is kept on the device');
          expect(await _check(own!, 2), server.claims[2]);
        }

        // The next start goes on: the new root when it was claimed (with the
        // key kept on the device), the old one otherwise.
        final claimed = server.claims.containsKey(2);
        final kept = store.keys[2] ?? store.pendings[2];
        final after = await gate(store).root(_user);
        expect(after.version, claimed ? 2 : 1);
        expect(store.marker, after.version);
        expect(store.confirmed[after.version], server.claims[after.version]);
        if (claimed) {
          expect(sameBytes(await after.key.extractBytes(), kept!), isTrue);
          expect(store.pendings, isEmpty);
        }
        // A new root asked for afterwards is the next one; a pending key that
        // never was claimed is the one it uses.
        final again = await gate(store).newRoot(_user);
        expect(again.version, after.version + 1);
        if (!claimed && kept != null) {
          expect(sameBytes(await again.key.extractBytes(), kept), isTrue);
        }
        expect(store.pendings, isEmpty);
        expect(store.marker, again.version);
        expect(sameBytes(store.keys[1]!, _bytes(1)), isTrue);
      });
    }

    test('the answer of the claim was lost: asking again gives that root, '
        'not one more', () async {
      final store = await holderOfFirst();
      server.after = (name) async {
        if (name == 'insertClaim') throw const _Cut();
      };
      await expectLater(gate(store).newRoot(_user), throwsA(isA<_Cut>()));
      server.after = null;
      final root = await gate(store).newRoot(_user);
      expect(root.version, 2);
      expect(server.claims.keys, [1, 2]);
      expect(server.inserts, 1);
    });

    test(
      'the claim never went out: it goes out later with the same key',
      () async {
        final store = await holderOfFirst();
        server.before = (name) async {
          if (name == 'insertClaim') throw const _Cut();
        };
        await expectLater(gate(store).newRoot(_user), throwsA(isA<_Cut>()));
        final kept = List.of(store.pendings[2]!);
        server.before = null;
        final root = await gate(store).newRoot(_user);
        expect(sameBytes(await root.key.extractBytes(), kept), isTrue);
      },
    );
  });

  group('another device made the new root', () {
    test('a device of the old root writes nothing under it and needs '
        'pairing; its old key stays', () async {
      final other = await holderOfFirst();
      final stale = await holderOfFirst();
      await gate(other).newRoot(_user);
      final before = stale.snapshot();
      await expectLater(
        gate(stale).root(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
      expect(stale.snapshot(), before);
    });

    test('a stale device gets the new root by pairing and keeps the old '
        'key', () async {
      final now = DateTime.utc(2026, 12, 24, 12);
      final pairingServer = FakePairingServer(() => now, caller: _user);
      final other = await holderOfFirst();
      final stale = await holderOfFirst();
      final root = await gate(other).newRoot(_user);
      SyncPairing pairing(VersionedKeyStore store) => SyncPairing(
        server: pairingServer,
        rootServer: server,
        store: store,
        clock: () => now,
        checkCurrent: () {},
      );
      final request = await pairing(
        stale,
      ).request(userId: _user, deviceId: 'stale-phone');
      final offer = await pairing(other).answer(
        userId: _user,
        sessionId: request.sessionId,
        ownDeviceId: 'other-phone',
      );
      expect(await pairing(stale).complete(request), PairingProgress.compare);
      expect(await pairing(other).look(offer, userId: _user), isTrue);
      await pairing(
        other,
      ).approve(offer, userId: _user, confirmedCode: offer.comparisonCode!);
      expect(await pairing(stale).complete(request), PairingProgress.paired);
      expect(stale.marker, 2);
      expect(sameBytes(stale.keys[2]!, await root.key.extractBytes()), isTrue);
      expect(sameBytes(stale.keys[1]!, _bytes(1)), isTrue);
      expect(stale.confirmed[2], server.claims[2]);
      expect((await gate(stale).root(_user)).version, 2);
    });

    test('a key under the new version that is not its claim: conflict, never '
        'overwritten', () async {
      await gate(await holderOfFirst()).newRoot(_user);
      final store = await holderOfFirst()
        ..keys[2] = _bytes(5);
      await expectLater(
        gate(store).root(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(sameBytes(store.keys[2]!, _bytes(5)), isTrue);
      expect(store.marker, 1);
    });

    test('a server that knows a lower root than this device: conflict, '
        'nothing written', () async {
      final store = await holderOfFirst();
      await gate(store).newRoot(_user);
      server.claims.remove(2);
      final before = store.snapshot();
      await expectLater(
        gate(store).root(_user),
        throwsA(isA<SyncRootConflict>()),
      );
      expect(store.snapshot(), before);
    });

    test('a marker whose key is gone is never healed by another key', () async {
      final store = await holderOfFirst();
      await gate(store).newRoot(_user);
      store.keys.remove(2);
      await expectLater(gate(store).root(_user), throwsA(anything));
      expect(store.keys.containsKey(2), isFalse);
      expect(store.marker, 2);
    });
  });

  test('proof and verifier: the values the server checks (same vector as '
      'tool/tests/test_sync_root_next.py computes)', () async {
    final key = SecretKey(List<int>.generate(32, (i) => i));
    const user = 'a1230000-0000-4000-8000-0000000000a1';
    expect(
      await syncRootNextProof(key, userId: user, keyVersion: 1),
      'nNpG-6TiN7qtzAwu1hebd8zI86zpFLN4EXktx-ymyi4',
    );
    expect(
      await syncRootNextVerifier(key, userId: user, keyVersion: 1),
      't8-y5bQQrF6nMS4fKi7F_BVTiSxg1PUBgga2MLNJFtw',
    );
    expect(
      await syncRootNextVerifier(key, userId: user, keyVersion: 2),
      'tnoUYV2F299k8k0S7oT2cGOnBDHRUzw4PApkrCforKk',
    );
    // The proof is not the check value of the key, nor the verifier.
    expect(
      await syncRootNextProof(key, userId: user, keyVersion: 1),
      isNot(await syncRootKeyCheck(key, userId: user, keyVersion: 1)),
    );
  });
}
