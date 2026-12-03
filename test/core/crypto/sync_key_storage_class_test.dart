import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';

// LIFE-186 PR-A (shared decision A): the sync root key is DEVICE-SPECIFIC.
//
// This file deliberately never calls SyncKeyService.setStorage, so
// `storageInUse` is the real production default. If someone drops `iOptions`
// from that constructor (or loosens the class), these tests fail — they do not
// only check a constant next to the code.
void main() {
  group('SyncKeyService production storage class (iOS)', () {
    test('uses the device-only Keychain class and never synchronizes', () {
      final ios = SyncKeyService.storageInUse.iOptions.toMap();
      expect(ios['accessibility'], 'first_unlock_this_device');
      expect(ios['synchronizable'], 'false');
      // No shared access group: the key stays in the app-private group.
      expect(ios, isNot(contains('groupId')));
    });

    test('the exposed constants are the options actually in use', () {
      expect(
        SyncKeyService.storageInUse.iOptions.toMap(),
        equals(SyncKeyService.iosOptions.toMap()),
      );
      expect(
        SyncKeyService.storageInUse.aOptions.toMap(),
        equals(SyncKeyService.androidOptions.toMap()),
      );
    });

    test('is not the package default class (which is backup-portable)', () {
      // flutter_secure_storage 11.2.0 default is `unlocked`, i.e. NOT a
      // ThisDeviceOnly class; only ThisDeviceOnly classes are excluded from
      // backups (Apple Platform Security, "Keychain data protection").
      final packageDefault = const FlutterSecureStorage().iOptions.toMap();
      expect(packageDefault['accessibility'], 'unlocked');
      expect(
        SyncKeyService.storageInUse.iOptions.toMap()['accessibility'],
        isNot(packageDefault['accessibility']),
      );
    });
  });

  group('SyncKeyService production storage (Android)', () {
    test('keeps resetOnError off and the existing namespace', () {
      final android = SyncKeyService.storageInUse.aOptions.toMap();
      expect(android['resetOnError'], 'false');
      // No new namespace: keys written before this change stay readable.
      // The package encodes "no namespace" as the empty string.
      expect(android['storageNamespace'], isEmpty);
      expect(
        android['storageNamespace'],
        equals(const AndroidOptions().toMap()['storageNamespace']),
      );
    });
  });
}
