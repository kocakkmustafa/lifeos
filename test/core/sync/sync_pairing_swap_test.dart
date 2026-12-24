// L2-124: a server that sits between the two phones and swaps the keys
// (docs/crypto/pairing-v2.md, section 3). It shows each phone its own row and
// its own keys and searches for a key that makes the codes equal, the attack
// that version 1 allowed. With version 2 it gets one try per request: it has
// to answer before the new phone's key is open, and the key it opens to the
// old phone must fit the commitment it wrote before the old phone answered.
//
// A search for all eight digits is out of reach in a test, so the attacker
// here searches for the first two digits only, with up to 3000 keys (it finds
// such a key in about 100). Every protection of version 2 that is taken out
// lets it reach that, so the test turns red; with all of them in place it
// cannot, and the phones' keys are fixed so the outcome does not depend on
// chance.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_pairing_fakes.dart';
import '../../support/sync_root_fakes.dart';

const _user = 'user-a';
const _budget = 3000;

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

Future<SimpleKeyPair> _seeded(int seed) => X25519().newKeyPairFromSeed(
  List<int>.generate(32, (i) => (seed >> (8 * (i % 4))) & 0xff ^ i),
);

Future<String> _publicOf(SimpleKeyPair pair) async =>
    _b64((await pair.extractPublicKey()).bytes);

String _prefix(String code) => code.substring(0, 2);

/// The attacker: it writes into the two rows the phones read, in any order it
/// likes, and keeps the private halves of its own keys.
final class _Attacker {
  _Attacker(this.toNew, this.toOld);

  final FakePairingServer toNew;
  final FakePairingServer toOld;

  /// A key whose code against [other] starts like [target], or null.
  Future<String?> search(
    String Function(String key) codeWith,
    String target,
  ) async {
    for (var seed = 100000; seed < 100000 + _budget; seed++) {
      final key = await _publicOf(await _seeded(seed));
      if (_prefix(codeWith(key)) == target) return key;
    }
    return null;
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 23, 12);
  late FakeRootServer rootServer;
  late MemoryKeyStore oldPhone;
  late MemoryKeyStore newPhone;
  late _Attacker attacker;

  SyncPairing phone(MemoryKeyStore store, FakePairingServer server, int seed) =>
      SyncPairing(
        server: server,
        rootServer: rootServer,
        store: store,
        clock: () => now,
        newKeyPair: () => _seeded(seed),
        checkCurrent: () {},
      );

  setUp(() async {
    rootServer = FakeRootServer();
    oldPhone = MemoryKeyStore()
      ..held = List<int>.generate(32, (i) => i)
      ..marker = true;
    rootServer.claim = await syncRootKeyCheck(
      SecretKey(oldPhone.held!),
      userId: _user,
      keyVersion: 1,
    );
    newPhone = MemoryKeyStore();
    attacker = _Attacker(
      FakePairingServer(() => now),
      FakePairingServer(() => now),
    );
  });

  String code(String id, String requester, String approver) =>
      pairingComparisonCode(
        userId: _user,
        sessionId: id,
        requesterPublicKeyB64: requester,
        approverPublicKeyB64: approver,
      );

  test('the search works when the attacker may choose after it saw both '
      'keys: the test can see the attack', () async {
    final a = await _publicOf(await _seeded(1));
    final b = await _publicOf(await _seeded(2));
    final target = _prefix(code('session-1', a, b));
    final found = await attacker.search((k) => code('session-1', k, b), target);
    expect(found, isNotNull);
  });

  test('a swapping server that answers first and searches for the key it '
      'opens to the old phone: the old phone refuses it', () async {
    // The new phone asks the attacker's row; the attacker writes its own
    // commitment into the old phone's row.
    final newSide = phone(newPhone, attacker.toNew, 1);
    final oldSide = phone(oldPhone, attacker.toOld, 2);
    final request = await newSide.request(userId: _user, deviceId: 'new-phone');
    final fake = await _publicOf(await _seeded(3));
    attacker.toOld.put({
      'id': request.sessionId,
      'requester_commitment_b64': pairingCommitment(
        userId: _user,
        requesterPublicKeyB64: fake,
      ),
    });
    final offer = await oldSide.answer(
      userId: _user,
      sessionId: request.sessionId,
      ownDeviceId: 'old-phone',
    );
    final oldKey =
        attacker.toOld.rows[request.sessionId]!['approver_public_key_b64']!
            as String;
    // The attacker answers the new phone with a key of its own.
    final ownAnswer = await _publicOf(await _seeded(4));
    await attacker.toNew.answer(
      id: request.sessionId,
      approverDeviceId: 'old-phone',
      approverPublicKeyB64: ownAnswer,
    );
    expect(await newSide.complete(request), PairingProgress.compare);
    final newCode = request.comparisonCode!;
    // Now it knows the code of the new phone and searches a key that gives
    // the old phone a code that starts the same.
    final found = await attacker.search(
      (k) => code(request.sessionId, k, oldKey),
      _prefix(newCode),
    );
    expect(found, isNotNull, reason: 'the search itself works');
    final bytes = base64Url.decode(base64Url.normalize(found!));
    attacker.toOld.rows[request.sessionId]!
      ..['requester_public_key_b64'] = found
      ..['requester_key_digest_b64'] = pairingKeyDigest(bytes);
    Object? refusal;
    try {
      await oldSide.look(offer, userId: _user);
    } on PairingRefused catch (e) {
      refusal = e.reason;
    }
    expect(refusal, PairingRefusal.changed);
    expect(offer.comparisonCode, isNull, reason: 'no code to compare');

    // Opening the key it committed to gives a code that differs.
    attacker.toOld.rows[request.sessionId]!
      ..['requester_public_key_b64'] = fake
      ..['requester_key_digest_b64'] = pairingKeyDigest(
        base64Url.decode(base64Url.normalize(fake)),
      );
    expect(await oldSide.look(offer, userId: _user), isTrue);
    expect(_prefix(offer.comparisonCode!), isNot(_prefix(newCode)));
    expect(offer.comparisonCode, isNot(newCode));
  });

  test('a swapping server that waits for the new phone\'s key before it '
      'answers: the new phone does not open its key first', () async {
    final newSide = phone(newPhone, attacker.toNew, 1);
    final oldSide = phone(oldPhone, attacker.toOld, 2);
    // The old phone's side is played to the end first: its code is fixed.
    final fake = await _publicOf(await _seeded(3));
    final request = await newSide.request(userId: _user, deviceId: 'new-phone');
    attacker.toOld.put({
      'id': request.sessionId,
      'requester_commitment_b64': pairingCommitment(
        userId: _user,
        requesterPublicKeyB64: fake,
      ),
    });
    final offer = await oldSide.answer(
      userId: _user,
      sessionId: request.sessionId,
      ownDeviceId: 'old-phone',
    );
    attacker.toOld.rows[request.sessionId]!
      ..['requester_public_key_b64'] = fake
      ..['requester_key_digest_b64'] = pairingKeyDigest(
        base64Url.decode(base64Url.normalize(fake)),
      );
    expect(await oldSide.look(offer, userId: _user), isTrue);
    final oldCode = offer.comparisonCode!;
    // The attacker waits for the new phone to open its key.
    expect(await newSide.complete(request), PairingProgress.waiting);
    final opened =
        attacker.toNew.rows[request.sessionId]!['requester_public_key_b64'];
    String? answer;
    if (opened is String) {
      // Only possible if the new phone opened its key too early.
      answer = await attacker.search(
        (k) => code(request.sessionId, opened, k),
        _prefix(oldCode),
      );
    }
    answer ??= await _publicOf(await _seeded(4));
    await attacker.toNew.answer(
      id: request.sessionId,
      approverDeviceId: 'old-phone',
      approverPublicKeyB64: answer,
    );
    expect(await newSide.complete(request), PairingProgress.compare);
    expect(_prefix(request.comparisonCode!), isNot(_prefix(oldCode)));
    expect(request.comparisonCode, isNot(oldCode));
  });

  test('the same keys through an honest server give equal codes', () async {
    final server = FakePairingServer(() => now);
    final newSide = phone(newPhone, server, 1);
    final oldSide = phone(oldPhone, server, 2);
    final request = await newSide.request(userId: _user, deviceId: 'new-phone');
    final offer = await oldSide.answer(
      userId: _user,
      sessionId: request.sessionId,
      ownDeviceId: 'old-phone',
    );
    await newSide.complete(request);
    await oldSide.look(offer, userId: _user);
    expect(offer.comparisonCode, request.comparisonCode);
  });
}
