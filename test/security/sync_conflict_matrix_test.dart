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
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';

void main() {
  _syncServiceTiebreak();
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
  }) => TrackerEntry(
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
  }) => ConflictResolver().resolveEntry(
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
          value: 20,
        ),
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
          value: 10,
        ),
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
      expect(
        result.merged.valueNum,
        20,
        reason: 'the higher device id must win, and consistently',
      );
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
        local: onA,
        remote: onB,
        lastSync: lastSync,
        localDeviceId: deviceA,
      );
      final fromB = resolve(
        local: onB,
        remote: onA,
        lastSync: lastSync,
        localDeviceId: deviceB,
      );

      expect(
        fromA.merged.valueNum,
        fromB.merged.valueNum,
        reason:
            'the two devices resolved the same tie differently and will '
            'stay out of sync forever',
      );
    });

    test(
      'converges even when the local row was written by a THIRD device',
      () async {
        // The arrangement the first convergence test missed. resolveEntry sets
        // merged.deviceId = remote.deviceId whenever the remote side wins, so
        // after any sync the local row carries ANOTHER device's id — local.
        // deviceId == localDeviceId is a starting condition, not the steady
        // state. A tiebreak that compares the remote row against the RUNNING
        // MACHINE rather than against the local ROW therefore stops being
        // symmetric the moment a third device has touched the record.
        final lastSync = ms(day.subtract(const Duration(days: 2)));
        const deviceC = 'device-ccc';

        // Same record, same instant, last written by C — as each side holds it.
        final onA = entry(updatedAt: ms(day), deviceId: deviceC, value: 10);
        final onB = entry(updatedAt: ms(day), deviceId: deviceB, value: 20);

        final fromA = resolve(
          local: onA,
          remote: onB,
          lastSync: lastSync,
          localDeviceId: deviceA,
        );
        final fromB = resolve(
          local: onB,
          remote: onA,
          lastSync: lastSync,
          localDeviceId: deviceB,
        );

        expect(
          fromA.merged.valueNum,
          fromB.merged.valueNum,
          reason:
              'device A kept one value and device B another; both believe '
              'the conflict is resolved and no later sync repairs it',
        );
      },
    );
  });

  test(
    'converges in ALL FOUR device-id arrangements, including both-null',
    () async {
      // The fix for the third-device case fell back to the RUNNING device when
      // the local row had no device id — which quietly reintroduces the same
      // asymmetry when NEITHER row has one: each side compares against its own
      // machine, so each keeps its own row forever. Reachable through legacy
      // rows: TrackerEntry.fromMap yields deviceId null when the key is
      // absent, which is exactly what the older-schema test above builds.
      //
      // Note `local.deviceId ?? ''` does NOT fix it — with both ids empty the
      // rows are genuinely indistinguishable by device, so the tiebreak has to
      // fall through to something both sides compute identically AND that
      // differs between the two rows.
      final lastSync = ms(day.subtract(const Duration(days: 2)));

      for (final arrangement in <List<String?>>[
        [deviceA, deviceB], // both set
        [null, deviceB], // local unknown
        [deviceA, null], // remote unknown
        [null, null], // both unknown  <- the one that diverged
      ]) {
        final localDev = arrangement[0];
        final remoteDev = arrangement[1];

        final onA = TrackerEntry(
          id: 'entry-1',
          trackerId: 'tracker-1',
          occurredAt: day,
          entryDate: day,
          valueNum: 10,
          valueBool: null,
          valueText: null,
          note: null,
          meta: null,
          createdAtEpochMs: ms(day),
          updatedAtEpochMs: ms(day),
          deviceId: localDev,
          isDeleted: false,
        );
        final onB = TrackerEntry(
          id: 'entry-1',
          trackerId: 'tracker-1',
          occurredAt: day,
          entryDate: day,
          valueNum: 20,
          valueBool: null,
          valueText: null,
          note: null,
          meta: null,
          createdAtEpochMs: ms(day),
          updatedAtEpochMs: ms(day),
          deviceId: remoteDev,
          isDeleted: false,
        );

        final fromA = resolve(
          local: onA,
          remote: onB,
          lastSync: lastSync,
          localDeviceId: deviceA,
        );
        final fromB = resolve(
          local: onB,
          remote: onA,
          lastSync: lastSync,
          localDeviceId: deviceB,
        );

        expect(
          fromA.merged.valueNum,
          fromB.merged.valueNum,
          reason:
              'arrangement local=$localDev remote=$remoteDev diverged: '
              'A kept ${fromA.merged.valueNum}, B kept '
              '${fromB.merged.valueNum}',
        );
      }
    },
  );

  test('conflicting meta keys merge to the same result on both devices', () {
    // Independent of the tiebreak, same divergence class one layer up:
    // `addAll(local)` then `addAll(remote)` looks neutral and is not, because
    // "remote" is a different row on each device. Only `tags` was safe (a
    // sorted union); every other meta key resolved differently on A and B.
    final lastSync = ms(day.subtract(const Duration(days: 2)));

    TrackerEntry withMeta(Map<String, dynamic> meta, double v, String dev) =>
        TrackerEntry(
          id: 'entry-1',
          trackerId: 'tracker-1',
          occurredAt: day,
          entryDate: day,
          valueNum: v,
          valueBool: null,
          valueText: null,
          note: null,
          meta: meta,
          createdAtEpochMs: ms(day),
          updatedAtEpochMs: ms(day),
          deviceId: dev,
          isDeleted: false,
        );

    final onA = withMeta({'source': 'A', 'only_a': 1}, 10, deviceA);
    final onB = withMeta({'source': 'B', 'only_b': 2}, 20, deviceB);

    final fromA = resolve(
      local: onA,
      remote: onB,
      lastSync: lastSync,
      localDeviceId: deviceA,
    );
    final fromB = resolve(
      local: onB,
      remote: onA,
      lastSync: lastSync,
      localDeviceId: deviceB,
    );

    expect(
      fromA.merged.meta?['source'],
      fromB.merged.meta?['source'],
      reason:
          'the two devices merged the same pair of records into '
          'different meta and stay that way',
    );
    // Keys only one side had must not be lost — a symmetric rule must not
    // become a lossy one. They are no longer joined into the winner: a join
    // cannot tell a key the other side never had from one it removed, so every
    // removed tag came back. The winner stays whole and the losing version
    // stays complete in the audit, on both devices, flagged for review.
    for (final result in [fromA, fromB]) {
      expect(result.merged.meta, {'source': 'B', 'only_b': 2});
      expect(result.needsReview, isTrue);
    }
    expect(fromA.audit?.localSnapshot['meta'], {'source': 'A', 'only_a': 1});
    expect(fromB.audit?.remoteSnapshot['meta'], {'source': 'A', 'only_a': 1});
  });

  group('clock skew', () {
    test(
      'a device 24h AHEAD wins under last-write-wins — recorded, not hidden',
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
            value: 999,
          ),
          lastSync: lastSync,
        );
        expect(result.merged.valueNum, 999);
      },
    );

    test('a device 24h BEHIND loses', () {
      final lastSync = ms(day.subtract(const Duration(days: 3)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(
          updatedAt: ms(day.subtract(const Duration(hours: 24))),
          deviceId: deviceB,
          value: 999,
        ),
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
        updatedAt: ms(day),
        deviceId: deviceA,
        value: 1,
        occurredAt: dstMoment,
      ),
      remote: entry(
        updatedAt: ms(day.add(const Duration(hours: 1))),
        deviceId: deviceB,
        value: 2,
        occurredAt: dstMoment,
      ),
      lastSync: lastSync,
    );
    expect(result.merged.occurredAt.toUtc(), dstMoment);
  });

  group('deletion', () {
    // The two tests below expected the deletion to win whatever the times
    // were. That lost a later edit or an undo, and the server, which orders
    // by time, kept the live version: the devices could end up apart. The
    // later version counts now, and the deletion stays in the audit.
    test('a remote delete does not beat a LATER local edit', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(
          updatedAt: ms(day.subtract(const Duration(hours: 5))),
          deviceId: deviceB,
          isDeleted: true,
        ),
        lastSync: lastSync,
        remoteDeleted: true,
      );
      expect(result.merged.isDeleted, isFalse);
      expect(result.merged.valueNum, 10);
      expect(result.needsReview, isTrue);
      expect(result.audit?.remoteSnapshot['isDeleted'], isTrue);
    });

    test('a remote delete beats an OLDER local edit', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(
          updatedAt: ms(day.add(const Duration(hours: 5))),
          deviceId: deviceB,
          isDeleted: true,
        ),
        lastSync: lastSync,
        remoteDeleted: true,
      );
      expect(result.strategy, 'delete-wins');
      expect(
        result.merged.isDeleted,
        isTrue,
        reason: 'a record the user deleted came back as a live row',
      );
      expect(result.needsReview, isTrue);
      expect(result.audit?.localSnapshot['valueNum'], 10);
    });

    test('a local delete does not beat a LATER remote edit', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, isDeleted: true),
        remote: entry(
          updatedAt: ms(day.add(const Duration(hours: 5))),
          deviceId: deviceB,
          value: 99,
        ),
        lastSync: lastSync,
      );
      expect(result.merged.isDeleted, isFalse);
      expect(result.merged.valueNum, 99);
      expect(result.needsReview, isTrue);
      expect(result.audit?.localSnapshot['isDeleted'], isTrue);
    });

    test('a local delete beats an OLDER remote edit', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, isDeleted: true),
        remote: entry(
          updatedAt: ms(day.subtract(const Duration(hours: 5))),
          deviceId: deviceB,
          value: 99,
        ),
        lastSync: lastSync,
      );
      expect(result.strategy, 'delete-wins');
      expect(result.merged.isDeleted, isTrue);
      expect(result.needsReview, isTrue);
      expect(result.audit?.remoteSnapshot['valueNum'], 99);
    });

    test('a one-sided delete is flagged for review', () {
      final lastSync = ms(day.subtract(const Duration(days: 2)));
      final result = resolve(
        local: entry(updatedAt: ms(day), deviceId: deviceA, value: 10),
        remote: entry(updatedAt: ms(day), deviceId: deviceB, isDeleted: true),
        lastSync: lastSync,
        remoteDeleted: true,
      );
      expect(
        result.needsReview,
        isTrue,
        reason:
            'one device deleting while another edited is exactly the '
            'case a user should be able to see and undo',
      );
    });
  });

  test('after a reinstall the server value wins — but every row is flagged', () {
    // Fresh install: nothing has ever synced, so the watermark is 0 and the
    // local row is whatever was just pulled.
    //
    // An earlier version of this test claimed the pulled copy "must not be
    // treated as a competing local edit" and asserted only the value, so it
    // passed while its own stated property was false. With lastSync = 0 every
    // local row IS fresh by definition, so each differing field is recorded as
    // a conflict and the result comes back needsReview. The value is right;
    // the flag is noise. Asserted as it BEHAVES so the claim and the code
    // agree, with the consequence named rather than hidden: after a reinstall
    // the user is shown a review prompt for every row that differs, which is
    // a P1 UX problem and not a correctness one.
    final result = resolve(
      local: entry(
        updatedAt: ms(day.subtract(const Duration(days: 10))),
        deviceId: deviceA,
        value: 5,
      ),
      remote: entry(updatedAt: ms(day), deviceId: deviceB, value: 42),
      lastSync: 0,
    );
    expect(result.merged.valueNum, 42);
    expect(
      result.needsReview,
      isTrue,
      reason:
          'documents the current behaviour: a zero watermark makes every '
          'pulled row look like a live local edit. If this ever becomes '
          'false, the reinstall path changed and someone should say so.',
    );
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
        value: 10,
      ),
      remote: entry(
        updatedAt: ms(day.subtract(const Duration(days: 1))),
        deviceId: deviceB,
        value: 20,
      ),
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
        value: 20,
      ),
      lastSync: lastSync,
    );
    expect(result.merged.valueNum, 20);
  });

  // WEAK BY CONSTRUCTION, named rather than left for the next reader to
  // discover: replacing resolveEntry with "always keep local" still passes
  // `the older edit loses`, `a device 24h BEHIND loses` and `a DST boundary
  // cannot shift the record's moment` — in all three, keeping local happens to
  // be the right answer, so they cannot tell the resolver from a no-op. They
  // are kept because each is the mirror of a test that DOES fail under that
  // sabotage, and a rule is only pinned when both directions are asserted.
  //
  // NOT COVERED HERE, deliberately, so the gap stays visible:
  //   * partial network failure mid-push and resume — needs a fault-injecting
  //     transport around the real Supabase client, not this pure resolver;
  //   * end-to-end two-device convergence through the actual server — belongs
  //     with the synthetic monitor, where a real round trip exists to observe.
}

// ── SyncService's own tiebreak ──────────────────────────────────────────────
// ConflictResolver is not the only place that ranks two versions of a row.
// SyncService._isRemoteNewer decides the same thing on the paths that do NOT
// go through the resolver (the "no real conflict, just take the newer one"
// shortcut), and it carried the same defect: four call sites passed the
// RUNNING device's id where the local ROW's authoring device belongs.
//
// SCOPE, stated so it is not overread: these tests cover the FUNCTION's
// symmetry, which is what makes convergence possible. They do NOT cover the
// four call sites now passing `local.deviceId ?? localDeviceId` — those sit
// inside private pull paths that need a mocked Supabase client to reach, and
// the equivalent end-to-end behaviour is covered by the ConflictResolver
// third-device test above. The call-site change itself is verified by
// inspection only.
void _syncServiceTiebreak() {
  group('SyncService tiebreak', () {
    const deviceA = 'device-aaa';
    const deviceB = 'device-bbb';
    const deviceC = 'device-ccc';
    const t = 1000;

    test('recency still decides when the timestamps differ', () {
      const l = {'id': 'e1', 'valueNum': 10};
      const r = {'id': 'e1', 'valueNum': 20};
      expect(
        SyncService.isRemoteNewerForTesting(
          t + 1,
          t,
          deviceB,
          deviceA,
          localContent: l,
          remoteContent: r,
        ),
        isTrue,
      );
      expect(
        SyncService.isRemoteNewerForTesting(
          t - 1,
          t,
          deviceB,
          deviceA,
          localContent: l,
          remoteContent: r,
        ),
        isFalse,
      );
    });

    test('a tie converges: both devices choose the same row', () {
      // Row last written by C, held on A and on B. Each side asks the same
      // question from its own perspective; the answers must agree, or the two
      // devices keep different data forever.
      const rowC = {'id': 'e1', 'valueNum': 10};
      const rowB = {'id': 'e1', 'valueNum': 20};
      final aTakesRemote = SyncService.isRemoteNewerForTesting(
        t,
        t,
        deviceB,
        deviceC,
        localContent: rowC,
        remoteContent: rowB,
      );
      final bTakesRemote = SyncService.isRemoteNewerForTesting(
        t,
        t,
        deviceC,
        deviceB,
        localContent: rowB,
        remoteContent: rowC,
      );

      expect(
        aTakesRemote && bTakesRemote,
        isFalse,
        reason:
            'both sides took the other\'s row — they swapped rather '
            'than converged',
      );
      expect(
        aTakesRemote || bTakesRemote,
        isTrue,
        reason:
            'neither side took the other\'s row — each kept its own and '
            'they will never agree',
      );
    });

    test('a tie with NO device ids on either side still converges', () {
      // Both rows missing a device id is reachable through legacy records
      // (TrackerEntry.fromMap yields null when the key is absent). With no
      // device to compare, the rule must fall through to something that
      // differs BETWEEN THE ROWS and is computed identically on both — not to
      // the running machine, which is different on each side by definition.
      final localRow = {'id': 'e1', 'valueNum': 10};
      final remoteRow = {'id': 'e1', 'valueNum': 20};

      final aTakesRemote = SyncService.isRemoteNewerForTesting(
        t,
        t,
        null,
        '',
        localContent: localRow,
        remoteContent: remoteRow,
      );
      final bTakesRemote = SyncService.isRemoteNewerForTesting(
        t,
        t,
        null,
        '',
        localContent: remoteRow,
        remoteContent: localRow,
      );

      expect(
        aTakesRemote && bTakesRemote,
        isFalse,
        reason: 'both sides took the other\'s row — they swapped',
      );
      expect(
        aTakesRemote || bTakesRemote,
        isTrue,
        reason:
            'neither side took the other\'s row — each kept its own and '
            'they will never agree',
      );
    });

    test('nested map ordering cannot change the winner either', () {
      // Sorting only TOP-LEVEL keys is not enough: Dart renders a Map in
      // INSERTION order, so a nested `meta` serialised differently on two
      // devices produced different keys for the same record — reintroducing
      // the divergence one level down. The encoder sorts recursively.
      final a = {
        'id': 'e1',
        'meta': {'a': 1, 'b': 2},
      };
      final b = {
        'id': 'e1',
        'meta': {'b': 2, 'a': 1},
      };
      expect(syncContentKeyFromMap(a), syncContentKeyFromMap(b));
    });

    test('a null field and the string "null" are not the same record', () {
      final withNull = {'id': 'e1', 'note': null, 'valueText': null};
      final withText = {'id': 'e1', 'note': 'null', 'valueText': 'null'};
      expect(
        syncContentKeyFromMap(withNull),
        isNot(syncContentKeyFromMap(withText)),
        reason:
            'a join-based key rendered both identically, so two '
            'genuinely different records tied',
      );
    });

    test('field values containing the old separator do not collide', () {
      final one = {'id': 'e1', 'valueText': 'aa', 'note': 'bb|cc'};
      final two = {'id': 'e1', 'valueText': 'aa|bb', 'note': 'cc'};
      expect(syncContentKeyFromMap(one), isNot(syncContentKeyFromMap(two)));
    });

    test('key order in the content map cannot change the winner', () {
      // Two devices can serialise the same record with different key orders.
      // A tiebreak that depends on that is not the same comparison on both
      // sides.
      final a = {'id': 'e1', 'valueNum': 10, 'note': 'x'};
      final b = {'note': 'x', 'valueNum': 10, 'id': 'e1'};
      expect(syncContentKeyFromMap(a), syncContentKeyFromMap(b));
    });
  });
}
