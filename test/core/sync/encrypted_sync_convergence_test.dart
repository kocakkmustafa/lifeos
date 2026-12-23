import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';

void main() {
  EncryptedSyncCandidate candidate({
    required int updatedAtMs,
    required String deviceId,
    required int value,
  }) {
    final payload = <String, dynamic>{'id': 'record-1', 'value': value};
    final updatedAt = DateTime.fromMillisecondsSinceEpoch(
      updatedAtMs,
      isUtc: true,
    );
    return EncryptedSyncCandidate(
      row: <String, dynamic>{
        'id': 'record-1',
        'user_id': 'user-1',
        'updated_at': updatedAt.toIso8601String(),
        'device_id': deviceId,
        'content_hash': 'hash-$value',
      },
      version: EncryptedSyncVersion(
        updatedAt: updatedAt,
        deviceId: deviceId,
        payload: payload,
      ),
    );
  }

  group('encrypted sync deterministic ordering', () {
    test('newer timestamp wins', () {
      final older = candidate(updatedAtMs: 10, deviceId: 'device-z', value: 1);
      final newer = candidate(updatedAtMs: 11, deviceId: 'device-a', value: 2);

      expect(compareEncryptedSyncVersions(newer.version, older.version), 1);
      expect(compareEncryptedSyncVersions(older.version, newer.version), -1);
    });

    test('equal timestamp is broken by authoring device id', () {
      final deviceA = candidate(
        updatedAtMs: 10,
        deviceId: 'device-a',
        value: 9,
      );
      final deviceB = candidate(
        updatedAtMs: 10,
        deviceId: 'device-b',
        value: 1,
      );

      expect(compareEncryptedSyncVersions(deviceB.version, deviceA.version), 1);
      expect(
        compareEncryptedSyncVersions(deviceA.version, deviceB.version),
        -1,
      );
    });

    test('equal timestamp and device use canonical payload ordering', () {
      final low = candidate(updatedAtMs: 10, deviceId: 'device-a', value: 1);
      final high = candidate(updatedAtMs: 10, deviceId: 'device-a', value: 2);

      expect(compareEncryptedSyncVersions(high.version, low.version), 1);
      expect(compareEncryptedSyncVersions(low.version, high.version), -1);
    });
  });

  group('EncryptedSyncConvergentWriter', () {
    test('both arrival orders converge to the same same-id winner', () async {
      final deviceA = candidate(
        updatedAtMs: 10,
        deviceId: 'device-a',
        value: 1,
      );
      final deviceB = candidate(
        updatedAtMs: 10,
        deviceId: 'device-b',
        value: 2,
      );

      final aThenB = _MemoryCasPort();
      final bThenA = _MemoryCasPort();
      final writerA = EncryptedSyncConvergentWriter(aThenB);
      final writerB = EncryptedSyncConvergentWriter(bThenA);

      await writerA.write(deviceA);
      await writerA.write(deviceB);
      await writerB.write(deviceB);
      await writerB.write(deviceA);

      expect(aThenB.current?.version.payload, deviceB.version.payload);
      expect(bThenA.current?.version.payload, deviceB.version.payload);
    });

    test(
      'stale ciphertext cannot overwrite a newer observed version',
      () async {
        final stale = candidate(
          updatedAtMs: 10,
          deviceId: 'device-z',
          value: 1,
        );
        final current = candidate(
          updatedAtMs: 11,
          deviceId: 'device-a',
          value: 2,
        );
        final port = _MemoryCasPort(initial: current);

        final outcome = await EncryptedSyncConvergentWriter(port).write(stale);

        expect(outcome, EncryptedSyncWriteOutcome.skipped);
        expect(port.current?.version.payload, current.version.payload);
        expect(port.replaceCalls, 0);
      },
    );

    test('an identical candidate is an accepted unchanged no-op', () async {
      final current = candidate(
        updatedAtMs: 10,
        deviceId: 'device-a',
        value: 1,
      );
      final port = _MemoryCasPort(initial: current);

      final outcome = await EncryptedSyncConvergentWriter(port).write(current);

      expect(outcome, EncryptedSyncWriteOutcome.unchanged);
      expect(port.replaceCalls, 0);
    });

    test(
      'CAS loss rereads and preserves a concurrently-written winner',
      () async {
        final original = candidate(
          updatedAtMs: 9,
          deviceId: 'device-a',
          value: 0,
        );
        final local = candidate(
          updatedAtMs: 10,
          deviceId: 'device-a',
          value: 1,
        );
        final concurrentWinner = candidate(
          updatedAtMs: 11,
          deviceId: 'device-b',
          value: 2,
        );
        final port = _MemoryCasPort(
          initial: original,
          replaceCollision: concurrentWinner,
        );

        final outcome = await EncryptedSyncConvergentWriter(port).write(local);

        expect(outcome, EncryptedSyncWriteOutcome.skipped);
        expect(port.current?.version.payload, concurrentWinner.version.payload);
        expect(port.readCalls, 2);
      },
    );

    test(
      'insert collision retries against the concurrently inserted row',
      () async {
        final local = candidate(
          updatedAtMs: 11,
          deviceId: 'device-b',
          value: 2,
        );
        final concurrentOlder = candidate(
          updatedAtMs: 10,
          deviceId: 'device-a',
          value: 1,
        );
        final port = _MemoryCasPort(insertCollision: concurrentOlder);

        final outcome = await EncryptedSyncConvergentWriter(port).write(local);

        expect(outcome, EncryptedSyncWriteOutcome.replaced);
        expect(port.current?.version.payload, local.version.payload);
        expect(port.readCalls, 2);
      },
    );

    test(
      'repeated CAS contention fails closed after the bounded attempts',
      () async {
        final original = candidate(
          updatedAtMs: 9,
          deviceId: 'device-a',
          value: 0,
        );
        final local = candidate(
          updatedAtMs: 11,
          deviceId: 'device-b',
          value: 2,
        );
        final port = _AlwaysContendedPort(original);

        expect(
          () =>
              EncryptedSyncConvergentWriter(port, maxAttempts: 3).write(local),
          throwsA(isA<EncryptedSyncContentionException>()),
        );
      },
    );
  });

  group('encrypted push cursor safety', () {
    for (final recordType in const ['tracker', 'entry', 'plan', 'tombstone']) {
      test(
        '$recordType skipped write does not advance the accepted cursor',
        () {
          const initial = EncryptedPushCursorState(maxAcceptedAtEpochMs: 100);

          final next = initial.record(
            candidateUpdatedAtEpochMs: 200,
            outcome: EncryptedSyncWriteOutcome.skipped,
          );

          expect(next.maxAcceptedAtEpochMs, 100);
          expect(next.hadSkippedWrite, isTrue);
        },
      );
    }

    test('inserted, replaced, and unchanged writes advance normally', () {
      var state = const EncryptedPushCursorState(maxAcceptedAtEpochMs: 100);

      state = state.record(
        candidateUpdatedAtEpochMs: 200,
        outcome: EncryptedSyncWriteOutcome.inserted,
      );
      state = state.record(
        candidateUpdatedAtEpochMs: 300,
        outcome: EncryptedSyncWriteOutcome.replaced,
      );
      state = state.record(
        candidateUpdatedAtEpochMs: 400,
        outcome: EncryptedSyncWriteOutcome.unchanged,
      );

      expect(state.maxAcceptedAtEpochMs, 400);
      expect(state.hadSkippedWrite, isFalse);
    });

    test('a skipped CAS keeps the strict-pull window open for its winner', () {
      const previousCursor = 100;
      const unseenWinnerUpdatedAt = 200;
      final state =
          const EncryptedPushCursorState(
            maxAcceptedAtEpochMs: previousCursor,
          ).record(
            candidateUpdatedAtEpochMs: unseenWinnerUpdatedAt,
            outcome: EncryptedSyncWriteOutcome.skipped,
          );

      final nextCursor = encryptedSyncNextRunCursor(
        previousCursor: previousCursor,
        maxSeen: state.maxAcceptedAtEpochMs,
        wallClockNow: 500,
        hadSkippedWrite: state.hadSkippedWrite,
      );

      expect(nextCursor, previousCursor);
      expect(unseenWinnerUpdatedAt, greaterThan(nextCursor));
    });

    test(
      'a run without skips retains the existing max-seen/wall-clock policy',
      () {
        expect(
          encryptedSyncNextRunCursor(
            previousCursor: 100,
            maxSeen: 300,
            wallClockNow: 250,
            hadSkippedWrite: false,
          ),
          300,
        );
        expect(
          encryptedSyncNextRunCursor(
            previousCursor: 100,
            maxSeen: 200,
            wallClockNow: 250,
            hadSkippedWrite: false,
          ),
          250,
        );
      },
    );
  });
}

class _MemoryCasPort implements EncryptedSyncCasPort {
  _MemoryCasPort({
    EncryptedSyncCandidate? initial,
    this.insertCollision,
    this.replaceCollision,
  }) : current = initial;

  EncryptedSyncCandidate? current;
  EncryptedSyncCandidate? insertCollision;
  EncryptedSyncCandidate? replaceCollision;
  int readCalls = 0;
  int replaceCalls = 0;

  @override
  Future<EncryptedSyncCandidate?> readCurrent(
    EncryptedSyncCandidate candidate,
  ) async {
    readCalls++;
    return current;
  }

  @override
  Future<bool> insertIfAbsent(EncryptedSyncCandidate candidate) async {
    if (insertCollision != null) {
      current = insertCollision;
      insertCollision = null;
      return false;
    }
    if (current != null) return false;
    current = candidate;
    return true;
  }

  @override
  Future<bool> replaceIfUnchanged({
    required EncryptedSyncCandidate observed,
    required EncryptedSyncCandidate replacement,
  }) async {
    replaceCalls++;
    if (replaceCollision != null) {
      current = replaceCollision;
      replaceCollision = null;
      return false;
    }
    if (!identical(current, observed)) return false;
    current = replacement;
    return true;
  }
}

class _AlwaysContendedPort implements EncryptedSyncCasPort {
  _AlwaysContendedPort(this.current);

  EncryptedSyncCandidate current;

  @override
  Future<EncryptedSyncCandidate> readCurrent(
    EncryptedSyncCandidate candidate,
  ) async => current;

  @override
  Future<bool> insertIfAbsent(EncryptedSyncCandidate candidate) async => false;

  @override
  Future<bool> replaceIfUnchanged({
    required EncryptedSyncCandidate observed,
    required EncryptedSyncCandidate replacement,
  }) async => false;
}
