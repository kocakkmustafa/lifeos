import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';

import '../../helpers/provider_credential_test_fakes.dart';

void main() {
  test('BYOK-RED-18 verifier outcomes are typed and redacted', () async {
    const secretText = 'hf_seeded_secret_123456789';
    final cases =
        <
          (
            Future<ProviderHttpResponse> Function(),
            ProviderVerificationFailureKind?,
          )
        >[
          (() async => const ProviderHttpResponse(204), null),
          (
            () async => const ProviderHttpResponse(401),
            ProviderVerificationFailureKind.invalidCredential,
          ),
          (
            () async => const ProviderHttpResponse(403),
            ProviderVerificationFailureKind.invalidCredential,
          ),
          (
            () async => const ProviderHttpResponse(429),
            ProviderVerificationFailureKind.rateLimited,
          ),
          (
            () async => const ProviderHttpResponse(503),
            ProviderVerificationFailureKind.serverUnavailable,
          ),
          (
            () async => throw TimeoutException('timeout'),
            ProviderVerificationFailureKind.transportUnavailable,
          ),
        ];
    for (final entry in cases) {
      final verifier = HttpProviderCredentialVerifier(send: (_) => entry.$1());
      Object? error;
      try {
        await verifier.verify(
          ProviderId.huggingFace,
          ProviderSecret.parse(ProviderId.huggingFace, secretText),
        );
      } catch (caught) {
        error = caught;
      }
      if (entry.$2 == null) {
        expect(error, isNull);
      } else {
        expect(
          error,
          isA<ProviderVerificationFailure>().having(
            (value) => value.kind,
            'kind',
            entry.$2,
          ),
        );
      }
      expect('$error', isNot(contains(secretText)));
    }

    for (final driver in [
      MemoryProviderSecureStorageDriver()..failOperation = 'read',
      MemoryProviderSecureStorageDriver()
        ..values['lifeos.provider_credential.v1.huggingFace.active_generation'] =
            'corrupt',
    ]) {
      final store = SecureProviderCredentialStore(
        storage: NamespacedProviderSecureStorage(driver),
      );
      Object? error;
      try {
        await store.resolveActive(ProviderId.huggingFace);
      } catch (caught) {
        error = caught;
      }
      expect(
        error,
        driver.failOperation == 'read'
            ? isA<ProviderSecureStorageUnavailable>()
            : isA<ProviderCredentialUnavailable>(),
      );
      expect('$error', isNot(contains(secretText)));
      expect(driver.operationCount, lessThanOrEqualTo(2));
    }
  });
}
