// LIFEOS-P0-04 — sync conflict matrix (roadmap §9 item 4).
//
// ConflictResolver had NO test coverage before this file: nothing under test/
// referenced it, while it decides which version of a user's record survives
// when two devices edit the same row. A wrong answer here is silent data loss
// that looks like ordinary sync.
//
// These are domain-level tests on purpose. The resolver is pure — local entry,
// remote entry, last-sync watermark, device id in; a merged entry out — so
// every case below is deterministic and needs no network, no Supabase and no
// clock. Cases that genuinely require the network (partial failure mid-push,
// resumed transfer) are NOT simulated here and are listed at the bottom rather
// than left implied.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';

void main() {
  const deviceA = 'device-aaa';
  const deviceB = 'device-bbb'; // sorts AFTER deviceA

  final day = DateTime.utc(2026, 8, 19, 12);
  int ms(DateTime d) => d.millisecondsSinceEpoch;

  TrackerEntry entry({
    required int updatedAt,
    required String deviceId,
    double? value,
    String? note,
    bool isDeleted = false,
    DateTime? occurredAt,
  }) =>
      TrackerEntry(
        id: 'entry-1',
        trackerId: 'tracker-1',
        occurredAt: occurredAt ?? day,
        entryDate: occurredAt ?? day,
        valueNum: value,
        valueBool: null,
        valueText: null,
        note: note,
        meta: null,
        createdAtEpochMs: ms(day.subtract(const Duration(days: 30))),
        updatedAtEpochMs: updatedAt,
        deviceId: deviceId,
        isDeleted: isDeleted,
      );

  ResolutionResult resolve({
    required TrackerEntry local,
    required TrackerEntry remote,
    required int lastSync,
    String localDeviceId = deviceA,
    bool remoteDeleted = false,
  }) =>
      ConflictResolver().resolveEntry(
        local: local,
        remote: remote,
        lastSyncedAtEpochMs: lastSync,
        localDeviceId: localDeviceId,
        remoteDeleted: remoteDeleted,
      );

  group('same record edited on two devices', () {
    test('the newer edit wins', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(
            updatedAt: ms(day.add(const Duration(hours: 1))),
            deviceId: deviceB,
            value: 20),
        lastSync: lastSync,
      );
      expect(result.merged.valueNum, 20);
    });

    test('the older edit loses', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(
            updatedAt: ms(day.add(const Duration(hours: 1))),
            deviceId: deviceA,
            value: 10),
        remote: entry(updatedAt: ms(day), deviceId: deviceB, value: 20),
        lastSync: lastSync,
      );
      expect(result.merged.valueNum, 10);
    });
  });

  group('exact timestamp tie', () {
    test('is broken deterministically by device id', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(updatedAt: ms(day), deviceId: deviceB, value: 20),
        lastSync: lastSync,
      );
      expect(result.merged.valueNum, 20,
          reason: 'the higher device id must win, and consistently');
    });

    test('BOTH devices reach the SAME answer (convergence)', () {
      // The property that matters in a distributed tiebreak. If the rule is
      // not symmetric, device A keeps its value, device B keeps its own, each
      // believes it has resolved the conflict, and they never agree again —
      // permanent divergence that no later sync repairs.
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final onA = entry(updatedAt: ms(day), deviceId: deviceA, value: 10);
      final onB = entry(updatedAt: ms(day), deviceId: deviceB, value: 20);

      final fromA = resolve(
          local: onA, remote: onB, lastSync: lastSync, localDeviceId: deviceA);
      final fromB = resolve(
          local: onB, remote: onA, lastSync: lastSync, localDeviceId: deviceB);

      expect(fromA.merged.valueNum, fromB.merged.valueNum,
          reason: 'the two devices resolved the same tie differently and will '
              'stay out of sync forever');
    });
  });

  group('clock skew', () {
    test('a device 24h AHEAD wins under last-write-wins — recorded, not hidden',
        () {
      // This is what the current rule does, stated plainly rather than
      // asserted as desirable. A phone with a badly set clock overwrites
      // correct data from every other device, and keeps doing so for 24h.
      // Fixing it needs a server-assigned timestamp or a vector clock, which
      // is a design change, not a test change. Locking the behaviour here so
      // the day it changes, it changes deliberately.
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(
            updatedAt: ms(day.add(const Duration(hours: 24))),
            deviceId: deviceB,
            value: 999),
        lastSync: lastSync,
      );
      expect(result.merged.valueNum, 999);
    });

    test('a device 24h BEHIND loses', () {
      final lastSync = ms(day.subtract(const Duration(days: 3)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(
            updatedAt: ms(day.subtract(const Duration(hours: 24))),
            deviceId: deviceB,
            value: 999),
        lastSync: lastSync,
      );
      expect(result.merged.valueNum, 10);
    });
  });

  test('a DST boundary cannot shift the record\'s moment', () {
    // Timestamps are absolute epoch milliseconds, so a wall-clock jump has
    // nothing to act on. Locked here because the day someone stores local
    // wall-clock instead, this is how it would show up.
    final dstMoment = DateTime.utc(2026, 3, 29, 1, 30);
    final lastSync = ms(day.subtract(const Duration(days: 2)));
    final result = resolve(
      local: entry(
          updatedAt: ms(day), deviceId: deviceA, value: 1, occurredAt: dstMoment),
      remote: entry(
          updatedAt: ms(day.add(const Duration(hours: 1))),
          deviceId: deviceB,
          value: 2,
          occurredAt: dstMoment),
      lastSync: lastSync,
    );
    expect(result.merged.occurredAt.toUtc(), dstMoment);
  });

  group('deletion', () {
    test('a remote delete beats a local edit', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(
            updatedAt: ms(day.subtract(const Duration(hours: 5))),
            deviceId: deviceB,
            isDeleted: true),
        lastSync: lastSync,
        remoteDeleted: true,
      );
      expect(result.strategy, 'delete-wins');
      expect(result.merged.isDeleted, isTrue,
          reason: 'a record the user deleted came back as a live row');
    });

    test('a local delete beats a remote edit', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, isDeleted: true),
        remote: entry(
            updatedAt: ms(day.add(const Duration(hours: 5))),
            deviceId: deviceB,
            value: 99),
        lastSync: lastSync,
      );
      expect(result.strategy, 'delete-wins');
      expect(result.merged.isDeleted, isTrue);
    });

    test('a one-sided delete is flagged for review', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(updatedAt: ms(day), deviceId: deviceB, isDeleted: true),
        lastSync: lastSync,
        remoteDeleted: true,
      );
      expect(result.needsReview, isTrue,
          reason: 'one device deleting while another edited is exactly the '
              'case a user should be able to see and undo');
    });
  });

  test('after a reinstall the pulled copy does not fight the server', () {
    // Fresh install: nothing has ever synced, so the watermark is 0 and the
    // local row is whatever was just pulled. It must not be treated as a
    // competing local edit.
    final result = resolve(
      local: entry(
          updatedAt: ms(day.subtract(const Duration(days: 10))),
          deviceId: deviceA,
          value: 5),
      remote: entry(updatedAt: ms(day), deviceId: deviceB, value: 42),
      lastSync: 0,
    );
    expect(result.merged.valueNum, 42);
  });

  test('a week offline still resolves by recency, not by who syncs first', () {
    // Local edited 6 days ago and only reconnects now; remote edited
    // yesterday. Both are newer than the week-old watermark, so both are
    // live edits and the newer one wins — "whoever reconnects first" must
    // NOT be the deciding factor.
    final lastSync = ms(day.subtract(const Duration(days: 7)));
    final result = resolve(
      local: entry(
          updatedAt: ms(day.subtract(const Duration(days: 6))),
          deviceId: deviceA,
          value: 10),
      remote: entry(
          updatedAt: ms(day.subtract(const Duration(days: 1))),
          deviceId: deviceB,
          value: 20),
      lastSync: lastSync,
    );
    expect(result.merged.valueNum, 20);
  });

  test('a record from an older schema survives the round trip', () {
    // A device on an older build sends a map without the newer keys.
    // fromMap must fill them rather than throw, or one stale client breaks
    // sync for everyone sharing the account.
    final legacy = TrackerEntry.fromMap({
      'id': 'entry-1',
      'categoryId': 'tracker-1', // pre-rename key
      'dateEpochMs': ms(day), // pre-split date key
      'value': 7, // int, not double, and pre-rename
    });

    expect(legacy.trackerId, 'tracker-1');
    expect(legacy.valueNum, 7.0);
    expect(legacy.isDeleted, isFalse);
    expect(legacy.occurredAt.millisecondsSinceEpoch, ms(day));

    final lastSync = ms(day.subtract(const Duration(days: 2)));
    final result = resolve(
      local: legacy,
      remote: entry(
          updatedAt: ms(day.add(const Duration(hours: 1))),
          deviceId: deviceB,
          value: 20),
      lastSync: lastSync,
    );
    expect(result.merged.valueNum, 20);
  });

  // NOT COVERED HERE, deliberately, so the gap stays visible:
  //   * partial network failure mid-push and resume — needs a fault-injecting
  //     transport around the real Supabase client, not this pure resolver;
  //   * end-to-end two-device convergence through the actual server — belongs
  //     with the synthetic monitor, where a real round trip exists to observe.
}
