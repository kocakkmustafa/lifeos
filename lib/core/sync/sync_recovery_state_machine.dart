import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';

enum SyncRecoveryState {
  freshLocal,
  active,
  recoveryRequired,
  recoveryPending,
  activationPending,
  destructiveResetPending,
  freshRootRequired,
}

enum SyncRecoveryReason {
  none,
  remoteStateWithoutKey,
  activeKeyUnavailable,
  invalidProof,
  expiredOrReplayed,
  staleGeneration,
  deletionIncomplete,
}

final class SyncRecoveryTransitionRejected implements Exception {
  const SyncRecoveryTransitionRejected();

  @override
  String toString() => 'SyncRecoveryTransitionRejected';
}

/// Pure state machine: it has no network, storage, account, or UI dependency.
final class SyncRecoveryStateMachine {
  SyncRecoveryStateMachine._({
    required this.state,
    required this.reason,
    required this.highestSeenGeneration,
    this.pendingActivationGeneration,
    this.pendingActivationSessionId,
  });

  factory SyncRecoveryStateMachine.bootstrap({
    required bool hasActiveMarker,
    required bool activeKeyReadable,
    required bool remoteEncryptedStatePresent,
    int highestSeenGeneration = 0,
    Set<String> consumedSessionIds = const {},
    int? pendingActivationGeneration,
    String? pendingActivationSessionId,
  }) {
    if (highestSeenGeneration < 0) {
      throw const SyncRecoveryTransitionRejected();
    }
    final hasPendingActivation =
        pendingActivationGeneration != null ||
        pendingActivationSessionId != null;
    if (hasPendingActivation) {
      if (pendingActivationGeneration == null ||
          pendingActivationSessionId == null ||
          pendingActivationGeneration < 1 ||
          pendingActivationGeneration != highestSeenGeneration ||
          !consumedSessionIds.contains(pendingActivationSessionId) ||
          hasActiveMarker) {
        throw const SyncRecoveryTransitionRejected();
      }
      return SyncRecoveryStateMachine._(
        state: SyncRecoveryState.activationPending,
        reason: SyncRecoveryReason.none,
        highestSeenGeneration: highestSeenGeneration,
        pendingActivationGeneration: pendingActivationGeneration,
        pendingActivationSessionId: pendingActivationSessionId,
      ).._consumedSessions.addAll(consumedSessionIds);
    }
    if (hasActiveMarker && activeKeyReadable) {
      return SyncRecoveryStateMachine._(
        state: SyncRecoveryState.active,
        reason: SyncRecoveryReason.none,
        highestSeenGeneration: highestSeenGeneration,
      ).._consumedSessions.addAll(consumedSessionIds);
    }
    if (hasActiveMarker && !activeKeyReadable) {
      return SyncRecoveryStateMachine._(
        state: SyncRecoveryState.recoveryRequired,
        reason: SyncRecoveryReason.activeKeyUnavailable,
        highestSeenGeneration: highestSeenGeneration,
      ).._consumedSessions.addAll(consumedSessionIds);
    }
    if (remoteEncryptedStatePresent) {
      return SyncRecoveryStateMachine._(
        state: SyncRecoveryState.recoveryRequired,
        reason: SyncRecoveryReason.remoteStateWithoutKey,
        highestSeenGeneration: highestSeenGeneration,
      ).._consumedSessions.addAll(consumedSessionIds);
    }
    return SyncRecoveryStateMachine._(
      state: SyncRecoveryState.freshLocal,
      reason: SyncRecoveryReason.none,
      highestSeenGeneration: highestSeenGeneration,
    ).._consumedSessions.addAll(consumedSessionIds);
  }

  SyncRecoveryState state;
  SyncRecoveryReason reason;
  int highestSeenGeneration;
  int? pendingActivationGeneration;
  String? pendingActivationSessionId;
  final Set<String> _consumedSessions = <String>{};

  Set<String> get consumedSessionIds => Set.unmodifiable(_consumedSessions);

  bool get canWriteEncryptedState => state == SyncRecoveryState.active;

  void beginRecovery(SyncRecoveryProofKind proofKind) {
    if (state != SyncRecoveryState.recoveryRequired ||
        proofKind == SyncRecoveryProofKind.authenticatedSession) {
      reason = SyncRecoveryReason.invalidProof;
      throw const SyncRecoveryTransitionRejected();
    }
    state = SyncRecoveryState.recoveryPending;
    reason = SyncRecoveryReason.none;
  }

  void acceptRecoveredGeneration({
    required String sessionId,
    required int generation,
    required DateTime expiresAt,
    required DateTime now,
  }) {
    if (state != SyncRecoveryState.recoveryPending ||
        !now.isBefore(expiresAt) ||
        _consumedSessions.contains(sessionId)) {
      reason = SyncRecoveryReason.expiredOrReplayed;
      throw const SyncRecoveryTransitionRejected();
    }
    if (generation < 1 || generation <= highestSeenGeneration) {
      reason = SyncRecoveryReason.staleGeneration;
      throw const SyncRecoveryTransitionRejected();
    }
    _consumedSessions.add(sessionId);
    highestSeenGeneration = generation;
    pendingActivationGeneration = generation;
    pendingActivationSessionId = sessionId;
    state = SyncRecoveryState.activationPending;
    reason = SyncRecoveryReason.none;
  }

  /// Marks a staged recovered key active only after its durable readback.
  ///
  /// Callers persist the pending generation, pending session, watermark, and
  /// consumed-session set atomically. A restart can then bootstrap directly
  /// into [SyncRecoveryState.activationPending] instead of weakening replay
  /// protection by rolling those values back.
  void completeActivation({required bool activeKeyDurable}) {
    if (state != SyncRecoveryState.activationPending ||
        !activeKeyDurable ||
        pendingActivationGeneration != highestSeenGeneration ||
        pendingActivationSessionId == null ||
        !_consumedSessions.contains(pendingActivationSessionId)) {
      reason = SyncRecoveryReason.activeKeyUnavailable;
      throw const SyncRecoveryTransitionRejected();
    }
    pendingActivationGeneration = null;
    pendingActivationSessionId = null;
    state = SyncRecoveryState.active;
    reason = SyncRecoveryReason.none;
  }

  void beginDestructiveReset() {
    pendingActivationGeneration = null;
    pendingActivationSessionId = null;
    state = SyncRecoveryState.destructiveResetPending;
    reason = SyncRecoveryReason.none;
  }

  void completeDestructiveReset({
    required bool oldCiphertextDeleted,
    required bool wrappersDeleted,
    required bool deviceRegistrationsDeleted,
  }) {
    if (state != SyncRecoveryState.destructiveResetPending ||
        !oldCiphertextDeleted ||
        !wrappersDeleted ||
        !deviceRegistrationsDeleted) {
      reason = SyncRecoveryReason.deletionIncomplete;
      throw const SyncRecoveryTransitionRejected();
    }
    highestSeenGeneration++;
    state = SyncRecoveryState.freshRootRequired;
    reason = SyncRecoveryReason.none;
  }

  bool canDecryptGeneration(int generation) =>
      generation >= 1 &&
      state == SyncRecoveryState.active &&
      generation <= highestSeenGeneration;
}
