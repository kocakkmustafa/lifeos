// L2-121: a key for an outside service belongs to the account that entered it,
// also when the server ended that account's session and nobody signed out.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

import '../../helpers/provider_credential_test_fakes.dart';

void main() {
  late Directory dir;
  late ProviderCredentialService service;
  final key = List<int>.generate(32, (i) => (i * 11 + 5) % 256);
  const coin = ProviderId.coinGecko;
  const face = ProviderId.huggingFace;

  Future<void> boot() =>
      HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_121_keys_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId('user-a');
    await boot();
    service = ProviderCredentialService(
      store: SecureProviderCredentialStore(
        storage: NamespacedProviderSecureStorage(
          MemoryProviderSecureStorageDriver(),
        ),
      ),
      ledger: const HiveProviderBindingLedger(),
      verifier: FakeProviderCredentialVerifier(),
    );
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<String> use(ProviderId provider) async =>
      (await service.resolve(provider)).use((value) => value);
  final refused = throwsA(isA<ProviderCredentialUnavailable>());

  // Built at run time; no real key.
  String made(ProviderId provider, String who) =>
      provider == face ? 'hf_${who}_${'x' * 20}' : 'CG-${who}_${'x' * 20}';

  test('after the session of A ended, neither a signed-out person nor B can '
      'use the key; A can again', () async {
    await service.replaceAndVerify(coin, made(coin, 'a'));
    expect(await use(coin), made(coin, 'a'));

    ScopeService.setCurrentUserId(null);
    await expectLater(use(coin), refused);
    ScopeService.setCurrentUserId('user-b');
    await expectLater(use(coin), refused);
    expect(
      (await service.readState(coin)).kind,
      isNot(ProviderCredentialStateKind.activeVerified),
    );
    await boot();
    await expectLater(use(coin), refused);

    ScopeService.setCurrentUserId('user-a');
    expect(await use(coin), made(coin, 'a'));
  });

  test('a key of B takes only its own place', () async {
    await service.replaceAndVerify(coin, made(coin, 'a'));
    await service.replaceAndVerify(face, made(face, 'a'));
    ScopeService.setCurrentUserId('user-b');
    await service.replaceAndVerify(coin, made(coin, 'b'));
    expect(await use(coin), made(coin, 'b'));
    await expectLater(use(face), refused);
    ScopeService.setCurrentUserId('user-a');
    await expectLater(use(coin), refused);
    expect(await use(face), made(face, 'a'));
  });

  test('a key from before this rule goes to the first account and to no '
      'other', () async {
    ScopeService.setCurrentUserId(null);
    await service.replaceAndVerify(coin, made(coin, 'old'));
    expect(
      PersonalMetaBox.read()['providerCredentialAccountBinding'],
      isA<String>(),
      reason: 'the form the released app wrote',
    );
    expect(await use(coin), made(coin, 'old'));
    ScopeService.setCurrentUserId('user-a');
    await const HiveProviderBindingLedger().readCurrentBinding();
    ScopeService.setCurrentUserId('user-b');
    await expectLater(use(coin), refused);
    ScopeService.setCurrentUserId('user-a');
    expect(await use(coin), made(coin, 'old'));
  });
}
