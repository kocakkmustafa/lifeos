// L2-124: a recovery code is made here, shown once, and written to the server
// only as its wrapper, and only after the person confirmed it was seen. A code
// somebody else saw gets a new root first. Older wrappers go only when the
// server allows it. The server is an in-memory fake with the rules of the
// wrapper table (next generation, unique locator, root of the claim).
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/crypto/sync_recovery_kit.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import '../../support/sync_root_fakes.dart' show sameBytes;
import '../../support/sync_root_versions_fakes.dart';

const _user = 'a1240000-0000-4000-8000-0000000000c2';
const _device = 'device-of-c2';

List<int> _bytes(int n) => List<int>.generate(32, (i) => (i * 13 + n) % 256);

/// The wrapper rows of one account, with the rules of the table.
class _WrapperServer implements SyncRecoveryWrapperServer {
  _WrapperServer(this.roots);

  final VersionedRootServer roots;
  final List<SyncRecoveryWrapperRow> rows = [];
  final List<String> steps = [];

  /// The generations below which a delete was asked for.
  final List<int> deletes = [];

  /// Generations the server lets go (the seven days have passed).
  Set<int> agedOut = {};

  /// Thrown by the next insert instead of storing (a refusal of the server).
  Object? refuseNext;

  /// The next insert is stored but its answer is lost.
  bool loseNextAnswer = false;

  @override
  Future<SyncRecoveryWrapperHead?> readNewest(String userId) async {
    if (rows.isEmpty) return null;
    final newest = rows.reduce((a, b) => a.generation > b.generation ? a : b);
    return SyncRecoveryWrapperHead(
      newest.generation,
      newest.locator,
      newest.keyVersion,
    );
  }

  @override
  Future<List<SyncRecoveryWrapperRow>> readAll(String userId) async =>
      [...rows]..sort((a, b) => b.generation - a.generation);

  @override
  Future<void> insert(SyncRecoveryWrapperRow row) async {
    steps.add('wrapper ${row.generation} of root ${row.keyVersion}');
    final refusal = refuseNext;
    if (refusal != null) {
      refuseNext = null;
      throw refusal;
    }
    final newest = rows.isEmpty
        ? 0
        : rows.map((r) => r.generation).reduce((a, b) => a > b ? a : b);
    if (row.generation != newest + 1) throw const SyncRecoveryCodeRaced();
    if (rows.any((r) => r.locator == row.locator)) {
      throw const SyncRecoveryCodeRaced();
    }
    final current = roots.claims.keys.reduce((a, b) => a > b ? a : b);
    if (row.keyVersion != current) throw const SyncRecoveryCodeRaced();
    rows.add(row);
    if (loseNextAnswer) {
      loseNextAnswer = false;
      throw SyncServerRefused('timeout');
    }
  }

  @override
  Future<void> deleteBelow(String userId, int generation) async {
    deletes.add(generation);
    rows.removeWhere(
      (r) => r.generation < generation && agedOut.contains(r.generation),
    );
  }
}

/// The marks of one device, in memory.
class _Marks implements SyncRecoveryCodeMarks {
  SyncRecoveryWrapperHead? written;
  int? owed;

  @override
  Future<SyncRecoveryWrapperHead?> readWritten(String userId) async => written;

  @override
  Future<void> writeWritten(
    String userId,
    SyncRecoveryWrapperHead head,
  ) async => written = head;

  @override
  Future<int?> readOwed(String userId) async => owed;

  @override
  Future<void> writeOwed(String userId, int? version) async => owed = version;
}

/// A new phone that has only the code: it opens the root of [row].
Future<SecretKey> _openWithCode(String code, SyncRecoveryWrapperRow row) {
  final wrapper = SyncRecoveryWrapperBlob.decode(
    row.wrapper,
    userId: _user,
    generation: row.generation,
    keyVersion: row.keyVersion,
  );
  return SyncRecoveryProtocol().unwrapRootKey(
    wrapper: wrapper,
    proof: SyncRecoveryProof.offlineKit(SyncRecoveryKit.parseCode(code)),
    expectedContext: wrapper.context,
    now: DateTime.utc(2026, 12, 24),
  );
}

void main() {
  late VersionedRootServer roots;
  late VersionedKeyStore store;
  late _WrapperServer server;
  late SyncRecoveryCodes codes;
  late _Marks marks;

  setUp(() async {
    roots = VersionedRootServer()
      ..claims[1] = await syncRootKeyCheck(
        SecretKey(_bytes(1)),
        userId: _user,
        keyVersion: 1,
      )
      ..verifiers[1] = await syncRootNextVerifier(
        SecretKey(_bytes(1)),
        userId: _user,
        keyVersion: 1,
      );
    store = VersionedKeyStore()
      ..keys[1] = _bytes(1)
      ..marker = 1
      ..confirmed[1] = roots.claims[1]!;
    server = _WrapperServer(roots);
    marks = _Marks();
    codes = SyncRecoveryCodes(
      gate: SyncRootGate(server: roots, store: store),
      server: server,
      deviceId: _device,
      marks: marks,
      now: () => DateTime.utc(2026, 12, 24),
    );
  });

  test('nothing is written before the person confirmed the code', () async {
    final code = codes.make();
    await expectLater(
      codes.write(_user, code),
      throwsA(isA<SyncRecoveryCodeNotConfirmed>()),
    );
    await expectLater(
      codes.writeAfterSeen(_user, code),
      throwsA(isA<SyncRecoveryCodeNotConfirmed>()),
    );
    expect(server.rows, isEmpty);
    expect(roots.claims.keys, [1], reason: 'no new root either');
  });

  test('the wrapper closes the current root for a phone that has only the '
      'code, ends never by date, and holds no part of the code', () async {
    final code = codes.make()..confirmSeen();

    final generation = await codes.write(_user, code);

    expect(generation, 1);
    final row = server.rows.single;
    expect(row.keyVersion, 1);
    expect(row.locator, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    expect(row.rotationVerifier, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    expect(
      sameBytes(await (await _openWithCode(code.text, row)).extractBytes(), [
        ..._bytes(1),
      ]),
      isTrue,
    );
    final wrapper = SyncRecoveryWrapperBlob.decode(
      row.wrapper,
      userId: _user,
      generation: 1,
      keyVersion: 1,
    );
    expect(
      wrapper.context.expiresAt.toIso8601String(),
      '9999-12-31T23:59:59.000Z',
    );
    expect(wrapper.context.sourceDeviceId, _device);
    // Neither the code nor its bytes travel.
    final raw = utf8.decode(base64Url.decode(base64Url.normalize(row.wrapper)));
    final plain = code.text.replaceAll('-', '');
    for (final text in [row.wrapper, raw, row.locator, row.rotationVerifier]) {
      expect(text, isNot(contains(plain.substring(3, 19))));
    }
    expect(code.toString(), isNot(contains(code.text)));
    // Another code opens nothing.
    await expectLater(
      _openWithCode(codes.make().text, row),
      throwsA(isA<SyncRecoveryRejected>()),
    );
  });

  test('a new code is the next generation; the old one stays the way back '
      'until the server lets it go', () async {
    final first = codes.make()..confirmSeen();
    await codes.write(_user, first);
    final second = codes.make();

    // Shown, not confirmed: the first code still opens the root.
    await expectLater(
      codes.write(_user, second),
      throwsA(isA<SyncRecoveryCodeNotConfirmed>()),
    );
    await codes.retireSuperseded(_user);
    expect(server.rows.map((r) => r.generation), [1]);
    expect(server.deletes, isEmpty, reason: 'one wrapper: nothing to ask');

    second.confirmSeen();
    expect(await codes.write(_user, second), 2);
    await codes.retireSuperseded(_user);
    expect(server.deletes, [2]);
    expect(server.rows.map((r) => r.generation), [
      1,
      2,
    ], reason: 'the server keeps the first one for seven days');

    server.agedOut = {1};
    await codes.retireSuperseded(_user);
    expect(server.rows.map((r) => r.generation), [2]);
    expect(
      await (await _openWithCode(
        second.text,
        server.rows.single,
      )).extractBytes(),
      _bytes(1),
    );
  });

  test('a wrapper whose answer was lost is found, not written twice', () async {
    final code = codes.make()..confirmSeen();
    server.loseNextAnswer = true;
    await expectLater(
      codes.write(_user, code),
      throwsA(isA<SyncServerRefused>()),
    );
    expect(await codes.write(_user, code), 1);
    expect(server.rows, hasLength(1));
  });

  test('a code raced by another one is not lost: written again it becomes '
      'the next generation', () async {
    final code = codes.make()..confirmSeen();
    server.refuseNext = const SyncRecoveryCodeRaced();
    await expectLater(
      codes.write(_user, code),
      throwsA(isA<SyncRecoveryCodeRaced>()),
    );
    final other = codes.make()..confirmSeen();
    await codes.write(_user, other);

    expect(await codes.write(_user, code), 2);
    expect(
      await (await _openWithCode(code.text, server.rows.last)).extractBytes(),
      _bytes(1),
    );
  });

  test('a code somebody saw: the new root comes first, then the new code '
      'closes the new root', () async {
    final old = codes.make()..confirmSeen();
    await codes.write(_user, old);
    final fresh = codes.make()..confirmSeen();

    expect(await codes.writeAfterSeen(_user, fresh), 2);

    expect(roots.claims.keys, [1, 2]);
    final row = server.rows.last;
    expect(row.keyVersion, 2);
    final newRoot = await _openWithCode(fresh.text, row);
    expect(sameBytes(await newRoot.extractBytes(), store.keys[2]!), isTrue);
    // The code that was seen opens only the root before.
    final opened = await _openWithCode(old.text, server.rows.first);
    expect(sameBytes(await opened.extractBytes(), store.keys[2]!), isFalse);
    expect(server.steps, ['wrapper 1 of root 1', 'wrapper 2 of root 2']);
  });

  test('a new root that is refused writes no wrapper; the old way back stays '
      'and the same code can be written later', () async {
    final old = codes.make()..confirmSeen();
    await codes.write(_user, old);
    final fresh = codes.make()..confirmSeen();
    roots.before = (step) async {
      if (step == 'insertClaim') throw SyncServerRefused('LS401');
    };

    await expectLater(
      codes.writeAfterSeen(_user, fresh),
      throwsA(isA<SyncServerRefused>()),
    );
    expect(server.rows, hasLength(1));
    expect(roots.claims.keys, [1]);

    roots.before = null;
    expect(await codes.writeAfterSeen(_user, fresh), 2);
    expect(server.rows.last.keyVersion, 2);
  });

  test('a cut after the new root: the old wrapper stays, and write with the '
      'same code closes the new root', () async {
    final old = codes.make()..confirmSeen();
    await codes.write(_user, old);
    final fresh = codes.make()..confirmSeen();
    server.refuseNext = SyncServerRefused('timeout');

    await expectLater(
      codes.writeAfterSeen(_user, fresh),
      throwsA(isA<SyncServerRefused>()),
    );
    expect(roots.claims.keys, [1, 2]);
    expect(server.rows.single.keyVersion, 1, reason: 'the way back stays');

    expect(await codes.write(_user, fresh), 2);
    expect(server.rows.last.keyVersion, 2);
    expect(roots.claims.keys, [1, 2], reason: 'no third root');
  });

  test('a blob of another form is refused', () {
    for (final blob in ['', 'e30', base64Url.encode(utf8.encode('{"v":2}'))]) {
      expect(
        () => SyncRecoveryWrapperBlob.decode(
          blob,
          userId: _user,
          generation: 1,
          keyVersion: 1,
        ),
        throwsA(isA<SyncRecoveryRejected>()),
      );
    }
  });

  test('a wrapper of unknown origin as the newest one: this device never '
      'asks to remove the way back the person holds', () async {
    final mine = codes.make()..confirmSeen();
    await codes.write(_user, mine);
    // Written by somebody else (another sign-in), not by this device.
    final foreign = await SyncRecoveryCodes(
      gate: SyncRootGate(server: roots, store: store),
      server: server,
      deviceId: 'elsewhere',
      marks: _Marks(),
    ).write(_user, codes.make()..confirmSeen());
    expect(foreign, 2);
    server.agedOut = {1};

    await codes.retireSuperseded(_user);

    expect(server.deletes, isEmpty);
    expect(server.rows.map((r) => r.generation), [1, 2]);
  });

  test('writeAfterSeen whose answer was lost: the retry makes no second new '
      'root and the code closes the newest root', () async {
    await codes.write(_user, codes.make()..confirmSeen());
    final fresh = codes.make()..confirmSeen();
    server.loseNextAnswer = true;
    await expectLater(
      codes.writeAfterSeen(_user, fresh),
      throwsA(isA<SyncServerRefused>()),
    );

    expect(await codes.writeAfterSeen(_user, fresh), 2);

    expect(roots.claims.keys, [1, 2], reason: 'no third root');
    final newest = server.rows.last;
    expect(newest.keyVersion, 2);
    expect(
      sameBytes(
        await (await _openWithCode(fresh.text, newest)).extractBytes(),
        store.keys[2]!,
      ),
      isTrue,
    );
    expect(await codes.owedRoot(_user), isNull);
  });

  test('a wrapper of this code under an older root is not taken for written: '
      'after a new root elsewhere the code closes the newest root', () async {
    final code = codes.make()..confirmSeen();
    server.loseNextAnswer = true;
    await expectLater(
      codes.write(_user, code),
      throwsA(isA<SyncServerRefused>()),
    );
    // Meanwhile a new root (this device's key store holds it too).
    await SyncRootGate(server: roots, store: store).newRoot(_user);

    expect(await codes.write(_user, code), 2);

    expect(server.rows.map((r) => r.keyVersion), [1, 2]);
    expect(
      sameBytes(
        await (await _openWithCode(code.text, server.rows.last)).extractBytes(),
        store.keys[2]!,
      ),
      isTrue,
    );
  });

  test('a cut between the new root and its code: the new root is marked as '
      'owed, across starts, until a code closes it', () async {
    final old = codes.make()..confirmSeen();
    await codes.write(_user, old);
    final fresh = codes.make()..confirmSeen();
    server.refuseNext = SyncServerRefused('timeout');
    await expectLater(
      codes.writeAfterSeen(_user, fresh),
      throwsA(isA<SyncServerRefused>()),
    );

    // The old code opens only the root before; the screen must ask for a code.
    final opened = await _openWithCode(old.text, server.rows.single);
    expect(sameBytes(await opened.extractBytes(), store.keys[1]!), isTrue);
    // A later start: a new service, the same marks.
    final later = SyncRecoveryCodes(
      gate: SyncRootGate(server: roots, store: store),
      server: server,
      deviceId: _device,
      marks: marks,
    );
    expect(await later.owedRoot(_user), 2);

    // The code of that cut is gone with the app; a new one is written.
    await later.write(_user, later.make()..confirmSeen());
    expect(await later.owedRoot(_user), isNull);
    expect(server.rows.last.keyVersion, 2);
  });

  test('a refused new root leaves nothing owed', () async {
    await codes.write(_user, codes.make()..confirmSeen());
    roots.before = (step) async {
      if (step == 'insertClaim') throw SyncServerRefused('LS401');
    };
    await expectLater(
      codes.writeAfterSeen(_user, codes.make()..confirmSeen()),
      throwsA(isA<SyncServerRefused>()),
    );
    roots.before = null;
    expect(marks.owed, isNull);
    expect(await codes.owedRoot(_user), isNull);
  });

  test('the marks kept beside the keys survive a start and refuse other '
      'forms', () async {
    FlutterSecureStorage.setMockInitialValues({});
    SyncKeyService.setStorage(const FlutterSecureStorage());
    const kept = SecureSyncRecoveryCodeMarks();
    expect(await kept.readWritten(_user), isNull);
    expect(await kept.readOwed(_user), isNull);

    await kept.writeWritten(_user, SyncRecoveryWrapperHead(3, 'l' * 43, 2));
    await kept.writeOwed(_user, 4);
    final written = await kept.readWritten(_user);
    expect(
      [written!.generation, written.locator, written.keyVersion],
      [3, 'l' * 43, 2],
    );
    expect(await kept.readOwed(_user), 4);
    await kept.writeOwed(_user, null);
    expect(await kept.readOwed(_user), isNull);

    for (final bad in ['', '3:x', 'a:x:2', '3:x:b']) {
      await SyncKeyService.writeRecoveryMark('written', _user, bad);
      expect(await kept.readWritten(_user), isNull, reason: bad);
    }
  });

  test('a new root whose answer was lost is this code\'s: the retry makes no '
      'second one, also from a new start', () async {
    await codes.write(_user, codes.make()..confirmSeen());
    final fresh = codes.make()..confirmSeen();
    roots.after = (step) async {
      if (step == 'insertClaim') {
        roots.after = null;
        throw SyncServerRefused('timeout');
      }
    };
    await expectLater(
      codes.writeAfterSeen(_user, fresh),
      throwsA(isA<SyncServerRefused>()),
    );
    expect(roots.claims.keys, [1, 2]);

    // The same code, retried.
    expect(await codes.writeAfterSeen(_user, fresh), 2);
    expect(roots.claims.keys, [1, 2], reason: 'no third root');
    expect(server.rows.last.keyVersion, 2);

    // A code made after a restart, before which the root was owed.
    marks.owed = 3;
    await SyncRootGate(server: roots, store: store).newRoot(_user);
    final again = codes.make()..confirmSeen();
    expect(await codes.writeAfterSeen(_user, again), 3);
    expect(roots.claims.keys, [1, 2, 3]);
    expect(server.rows.last.keyVersion, 3);
  });
  group('L2-124 step D', () {
    test('removing the other devices makes a new root, ends the other '
        'sign-ins and owes a code for it; the old code still opens the root '
        'before', () async {
      final old = codes.make()..confirmSeen();
      await codes.write(_user, old);

      final root = await codes.removeOtherDevices(_user);

      expect(root.version, 2);
      expect(roots.endedOthers, 1);
      expect(marks.owed, 2);
      expect(await codes.owedRoot(_user), 2);
      final opened = await _openWithCode(old.text, server.rows.single);
      expect(sameBytes(await opened.extractBytes(), _bytes(1)), isTrue);
      // A new code for the new root pays what is owed.
      await codes.write(_user, codes.make()..confirmSeen());
      expect(await codes.owedRoot(_user), isNull);
    });

    test('a refused removal leaves the old root and nothing owed', () async {
      roots.before = (step) async {
        if (step == 'insertClaim') {
          roots.before = null;
          throw SyncServerRefused('LS401');
        }
      };
      await expectLater(
        codes.removeOtherDevices(_user),
        throwsA(isA<SyncServerRefused>()),
      );
      expect(roots.claims.keys, [1]);
      expect(marks.owed, isNull);
    });

    test(
      'a removal whose answer was lost made the root: it stays owed',
      () async {
        roots.after = (step) async {
          if (step == 'insertClaim') {
            roots.after = null;
            throw SyncServerRefused('timeout');
          }
        };
        await expectLater(
          codes.removeOtherDevices(_user),
          throwsA(isA<SyncServerRefused>()),
        );
        expect(roots.claims.keys, [1, 2]);
        expect(await codes.owedRoot(_user), 2);
      },
    );

    test('a root that still owes its code keeps its mark through a refused '
        'or a cut removal', () async {
      await codes.removeOtherDevices(_user);
      expect(marks.owed, 2);
      roots.before = (step) async {
        if (step == 'insertClaim') {
          roots.before = null;
          throw SyncServerRefused('LS401');
        }
      };
      await expectLater(
        codes.removeOtherDevices(_user),
        throwsA(isA<SyncServerRefused>()),
      );
      expect(marks.owed, 2);
      expect(await codes.owedRoot(_user), 2);

      // A successful one: a code for the newest root pays both.
      await codes.removeOtherDevices(_user);
      expect(roots.claims.keys, [1, 2, 3]);
      expect(marks.owed, 2);
      await codes.write(_user, codes.make()..confirmSeen());
      expect(await codes.owedRoot(_user), isNull);
    });

    group('take-back after a start over elsewhere', () {
      setUp(() async {
        final elsewhere = SyncRootGate(
          server: roots,
          store: VersionedKeyStore(),
        );
        await elsewhere.startOver(_user);
        await elsewhere.newRoot(_user);
        expect(roots.claims.keys, [1, 2, 3]);
      });

      test('the new root owes a code; a code for it pays', () async {
        final root = await codes.takeBack(_user);

        expect(root.version, 4);
        expect(roots.takeBacks, 1);
        expect(marks.owed, 4);
        expect(await codes.owedRoot(_user), 4);
        await codes.write(_user, codes.make()..confirmSeen());
        expect(server.rows.last.keyVersion, 4);
        expect(await codes.owedRoot(_user), isNull);
      });

      test('a root that is not the newest before the start over: pairing, '
          'nothing owed', () async {
        store
          ..keys.clear()
          ..confirmed.clear()
          ..marker = null;
        await expectLater(
          codes.takeBack(_user),
          throwsA(isA<SyncRootNeedsPairing>()),
        );
        expect(roots.claims.keys, [1, 2, 3]);
        expect(roots.takeBacks, 0);
        expect(marks.owed, isNull);
      });

      test('a refused take-back leaves nothing owed', () async {
        roots.before = (step) async {
          if (step == 'insertClaim') {
            roots.before = null;
            throw SyncServerRefused('LS401');
          }
        };
        await expectLater(
          codes.takeBack(_user),
          throwsA(isA<SyncServerRefused>()),
        );
        expect(roots.claims.keys, [1, 2, 3]);
        expect(marks.owed, isNull);
        expect(store.marker, 1);
      });

      test('a take-back whose answer was lost made the root: it stays owed, '
          'and the retry makes no second one', () async {
        roots.after = (step) async {
          if (step == 'insertClaim') {
            roots.after = null;
            throw SyncServerRefused('timeout');
          }
        };
        await expectLater(
          codes.takeBack(_user),
          throwsA(isA<SyncServerRefused>()),
        );
        expect(roots.claims.keys, [1, 2, 3, 4]);
        expect(await codes.owedRoot(_user), 4);
        expect((await codes.takeBack(_user)).version, 4);
        expect(roots.takeBacks, 1);
        expect(roots.claims.keys, [1, 2, 3, 4]);
        expect(marks.owed, 4);
      });
    });

    test('a code that names a wrapper that does not open is refused, '
        'nothing kept', () async {
      final code = codes.make()..confirmSeen();
      await codes.write(_user, code);
      final row = server.rows.single;
      server.rows[0] = SyncRecoveryWrapperRow(
        userId: row.userId,
        generation: row.generation,
        keyVersion: row.keyVersion,
        locator: row.locator,
        wrapper: 'broken',
        rotationVerifier: row.rotationVerifier,
      );
      final phone = VersionedKeyStore();
      await expectLater(
        SyncRecoveryCodes(
          gate: SyncRootGate(server: roots, store: phone),
          server: server,
          deviceId: 'new-phone',
          marks: _Marks(),
        ).open(_user, code.text),
        throwsA(isA<SyncRecoveryRejected>()),
      );
      expect(phone.pendings, isEmpty);
    });

    test('a start over owes a code for its root', () async {
      store
        ..keys.clear()
        ..confirmed.clear()
        ..marker = null;

      final root = await codes.startOver(_user);

      expect(root.version, 2);
      expect(roots.startOvers, 1);
      expect(marks.owed, 2);
      expect(await codes.owedRoot(_user), 2);
    });

    test('a refused start over owes nothing', () async {
      store
        ..keys.clear()
        ..confirmed.clear()
        ..marker = null;
      roots.before = (step) async {
        if (step == 'insertClaim') {
          roots.before = null;
          throw SyncServerRefused('LS401');
        }
      };
      await expectLater(
        codes.startOver(_user),
        throwsA(isA<SyncServerRefused>()),
      );
      expect(marks.owed, isNull);
    });

    test('a new phone with only the code opens the root; a wrong code, or '
        'a code of another account, opens nothing and keeps nothing', () async {
      final code = codes.make()..confirmSeen();
      await codes.write(_user, code);
      final phone = VersionedKeyStore();
      final opener = SyncRecoveryCodes(
        gate: SyncRootGate(server: roots, store: phone),
        server: server,
        deviceId: 'new-phone',
        marks: _Marks(),
        now: () => DateTime.utc(2026, 12, 24),
      );

      for (final wrong in [codes.make().text, 'not a code', '']) {
        await expectLater(
          opener.open(_user, wrong),
          throwsA(
            isA<SyncRecoveryRejected>().having(
              (e) => e.toString().contains(code.text),
              'names the code',
              isFalse,
            ),
          ),
        );
      }
      await expectLater(
        opener.open('a1240000-0000-4000-8000-0000000000ff', code.text),
        throwsA(isA<SyncRecoveryRejected>()),
      );
      expect(phone.snapshot()['keys'], isEmpty);
      expect(phone.pendings, isEmpty);

      expect(await opener.open(_user, code.text), 1);

      final root = await SyncRootGate(server: roots, store: phone).root(_user);
      expect(sameBytes(await root.key.extractBytes(), _bytes(1)), isTrue);
      expect(roots.claims.keys, [1], reason: 'no claim was sent');
    });

    test('an older code that still has its wrapper opens its root; a root '
        'made after it still needs pairing or a start over', () async {
      final old = codes.make()..confirmSeen();
      await codes.write(_user, old);
      await codes.writeAfterSeen(_user, codes.make()..confirmSeen());
      expect(roots.claims.keys, [1, 2]);
      final phone = VersionedKeyStore();
      final opener = SyncRecoveryCodes(
        gate: SyncRootGate(server: roots, store: phone),
        server: server,
        deviceId: 'new-phone',
        marks: _Marks(),
        now: () => DateTime.utc(2026, 12, 24),
      );

      expect(await opener.open(_user, old.text), 1);

      expect(sameBytes(phone.keys[1]!, _bytes(1)), isTrue);
      await expectLater(
        SyncRootGate(server: roots, store: phone).root(_user),
        throwsA(isA<SyncRootNeedsPairing>()),
      );
    });

    test('a wrapper whose root the claim does not name is refused', () async {
      final code = codes.make()..confirmSeen();
      await codes.write(_user, code);
      roots.claims[1] = 'c' * 43;
      final phone = VersionedKeyStore();
      final opener = SyncRecoveryCodes(
        gate: SyncRootGate(server: roots, store: phone),
        server: server,
        deviceId: 'new-phone',
        marks: _Marks(),
      );
      await expectLater(
        opener.open(_user, code.text),
        throwsA(isA<SyncRecoveryRejected>()),
      );
      expect(phone.snapshot()['keys'], isEmpty);
      expect(phone.pendings, isEmpty);
    });

    test('the erase of the keys of an account takes the marks of the code '
        'and the keys set aside with them', () async {
      FlutterSecureStorage.setMockInitialValues({});
      SyncKeyService.setStorage(const FlutterSecureStorage());
      const kept = SecureSyncRecoveryCodeMarks();
      await kept.writeWritten(_user, SyncRecoveryWrapperHead(3, 'l' * 43, 2));
      await kept.writeOwed(_user, 4);
      await SyncKeyService.activate(_user, 1, SecretKey(_bytes(5)));
      await SyncKeyService.setAsideKey(_user, 1);
      expect(await SyncKeyService.readAsideKey(_user, 1), isNotNull);

      await SyncKeyService.deleteAllKeys(_user);

      expect(await kept.readWritten(_user), isNull);
      expect(await kept.readOwed(_user), isNull);
      expect(await SyncKeyService.readAsideKey(_user, 1), isNull);
    });
  });
}
