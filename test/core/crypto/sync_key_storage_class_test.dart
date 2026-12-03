import 'dart:io';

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
      // ThisDeviceOnly class; ThisDeviceOnly items are "always protected with
      // the UID when being copied from the device during a backup" (Apple
      // Platform Security, "Keychain data protection"), so they are unusable
      // on another device.
      final packageDefault = const FlutterSecureStorage().iOptions.toMap();
      expect(packageDefault['accessibility'], 'unlocked');
      expect(
        SyncKeyService.storageInUse.iOptions.toMap()['accessibility'],
        isNot(packageDefault['accessibility']),
      );
    });
  });

  group('SyncKeyService production storage class (macOS)', () {
    test('uses the same device-only class, not the `unlocked` default', () {
      final mac = SyncKeyService.storageInUse.mOptions.toMap();
      expect(mac['accessibility'], 'first_unlock_this_device');
      expect(mac['synchronizable'], 'false');
      expect(mac, isNot(contains('groupId')));
      expect(
        mac['accessibility'],
        isNot(const FlutterSecureStorage().mOptions.toMap()['accessibility']),
      );
      expect(mac, equals(SyncKeyService.macOsOptions.toMap()));
    });
  });

  group('flutter_secure_storage_darwin version pin (read fallback)', () {
    test('pubspec.lock resolves darwin >= 0.4.3', () {
      // 0.4.3 added the cross-accessibility READ fallback ("find keychain
      // items across accessibility levels", darwin CHANGELOG 0.4.3). Before
      // it, an item written under another class became unreadable and
      // un-addable after the class changed; a lock regenerated to an older
      // darwin would make an existing key look absent.
      final lock = File('pubspec.lock').readAsStringSync();
      final match = RegExp(
        r'flutter_secure_storage_darwin:\n(?:[ \t]+.*\n)*?[ \t]+version: "(\d+)\.(\d+)\.(\d+)"',
      ).firstMatch(lock);
      expect(match, isNotNull, reason: 'darwin plugin entry not found');
      final version = [
        for (var i = 1; i <= 3; i++) int.parse(match!.group(i)!),
      ];
      bool atLeast(List<int> min) {
        for (var i = 0; i < 3; i++) {
          if (version[i] != min[i]) return version[i] > min[i];
        }
        return true;
      }

      expect(atLeast([0, 4, 3]), isTrue, reason: 'resolved $version');
    });
  });

  group('SyncKeyService production storage (Android)', () {
    test('keeps resetOnError off and the existing namespace', () {
      final android = SyncKeyService.storageInUse.aOptions.toMap();
      expect(android['resetOnError'], 'false');
      // No new namespace: keys written before this change stay readable.
      // The package encodes "no namespace" as the empty string.
      expect(android['storageNamespace'], isEmpty);
      // The WHOLE option map equals what the code used before this change
      // (`AndroidOptions(resetOnError: false)`): any other field (prefix,
      // cipher algorithm, ...) would make existing keys unreadable.
      expect(
        android,
        equals(const AndroidOptions(resetOnError: false).toMap()),
      );
    });
  });
}
