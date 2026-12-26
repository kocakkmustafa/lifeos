// L2-132: the version that loses is kept before the other one is written over
// it, for entries, trackers and plans; which records a person should look at
// does not hang on the clocks of the devices; a row of a newer app is no fault.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/sync/encrypted_pull_place.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_pull_refusals.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';

import '../../support/sync_devices_fixture.dart';

const _t = '10000000-0000-4000-8000-000000000001';
const _p = '10000000-0000-4000-8000-000000000002';
const _e = '10000000-0000-4000-8000-000000000003';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late int now;

  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    f = SyncDevicesFixture();
    await f.start('phone-a');
  });
  tearDown(() => f.stop());

  int at(Duration ago) => now - ago.inMilliseconds;
  // The time of an edit made here: always after the runs before it.
  int justNow() => DateTime.now().millisecondsSinceEpoch + 1;
  const minute = Duration(minutes: 1);
  List<Json> audits() => HiveService.readConflictAudits();
  Json audit(String id) => audits().singleWhere((a) => a['entityId'] == id);

  Json? stored(String kind, String id) => switch (kind) {
    'tracker' => HiveService.readTracker(id),
    'plan' => HiveService.readTrackerPlan(id),
    _ => HiveService.readEntry(id),
  };
  Json record(String kind, int at, String device, String title) =>
      switch (kind) {
        'tracker' => syncTracker(_t, at: at, device: device, title: title),
        'plan' => syncPlan(
          _p,
          at: at,
          device: device,
          tracker: _t,
          title: title,
        ),
        _ => syncEntry(_e, at: at, device: device, tracker: _t, note: title),
      };
  String idOf(String kind) => {'tracker': _t, 'plan': _p, 'entry': _e}[kind]!;
  String boxOf(String kind) => switch (kind) {
    'tracker' => TrackerSyncGateWriter.trackers,
    'plan' => TrackerSyncGateWriter.plans,
    _ => TrackerSyncGateWriter.entries,
  };
  String entityOf(String kind) => switch (kind) {
    'tracker' => 'tracker',
    'plan' => 'tracker_plan',
    _ => 'tracker_entry',
  };
  String titleOf(String kind) => kind == 'entry' ? 'note' : 'title';

  Future<void> write(String kind, Json row, {bool pending = true}) =>
      switch (kind) {
        'tracker' => HiveService.writeTracker(row['id'] as String, row),
        'plan' => HiveService.writeTrackerPlan(row['id'] as String, row),
        _ => HiveService.writeTrackerEntry(
          row['id'] as String,
          row,
          pendingSync: pending,
          locallyCreated: false,
        ),
      };

  for (final kind in ['tracker', 'plan', 'entry']) {
    group(kind, () {
      final id = idOf(kind);
      final title = titleOf(kind);

      test('a deletion not yet sent is not undone by the pull before it, and '
          'the next run has nothing left', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        expect(f.status, 'success');

        await TrackerSyncGateWriter.delete(
          boxOf(kind),
          id,
          verify: () {},
          decide: (_) => true,
        );
        await HiveService.writeTombstoneRaw({
          'id': id,
          'entityType': entityOf(kind),
          'deletedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
          'deviceId': 'phone-a',
        });
        for (var run = 0; run < 2; run++) {
          await SyncService.syncNow();
          expect(f.status, 'success', reason: 'run $run');
          expect(stored(kind, id), isNull, reason: 'run $run');
        }
        expect(f.server.rows[id]!['deleted_at'], isNotNull);
      });

      test('a deletion this device already knows removes an older row that '
          'stayed behind', () async {
        final deleted = {
          'id': id,
          'entityType': entityOf(kind),
          'deletedAtEpochMs': at(minute),
          'deviceId': 'phone-b',
        };
        await write(
          kind,
          record(kind, at(minute * 9), 'phone-a', 'Stayed'),
          pending: false,
        );
        await HiveService.writeTombstoneRaw(deleted);
        f.server.put(
          await SyncDevicesFixture.seal(
            'tombstone',
            deleted,
            author: 'phone-b',
            deletedAt: DateTime.fromMillisecondsSinceEpoch(at(minute)),
          ),
        );
        await SyncService.syncNow();
        expect(stored(kind, id), isNull);
        expect(f.status, 'success');
      });

      test('both devices changed it: the later one counts here and there, the '
          'other one stays readable whole', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        expect(f.status, 'success');

        final mine = {
          ...record(
            kind,
            DateTime.now().millisecondsSinceEpoch,
            'phone-a',
            'Mine',
          ),
          SyncRecordFormat.unknownKey: {'mood': 'calm'},
        };
        await write(kind, mine);
        final theirs = record(kind, now + 60000, 'phone-b', 'Theirs');
        f.server.put(
          await SyncDevicesFixture.seal(kind, theirs, author: 'phone-b'),
        );
        await SyncService.syncNow();

        expect(stored(kind, id)![title], 'Theirs');
        final kept = audit(id);
        expect(kept['entityType'], kind);
        expect(kept['needsReview'], isTrue);
        expect(kept['chosenSide'], 'remote');
        final lost = kept['localSnapshot'] as Map;
        expect(lost[title], 'Mine');
        expect(lost[SyncRecordFormat.unknownKey], {'mood': 'calm'});
        expect((kept['remoteSnapshot'] as Map)[title], 'Theirs');

        // Read again: the same two versions are kept once.
        await SyncService.syncNow();
        expect(audits().where((a) => a['entityId'] == id), hasLength(1));
      });

      test('the version of the other device loses: it is kept before the '
          'one of this device goes over it', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        await write(kind, record(kind, now + 60000, 'phone-a', 'Mine'));
        f.server.put(
          await SyncDevicesFixture.seal(
            kind,
            record(kind, now + 30000, 'phone-b', 'Theirs'),
            author: 'phone-b',
          ),
        );
        await SyncService.syncNow();
        expect(stored(kind, id)![title], 'Mine');
        expect((await f.payloadOf(id))[title], 'Mine');
        final kept = audits().firstWhere(
          (a) => (a['remoteSnapshot'] as Map)[title] == 'Theirs',
        );
        expect(kept['chosenSide'], 'local');
        expect(kept['needsReview'], isTrue);
      });

      test('the lost version cannot be kept: nothing is written over it and '
          'nothing is sent over the other one', () async {
        final mine = record(kind, at(minute), 'phone-a', 'Mine');
        await write(kind, mine);
        final theirs = record(kind, now, 'phone-b', 'Theirs');
        f.server.put(
          await SyncDevicesFixture.seal(kind, theirs, author: 'phone-b'),
        );
        HiveService.debugCloseConflictAudits();
        await SyncService.syncNow();
        expect(stored(kind, id)![title], 'Mine');
        expect((await f.payloadOf(id))[title], 'Theirs');
        expect(f.status, 'error');
        expect(f.meta['lastSyncError'], kSyncErrStorage);

        await f.use('phone-a'); // a new start opens the records again
        await SyncService.syncNow(manual: true);
        expect(stored(kind, id)![title], 'Theirs');
        expect((audit(id)['localSnapshot'] as Map)[title], 'Mine');
      });

      test('an edit of this device that another one deletes is kept', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        await write(kind, record(kind, justNow(), 'phone-a', 'Mine'));
        final gone = DateTime.fromMillisecondsSinceEpoch(now + 60000);
        f.server.put(
          await SyncDevicesFixture.seal(
            'tombstone',
            {
              'id': id,
              'entityType': kind,
              'deletedAtEpochMs': gone.millisecondsSinceEpoch,
            },
            author: 'phone-b',
            deletedAt: gone,
          ),
        );
        await SyncService.syncNow();
        expect(stored(kind, id), isNull);
        final kept = audit(id);
        expect((kept['localSnapshot'] as Map)[title], 'Mine');
        expect(kept['strategyUsed'], 'delete-wins');
        expect(kept['needsReview'], isTrue);
      });

      test('the deletion of a version the server had leaves no copy', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        final gone = DateTime.fromMillisecondsSinceEpoch(now + 60000);
        f.server.put(
          await SyncDevicesFixture.seal(
            'tombstone',
            {
              'id': id,
              'entityType': kind,
              'deletedAtEpochMs': gone.millisecondsSinceEpoch,
            },
            author: 'phone-b',
            deletedAt: gone,
          ),
        );
        await SyncService.syncNow();
        expect(stored(kind, id), isNull);
        expect(audits(), isEmpty);
      });

      test('a damaged row here: the version of the server counts, the row '
          'stays in the records', () async {
        await write(kind, {
          ...record(kind, at(minute), 'phone-a', 'Mine'),
          'updatedAtEpochMs': 'damaged',
        });
        f.server.put(
          await SyncDevicesFixture.seal(
            kind,
            record(kind, now, 'phone-b', 'Theirs'),
            author: 'phone-b',
          ),
        );
        await SyncService.syncNow();
        expect(stored(kind, id)![title], 'Theirs');
        expect((audit(id)['localSnapshot'] as Map)[title], 'Mine');
        expect(f.status, 'success');
      });
    });
  }

  test('a change made while the losing version is kept is not written over: '
      'it is weighed and kept too', () async {
    await write('tracker', record('tracker', at(minute * 5), 'phone-a', 'One'));
    final remote = record('tracker', at(minute), 'phone-b', 'Theirs');
    final kept = <Object?>[];
    Json? seen;
    var edits = 0;
    final written = await TrackerSyncGateWriter.apply(
      TrackerSyncGateWriter.trackers,
      _t,
      verify: () {},
      decide: (local) {
        seen = local;
        return remote;
      },
      keep: () async {
        kept.add(seen?['title']);
        if (edits++ == 0) {
          await write(
            'tracker',
            record('tracker', at(minute * 3), 'phone-a', 'Two'),
          );
        }
      },
    );
    expect(written, isTrue);
    expect(kept, ['One', 'Two']);
    expect(stored('tracker', _t)!['title'], 'Theirs');
  });

  group('two devices with wrong clocks', () {
    test('the other clock is a day behind: its change loses, but the person '
        'is asked to look', () async {
      await write('tracker', record('tracker', at(minute * 9), 'phone-a', '1'));
      await SyncService.syncNow();
      f.server.put(
        await SyncDevicesFixture.seal(
          'tracker',
          record('tracker', at(const Duration(days: 1)), 'phone-b', 'Theirs'),
          author: 'phone-b',
        ),
      );
      await write('tracker', record('tracker', justNow(), 'phone-a', 'Mine'));
      await SyncService.syncNow();
      expect(stored('tracker', _t)!['title'], 'Mine');
      final kept = audits().firstWhere(
        (a) => (a['remoteSnapshot'] as Map)['title'] == 'Theirs',
      );
      expect(kept['needsReview'], isTrue);
    });

    test('the other clock is a day ahead: its change wins, the edit of this '
        'device is shown', () async {
      await write('tracker', record('tracker', at(minute * 9), 'phone-a', '1'));
      f.server.put(
        await SyncDevicesFixture.seal(
          'entry',
          syncEntry(
            _e,
            at: now + const Duration(days: 1).inMilliseconds,
            device: 'phone-b',
            tracker: _t,
          ),
          author: 'phone-b',
        ),
      );
      await SyncService.syncNow();
      expect(
        f.meta['lastSyncAtEpochMs'],
        greaterThan(f.meta[kSyncRunAtMetaKey] as int),
      );
      await write('tracker', record('tracker', now + 60000, 'phone-a', 'Mine'));
      f.server.put(
        await SyncDevicesFixture.seal(
          'tracker',
          record(
            'tracker',
            now + const Duration(days: 1).inMilliseconds,
            'phone-b',
            'Theirs',
          ),
          author: 'phone-b',
        ),
      );
      await SyncService.syncNow();
      expect(audit(_t)['needsReview'], isTrue);
      expect((audit(_t)['localSnapshot'] as Map)['title'], 'Mine');
    });

    test(
      'an ordinary edit of what both had is no conflict to look at',
      () async {
        await write(
          'tracker',
          record('tracker', at(minute * 9), 'phone-a', '1'),
        );
        await SyncService.syncNow();
        await f.use('phone-b');
        await SyncService.syncNow();
        expect(stored('tracker', _t)!['title'], '1');
        await write('tracker', record('tracker', justNow(), 'phone-b', '2'));
        await SyncService.syncNow();
        expect(f.status, 'success');
        await f.use('phone-a');
        await SyncService.syncNow();
        expect(stored('tracker', _t)!['title'], '2');
        expect(audits().where((a) => a['needsReview'] == true), isEmpty);
      },
    );
  });

  group('a row of a newer app', () {
    Future<void> newer(String kind, {int format = 2}) async => f.server.put(
      await SyncDevicesFixture.seal(
        kind,
        {...record('entry', now, 'phone-b', 'Later'), 'id': _p},
        author: 'phone-b',
        format: format,
      ),
    );

    test('is no fault: the run ends, says "update the app", counts the row and '
        'moves the cursor', () async {
      await write('entry', record('entry', at(minute), 'phone-a', 'Mine'));
      await newer('entry');
      await SyncService.syncNow();
      expect(f.status, kSyncStatusUpdateApp);
      expect(f.meta['lastSyncError'], isNull);
      expect(f.meta['lastSyncAtEpochMs'], greaterThan(0));
      expect(f.server.rows, contains(_e));
      expect(HiveService.readEntry(_p), isNull);
      final refused = SyncPullRefusals.read();
      expect(refused.newerFormat, {'entry': 1});
      expect(refused.unreadable, 0);
      expect(audits(), isEmpty);
    });

    test('a kind this app does not know is counted without its name', () async {
      await newer('dream', format: 1);
      await SyncService.syncNow();
      expect(f.status, kSyncStatusUpdateApp);
      expect(SyncPullRefusals.read().newerFormat, {'other': 1});
    });

    test('its record is not taken for one deleted elsewhere', () async {
      final old = at(const Duration(days: 60));
      await write('entry', {
        ...record('entry', old, 'phone-a', 'Mine'),
        'id': _p,
      }, pending: false);
      await newer('entry');
      await HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': at(const Duration(days: 45)),
      });
      await SyncService.syncNow();
      expect(SyncService.heldResurrectionCount, 0);
      expect(HiveService.readEntry(_p)!['note'], 'Mine');
    });

    test('an unreadable row stays a fault and is counted apart', () async {
      final row = await SyncDevicesFixture.seal(
        'entry',
        record('entry', now, 'phone-b', 'Theirs'),
        author: 'phone-b',
      );
      f.server.put({...row, 'ciphertext_b64': 'AAAA'});
      await SyncService.syncNow();
      expect(f.status, 'error');
      expect(SyncPullRefusals.read().unreadable, 1);
      expect(SyncPullRefusals.read().newerFormat, isEmpty);
    });

    test('the state goes with the row', () async {
      await newer('entry');
      await SyncService.syncNow();
      f.server.rows.remove(_p);
      await SyncService.syncNow();
      expect(f.status, 'success');
      expect(SyncPullRefusals.read().newerFormatCount, 0);
    });
  });

  test(
    'the place in the changes of the server is kept with the pull',
    () async {
      await write('tracker', record('tracker', at(minute), 'phone-a', 'Mine'));
      f.server.put(
        await SyncDevicesFixture.seal(
          'entry',
          record('entry', now, 'phone-b', 'Theirs'),
          author: 'phone-b',
        ),
      );
      await SyncService.syncNow();
      expect(f.meta[kSyncSeenChangeMetaKey], 1);
    },
  );

  group('what the reading of the server did not show', () {
    for (final kind in ['tracker', 'plan', 'entry']) {
      final id = idOf(kind);
      final title = titleOf(kind);

      Future<void> theirsArriveBeforeTheSend(
        int at, {
        bool canKeep = true,
      }) async {
        final row = await SyncDevicesFixture.seal(
          kind,
          record(kind, at, 'phone-b', 'Theirs'),
          author: 'phone-b',
        );
        f.server.answer = (request) async {
          if (request.method == 'GET' &&
              request.url.queryParameters['id'] == 'eq.$id') {
            f.server.answer = null;
            f.server.put(row);
            if (!canKeep) HiveService.debugCloseConflictAudits();
          }
          return null;
        };
      }

      test('$kind: a version that came after the reading is kept before the '
          'later one of this device replaces it', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        await write(kind, record(kind, now + 60000, 'phone-a', 'Mine'));
        await theirsArriveBeforeTheSend(now + 30000);
        await SyncService.syncNow();
        expect(f.server.answer, isNull);
        expect((await f.payloadOf(id))[title], 'Mine');
        final kept = audits().singleWhere(
          (a) => (a['remoteSnapshot'] as Map)[title] == 'Theirs',
        );
        expect(kept['chosenSide'], 'local');
        expect(kept['needsReview'], isTrue);
      });

      test('$kind: when it cannot be kept, it is not replaced', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        await write(kind, record(kind, now + 60000, 'phone-a', 'Mine'));
        await theirsArriveBeforeTheSend(now + 30000, canKeep: false);
        await SyncService.syncNow();
        expect((await f.payloadOf(id))[title], 'Theirs');
        expect(f.status, 'error');
        expect(f.meta['lastSyncError'], kSyncErrStorage);
      });
    }

    test('a deletion here goes over an edit made elsewhere: the edit is '
        'kept', () async {
      await write('plan', record('plan', at(minute * 9), 'phone-a', 'First'));
      await SyncService.syncNow();
      f.server.put(
        await SyncDevicesFixture.seal(
          'plan',
          record('plan', now + 30000, 'phone-b', 'Theirs'),
          author: 'phone-b',
        ),
      );
      await HiveService.deleteTrackerPlan(_p);
      await HiveService.writeTombstoneRaw({
        'id': _p,
        'entityType': 'plan',
        'deletedAtEpochMs': now + 60000,
        'deviceId': 'phone-a',
      });
      await SyncService.syncNow();
      expect(f.server.rows[_p]!['record_type'], 'tombstone');
      final kept = audit(_p);
      expect((kept['remoteSnapshot'] as Map)['title'], 'Theirs');
      expect(kept['needsReview'], isTrue);
    });

    test('an ordinary edit or deletion of what this device knows is no '
        'conflict', () async {
      await write('plan', record('plan', at(minute * 9), 'phone-a', 'First'));
      await SyncService.syncNow();
      await write('plan', record('plan', justNow(), 'phone-a', 'Second'));
      await SyncService.syncNow();
      expect(audits().where((a) => a['needsReview'] == true), isEmpty);
    });
  });

  test('of a record erased for good no copy is made', () async {
    await write('tracker', record('tracker', at(minute * 9), 'phone-a', '1'));
    await write('entry', record('entry', justNow(), 'phone-a', 'Mine'));
    await HiveService.writePermanentErasures({_t: 'tracker'});
    expect(HiveService.isPermanentlyErased(_t), isTrue);
    final conflicts = SyncConflicts.read('phone-a', 0);
    await conflicts.keep(
      conflicts.auditOfDeletion('entry', HiveService.readEntry(_e), {
        'id': _e,
        'deletedAtEpochMs': now + 60000,
      }),
      () {},
    );
    expect(audits(), isEmpty);
  });

  test('the clock of this device was set back: an unsent edit that another '
      'device deletes is kept', () async {
    await write('tracker', record('tracker', at(minute * 9), 'phone-a', '1'));
    await SyncService.syncNow();
    await HiveService.updateScopedMeta({
      kSyncRunAtMetaKey: now + const Duration(days: 1).inMilliseconds,
      'lastSyncAtEpochMs': now + const Duration(days: 1).inMilliseconds,
    });
    await write('tracker', record('tracker', justNow(), 'phone-a', 'Mine'));
    final gone = DateTime.fromMillisecondsSinceEpoch(now + 60000);
    f.server.put(
      await SyncDevicesFixture.seal(
        'tombstone',
        {
          'id': _t,
          'entityType': 'tracker',
          'deletedAtEpochMs': gone.millisecondsSinceEpoch,
        },
        author: 'phone-b',
        deletedAt: gone,
      ),
    );
    await SyncService.syncNow();
    expect(stored('tracker', _t), isNull);
    expect((audit(_t)['localSnapshot'] as Map)['title'], 'Mine');
  });

  test('a row that could not be read is not taken as seen', () async {
    final row = await SyncDevicesFixture.seal(
      'entry',
      record('entry', now, 'phone-b', 'Theirs'),
      author: 'phone-b',
    );
    f.server.put({...row, 'ciphertext_b64': 'AAAA'});
    await SyncService.syncNow();
    expect(f.meta[kSyncSeenChangeMetaKey], isNull);
  });

  test('a row of another account: nothing is shown, and it is said until a '
      'reading ends well', () async {
    final row = await SyncDevicesFixture.seal(
      'entry',
      record('entry', now, 'phone-b', 'Theirs'),
      author: 'phone-b',
    );
    f.server.answer = (request) async =>
        request.method == 'GET' &&
            request.url.path.endsWith('encrypted_sync_records')
        ? SyncMemoryServer.reply(request, [
            {...row, 'user_id': 'another', 'change_seq': 9},
          ])
        : null;
    await SyncService.syncNow();
    expect(f.status, 'error');
    expect(HiveService.readEntry(_e), isNull);
    expect(SyncPullRefusals.read().notYours, isTrue);
    expect(SyncPullRefusals.read().count, 1);
    f.server.answer = null;
    await SyncService.syncNow();
    expect(SyncPullRefusals.read().count, 0);
  });

  test('the end of an account takes its kept versions along, not those of '
      'another one', () async {
    final log = HiveService.conflictAudits!;
    for (final scope in [SyncDevicesFixture.account, 'another', null]) {
      await log.add({
        'id': 'of $scope',
        'scope': scope,
        'entityId': _e,
        'localSnapshot': {'note': 'x'},
        'remoteSnapshot': {'note': 'y'},
        'needsReview': true,
      }, now: now);
    }
    await HiveService.clearScopeData(SyncDevicesFixture.account);
    expect(log.read().map((a) => a['scope']), ['another']);
  });

  Future<void> theirs(String kind, int at, String title) async => f.server.put(
    await SyncDevicesFixture.seal(
      kind,
      record(kind, at, 'phone-b', title),
      author: 'phone-b',
    ),
  );
  Future<void> theirDeletion(String kind, int at) async {
    final gone = DateTime.fromMillisecondsSinceEpoch(at);
    f.server.put(
      await SyncDevicesFixture.seal(
        'tombstone',
        {
          'id': idOf(kind),
          'entityType': entityOf(kind),
          'deletedAtEpochMs': at,
        },
        author: 'phone-b',
        deletedAt: gone,
      ),
    );
  }

  Future<void> deleteHere(String kind, int at) async {
    await TrackerSyncGateWriter.delete(
      boxOf(kind),
      idOf(kind),
      verify: () {},
      decide: (_) => true,
    );
    await HiveService.writeTombstoneRaw({
      'id': idOf(kind),
      'entityType': entityOf(kind),
      'deletedAtEpochMs': at,
      'deviceId': 'phone-a',
    });
  }

  group('a deletion here goes over an edit made elsewhere: the edit is kept '
      'once', () {
    for (final kind in ['tracker', 'plan', 'entry']) {
      test('$kind, when the send breaks off after the reading', () async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        await theirs(kind, now + 30000, 'Theirs');
        await deleteHere(kind, now + 60000);
        f.server.answer = (request) async => request.method == 'PATCH'
            ? SyncMemoryServer.refuse(request, '57014', 500)
            : null;
        await SyncService.syncNow();
        expect(f.status, 'error');
        f.server.answer = null;
        await SyncService.syncNow();
        expect(f.server.rows[idOf(kind)]!['record_type'], 'tombstone');
        final kept = audit(idOf(kind));
        expect((kept['remoteSnapshot'] as Map)[titleOf(kind)], 'Theirs');
        expect(kept['needsReview'], isTrue);
        expect(kept['localUpdatedAt'], isNotNull);
      });
    }

    for (final kind in ['tracker', 'plan', 'entry']) {
      test('$kind, when the app was killed before the deleted row '
          'went', () async {
        final first = record(kind, at(minute * 9), 'phone-a', 'First');
        await write(kind, first);
        await SyncService.syncNow();
        await theirs(kind, now + 30000, 'Theirs');
        await deleteHere(kind, now + 60000);
        await write(kind, first, pending: false);
        await SyncService.syncNow();
        expect(f.server.rows[idOf(kind)]!['record_type'], 'tombstone');
        final kept = audit(idOf(kind));
        expect((kept['remoteSnapshot'] as Map)[titleOf(kind)], 'Theirs');
        expect(kept['needsReview'], isTrue);
        await SyncService.syncNow();
        expect(stored(kind, idOf(kind)), isNull);
      });
    }

    test('with "sync again"', () async {
      await write('plan', record('plan', at(minute * 9), 'phone-a', 'First'));
      await SyncService.syncNow();
      await theirs('plan', now + 30000, 'Theirs');
      await deleteHere('plan', now + 60000);
      expect(await SyncService.resync(), isNotNull);
      expect(f.server.rows[_p]!['record_type'], 'tombstone');
      expect((audit(_p)['remoteSnapshot'] as Map)['title'], 'Theirs');
    });
  });

  test('an entry not yet sent whose tracker another device deleted is shown '
      'after "sync again", and its tracker is in the backup', () async {
    await write('tracker', record('tracker', at(minute * 9), 'phone-a', 'T'));
    await SyncService.syncNow();
    await write('entry', record('entry', now, 'phone-a', 'Mine'));
    await theirDeletion('tracker', now + 60000);
    expect(await SyncService.resync(), isNotNull);
    expect(stored('entry', _e), isNull);
    expect((audit(_e)['localSnapshot'] as Map)['note'], 'Mine');
    expect(audit(_e)['needsReview'], isTrue);
    final back = await restoreResyncBackup(
      readResyncBackups().single,
      syncAfter: false,
    );
    expect(back.restored, 2);
    expect(stored('entry', _e)!['note'], 'Mine');
  });

  test('a new backup is never the oldest one, also when the clock was ahead '
      'before', () async {
    final ahead = now + const Duration(days: 400).inMilliseconds;
    String id(int at) => '$at'.padLeft(16, '0');
    await ResyncBackupStore.write({
      for (var i = 0; i < 3; i++)
        id(ahead + i): {'at': ahead + i, 'records': <String, dynamic>{}},
    });
    await write('tracker', record('tracker', at(minute), 'phone-a', 'Mine'));
    expect(await SyncService.resync(), isNotNull);
    final runs = ResyncBackupStore.read()! as Map;
    expect(runs, hasLength(3));
    expect((runs[id(ahead + 3)] as Map)['records'], contains(_t));
  });

  test('a tracker deleted elsewhere is shown when entries hang under '
      'it', () async {
    await write('tracker', record('tracker', at(minute * 9), 'phone-a', 'T'));
    await write('entry', record('entry', at(minute * 9), 'phone-a', 'Mine'));
    await SyncService.syncNow();
    await theirDeletion('tracker', now + 60000);
    await SyncService.syncNow();
    expect((audit(_t)['localSnapshot'] as Map)['title'], 'T');
    expect(audit(_t)['needsReview'], isTrue);
  });

  for (final kind in ['tracker', 'plan', 'entry']) {
    test('$kind: an edit that came with a backup file of an older phone is '
        'shown when it loses', () async {
      await SyncService.syncNow();
      await write(kind, record(kind, at(minute), 'old-phone', 'Mine'));
      final file = await HiveService.exportBackupJson();
      await HiveService.restoreBackupFromJson(file, mode: RestoreMode.replace);
      expect(HiveService.readScopedMeta()['syncSentVersions'], {
        SyncConflicts.restoredMark: 0,
      });
      await theirs(kind, now + 60000, 'Theirs');
      await SyncService.syncNow();
      expect(stored(kind, idOf(kind))![titleOf(kind)], 'Theirs');
      expect(audit(idOf(kind))['needsReview'], isTrue);
      expect(
        HiveService.readScopedMeta()['syncSentVersions'],
        isNot(contains(SyncConflicts.restoredMark)),
      );
    });

    test('$kind: the same without any sync before, and nothing is written '
        'beside the rows', () async {
      await write(kind, record(kind, at(minute), 'old-phone', 'Mine'));
      final file = await HiveService.exportBackupJson();
      final before = HiveService.readScopedMeta();
      await HiveService.restoreBackupFromJson(file, mode: RestoreMode.replace);
      expect(HiveService.readScopedMeta(), before);
      await theirs(kind, now + 60000, 'Theirs');
      await SyncService.syncNow();
      expect(audit(idOf(kind))['needsReview'], isTrue);
    });
  }

  for (final kind in ['tracker', 'plan', 'entry']) {
    for (final author in ['phone-a', 'phone-b']) {
      test('$kind: an edit not yet sent that loses against an older version of '
          '$author, whose clock was ahead, is shown', () async {
        final ahead = now + const Duration(days: 1).inMilliseconds;
        if (author == 'phone-a') {
          await write(kind, record(kind, ahead, author, 'Ahead'));
        } else {
          await theirs(kind, ahead, 'Ahead');
        }
        await SyncService.syncNow();
        await SyncService.syncNow();
        expect(f.status, 'success');
        expect(audits(), isEmpty);
        // The clock is right again; the server has nothing new.
        await write(kind, record(kind, justNow(), 'phone-a', 'Mine'));
        await SyncService.syncNow();
        expect(stored(kind, idOf(kind))![titleOf(kind)], 'Ahead');
        final kept = audit(idOf(kind));
        expect((kept['localSnapshot'] as Map)[titleOf(kind)], 'Mine');
        expect(kept['needsReview'], isTrue);
      });
    }
  }

  for (final kind in ['tracker', 'plan']) {
    group('$kind: an edit made while the clock of this device was behind, '
        'put right before the sync,', () {
      Future<void> editWithTheClockBehind() async {
        await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
        await SyncService.syncNow();
        await write(kind, record(kind, at(minute * 5), 'phone-a', 'Mine'));
      }

      test('is kept when another device deletes the record', () async {
        await editWithTheClockBehind();
        await theirDeletion(kind, now + 60000);
        await SyncService.syncNow();
        expect(stored(kind, idOf(kind)), isNull);
        expect((audit(idOf(kind))['localSnapshot'] as Map)['title'], 'Mine');
      });

      test('is shown when another device wrote over it', () async {
        await editWithTheClockBehind();
        await theirs(kind, now + 60000, 'Theirs');
        await SyncService.syncNow();
        expect(audit(idOf(kind))['needsReview'], isTrue);
      });
    });

    test('$kind: what the server had is no conflict when another device '
        'deletes it', () async {
      await write(kind, record(kind, at(minute * 9), 'phone-a', 'First'));
      await SyncService.syncNow();
      await theirDeletion(kind, now + 60000);
      await SyncService.syncNow();
      expect(stored(kind, idOf(kind)), isNull);
      expect(audits(), isEmpty);
    });
  }

  test('an entry only the other device edits is nothing to look at, also '
      'when the clock there is ahead', () async {
    await write('tracker', record('tracker', at(minute * 9), 'phone-a', 'T'));
    final ahead = now + const Duration(days: 1).inMilliseconds;
    await theirs('entry', ahead, 'One');
    await SyncService.syncNow();
    await theirs('entry', ahead + 1000, 'Two');
    await SyncService.syncNow();
    expect(stored('entry', _e)!['note'], 'Two');
    expect(audits().where((a) => a['needsReview'] == true), isEmpty);
  });

  test('the author inside the envelope counts, not the column', () async {
    await write('tracker', record('tracker', at(minute * 9), 'phone-a', '1'));
    await SyncService.syncNow();
    await write('tracker', record('tracker', justNow(), 'phone-a', 'Mine'));
    final row = await SyncDevicesFixture.seal(
      'tracker',
      record('tracker', now + 60000, 'phone-b', 'Theirs'),
      author: 'phone-b',
    );
    f.server.put({...row, 'device_id': 'phone-a'});
    await SyncService.syncNow();
    expect(audit(_t)['needsReview'], isTrue);
  });

  test('the row read before a write belongs to another account or another '
      'record: no key is asked for and nothing is kept', () async {
    await write('tracker', record('tracker', at(minute * 9), 'phone-a', '1'));
    await SyncService.syncNow();
    for (final (change, code) in [
      ({'user_id': 'another'}, kSyncErrCrypto),
      ({'id': _p}, kSyncErrCrypto),
    ]) {
      await write('tracker', record('tracker', justNow(), 'phone-a', 'Mine'));
      final row = await SyncDevicesFixture.seal(
        'tracker',
        record('tracker', now + 30000, 'phone-b', 'Theirs'),
        author: 'phone-b',
      );
      f.server.answer = (request) async =>
          request.method == 'GET' &&
              request.url.queryParameters['id'] == 'eq.$_t'
          ? SyncMemoryServer.reply(request, [
              {...row, 'change_seq': 99, 'revision': 1, ...change},
            ])
          : null;
      await SyncService.syncNow(manual: true);
      f.server.answer = null;
      expect(f.status, 'error', reason: '$change');
      expect(f.meta['lastSyncError'], code, reason: '$change');
      expect(SyncPullRefusals.read().notYours, change.containsKey('user_id'));
      expect(
        audits().where(
          (a) => (a['remoteSnapshot'] as Map)['title'] == 'Theirs',
        ),
        isEmpty,
        reason: '$change',
      );
    }
  });

  test('a deletion that a later version of the record has overtaken goes and '
      'does not hold up the runs', () async {
    await write('entry', record('entry', at(minute * 9), 'phone-a', 'First'));
    await HiveService.writeTombstoneRaw({
      'id': _e,
      'entityType': 'tracker_entry',
      'deletedAtEpochMs': at(minute * 10),
      'deviceId': 'phone-a',
    });
    await SyncService.syncNow();
    expect(f.status, 'success');
    expect(HiveService.readTombstone(_e), isNull);
    expect(f.server.rows[_e]!['record_type'], 'entry');
  });

  test('a reading that goes on after an interruption still counts what the '
      'first part refused', () async {
    final newer = await SyncDevicesFixture.seal(
      'entry',
      record('entry', now, 'phone-b', 'Newer'),
      author: 'phone-b',
      format: 99,
    );
    f.server.put(newer);
    final refused = SyncPullRefusals({'entry': 1});
    await EncryptedPullPlace.keep(1, refused);
    await theirs('tracker', now, 'After the interruption');
    await SyncService.syncNow();
    expect(stored('tracker', _t), isNotNull);
    expect(SyncPullRefusals.read().newerFormatCount, 1);
    expect(f.status, kSyncStatusUpdateApp);
  });

  test('the erasure in one account leaves the kept versions of another one '
      'alone', () async {
    final log = HiveService.conflictAudits!;
    for (final scope in [SyncDevicesFixture.account, 'another']) {
      await log.add({
        'id': 'of $scope',
        'scope': scope,
        'entityId': _e,
        'localSnapshot': {'note': 'x', 'trackerId': _t},
        'remoteSnapshot': {'note': 'y', 'trackerId': _t},
        'needsReview': true,
      }, now: now);
    }
    await HiveService.writePermanentErasures({_t: 'tracker'});
    await ErasedRecordCopies.purge();
    expect(log.read().map((a) => a['scope']), ['another']);
  });

  test('an account whose kept versions cannot be reached is not reported as '
      'deleted', () async {
    HiveService.debugCloseConflictAudits();
    await expectLater(
      HiveService.clearScopeData(SyncDevicesFixture.account),
      throwsA(isA<HiveWipeIncomplete>()),
    );
  });
}
