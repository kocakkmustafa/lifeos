// L2-124: the erase of every sync key of an account (account deletion) waits
// for a root decision or pairing step of that account that runs on this
// device, so that such a step cannot write a key after the erase.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

const _user = 'a1240000-0000-4000-8000-0000000000e2';

List<int> _bytes(int n) => List<int>.generate(32, (i) => (i * 13 + n) % 256);

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_sync_key_active_version_$_user': '1',
      'lifeos_sync_key_v1_$_user': base64Encode(_bytes(1)),
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
  });

  test(
    'a key kept by a step that ran during the erase is gone after it',
    () async {
      const store = SecureSyncRootKeyStore();
      final going = Completer<void>();
      // A pairing step in its turn: it keeps the received root as pending.
      final step = SyncRootGate.inTurn(store, _user, () async {
        await going.future;
        await SyncKeyService.keepPendingKey(_user, 2, SecretKey(_bytes(2)));
      });

      final erase = SyncRootGate.deleteAllKeys(_user);
      // Time for an erase that does not wait to finish before the step goes on.
      await Future.any([
        erase,
        Future<void>.delayed(const Duration(milliseconds: 200)),
      ]);
      going.complete();
      await step;
      await erase;

      expect(await SyncKeyService.readPendingKey(_user, 2), isNull);
      expect(await SyncKeyService.hasActiveKey(_user), isFalse);
    },
  );

  test('account deletion erases the keys through the turn, and nothing in '
      'lib erases them around it', () {
    final deletion = File(
      'lib/core/services/account_deletion_service.dart',
    ).readAsStringSync();
    expect(deletion, contains('SyncRootGate.deleteAllKeys(userId)'));
    final around = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where(
          (f) => f.readAsStringSync().contains('SyncKeyService.deleteAllKeys('),
        )
        .map((f) => f.path.replaceAll(r'\\', '/'))
        .toList();
    expect(around, ['lib/core/sync/sync_root_gate.dart']);
  });

  test('an erase with no step running removes every key at once', () async {
    await SyncRootGate.deleteAllKeys(_user);
    expect(await SyncKeyService.hasActiveKey(_user), isFalse);
  });

  test('a step that comes after the erase finds no key', () async {
    await SyncRootGate.deleteAllKeys(_user);
    final seen = await SyncRootGate.inTurn(
      const SecureSyncRootKeyStore(),
      _user,
      () => const SecureSyncRootKeyStore().readActive(_user),
    );
    expect(seen, isNull);
  });
}
