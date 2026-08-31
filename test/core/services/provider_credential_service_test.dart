import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';

import '../../helpers/provider_credential_test_fakes.dart';

void main() {
  test(
    'BYOK-RED-06 stored-unverified survives only same local binding',
    () async {
      final fixture = CredentialFixture.offline();
      final state = await fixture.service.importUnverified(
        ProviderId.huggingFace,
        'hf_user_value_123456',
      );
      expect(state.kind, ProviderCredentialStateKind.storedUnverified);
      expect(fixture.verifier.calls, isEmpty);

      final restarted = ProviderCredentialService(
        store: fixture.store,
        ledger: fixture.ledger,
        verifier: fixture.verifier,
      );
      expect(
        (await restarted.readState(ProviderId.huggingFace)).kind,
        ProviderCredentialStateKind.storedUnverified,
      );
      await expectLater(
        restarted.resolve(ProviderId.huggingFace),
        throwsA(isA<ProviderCredentialUnavailable>()),
      );

      for (final ledger in [
        MemoryProviderBindingLedger()..currentBinding = 'different-binding',
        MemoryProviderBindingLedger(),
      ]) {
        final quarantined = ProviderCredentialService(
          store: fixture.store,
          ledger: ledger,
          verifier: fixture.verifier,
        );
        expect(
          (await quarantined.readState(ProviderId.huggingFace)).kind,
          ProviderCredentialStateKind.revokedLocally,
        );
        await expectLater(
          quarantined.resolve(ProviderId.huggingFace),
          throwsA(isA<ProviderCredentialUnavailable>()),
        );
      }

      fixture.verifier.offline = false;
      await restarted.verifyStaged(ProviderId.huggingFace);
      expect(
        await fixture.resolveRaw(ProviderId.huggingFace),
        'hf_user_value_123456',
      );

      fixture.verifier.offline = true;
      await restarted.importUnverified(
        ProviderId.finnhub,
        'fh_user_value_123456',
      );
      await restarted.discardUnverified(ProviderId.finnhub);
      expect(
        (await restarted.readState(ProviderId.finnhub)).kind,
        ProviderCredentialStateKind.notConfigured,
      );
    },
  );

  test(
    'BYOK-RED-05 failed replacement preserves old active generation',
    () async {
      final fixture = CredentialFixture.onlineAccepted();
      await fixture.activate(ProviderId.coinGecko, 'old_valid_value_123');
      fixture.verifier.reject = true;
      await expectLater(
        fixture.service.replaceAndVerify(
          ProviderId.coinGecko,
          'new_bad_value_123',
        ),
        throwsA(isA<ProviderVerificationRejected>()),
      );
      expect(
        await fixture.resolveRaw(ProviderId.coinGecko),
        'old_valid_value_123',
      );
    },
  );

  test('BYOK-RED-07 partial delete never reports complete removal', () async {
    final fixture = CredentialFixture.onlineAccepted();
    await fixture.activate(ProviderId.finnhub, 'finnhub_value_12345');
    fixture.driver.failOperation = 'delete';
    final receipt = await fixture.service.delete(ProviderId.finnhub);
    expect(receipt.runtimeDenied, isTrue);
    expect(receipt.secureBytesRemoved, isFalse);
    expect(receipt.complete, isFalse);
  });

  test(
    'BYOK-RED-08 residual credential cannot authorize after failure',
    () async {
      final fixture = CredentialFixture.onlineAccepted();
      await fixture.activate(ProviderId.finnhub, 'finnhub_value_12345');
      fixture.driver.failOperation = 'delete';
      await fixture.service.delete(ProviderId.finnhub);
      await expectLater(
        fixture.service.resolve(ProviderId.finnhub),
        throwsA(isA<ProviderCredentialUnavailable>()),
      );
    },
  );

  test('BYOK-RED-21 named faults converge after restart', () async {
    const boundaries = <({String label, int occurrence})>[
      (label: 'readAll:*', occurrence: 1),
      (
        label: 'write:lifeos.provider_credential.v1.coinGecko.generation.2',
        occurrence: 1,
      ),
      (
        label:
            'write:lifeos.provider_credential.v1.coinGecko.active_generation',
        occurrence: 1,
      ),
      (
        label: 'delete:lifeos.provider_credential.v1.coinGecko.generation.1',
        occurrence: 1,
      ),
      (label: 'readAll:*', occurrence: 3),
    ];
    for (final boundary in boundaries) {
      final fixture = CredentialFixture.onlineAccepted();
      await fixture.activate(ProviderId.coinGecko, 'old_valid_value_123');
      fixture.driver
        ..faultTriggered = false
        ..triggeredCallLabel = null
        ..callOccurrences.clear()
        ..failCallLabel = boundary.label
        ..failCallOccurrence = boundary.occurrence;
      try {
        await fixture.service.replaceAndVerify(
          ProviderId.coinGecko,
          'new_valid_value_123',
        );
      } catch (_) {}
      expect(fixture.driver.faultTriggered, isTrue, reason: boundary.label);
      fixture.driver.failCallLabel = null;
      final restarted = ProviderCredentialService(
        store: fixture.store,
        ledger: fixture.ledger,
        verifier: fixture.verifier,
      );
      try {
        final raw = await restarted
            .resolve(ProviderId.coinGecko)
            .then((secret) => secret.use((value) => value));
        expect(raw, anyOf('old_valid_value_123', 'new_valid_value_123'));
      } on ProviderCredentialUnavailable {
        // Durable denial is the only other valid post-crash state.
      }
    }
  });

  test(
    'same-binding unverified replacement keeps one durable staged generation',
    () async {
      final fixture = CredentialFixture.onlineAccepted();
      await fixture.service.importUnverified(
        ProviderId.huggingFace,
        'hf_first_staged_value_123',
      );
      await fixture.service.importUnverified(
        ProviderId.huggingFace,
        'hf_second_staged_value_123',
      );

      final stagedKeys = fixture.driver.values.keys.where(
        (key) => key.contains('huggingFace.staged_binding.'),
      );
      final generationKeys = fixture.driver.values.keys.where(
        (key) => key.contains('huggingFace.generation.'),
      );
      expect(stagedKeys, hasLength(1));
      expect(generationKeys, hasLength(1));

      final restarted = ProviderCredentialService(
        store: fixture.store,
        ledger: fixture.ledger,
        verifier: fixture.verifier,
      );
      await restarted.verifyStaged(ProviderId.huggingFace);
      expect(
        await fixture.resolveRaw(ProviderId.huggingFace),
        'hf_second_staged_value_123',
      );
    },
  );

  test(
    'staged replacement delete fault preserves the prior durable value',
    () async {
      final fixture = CredentialFixture.onlineAccepted();
      await fixture.service.importUnverified(
        ProviderId.huggingFace,
        'hf_first_staged_value_123',
      );
      fixture.driver
        ..failCallLabel =
            'delete:lifeos.provider_credential.v1.huggingFace.generation.1'
        ..failCallOccurrence = 1;

      await expectLater(
        fixture.service.importUnverified(
          ProviderId.huggingFace,
          'hf_second_staged_value_123',
        ),
        throwsA(isA<ProviderSecureStorageUnavailable>()),
      );
      expect(fixture.driver.faultTriggered, isTrue);
      expect(
        fixture.driver.values.values,
        contains('hf_first_staged_value_123'),
      );
      expect(
        fixture.driver.values.values,
        isNot(contains('hf_second_staged_value_123')),
      );

      fixture.driver.failCallLabel = null;
      final restarted = ProviderCredentialService(
        store: fixture.store,
        ledger: fixture.ledger,
        verifier: fixture.verifier,
      );
      await restarted.verifyStaged(ProviderId.huggingFace);
      expect(
        await fixture.resolveRaw(ProviderId.huggingFace),
        'hf_first_staged_value_123',
      );
    },
  );
}
