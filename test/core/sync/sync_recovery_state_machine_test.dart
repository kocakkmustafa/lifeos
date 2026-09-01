import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/sync/sync_recovery_state_machine.dart';

void main() {
  final now = DateTime.utc(2026, 8, 31, 12);

  test(
    'KR-RED-01 remote encrypted rows without local marker require recovery',
    () {
      final machine = SyncRecoveryStateMachine.bootstrap(
        hasActiveMarker: false,
        activeKeyReadable: false,
        remoteEncryptedStatePresent: true,
      );
      expect(machine.state, SyncRecoveryState.recoveryRequired);
      expect(machine.canWriteEncryptedState, isFalse);
    },
  );

  test('KR-RED-02 marker/key mismatch blocks writes without minting', () {
    final machine = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: true,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
    );
    expect(machine.state, SyncRecoveryState.recoveryRequired);
    expect(machine.reason, SyncRecoveryReason.activeKeyUnavailable);
    expect(machine.canWriteEncryptedState, isFalse);
  });

  test(
    'only pairing or kit proof enters recovery pending; auth alone cannot',
    () {
      final machine = SyncRecoveryStateMachine.bootstrap(
        hasActiveMarker: false,
        activeKeyReadable: false,
        remoteEncryptedStatePresent: true,
      );
      expect(
        () => machine.beginRecovery(SyncRecoveryProofKind.authenticatedSession),
        throwsA(isA<SyncRecoveryTransitionRejected>()),
      );
      expect(machine.state, SyncRecoveryState.recoveryRequired);
      machine.beginRecovery(SyncRecoveryProofKind.offlineKit);
      expect(machine.state, SyncRecoveryState.recoveryPending);
    },
  );

  test('KR-RED-04 session is single use and expiry is fail closed', () {
    final machine = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
    )..beginRecovery(SyncRecoveryProofKind.pairedDevice);

    machine.acceptRecoveredGeneration(
      sessionId: 'one-time',
      generation: 4,
      expiresAt: now.add(const Duration(minutes: 1)),
      now: now,
    );
    expect(machine.state, SyncRecoveryState.activationPending);
    expect(
      () => machine.acceptRecoveredGeneration(
        sessionId: 'one-time',
        generation: 4,
        expiresAt: now.add(const Duration(minutes: 1)),
        now: now,
      ),
      throwsA(isA<SyncRecoveryTransitionRejected>()),
    );

    final afterRestart = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
      consumedSessionIds: machine.consumedSessionIds,
    )..beginRecovery(SyncRecoveryProofKind.pairedDevice);
    expect(
      () => afterRestart.acceptRecoveredGeneration(
        sessionId: 'one-time',
        generation: 5,
        expiresAt: now.add(const Duration(minutes: 1)),
        now: now,
      ),
      throwsA(isA<SyncRecoveryTransitionRejected>()),
    );

    final expired = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
    )..beginRecovery(SyncRecoveryProofKind.pairedDevice);
    expect(
      () => expired.acceptRecoveredGeneration(
        sessionId: 'expired',
        generation: 4,
        expiresAt: now.subtract(const Duration(seconds: 1)),
        now: now,
      ),
      throwsA(isA<SyncRecoveryTransitionRejected>()),
    );
  });

  test(
    'KR-RED-11 replayed lower/equal generation cannot replace watermark',
    () {
      final machine = SyncRecoveryStateMachine.bootstrap(
        hasActiveMarker: false,
        activeKeyReadable: false,
        remoteEncryptedStatePresent: true,
        highestSeenGeneration: 8,
      )..beginRecovery(SyncRecoveryProofKind.offlineKit);
      for (final generation in [7, 8]) {
        expect(
          () => machine.acceptRecoveredGeneration(
            sessionId: 'session-$generation',
            generation: generation,
            expiresAt: now.add(const Duration(minutes: 1)),
            now: now,
          ),
          throwsA(isA<SyncRecoveryTransitionRejected>()),
        );
      }
      expect(machine.highestSeenGeneration, 8);
    },
  );

  test(
    'KR-RED-25 destructive reset is separate and old domain stays unreadable',
    () {
      final machine = SyncRecoveryStateMachine.bootstrap(
        hasActiveMarker: true,
        activeKeyReadable: true,
        remoteEncryptedStatePresent: true,
        highestSeenGeneration: 2,
      );
      machine.beginDestructiveReset();
      expect(machine.state, SyncRecoveryState.destructiveResetPending);
      expect(machine.canWriteEncryptedState, isFalse);
      expect(
        () => machine.completeDestructiveReset(
          oldCiphertextDeleted: false,
          wrappersDeleted: true,
          deviceRegistrationsDeleted: true,
        ),
        throwsA(isA<SyncRecoveryTransitionRejected>()),
      );
      machine.completeDestructiveReset(
        oldCiphertextDeleted: true,
        wrappersDeleted: true,
        deviceRegistrationsDeleted: true,
      );
      expect(machine.state, SyncRecoveryState.freshRootRequired);
      expect(machine.highestSeenGeneration, 3);
      expect(machine.canDecryptGeneration(2), isFalse);
    },
  );

  test('F2 generation zero and negatives are never decryptable', () {
    final active = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: true,
      activeKeyReadable: true,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 3,
    );
    final recovery = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 3,
    );
    final reset = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: true,
      activeKeyReadable: true,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 3,
    )..beginDestructiveReset();
    final restart = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: true,
      activeKeyReadable: true,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: active.highestSeenGeneration,
      consumedSessionIds: active.consumedSessionIds,
    );

    for (final machine in [active, recovery, reset, restart]) {
      expect(machine.canDecryptGeneration(0), isFalse);
      expect(machine.canDecryptGeneration(-1), isFalse);
      expect(machine.canDecryptGeneration(-999), isFalse);
    }
  });

  test(
    'generation-domain persisted negative watermark fails closed at bootstrap',
    () {
      for (final fixture
          in <({bool marker, bool key, bool remote, bool restart})>[
            (marker: true, key: true, remote: true, restart: false),
            (marker: false, key: false, remote: true, restart: false),
            (marker: true, key: false, remote: true, restart: true),
            (marker: false, key: false, remote: false, restart: true),
          ]) {
        expect(
          () => SyncRecoveryStateMachine.bootstrap(
            hasActiveMarker: fixture.marker,
            activeKeyReadable: fixture.key,
            remoteEncryptedStatePresent: fixture.remote,
            highestSeenGeneration: -1,
            consumedSessionIds: fixture.restart ? {'persisted-session'} : {},
          ),
          throwsA(
            isA<SyncRecoveryTransitionRejected>().having(
              (error) => error.toString(),
              'generic fail-closed error',
              'SyncRecoveryTransitionRejected',
            ),
          ),
        );
      }
    },
  );

  test(
    'generation-domain recovery never accepts zero or negative generation',
    () {
      for (final generation in [0, -1, -999]) {
        final machine = SyncRecoveryStateMachine.bootstrap(
          hasActiveMarker: false,
          activeKeyReadable: false,
          remoteEncryptedStatePresent: true,
          highestSeenGeneration: 0,
        )..beginRecovery(SyncRecoveryProofKind.offlineKit);

        expect(
          () => machine.acceptRecoveredGeneration(
            sessionId: 'invalid-generation-$generation',
            generation: generation,
            expiresAt: now.add(const Duration(minutes: 1)),
            now: now,
          ),
          throwsA(isA<SyncRecoveryTransitionRejected>()),
        );
        expect(machine.state, SyncRecoveryState.recoveryPending);
        expect(machine.highestSeenGeneration, 0);
        expect(machine.consumedSessionIds, isEmpty);
        expect(machine.reason, SyncRecoveryReason.staleGeneration);
      }
    },
  );

  test(
    'accepted recovery persists a resumable pending activation across restart',
    () {
      final accepted = SyncRecoveryStateMachine.bootstrap(
        hasActiveMarker: false,
        activeKeyReadable: false,
        remoteEncryptedStatePresent: true,
      )..beginRecovery(SyncRecoveryProofKind.offlineKit);

      accepted.acceptRecoveredGeneration(
        sessionId: 'durable-pending',
        generation: 4,
        expiresAt: now.add(const Duration(minutes: 1)),
        now: now,
      );
      expect(accepted.state, SyncRecoveryState.activationPending);
      expect(accepted.pendingActivationGeneration, 4);
      expect(accepted.pendingActivationSessionId, 'durable-pending');
      expect(accepted.canDecryptGeneration(4), isFalse);

      final afterCrash = SyncRecoveryStateMachine.bootstrap(
        hasActiveMarker: false,
        activeKeyReadable: false,
        remoteEncryptedStatePresent: true,
        highestSeenGeneration: accepted.highestSeenGeneration,
        consumedSessionIds: accepted.consumedSessionIds,
        pendingActivationGeneration: accepted.pendingActivationGeneration,
        pendingActivationSessionId: accepted.pendingActivationSessionId,
      );
      expect(afterCrash.state, SyncRecoveryState.activationPending);
      expect(afterCrash.highestSeenGeneration, 4);
      expect(afterCrash.consumedSessionIds, {'durable-pending'});
      expect(afterCrash.canDecryptGeneration(4), isFalse);
      expect(
        () => afterCrash.acceptRecoveredGeneration(
          sessionId: 'durable-pending',
          generation: 4,
          expiresAt: now.add(const Duration(minutes: 1)),
          now: now,
        ),
        throwsA(isA<SyncRecoveryTransitionRejected>()),
      );
      expect(afterCrash.state, SyncRecoveryState.activationPending);
      expect(afterCrash.highestSeenGeneration, 4);

      expect(
        () => afterCrash.completeActivation(activeKeyDurable: false),
        throwsA(isA<SyncRecoveryTransitionRejected>()),
      );
      expect(afterCrash.state, SyncRecoveryState.activationPending);
      expect(afterCrash.pendingActivationGeneration, 4);

      afterCrash.completeActivation(activeKeyDurable: true);
      expect(afterCrash.state, SyncRecoveryState.active);
      expect(afterCrash.pendingActivationGeneration, isNull);
      expect(afterCrash.pendingActivationSessionId, isNull);
      expect(afterCrash.canDecryptGeneration(4), isTrue);
    },
  );

  test('inconsistent pending activation snapshot fails closed generically', () {
    for (final fixture
        in <
          ({
            int? generation,
            String? session,
            int watermark,
            Set<String> consumed,
          })
        >[
          (
            generation: 4,
            session: null,
            watermark: 4,
            consumed: {'durable-pending'},
          ),
          (
            generation: null,
            session: 'durable-pending',
            watermark: 4,
            consumed: {'durable-pending'},
          ),
          (
            generation: 4,
            session: 'durable-pending',
            watermark: 3,
            consumed: {'durable-pending'},
          ),
          (
            generation: 4,
            session: 'durable-pending',
            watermark: 4,
            consumed: {},
          ),
        ]) {
      expect(
        () => SyncRecoveryStateMachine.bootstrap(
          hasActiveMarker: false,
          activeKeyReadable: false,
          remoteEncryptedStatePresent: true,
          highestSeenGeneration: fixture.watermark,
          consumedSessionIds: fixture.consumed,
          pendingActivationGeneration: fixture.generation,
          pendingActivationSessionId: fixture.session,
        ),
        throwsA(
          isA<SyncRecoveryTransitionRejected>().having(
            (error) => error.toString(),
            'generic fail-closed error',
            'SyncRecoveryTransitionRejected',
          ),
        ),
      );
    }
  });

  test('only active is a key-bearing decryption state', () {
    final fresh = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: false,
      highestSeenGeneration: 4,
    );
    final active = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: true,
      activeKeyReadable: true,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 4,
    );
    final required = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: true,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 4,
    );
    final pending = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 4,
    )..beginRecovery(SyncRecoveryProofKind.offlineKit);
    final activation = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: false,
      activeKeyReadable: false,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 4,
      consumedSessionIds: {'pending'},
      pendingActivationGeneration: 4,
      pendingActivationSessionId: 'pending',
    );
    final reset = SyncRecoveryStateMachine.bootstrap(
      hasActiveMarker: true,
      activeKeyReadable: true,
      remoteEncryptedStatePresent: true,
      highestSeenGeneration: 4,
    )..beginDestructiveReset();
    final freshRoot =
        SyncRecoveryStateMachine.bootstrap(
            hasActiveMarker: true,
            activeKeyReadable: true,
            remoteEncryptedStatePresent: true,
            highestSeenGeneration: 4,
          )
          ..beginDestructiveReset()
          ..completeDestructiveReset(
            oldCiphertextDeleted: true,
            wrappersDeleted: true,
            deviceRegistrationsDeleted: true,
          );

    expect(active.canDecryptGeneration(4), isTrue);
    for (final machine in [
      fresh,
      required,
      pending,
      activation,
      reset,
      freshRoot,
    ]) {
      expect(machine.canDecryptGeneration(4), isFalse);
    }
  });
}
