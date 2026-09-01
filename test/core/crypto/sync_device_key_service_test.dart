import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_device_key_service.dart';

class _MemoryDeviceKeyDriver implements SyncDeviceKeyStorageDriver {
  final values = <String, String>{};
  var writes = 0;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    writes++;
    values[key] = value;
  }
}

final class _BlockingFirstReadDriver extends _MemoryDeviceKeyDriver {
  final firstReadStarted = Completer<void>();
  final releaseFirstRead = Completer<void>();
  var _reads = 0;

  @override
  Future<String?> read(String key) async {
    _reads++;
    if (_reads == 1) {
      firstReadStarted.complete();
      await releaseFirstRead.future;
    }
    return super.read(key);
  }
}

void main() {
  test(
    'KR-SUP-P1-03 device storage options are device-only and non-syncing',
    () {
      expect(
        SyncDeviceKeyService.androidStorageNamespace,
        'lifeos.sync_recovery.device_key.v1',
      );
      expect(SyncDeviceKeyService.androidResetOnError, isFalse);
      expect(SyncDeviceKeyService.iosAccessibility, 'first_unlock_this_device');
      expect(SyncDeviceKeyService.claimsHardwareBacked, isFalse);
    },
  );

  test(
    'device key persists and derives the same X25519 shared secret',
    () async {
      final driver = _MemoryDeviceKeyDriver();
      final alice = SyncDeviceKeyService(driver: driver);
      final bob = SyncDeviceKeyService(driver: _MemoryDeviceKeyDriver());
      final aliceKey = await alice.create(
        accountBinding: 'account-a',
        deviceId: 'device-a',
        generation: 3,
      );
      final bobKey = await bob.create(
        accountBinding: 'account-a',
        deviceId: 'device-b',
        generation: 3,
      );

      final loadedAlice = await alice.load(
        accountBinding: 'account-a',
        deviceId: 'device-a',
        generation: 3,
      );
      final aSecret = await alice.sharedSecret(
        localKeyPair: loadedAlice,
        remotePublicKey: await bobKey.extractPublicKey(),
      );
      final bSecret = await bob.sharedSecret(
        localKeyPair: bobKey,
        remotePublicKey: await aliceKey.extractPublicKey(),
      );
      expect(await aSecret.extractBytes(), await bSecret.extractBytes());
    },
  );

  test(
    'concurrent same-binding create returns one durable restart-safe identity',
    () async {
      final driver = _BlockingFirstReadDriver();
      final firstService = SyncDeviceKeyService(driver: driver);
      final secondService = SyncDeviceKeyService(driver: driver);

      final firstCreate = firstService.create(
        accountBinding: 'account-concurrent',
        deviceId: 'device-concurrent',
        generation: 7,
      );
      await driver.firstReadStarted.future;
      final secondCreate = secondService.create(
        accountBinding: 'account-concurrent',
        deviceId: 'device-concurrent',
        generation: 7,
      );
      driver.releaseFirstRead.complete();

      final identities = await Future.wait([firstCreate, secondCreate]);
      expect(driver.writes, 1);
      expect(
        await identities.first.extractPrivateKeyBytes(),
        await identities.last.extractPrivateKeyBytes(),
      );
      expect(
        (await identities.first.extractPublicKey()).bytes,
        (await identities.last.extractPublicKey()).bytes,
      );

      final afterRestart = SyncDeviceKeyService(driver: driver);
      final loaded = await afterRestart.load(
        accountBinding: 'account-concurrent',
        deviceId: 'device-concurrent',
        generation: 7,
      );
      expect(
        await loaded.extractPrivateKeyBytes(),
        await identities.first.extractPrivateKeyBytes(),
      );
    },
  );

  test(
    'missing or malformed persisted key fails closed without replacement',
    () async {
      final driver = _MemoryDeviceKeyDriver();
      final service = SyncDeviceKeyService(driver: driver);

      await expectLater(
        service.load(
          accountBinding: 'account-secret',
          deviceId: 'device-secret',
          generation: 1,
        ),
        throwsA(isA<SyncDeviceKeyUnavailable>()),
      );
      expect(driver.writes, 0);

      driver.values[service.storageKey(
        accountBinding: 'account-secret',
        deviceId: 'device-secret',
        generation: 1,
      )] = jsonEncode({
        'private': 'broken',
        'public': 'broken',
      });
      await expectLater(
        service.load(
          accountBinding: 'account-secret',
          deviceId: 'device-secret',
          generation: 1,
        ),
        throwsA(
          isA<SyncDeviceKeyUnavailable>().having(
            (error) => error.toString(),
            'redacted',
            isNot(contains('account-secret')),
          ),
        ),
      );
      expect(driver.writes, 0);
    },
  );

  test('account device and generation form distinct storage domains', () {
    final service = SyncDeviceKeyService(driver: _MemoryDeviceKeyDriver());
    final base = service.storageKey(
      accountBinding: 'a',
      deviceId: 'd',
      generation: 1,
    );
    expect({
      base,
      service.storageKey(accountBinding: 'b', deviceId: 'd', generation: 1),
      service.storageKey(accountBinding: 'a', deviceId: 'x', generation: 1),
      service.storageKey(accountBinding: 'a', deviceId: 'd', generation: 2),
    }, hasLength(4));
  });
}
