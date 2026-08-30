import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';

import '../../helpers/provider_credential_test_fakes.dart';

void main() {
  test(
    'adapter uses dedicated namespace and Android resetOnError false',
    () async {
      expect(
        FlutterSecureStorageDriver.androidOptions.toMap(),
        containsPair('resetOnError', 'false'),
      );
      expect(
        FlutterSecureStorageDriver.androidOptions.toMap(),
        containsPair('storageNamespace', 'lifeos.provider_credential.v1'),
      );
      final driver = MemoryProviderSecureStorageDriver();
      final storage = NamespacedProviderSecureStorage(driver);
      await storage.write('huggingFace.generation.1', 'hf_user_value_123456');
      expect(driver.values.keys, [
        'lifeos.provider_credential.v1.huggingFace.generation.1',
      ]);
      expect(driver.calls, [
        'write:lifeos.provider_credential.v1.huggingFace.generation.1',
      ]);
    },
  );

  test('opaque secret never renders its value', () {
    final secret = ProviderSecret.parse(
      ProviderId.huggingFace,
      'hf_user_value_123456',
    );
    expect(secret.toString(), 'ProviderSecret(<redacted>)');
    expect(secret.toString(), isNot(contains('hf_user_value_123456')));
  });

  test(
    'BYOK-RED-04 failed durable stage cannot activate a generation',
    () async {
      final driver = MemoryProviderSecureStorageDriver()
        ..failOperation = 'write';
      final store = SecureProviderCredentialStore(
        storage: NamespacedProviderSecureStorage(driver),
      );
      final secret = ProviderSecret.parse(
        ProviderId.coinGecko,
        'cg_user_value_123456',
      );
      await expectLater(
        store.stage(ProviderId.coinGecko, 1, secret, 'binding-a'),
        throwsA(isA<ProviderSecureStorageUnavailable>()),
      );
      driver.failOperation = null;
      await expectLater(
        store.activate(
          ProviderId.coinGecko,
          1,
          DateTime.utc(2026, 8, 29),
          'binding-a',
        ),
        throwsA(isA<ProviderCredentialUnavailable>()),
      );
    },
  );

  test(
    'read write delete and readAll failures are typed and never erase or recreate',
    () async {
      for (final operation in ['read', 'write', 'delete', 'readAll']) {
        final driver = MemoryProviderSecureStorageDriver()
          ..values['lifeos.provider_credential.v1.huggingFace.generation.1'] =
              'hf_user_value_123456'
          ..values['unrelated'] = 'keep'
          ..failOperation = operation;
        final before = Map<String, String>.from(driver.values);
        final storage = NamespacedProviderSecureStorage(driver);
        final action = switch (operation) {
          'read' => () => storage.read('huggingFace.generation.1'),
          'write' => () => storage.write(
            'huggingFace.generation.2',
            'hf_replacement_123456',
          ),
          'delete' => () => storage.delete('huggingFace.generation.1'),
          _ => storage.readAll,
        };
        await expectLater(
          action(),
          throwsA(isA<ProviderSecureStorageUnavailable>()),
        );
        expect(driver.values, before);
        expect(
          driver.calls.where((c) => c.startsWith('delete:')).length,
          operation == 'delete' ? 1 : 0,
        );
        expect(driver.calls.length, 1);
      }
    },
  );

  test(
    'corrupt marker and plugin reset error preserve namespace bytes',
    () async {
      final driver = MemoryProviderSecureStorageDriver()
        ..values.addAll({
          'lifeos.provider_credential.v1.coinGecko.active_generation':
              'not-an-int',
          'lifeos.provider_credential.v1.coinGecko.generation.1':
              'cg_user_value_123456',
        });
      final before = Map<String, String>.from(driver.values);
      final store = SecureProviderCredentialStore(
        storage: NamespacedProviderSecureStorage(driver),
      );
      await expectLater(
        store.resolveActive(ProviderId.coinGecko),
        throwsA(isA<ProviderCredentialUnavailable>()),
      );
      expect(driver.values, before);
      expect(driver.calls.where((c) => c.startsWith('delete:')), isEmpty);
      driver
        ..calls.clear()
        ..failOperation = 'read';
      await expectLater(
        store.resolveActive(ProviderId.coinGecko),
        throwsA(isA<ProviderSecureStorageUnavailable>()),
      );
      expect(driver.values, before);
      expect(driver.calls.single, startsWith('read:'));
    },
  );

  test(
    'BYOK-RED-03 missing active value never generates or falls back',
    () async {
      final driver = MemoryProviderSecureStorageDriver();
      final store = SecureProviderCredentialStore(
        storage: NamespacedProviderSecureStorage(driver),
      );
      await expectLater(
        store.resolveActive(ProviderId.finnhub),
        throwsA(isA<ProviderCredentialUnavailable>()),
      );
      expect(driver.values, isEmpty);
      expect(driver.calls.single, startsWith('read:'));
    },
  );
}
