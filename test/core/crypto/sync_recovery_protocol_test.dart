import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_recovery_kit.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';

void main() {
  final now = DateTime.utc(2026, 8, 31, 12);
  SyncRecoveryContext context() => SyncRecoveryContext(
    accountBinding: 'account-a',
    sourceDeviceId: 'old-device',
    recipientDeviceId: 'new-device',
    generation: 7,
    keyVersion: 1,
    sessionId: 'session-1',
    recipientPublicKeyDigest: 'recipient-key-digest',
    expiresAt: now.add(const Duration(minutes: 5)),
  );

  test(
    'paired-device proof round trips a root key with transcript binding',
    () async {
      final protocol = SyncRecoveryProtocol();
      final root = SecretKeyData.random(length: 32);
      final proof = SyncRecoveryProof.pairedDevice(
        SecretKeyData.random(length: 32),
      );
      final wrapper = await protocol.wrapRootKey(
        rootKey: root,
        proof: proof,
        context: context(),
        now: now,
      );
      final recovered = await protocol.unwrapRootKey(
        wrapper: wrapper,
        proof: proof,
        expectedContext: context(),
        now: now,
      );
      expect(await recovered.extractBytes(), await root.extractBytes());
    },
  );

  test(
    'KR-RED-03 substitution and wrong binding/version/generation fail closed',
    () async {
      final protocol = SyncRecoveryProtocol();
      final proof = SyncRecoveryProof.pairedDevice(
        SecretKeyData.random(length: 32),
      );
      final wrapper = await protocol.wrapRootKey(
        rootKey: SecretKeyData.random(length: 32),
        proof: proof,
        context: context(),
        now: now,
      );

      for (final changed in [
        context().copyWith(accountBinding: 'other-account'),
        context().copyWith(recipientDeviceId: 'substituted-device'),
        context().copyWith(recipientPublicKeyDigest: 'substituted-key'),
        context().copyWith(keyVersion: 2),
        context().copyWith(generation: 8),
      ]) {
        await expectLater(
          protocol.unwrapRootKey(
            wrapper: wrapper,
            proof: proof,
            expectedContext: changed,
            now: now,
          ),
          throwsA(isA<SyncRecoveryRejected>()),
        );
      }
    },
  );

  test(
    'KR-RED-04 expired proof and KR-RED-23 auth-only proof are rejected',
    () async {
      final protocol = SyncRecoveryProtocol();
      final root = SecretKeyData.random(length: 32);

      await expectLater(
        protocol.wrapRootKey(
          rootKey: root,
          proof: SyncRecoveryProof.authenticatedSession(),
          context: context(),
          now: now,
        ),
        throwsA(isA<SyncRecoveryRejected>()),
      );
      await expectLater(
        protocol.wrapRootKey(
          rootKey: root,
          proof: SyncRecoveryProof.pairedDevice(
            SecretKeyData.random(length: 32),
          ),
          context: context(),
          now: now.add(const Duration(minutes: 6)),
        ),
        throwsA(isA<SyncRecoveryRejected>()),
      );
    },
  );

  test(
    'KR-RED-06 wrong kit and malformed wrapper share one generic failure',
    () async {
      final protocol = SyncRecoveryProtocol();
      final good = SyncRecoveryProof.offlineKit(SyncRecoveryKit.generate());
      final wrapper = await protocol.wrapRootKey(
        rootKey: SecretKeyData.random(length: 32),
        proof: good,
        context: context(),
        now: now,
      );

      final errors = <Object>[];
      for (final attempt in [
        () => protocol.unwrapRootKey(
          wrapper: wrapper,
          proof: SyncRecoveryProof.offlineKit(SyncRecoveryKit.generate()),
          expectedContext: context(),
          now: now,
        ),
        () => protocol.unwrapRootKey(
          wrapper: wrapper.copyWith(cipherText: const [1, 2]),
          proof: good,
          expectedContext: context(),
          now: now,
        ),
      ]) {
        try {
          await attempt();
        } catch (error) {
          errors.add(error);
        }
      }
      expect(errors, hasLength(2));
      expect(errors.map((error) => error.toString()).toSet(), {
        'SyncRecoveryRejected',
      });
    },
  );
}
