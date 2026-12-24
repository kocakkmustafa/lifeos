import 'dart:io';

import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';

// Same Fake+noSuchMethod interception pattern as
// test/core/database/encryption_test.dart's FakeSecureStorage — kept local
// (not shared) so each key-manager's tests stay independent of the other's
// test fixture evolving.
class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> data = {};

  /// Items whose read fails (a lost keystore key on Android).
  final Set<String> unreadable = {};

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #read &&
        unreadable.contains(invocation.namedArguments[#key])) {
      return Future<String?>.error(StateError('unreadable item'));
    }
    if (invocation.memberName == #read) {
      return Future.value(data[invocation.namedArguments[#key]]);
    }
    if (invocation.memberName == #write) {
      final value = invocation.namedArguments[#value];
      if (value == null) {
        data.remove(invocation.namedArguments[#key]);
      } else {
        data[invocation.namedArguments[#key] as String] = value as String;
      }
      return Future.value();
    }
    if (invocation.memberName == #delete) {
      data.remove(invocation.namedArguments[#key]);
      return Future.value();
    }
    if (invocation.memberName == #readAll) {
      return Future.value(Map<String, String>.from(data));
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  late FakeSecureStorage storage;

  setUp(() {
    storage = FakeSecureStorage();
    SyncKeyService.setStorage(storage);
  });

  group('SyncKeyService.getOrCreateActiveKey', () {
    test('generates and persists a key on first use', () async {
      expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);
      final key = await SyncKeyService.getOrCreateActiveKey('user-1');
      final bytes = await key.extractBytes();
      expect(bytes, hasLength(32)); // 256-bit
      expect(await SyncKeyService.hasActiveKey('user-1'), isTrue);
    });

    test(
      'is idempotent — repeated calls return the same key, not a new one',
      () async {
        final first = await SyncKeyService.getOrCreateActiveKey('user-1');
        final second = await SyncKeyService.getOrCreateActiveKey('user-1');
        expect(await first.extractBytes(), equals(await second.extractBytes()));
      },
    );

    test('different users get different, independent keys', () async {
      final a = await SyncKeyService.getOrCreateActiveKey('user-a');
      final b = await SyncKeyService.getOrCreateActiveKey('user-b');
      expect(await a.extractBytes(), isNot(equals(await b.extractBytes())));
    });

    test(
      'a corrupt active-version marker throws instead of silently recovering',
      () async {
        storage.data['lifeos_sync_key_active_version_user-1'] = 'not-a-number';
        expect(
          () => SyncKeyService.getOrCreateActiveKey('user-1'),
          throwsA(
            isA<SyncKeyUnavailableException>().having(
              (error) => error.toString(),
              'redacted diagnostic',
              allOf(isNot(contains('user-1')), isNot(contains('not-a-number'))),
            ),
          ),
        );
      },
    );

    test(
      'REGRESSION (DEFTER L-104 class): an active marker whose key row is '
      'missing throws — it must NOT silently mint and store a replacement '
      'key, which would orphan data already encrypted under the lost one',
      () async {
        // Simulates the exact failure mode that hit the sibling
        // EncryptionKeyManager: the "which version is active" marker survived
        // but the actual key material read came back null (partial keychain
        // failure, not "never created").
        storage.data['lifeos_sync_key_active_version_user-1'] = '1';
        expect(storage.data.containsKey('lifeos_sync_key_v1_user-1'), isFalse);

        expect(
          () => SyncKeyService.getOrCreateActiveKey('user-1'),
          throwsA(isA<SyncKeyUnavailableException>()),
        );
        // Crucially: no key was fabricated and written over the missing slot.
        expect(storage.data.containsKey('lifeos_sync_key_v1_user-1'), isFalse);
      },
    );
  });

  group('SyncKeyService.getOrCreateActiveKey(createIfAbsent: false)', () {
    test(
      'device restored from a backup (no marker, no key): throws and mints '
      'NOTHING — the recovery code / paired device path must run instead',
      () async {
        // "Device A" had a key. A ThisDeviceOnly Keychain item is wrapped with
        // the originating device's UID, so on "device B" it is unusable: B is
        // modelled as an empty secure storage.
        final deviceA = FakeSecureStorage();
        SyncKeyService.setStorage(deviceA);
        await SyncKeyService.getOrCreateActiveKey('user-1');
        expect(deviceA.data, isNotEmpty);

        final deviceB = FakeSecureStorage();
        SyncKeyService.setStorage(deviceB);
        await expectLater(
          () => SyncKeyService.getOrCreateActiveKey(
            'user-1',
            createIfAbsent: false,
          ),
          throwsA(isA<SyncKeyUnavailableException>()),
        );
        expect(deviceB.data, isEmpty, reason: 'no key, no marker written');
        expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);
      },
    );

    test(
      'the default still creates on first use (no remote state known)',
      () async {
        final key = await SyncKeyService.getOrCreateActiveKey('user-1');
        expect(await key.extractBytes(), hasLength(32));
        expect(await SyncKeyService.hasActiveKey('user-1'), isTrue);
      },
    );

    test('with an existing key it returns that same key', () async {
      final created = await SyncKeyService.getOrCreateActiveKey('user-1');
      final again = await SyncKeyService.getOrCreateActiveKey(
        'user-1',
        createIfAbsent: false,
      );
      expect(await again.extractBytes(), equals(await created.extractBytes()));
    });

    test(
      'a marker whose key is missing still throws and writes nothing',
      () async {
        storage.data['lifeos_sync_key_active_version_user-1'] = '1';
        final before = Map<String, String>.from(storage.data);
        await expectLater(
          () => SyncKeyService.getOrCreateActiveKey(
            'user-1',
            createIfAbsent: false,
          ),
          throwsA(isA<SyncKeyUnavailableException>()),
        );
        expect(storage.data, equals(before));
      },
    );

    test(
      'is scoped per user: another user having a key does not help',
      () async {
        await SyncKeyService.getOrCreateActiveKey('user-other');
        await expectLater(
          () => SyncKeyService.getOrCreateActiveKey(
            'user-1',
            createIfAbsent: false,
          ),
          throwsA(isA<SyncKeyUnavailableException>()),
        );
        expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);
      },
    );
  });

  group('SyncKeyService.getKeyForVersion', () {
    test('throws for a version that was never created', () async {
      expect(
        () => SyncKeyService.getKeyForVersion('user-1', 1),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
    });

    test('returns the same bytes getOrCreateActiveKey produced', () async {
      final created = await SyncKeyService.getOrCreateActiveKey('user-1');
      final fetched = await SyncKeyService.getKeyForVersion(
        'user-1',
        SyncKeyService.currentKeyVersion,
      );
      expect(
        await created.extractBytes(),
        equals(await fetched.extractBytes()),
      );
    });

    test(
      'throws on non-base64 stored key material instead of crashing',
      () async {
        storage.data['lifeos_sync_key_v1_user-1'] = 'not valid base64 !!!';
        expect(
          () => SyncKeyService.getKeyForVersion('user-1', 1),
          throwsA(
            isA<SyncKeyUnavailableException>().having(
              (error) => error.toString(),
              'redacted diagnostic',
              allOf(
                isNot(contains('user-1')),
                isNot(contains('not valid base64')),
              ),
            ),
          ),
        );
      },
    );
  });

  group('SyncKeyService.deleteAllKeys', () {
    test(
      'removes the active marker and key so a later call mints a new key',
      () async {
        final original = await SyncKeyService.getOrCreateActiveKey('user-1');
        await SyncKeyService.deleteAllKeys('user-1');
        expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);

        final replacement = await SyncKeyService.getOrCreateActiveKey('user-1');
        expect(
          await original.extractBytes(),
          isNot(equals(await replacement.extractBytes())),
        );
      },
    );

    test('does not touch other users\' keys', () async {
      final other = await SyncKeyService.getOrCreateActiveKey('user-other');
      await SyncKeyService.getOrCreateActiveKey('user-1');

      await SyncKeyService.deleteAllKeys('user-1');

      expect(await SyncKeyService.hasActiveKey('user-other'), isTrue);
      final stillThere = await SyncKeyService.getKeyForVersion('user-other', 1);
      expect(
        await stillThere.extractBytes(),
        equals(await other.extractBytes()),
      );
    });
  });

  group('L2-123 root key store', () {
    List<int> bytes(int seed) =>
        List<int>.generate(32, (i) => (i * 3 + seed) % 256);

    test('activate never overwrites another stored key', () async {
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      final before = Map.of(storage.data);
      await expectLater(
        SyncKeyService.activate('user-1', 1, SecretKey(bytes(2))),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      expect(storage.data, before);
    });

    test('activate gives a kept key its lost marker back', () async {
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      storage.data.remove('lifeos_sync_key_active_version_user-1');
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      expect(await SyncKeyService.hasActiveKey('user-1'), isTrue);
      final key = await SyncKeyService.getKeyForVersion('user-1', 1);
      expect(await key.extractBytes(), bytes(1));
    });

    test('a key without its marker is never replaced by a new one', () async {
      storage.data['lifeos_sync_key_v1_user-1'] = base64Encode(bytes(4));
      await expectLater(
        SyncKeyService.getOrCreateActiveKey('user-1'),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      expect(storage.data['lifeos_sync_key_v1_user-1'], base64Encode(bytes(4)));
      expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);
    });

    test('the pending key is made once and kept until it is removed', () async {
      final first = await SyncKeyService.pendingKey('user-1', 1);
      final again = await SyncKeyService.pendingKey('user-1', 1);
      expect(await again.extractBytes(), await first.extractBytes());
      expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);
      expect(await SyncKeyService.readHeldKey('user-1', 1), isNull);
      await SyncKeyService.deletePendingKey('user-1', 1);
      expect(await SyncKeyService.readPendingKey('user-1', 1), isNull);
    });

    test('removing all keys also removes items that cannot be read', () async {
      await SyncKeyService.pendingKey('user-1', 1);
      await SyncKeyService.writeConfirmedCheck('user-1', 1, 'check');
      storage.unreadable.addAll({
        'lifeos_sync_key_pending_v1_user-1',
        'lifeos_sync_key_confirmed_v1_user-1',
      });
      await SyncKeyService.deleteAllKeys('user-1');
      expect(storage.data, isEmpty);
    });

    test('removing all keys also removes pending and confirmed', () async {
      await SyncKeyService.pendingKey('user-1', 1);
      await SyncKeyService.writeConfirmedCheck('user-1', 1, 'check');
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(5)));
      await SyncKeyService.deleteAllKeys('user-1');
      expect(storage.data, isEmpty);
    });
  });

  group('L2-124 a new root', () {
    List<int> bytes(int n) => List<int>.filled(32, n);
    const active = 'lifeos_sync_key_active_version_user-1';

    test('an older key from the chain is stored below the active one only, '
        'never over another key, and the marker stays', () async {
      await SyncKeyService.activate('user-1', 3, SecretKey(bytes(3)));
      await SyncKeyService.keepOlderKey('user-1', 1, SecretKey(bytes(1)));
      expect(storage.data['lifeos_sync_key_v1_user-1'], base64Encode(bytes(1)));
      expect(storage.data[active], '3');
      // The same key again is no change; another one is refused.
      await SyncKeyService.keepOlderKey('user-1', 1, SecretKey(bytes(1)));
      await expectLater(
        SyncKeyService.keepOlderKey('user-1', 1, SecretKey(bytes(9))),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      expect(storage.data['lifeos_sync_key_v1_user-1'], base64Encode(bytes(1)));
      for (final version in [3, 4, 0]) {
        await expectLater(
          SyncKeyService.keepOlderKey('user-1', version, SecretKey(bytes(5))),
          throwsA(isA<SyncKeyUnavailableException>()),
          reason: 'v$version',
        );
      }
      expect(storage.data['lifeos_sync_key_v3_user-1'], base64Encode(bytes(3)));
      expect(storage.data.containsKey('lifeos_sync_key_v4_user-1'), isFalse);
      await expectLater(
        SyncKeyService.keepOlderKey('user-1', 2, SecretKey(List.filled(16, 2))),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      // Without an active key nothing is stored.
      await expectLater(
        SyncKeyService.keepOlderKey('user-2', 1, SecretKey(bytes(1))),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      expect(storage.data.containsKey('lifeos_sync_key_v1_user-2'), isFalse);
      // A key from the chain goes with all the others.
      await SyncKeyService.deleteAllKeys('user-1');
      expect(storage.data, isEmpty);
    });

    test('promote stores the key first, then moves the marker; the old key '
        'stays', () async {
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      final writes = <String>[];
      final before = Map.of(storage.data);
      await SyncKeyService.promote('user-1', 1, 2, SecretKey(bytes(2)));
      for (final key in storage.data.keys) {
        if (storage.data[key] != before[key]) writes.add(key);
      }
      expect(writes.toSet(), {'lifeos_sync_key_v2_user-1', active});
      expect(storage.data[active], '2');
      expect(storage.data['lifeos_sync_key_v1_user-1'], base64Encode(bytes(1)));
      expect(await SyncKeyService.readActiveVersion('user-1'), 2);
      expect(
        await (await SyncKeyService.getOrCreateActiveKey(
          'user-1',
          createIfAbsent: false,
        )).extractBytes(),
        bytes(2),
      );
      expect(
        await (await SyncKeyService.getKeyForVersion(
          'user-1',
          1,
        )).extractBytes(),
        bytes(1),
      );
      // Again with the same key (a start after a cut): nothing changes.
      await SyncKeyService.promote('user-1', 1, 2, SecretKey(bytes(2)));
      expect(storage.data[active], '2');
    });

    test('a cut between the key and the marker leaves the old root active, '
        'and the promotion goes on with the same key', () async {
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      storage.data['lifeos_sync_key_v2_user-1'] = base64Encode(bytes(2));
      expect(await SyncKeyService.readActiveVersion('user-1'), 1);
      await SyncKeyService.promote('user-1', 1, 2, SecretKey(bytes(2)));
      expect(storage.data[active], '2');
    });

    test('promote never overwrites another key, a marker of another version '
        'or a version that is not later', () async {
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      storage.data['lifeos_sync_key_v2_user-1'] = base64Encode(bytes(7));
      final before = Map.of(storage.data);
      for (final (from, to) in [(1, 2), (3, 4), (1, 1), (2, 1)]) {
        await expectLater(
          SyncKeyService.promote('user-1', from, to, SecretKey(bytes(2))),
          throwsA(isA<SyncKeyUnavailableException>()),
          reason: '$from -> $to',
        );
      }
      expect(storage.data, before);
    });

    test('a marker that is not a version is never guessed at', () async {
      expect(await SyncKeyService.readActiveVersion('user-1'), isNull);
      for (final bad in ['x', '0', '-1']) {
        storage.data[active] = bad;
        await expectLater(
          SyncKeyService.readActiveVersion('user-1'),
          throwsA(isA<SyncKeyUnavailableException>()),
        );
      }
    });

    test('a delete cut in the middle keeps the marker, so a retry removes '
        'every version', () async {
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      await SyncKeyService.promote('user-1', 1, 2, SecretKey(bytes(2)));
      final failing = _FailOnceDelete(storage, 'lifeos_sync_key_v1_user-1');
      SyncKeyService.setStorage(failing);
      await expectLater(
        SyncKeyService.deleteAllKeys('user-1'),
        throwsA(isA<StateError>()),
      );
      expect(storage.data[active], '2');
      await SyncKeyService.deleteAllKeys('user-1');
      expect(storage.data, isEmpty);
    });

    test('removing all keys after a new root removes every version and the '
        'pending key of the next', () async {
      await SyncKeyService.activate('user-1', 1, SecretKey(bytes(1)));
      await SyncKeyService.promote('user-1', 1, 2, SecretKey(bytes(2)));
      await SyncKeyService.writeConfirmedCheck('user-1', 2, 'check');
      await SyncKeyService.pendingKey('user-1', 3);
      storage.data['lifeos_sync_key_v1_user-2'] = 'other';
      await SyncKeyService.deleteAllKeys('user-1');
      expect(storage.data, {'lifeos_sync_key_v1_user-2': 'other'});
    });
  });

  group('SyncKeyService.setAsideKey (L2-124)', () {
    test('the key is kept aside before it leaves use, with its marker and '
        'confirmed mark; another key aside is never overwritten', () async {
      final key = SecretKey(List<int>.filled(32, 3));
      await SyncKeyService.activate('user-1', 1, key);
      await SyncKeyService.writeConfirmedCheck('user-1', 1, 'c' * 43);

      await SyncKeyService.setAsideKey('user-1', 1);

      expect(
        await (await SyncKeyService.readAsideKey('user-1', 1))!.extractBytes(),
        List<int>.filled(32, 3),
      );
      expect(await SyncKeyService.readHeldKey('user-1', 1), isNull);
      expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);
      expect(await SyncKeyService.readConfirmedCheck('user-1', 1), isNull);
      // Again with nothing left to set aside: nothing changes.
      await SyncKeyService.setAsideKey('user-1', 1);
      expect(await SyncKeyService.readAsideKey('user-1', 1), isNotNull);

      await SyncKeyService.activate(
        'user-1',
        1,
        SecretKey(List<int>.filled(32, 4)),
      );
      await expectLater(
        SyncKeyService.setAsideKey('user-1', 1),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      expect(
        await (await SyncKeyService.readHeldKey('user-1', 1))!.extractBytes(),
        List<int>.filled(32, 4),
      );
      expect(
        await (await SyncKeyService.readAsideKey('user-1', 1))!.extractBytes(),
        List<int>.filled(32, 3),
      );
    });

    test('the erase reaches keys above a marker that went with a set aside, '
        'and a pending key past them', () async {
      await SyncKeyService.activate(
        'user-1',
        1,
        SecretKey(List<int>.filled(32, 1)),
      );
      await SyncKeyService.promote(
        'user-1',
        1,
        3,
        SecretKey(List<int>.filled(32, 3)),
      );
      await SyncKeyService.setAsideKey('user-1', 3);
      expect(await SyncKeyService.hasActiveKey('user-1'), isFalse);
      await SyncKeyService.pendingKey('user-1', 6);

      await SyncKeyService.deleteAllKeys('user-1');

      expect(
        storage.data.keys.where((k) => k.endsWith('user-1')),
        isEmpty,
        reason: storage.data.keys.join(', '),
      );
    });

    test('a record of a set-aside key still opens: the read lookup falls back '
        'to it, the held key wins, and no write ever takes it', () async {
      await SyncKeyService.activate(
        'user-1',
        2,
        SecretKey(List<int>.filled(32, 2)),
      );
      await SyncKeyService.setAsideKey('user-1', 2);

      expect(
        await (await SyncKeyService.getReadKeyForVersion(
          'user-1',
          2,
        )).extractBytes(),
        List<int>.filled(32, 2),
      );
      // The write paths never name it.
      await expectLater(
        SyncKeyService.getKeyForVersion('user-1', 2),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      expect(
        await SyncKeyService.getOrCreateActiveKey(
          'user-1',
          createIfAbsent: false,
        ).then((_) => 'key', onError: (_) => 'none'),
        'none',
      );
      await expectLater(
        SyncKeyService.getReadKeyForVersion('user-1', 3),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      // The account's key of that version, held again, is the one read with.
      await SyncKeyService.activate(
        'user-1',
        2,
        SecretKey(List<int>.filled(32, 5)),
      );
      expect(
        await (await SyncKeyService.getReadKeyForVersion(
          'user-1',
          2,
        )).extractBytes(),
        List<int>.filled(32, 5),
      );
    });

    test('the pull and the erase read records with the read lookup', () {
      for (final path in [
        'lib/core/services/sync_service.dart',
        'lib/core/services/tracker_erasure_service.dart',
      ]) {
        final source = File(path).readAsStringSync();
        expect(source, contains('SyncKeyService.getReadKeyForVersion('));
        expect(source, isNot(contains('SyncKeyService.getKeyForVersion(')));
      }
    });

    test('an aside item of another form is never guessed at', () async {
      await SyncKeyService.activate(
        'user-1',
        1,
        SecretKey(List<int>.filled(32, 3)),
      );
      storage.data['lifeos_sync_key_aside_user-1'] = 'not json';
      await expectLater(
        SyncKeyService.setAsideKey('user-1', 1),
        throwsA(isA<SyncKeyUnavailableException>()),
      );
      expect(await SyncKeyService.readHeldKey('user-1', 1), isNotNull);
      expect(storage.data['lifeos_sync_key_aside_user-1'], 'not json');
    });
  });
}

/// Storage whose first delete of [name] fails (a cut in the middle).
class _FailOnceDelete extends Fake implements FlutterSecureStorage {
  _FailOnceDelete(this.inner, this.name);

  final FakeSecureStorage inner;
  final String name;
  bool failed = false;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #delete &&
        invocation.namedArguments[#key] == name &&
        !failed) {
      failed = true;
      return Future<void>.error(StateError('cut'));
    }
    return inner.noSuchMethod(invocation);
  }
}
