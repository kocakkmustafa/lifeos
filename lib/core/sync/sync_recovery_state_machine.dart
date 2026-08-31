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
  });

  factory SyncRecoveryStateMachine.bootstrap({
    required bool hasActiveMarker,
    required bool activeKeyReadable,
    required bool remoteEncryptedStatePresent,
    int highestSeenGeneration = 0,
    Set<String> consumedSessionIds = const {},
  }) {
    if (highestSeenGeneration < 0) {
      throw const SyncRecoveryTransitionRejected();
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
    state = SyncRecoveryState.activationPending;
    reason = SyncRecoveryReason.none;
  }

  void beginDestructiveReset() {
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
      state != SyncRecoveryState.freshRootRequired &&
      generation <= highestSeenGeneration;
}
