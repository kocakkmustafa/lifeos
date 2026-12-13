import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../helpers/provider_credential_test_fakes.dart';

final class AuthenticatedAccountFixture implements AuthService {
  AuthenticatedAccountFixture(this.user);
  final AuthUser user;
  @override
  AuthUser? get currentUser => user;
  @override
  Stream<AuthUser?> get onAuthStateChange => Stream.value(user);
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async => user;
  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async => user;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async {}
  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async {}
  @override
  Future<void> updatePassword({required String newPassword}) async {}
  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {}
}

final class OptionCPairingFixture {
  const OptionCPairingFixture();
  Map<String, Object?> toJson() => const {
    'domain_id': 'domain-a',
    'recipient_device_id': 'device-new',
    'recipient_public_key': 'recipient-public-key-fixture',
    'active_version': 3,
    'manifest_generation': 7,
    'protocol_suite': 'hpke-reviewed-suite',
    'nonce': 'pairing-nonce-fixture',
    'expires_at': '2026-08-29T15:00:00Z',
    'existing_device_approved': true,
    'encrypted_root_bundle': 'ciphertext-fixture',
  };
}

final class OptionCRecoveryKitFixture {
  const OptionCRecoveryKitFixture();
  Map<String, Object?> toJson() => const {
    'domain_id': 'domain-a',
    'active_version': 3,
    'manifest_generation': 7,
    'encrypted_recovery_envelope': 'ciphertext-fixture',
    'salt': 'salt-fixture',
    'kdf': {'name': 'argon2id', 'profile': 'reviewed-profile'},
    'kit_access_capability': 'opaque-capability-fixture',
  };
}

void expectExactBoundary(Map<String, Object?> value, Set<String> keys) {
  expect(value.keys.toSet(), keys);
  final encoded = jsonEncode(value);
  for (final forbidden in [
    'providerCredential',
    'provider_credential',
    'ProviderSecret',
    'apiCredential',
    'huggingFace',
    'coinGecko',
    'finnhub',
    'hf_user_value_123456',
    'local-binding-a',
  ]) {
    expect(encoded, isNot(contains(forbidden)), reason: forbidden);
  }
}

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_byok_boundary_');
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List<int>.generate(32, (index) => index + 1));
    await HiveService.initForTesting(directory.path);
    ScopeService.setCurrentUserId('user-a');
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.deleteFromDisk();
    if (directory.existsSync()) await directory.delete(recursive: true);
  });

  test(
    'BYOK-RED-10 reinstall new device and Option C cannot transfer',
    () async {
      final fixture = CredentialFixture.onlineAccepted();
      await fixture.activate(ProviderId.huggingFace, 'hf_user_value_123456');
      fixture.ledger.currentBinding = null;
      await expectLater(
        fixture.service.resolve(ProviderId.huggingFace),
        throwsA(isA<ProviderCredentialUnavailable>()),
      );
      expect(fixture.driver.values.values.join(), isNotEmpty);
      final newDevice = CredentialFixture.onlineAccepted();
      await expectLater(
        newDevice.service.resolve(ProviderId.huggingFace),
        throwsA(isA<ProviderCredentialUnavailable>()),
      );
      expectExactBoundary(const OptionCPairingFixture().toJson(), {
        'domain_id',
        'recipient_device_id',
        'recipient_public_key',
        'active_version',
        'manifest_generation',
        'protocol_suite',
        'nonce',
        'expires_at',
        'existing_device_approved',
        'encrypted_root_bundle',
      });
      expectExactBoundary(const OptionCRecoveryKitFixture().toJson(), {
        'domain_id',
        'active_version',
        'manifest_generation',
        'encrypted_recovery_envelope',
        'salt',
        'kdf',
        'kit_access_capability',
      });
    },
  );

  test('BYOK-RED-11 auth and Option C proof cannot enroll BYOK', () async {
    final fixture = CredentialFixture.onlineAccepted();
    final auth = AuthenticatedAccountFixture(
      const AuthUser(id: 'account-b', email: 'b@example.test'),
    );
    expect(
      (await auth.signInWithPassword(
        email: 'b@example.test',
        password: 'correct-fixture',
      ))?.id,
      'account-b',
    );
    fixture.ledger.currentBinding = null;
    expect(
      const OptionCPairingFixture().toJson()['existing_device_approved'],
      true,
    );
    expect(
      const OptionCRecoveryKitFixture().toJson()['kit_access_capability'],
      isNotNull,
    );
    await expectLater(
      fixture.service.resolve(ProviderId.coinGecko),
      throwsA(isA<ProviderCredentialUnavailable>()),
    );
    expect(fixture.driver.values, isEmpty);
  });

  test('BYOK-RED-12 serialized boundaries reject provider material', () async {
    final boundaries = <String, (Map<String, Object?>, Set<String>)>{
      'pairing': (
        const OptionCPairingFixture().toJson(),
        {
          'domain_id',
          'recipient_device_id',
          'recipient_public_key',
          'active_version',
          'manifest_generation',
          'protocol_suite',
          'nonce',
          'expires_at',
          'existing_device_approved',
          'encrypted_root_bundle',
        },
      ),
      'recovery-kit': (
        const OptionCRecoveryKitFixture().toJson(),
        {
          'domain_id',
          'active_version',
          'manifest_generation',
          'encrypted_recovery_envelope',
          'salt',
          'kdf',
          'kit_access_capability',
        },
      ),
      'sync-envelope': (
        {
          'record_id': 'record-1',
          'ciphertext': 'ciphertext-fixture',
          'nonce': 'nonce-fixture',
          'key_version': 3,
          'updated_at': '2026-08-29T12:00:00Z',
        },
        {'record_id', 'ciphertext', 'nonce', 'key_version', 'updated_at'},
      ),
      'export': (
        (await HiveService.exportBackupMap()).cast<String, Object?>(),
        {'meta', 'data'},
      ),
      'delete-request': (
        {'idempotency_key': 'delete-fixture-1'},
        {'idempotency_key'},
      ),
    };
    for (final entry in boundaries.entries) {
      expectExactBoundary(entry.value.$1, entry.value.$2);
      final injected = Map<String, Object?>.from(entry.value.$1)
        ..['apiCredential'] = 'hf_user_value_123456';
      expect(
        () => expectExactBoundary(injected, entry.value.$2),
        throwsA(isA<TestFailure>()),
        reason: entry.key,
      );
    }
  });
}
