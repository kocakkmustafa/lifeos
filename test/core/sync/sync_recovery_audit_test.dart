import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_recovery_audit.dart';

void main() {
  test('KR-RED-27 audit output is an exact non-secret allowlist', () {
    const event = SyncRecoveryAuditEvent(
      type: SyncRecoveryAuditType.proofRejected,
      outcome: SyncRecoveryAuditOutcome.denied,
      reason: SyncRecoveryAuditReason.invalidProof,
      generation: 4,
    );
    expect(event.toJson().keys.toSet(), {
      'event',
      'outcome',
      'reason',
      'generation',
    });
    expect(event.toJson(), {
      'event': 'proof_rejected',
      'outcome': 'denied',
      'reason': 'invalid_proof',
      'generation': 4,
    });
  });

  test(
    'KR-RED-19 arbitrary exception text and secret-like inputs never echo',
    () {
      const secret = 'hf_super_secret_account@example.com';
      final event = SyncRecoveryAuditEvent.fromBoundaryFailure(
        type: SyncRecoveryAuditType.wrapperRejected,
        error: StateError(secret),
        secretLikeContext: secret,
      );
      final rendered = '${event.toJson()} $event';
      expect(rendered, isNot(contains(secret)));
      expect(rendered, isNot(contains('example.com')));
      expect(event.reason, SyncRecoveryAuditReason.boundaryFailure);
    },
  );

  test(
    'audit API contains no free-text field or secret-bearing identifiers',
    () {
      const event = SyncRecoveryAuditEvent(
        type: SyncRecoveryAuditType.recoveryStarted,
        outcome: SyncRecoveryAuditOutcome.allowed,
        reason: SyncRecoveryAuditReason.pairedDeviceProof,
        generation: 1,
      );
      final json = event.toJson();
      for (final forbidden in [
        'userId',
        'accountId',
        'deviceId',
        'publicKey',
        'qr',
        'sas',
        'secret',
        'token',
        'message',
        'stackTrace',
      ]) {
        expect(json, isNot(contains(forbidden)));
      }
    },
  );
}
