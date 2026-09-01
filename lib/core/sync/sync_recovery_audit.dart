enum SyncRecoveryAuditType {
  recoveryStarted('recovery_started'),
  proofRejected('proof_rejected'),
  wrapperRejected('wrapper_rejected'),
  activationCompleted('activation_completed'),
  destructiveResetStarted('destructive_reset_started'),
  destructiveResetCompleted('destructive_reset_completed');

  const SyncRecoveryAuditType(this.wireName);
  final String wireName;
}

enum SyncRecoveryAuditOutcome {
  allowed('allowed'),
  denied('denied');

  const SyncRecoveryAuditOutcome(this.wireName);
  final String wireName;
}

enum SyncRecoveryAuditReason {
  pairedDeviceProof('paired_device_proof'),
  offlineKitProof('offline_kit_proof'),
  invalidProof('invalid_proof'),
  expiredOrReplayed('expired_or_replayed'),
  boundaryFailure('boundary_failure'),
  deletionReadbackComplete('deletion_readback_complete');

  const SyncRecoveryAuditReason(this.wireName);
  final String wireName;
}

/// Secret-free local audit record. There is intentionally no message,
/// identifier, stack trace, public key, QR, SAS, or arbitrary metadata field.
final class SyncRecoveryAuditEvent {
  const SyncRecoveryAuditEvent({
    required this.type,
    required this.outcome,
    required this.reason,
    required this.generation,
  });

  factory SyncRecoveryAuditEvent.fromBoundaryFailure({
    required SyncRecoveryAuditType type,
    required Object error,
    required String secretLikeContext,
  }) {
    // Boundary values are deliberately ignored rather than sanitized: an
    // allowlist is safer than attempting to recognize every possible secret.
    return SyncRecoveryAuditEvent(
      type: type,
      outcome: SyncRecoveryAuditOutcome.denied,
      reason: SyncRecoveryAuditReason.boundaryFailure,
      generation: 0,
    );
  }

  final SyncRecoveryAuditType type;
  final SyncRecoveryAuditOutcome outcome;
  final SyncRecoveryAuditReason reason;
  final int generation;

  Map<String, Object> toJson() => Map.unmodifiable({
    'event': type.wireName,
    'outcome': outcome.wireName,
    'reason': reason.wireName,
    'generation': generation,
  });

  @override
  String toString() => 'SyncRecoveryAuditEvent(${toJson()})';
}
