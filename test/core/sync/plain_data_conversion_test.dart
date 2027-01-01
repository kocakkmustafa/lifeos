// L2-133: records an older app version stored in the plain tables. A normal run
// takes them in and stores them encrypted; the plain rows are only read. No
// record gets lost on the way, comes back after a deletion or overrides a later
// version.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/old_copy_versions.dart';

import '../../support/encrypted_sync_server.dart';
import '../../support/sync_devices_fixture.dart';

String _id(int n) => '10000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';
const _day = Duration(days: 1);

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

  int ago(Duration d) => now - d.inMilliseconds;
  // The older app sent the wall clock of the phone without its zone; the
  // database took it for UTC and answers with microseconds and an offset.
  String time(int ms) {
    final wall = DateTime.fromMillisecondsSinceEpoch(ms).toIso8601String();
    return '${wall}789+00:00';
  }

  // The first moment that clock was seen anywhere: the same on every phone.
  int first(int ms) => DateTime.parse(
    time(ms),
  ).subtract(const Duration(hours: 14)).millisecondsSinceEpoch;

  void plainTracker(
    int n, {
    String title = 'T',
    bool archived = false,
    int? at,
  }) => f.server.put({
    'id': _id(n),
    'user_id': SyncDevicesFixture.account,
    'title': title,
    'icon': 'category',
    'color': '#5B8DEF',
    'sort_order': n,
    'is_archived': archived,
    'value_type': 'number',
    'unit': 'km',
    'scale_min': null,
    'scale_max': null,
    'device_id': 'old-phone',
    'created_at': time(ago(_day * 91)),
    'updated_at': time(at ?? ago(_day * 90)),
  }, table: 'trackers');
  void plainEntry(
    int n, {
    required int tracker,
    int? at,
    String? note,
    Duration shift = Duration.zero,
  }) => f.server.put({
    'id': _id(n),
    'user_id': SyncDevicesFixture.account,
    'tracker_id': _id(tracker),
    'occurred_at': time(ago(_day * 90 - shift)),
    'entry_date': '2026-01-02',
    'value_num': 4.5,
    'value_bool': null,
    'value_text': null,
    'note': note,
    'meta': {'kept': 'yes'},
    'device_id': 'old-phone',
    'created_at': time(ago(_day * 91)),
    'updated_at': time(at ?? ago(_day * 90)),
  }, table: 'tracker_entries');

  List<http.Request> writes() => [
    for (final r in f.server.requests)
      if (r.method != 'GET' && !r.url.path.contains('/rpc/')) r,
  ];
  String plain() => jsonEncode([
    f.server.tables['trackers'],
    f.server.tables['tracker_entries'],
  ]);
  Future<void> delete(int n, String kind, {int? at}) async {
    kind == 'tracker'
        ? await HiveService.deleteTracker(_id(n))
        : await HiveService.deleteTrackerEntry(_id(n));
    await HiveService.writeTombstoneRaw({
      'id': _id(n),
      'entityType': kind,
      'deletedAtEpochMs': at ?? DateTime.now().millisecondsSinceEpoch,
      'deviceId': f.device,
    });
  }

  test('a phone without data takes every plain record in and stores it '
      'encrypted, the plain rows stay as they are', () async {
    plainTracker(1, title: 'Run');
    plainTracker(2, title: 'Old one', archived: true);
    plainEntry(11, tracker: 1, note: 'first');
    plainEntry(12, tracker: 2);
    plainEntry(13, tracker: 99); // its tracker is missing
    final before = plain();
    await SyncService.syncNow();
    expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
    expect(
      f.server.rows.keys,
      unorderedEquals([_id(1), _id(2), _id(11), _id(12), _id(13)]),
    );
    expect((await f.payloadOf(_id(1)))['title'], 'Run');
    expect((await f.payloadOf(_id(1)))['unit'], 'km');
    expect((await f.payloadOf(_id(2)))['isArchived'], isTrue);
    final entry = await f.payloadOf(_id(11));
    expect(entry['note'], 'first');
    expect(entry['valueNum'], 4.5);
    expect(entry['meta'], {'kept': 'yes'});
    expect(entry['updatedAtEpochMs'], first(ago(_day * 90)));
    expect(plain(), before);
    expect(
      writes().map((r) => r.url.pathSegments.last),
      isNot(anyOf(contains('trackers'), contains('tracker_entries'))),
    );

    final done = writes().length;
    await SyncService.syncNow();
    expect(writes(), hasLength(done), reason: 'nothing is left to send');
    expect(HiveService.readConflictAudits(), isEmpty);
  });

  test('a phone whose last plain sync is long ago converts what it and the '
      'server hold', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1);
    // The state such a phone is in: the records, and an old cursor.
    await SyncService.syncNow();
    f.server.rows.clear();
    await HiveService.updateScopedMeta({
      'lastSyncAtEpochMs': ago(_day * 60),
      'syncRunAtEpochMs': ago(_day * 60),
      'syncSeenChange': null,
      'syncSentVersions': null,
    });
    await SyncService.syncNow();
    expect(SyncService.heldResurrectionCount, 0);
    expect(f.server.rows.keys, unorderedEquals([_id(1), _id(11)]));
  });

  test('the first encrypted run of a phone that was away sends what no plain '
      'table has: a plan, and an entry that was left behind', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1);
    await SyncService.syncNow();
    // As the older app leaves the phone: no trace of an encrypted run.
    f.server.rows.clear();
    final old = ago(_day * 60);
    await HiveService.writeTrackerEntry(_id(12), {
      ...HiveService.readEntry(_id(11))!,
      'id': _id(12),
      'updatedAtEpochMs': old,
      'localSyncPending': false,
    });
    await HiveService.writeTrackerPlan(_id(21), {
      'id': _id(21),
      'trackerId': _id(1),
      'title': 'P',
      'createdAtEpochMs': old,
      'updatedAtEpochMs': old,
      'deviceId': f.device,
    });
    await HiveService.updateScopedMeta({
      'lastSyncAtEpochMs': ago(_day * 50),
      'syncRunAtEpochMs': null,
      'syncOldCopiesTimed': null,
      'syncSeenChange': null,
      'syncSentVersions': null,
      'syncSendQueue': null,
    });
    await SyncService.resync();
    expect(HiveService.readTrackerPlan(_id(21)), isNotNull);
    expect(HiveService.readEntry(_id(12)), isNotNull);
    await SyncService.syncNow();
    expect(SyncService.heldResurrectionCount, 0);
    expect(
      f.server.rows.keys,
      unorderedEquals([_id(1), _id(11), _id(12), _id(21)]),
    );
  });

  test('an edit made shortly after the last plain version stays the later one, '
      'in every zone', () async {
    final before = now - const Duration(minutes: 30).inMilliseconds;
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old', at: before);
    await SyncService.syncNow();
    expect((await f.payloadOf(_id(11)))['updatedAtEpochMs'], first(before));
    expect(
      HiveService.readEntry(_id(11))!['occurredAtEpochMs'],
      ago(_day * 90),
    );
    await HiveService.writeTrackerEntry(_id(11), {
      ...HiveService.readEntry(_id(11))!,
      'note': 'edited',
      'updatedAtEpochMs': before + 60000,
      'deviceId': f.device,
      'localSyncPending': true,
    });
    await SyncService.syncNow();
    await SyncService.syncNow();
    expect(HiveService.readEntry(_id(11))!['note'], 'edited');
    expect((await f.payloadOf(_id(11)))['note'], 'edited');
  });

  // A phone that is seven hours behind the one that wrote the plain row reads
  // its clock seven hours later than it was.
  test('an edit and a deletion made after the last plain version stay, also '
      'when that version was written in another zone', () async {
    final away = now + const Duration(hours: 5).inMilliseconds;
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old', at: away);
    plainEntry(12, tracker: 1, note: 'gone', at: away);
    await SyncService.syncNow();
    await HiveService.writeTrackerEntry(_id(11), {
      ...HiveService.readEntry(_id(11))!,
      'note': 'edited',
      'updatedAtEpochMs': now,
      'deviceId': f.device,
      'localSyncPending': true,
    });
    await delete(12, 'entry');
    for (final phone in ['phone-a', 'phone-b', 'phone-a']) {
      await f.use(phone);
      for (var n = 0; n < 2; n++) {
        await SyncService.syncNow();
        expect(HiveService.readEntry(_id(11))!['note'], 'edited');
        expect(HiveService.readEntry(_id(12)), isNull, reason: '$phone $n');
      }
    }
    expect((await f.payloadOf(_id(11)))['note'], 'edited');
    expect(f.server.rows[_id(12)]!['record_type'], 'tombstone');
  });

  test('a plain version that may be the later one is not lost: it is kept '
      'beside the one that stays', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old');
    await SyncService.syncNow();
    await HiveService.writeTrackerEntry(_id(11), {
      ...HiveService.readEntry(_id(11))!,
      'note': 'edited',
      'updatedAtEpochMs': now - const Duration(hours: 3).inMilliseconds,
      'deviceId': f.device,
      'localSyncPending': true,
    });
    await SyncService.syncNow();
    plainEntry(11, tracker: 1, note: 'from the older app', at: now);
    for (var n = 0; n < 3; n++) {
      await SyncService.syncNow();
    }
    expect(HiveService.readEntry(_id(11))!['note'], 'edited');
    expect(
      HiveService.readConflictAudits().where(
        (a) => jsonEncode(a).contains('from the older app'),
      ),
      hasLength(1),
    );
  });

  // The phone as the older app leaves it: tracker 1 and entry 11 of the time
  // [at], either written here or pulled (the clock taken for UTC).
  Future<void> oldPhone(String phone, int at, {required bool pulled}) async {
    await f.use(phone);
    final stamp = pulled ? DateTime.parse(time(at)).millisecondsSinceEpoch : at;
    await HiveService.writeTracker(_id(1), {
      'id': _id(1),
      'title': 'old',
      'icon': 'category',
      'colorHex': '#5B8DEF',
      'sortOrder': 1,
      'isArchived': false,
      'targetValue': 5.0,
      'valueType': 'numeric',
      'unit': 'km',
      'deviceId': 'old-phone',
      'createdAtEpochMs': at,
      'updatedAtEpochMs': stamp,
    });
    await HiveService.writeTrackerEntry(
      _id(11),
      {
        'id': _id(11),
        'trackerId': _id(1),
        'occurredAtEpochMs': at,
        'entryDateEpochMs': at,
        'valueNum': 4.5,
        'note': 'old',
        'deviceId': 'old-phone',
        'createdAtEpochMs': at,
        'updatedAtEpochMs': stamp,
      },
      pendingSync: false,
      locallyCreated: false,
    );
    await HiveService.updateScopedMeta({'lastSyncAtEpochMs': stamp + 1000});
  }

  for (final pulled in [false, true]) {
    final copy = pulled ? 'pulled' : 'written here';
    test('a copy of the older app ($copy) does not win over what another '
        'phone stored in the plain tables since', () async {
      for (final hours in [1, 9, 13, 50]) {
        final at = ago(_day * 30);
        f.server.rows.clear();
        await oldPhone('phone-$hours', at, pulled: pulled);
        final later = at + hours * 3600000 + 1234;
        plainTracker(1, title: 'later', at: later);
        plainEntry(11, tracker: 1, note: 'later', at: later);
        await SyncService.syncNow();
        expect(f.status, 'success');
        final tracker = HiveService.readTracker(_id(1))!;
        expect(tracker['title'], 'later', reason: '$hours h');
        expect(tracker['targetValue'], 5.0);
        expect(HiveService.readEntry(_id(11))!['note'], 'later');
        expect((await f.payloadOf(_id(1)))['title'], 'later');
        expect((await f.payloadOf(_id(11)))['note'], 'later');
      }
    });

    test('a copy of the older app ($copy) does not win over an edit and a '
        'deletion another phone made an hour later', () async {
      final at = ago(_day * 30);
      plainTracker(1, title: 'old', at: at);
      plainEntry(11, tracker: 1, note: 'old', at: at);
      await SyncService.syncNow();
      final hourLater = at + 3600000;
      await HiveService.writeTracker(_id(1), {
        ...HiveService.readTracker(_id(1))!,
        'title': 'edited',
        'updatedAtEpochMs': hourLater,
        'deviceId': f.device,
      });
      await delete(11, 'entry', at: hourLater);
      await SyncService.syncNow();
      expect(f.server.rows[_id(11)]!['record_type'], 'tombstone');
      await oldPhone('phone-b', at, pulled: pulled);
      for (var n = 0; n < 2; n++) {
        await SyncService.syncNow();
        expect(HiveService.readTracker(_id(1))!['title'], 'edited');
        expect(HiveService.readEntry(_id(11)), isNull);
        expect((await f.payloadOf(_id(1)))['title'], 'edited');
        expect(f.server.rows[_id(11)]!['record_type'], 'tombstone');
      }
    });

    test('a copy of the older app ($copy) stays as it is when the plain row '
        'is the same version', () async {
      final at = ago(_day * 30);
      await oldPhone('phone-b', at, pulled: pulled);
      plainTracker(1, title: 'old', at: at);
      plainEntry(11, tracker: 1, note: 'old', at: at);
      await SyncService.syncNow();
      final entry = HiveService.readEntry(_id(11))!;
      expect(entry['occurredAtEpochMs'], at);
      expect(entry['updatedAtEpochMs'], first(at));
      expect((await f.payloadOf(_id(11)))['occurredAtEpochMs'], at);
      expect(HiveService.readConflictAudits(), isEmpty);
    });
  }

  test('an edit that was not sent yet keeps its own time', () async {
    final at = ago(_day * 30);
    await oldPhone('phone-b', at, pulled: false);
    await HiveService.writeTrackerEntry(
      _id(11),
      {
        ...HiveService.readEntry(_id(11))!,
        'note': 'not sent',
        'updatedAtEpochMs': at + 500,
      },
      pendingSync: true,
      locallyCreated: false,
    );
    plainTracker(1, title: 'old', at: at);
    plainEntry(11, tracker: 1, note: 'old', at: at);
    await SyncService.syncNow();
    final sent = await f.payloadOf(_id(11));
    expect(sent['note'], 'not sent');
    expect(sent['updatedAtEpochMs'], at + 500);
  });

  test('the time of an old copy: the same version, another one, none', () {
    const minute = 60000;
    const hour = 60 * minute;
    const plain = 1000 * hour;
    for (final late in [0, 11 * hour, 14 * hour, 26 * hour, 345 * minute]) {
      expect(oldCopyTime(plain + late, plain), plain, reason: '$late');
    }
    for (final late in [-hour, 1, 11 * hour + 1, 26 * hour + 15 * minute]) {
      final time = oldCopyTime(plain + late, plain);
      expect(time, plain - 1, reason: '$late');
      expect(oldCopyTime(time, plain), time, reason: 'asked again');
    }
    expect(oldCopyTime(plain, null), plain - 26 * hour);
  });

  test('two versions of the older app shortly after each other: the later one '
      'counts', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'one', at: now - 3600000);
    await SyncService.syncNow();
    plainEntry(11, tracker: 1, note: 'two', at: now - 1800000);
    await SyncService.syncNow();
    expect((await f.payloadOf(_id(11)))['note'], 'two');
  });

  test('another phone read the other times of the same plain row in its own '
      'zone: what is stored stays', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1);
    await SyncService.syncNow();
    final done = writes().length;
    for (final hours in [7, -7]) {
      plainEntry(11, tracker: 1, shift: Duration(hours: hours));
      await SyncService.syncNow();
      expect(
        HiveService.readEntry(_id(11))!['occurredAtEpochMs'],
        ago(_day * 90),
      );
    }
    expect(writes(), hasLength(done));
    expect(HiveService.readConflictAudits(), isEmpty);
  });

  test('a record deleted on this phone does not come back from its plain '
      'row', () async {
    plainTracker(1);
    plainTracker(2);
    plainEntry(11, tracker: 2);
    await SyncService.syncNow();
    await delete(1, 'tracker');
    await delete(11, 'entry');
    for (var n = 0; n < 3; n++) {
      await SyncService.syncNow();
      expect(HiveService.readTracker(_id(1)), isNull, reason: 'run $n');
      expect(HiveService.readEntry(_id(11)), isNull, reason: 'run $n');
    }
    expect(f.server.rows[_id(1)]!['record_type'], 'tombstone');
    expect(f.server.rows[_id(11)]!['record_type'], 'tombstone');
    expect(f.status, 'success');
  });

  test('a record deleted on one phone stays away on the other one and on a '
      'new one, though the plain row is still there', () async {
    plainTracker(1);
    plainTracker(2);
    plainEntry(11, tracker: 2);
    await SyncService.syncNow();
    await f.use('phone-b');
    await SyncService.syncNow();
    await delete(1, 'tracker');
    await delete(11, 'entry');
    await SyncService.syncNow();
    for (final phone in ['phone-a', 'phone-c', 'phone-a', 'phone-b']) {
      await f.use(phone);
      for (var n = 0; n < 3; n++) {
        await SyncService.syncNow();
        expect(HiveService.readTracker(_id(1)), isNull, reason: '$phone $n');
        expect(HiveService.readEntry(_id(11)), isNull, reason: '$phone $n');
        expect(f.server.rows[_id(1)]!['record_type'], 'tombstone');
        expect(f.server.rows[_id(11)]!['record_type'], 'tombstone');
      }
      expect(HiveService.readTracker(_id(2)), isNotNull);
      expect(HiveService.readConflictAudits(), isEmpty, reason: phone);
    }
  });

  test('two phones convert the same rows and agree; the plain row does not '
      'override a later edit', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old');
    await SyncService.syncNow();
    await f.use('phone-b');
    await SyncService.syncNow();
    final row = {...HiveService.readEntry(_id(11))!};
    await HiveService.writeTrackerEntry(_id(11), {
      ...row,
      'note': 'edited',
      'updatedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
      'deviceId': f.device,
      'localSyncPending': true,
    });
    await SyncService.syncNow();
    for (final phone in ['phone-a', 'phone-b', 'phone-c']) {
      await f.use(phone);
      await SyncService.syncNow();
      final done = writes().length;
      await SyncService.syncNow();
      expect(writes(), hasLength(done), reason: phone);
      expect(HiveService.readEntry(_id(11))!['note'], 'edited', reason: phone);
      expect((await f.payloadOf(_id(11)))['note'], 'edited');
      expect(
        HiveService.readConflictAudits().where((a) => a['needsReview'] == true),
        isEmpty,
        reason: phone,
      );
    }
  });

  test('"sync again" keeps a record that only the plain table has', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1);
    await SyncService.syncNow();
    // The goal is only on the phone: a tracker taken in anew would lose it.
    await HiveService.writeTracker(_id(1), {
      ...HiveService.readTracker(_id(1))!,
      'targetValue': 5.0,
    });
    f.server.rows.clear();
    await SyncService.resync();
    expect(HiveService.readTracker(_id(1))!['targetValue'], 5.0);
    expect(HiveService.readEntry(_id(11)), isNotNull);
    await SyncService.syncNow();
    expect(f.server.rows.keys, unorderedEquals([_id(1), _id(11)]));
  });

  test('a plain version an older app writes later is taken in and stored '
      'encrypted', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old');
    await SyncService.syncNow();
    plainEntry(11, tracker: 1, note: 'from the older app', at: now - 1000);
    await SyncService.syncNow();
    await SyncService.syncNow();
    expect((await f.payloadOf(_id(11)))['note'], 'from the older app');
  });

  test('a conversion that breaks off goes on with the next run', () async {
    // More than one write of new rows; the first is stored.
    const all = EncryptedSyncRepository.maxBulkRows + 8;
    for (var n = 1; n <= all; n++) {
      plainTracker(n);
    }
    var left = 1;
    f.server.answer = (r) async {
      if (newRowsOf(r) == null || left-- > 0) return null;
      throw http.ClientException('gone');
    };
    await SyncService.syncNow();
    expect(f.server.rows, hasLength(EncryptedSyncRepository.maxBulkRows));
    expect(HiveService.readTrackers(), hasLength(all));
    f.server.answer = null;
    await SyncService.syncNow(manual: true);
    expect(f.server.rows, hasLength(all));
    expect(f.status, 'success');
  });

  test('a run that ends between the encrypted and the plain records loses '
      'nothing and brings nothing back', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old');
    plainEntry(12, tracker: 1, note: 'gone');
    await SyncService.syncNow();
    await HiveService.writeTrackerEntry(_id(11), {
      ...HiveService.readEntry(_id(11))!,
      'note': 'edited',
      'updatedAtEpochMs': now,
      'deviceId': f.device,
    }, pendingSync: true);
    await delete(12, 'entry');
    await SyncService.syncNow(manual: true);
    // Only the plain tables have this one.
    plainEntry(13, tracker: 1, note: 'plain only');

    await f.use('phone-b');
    f.server.answer = (r) async {
      if (r.method != 'GET' || !r.url.path.contains('/tracker')) return null;
      if (HiveService.readEntry(_id(11)) == null) return null;
      throw http.ClientException('gone');
    };
    await SyncService.syncNow(manual: true);
    expect(f.status, isNot('success'));
    expect(HiveService.readEntry(_id(11))!['note'], 'edited');
    f.server.answer = null;
    for (final phone in ['phone-b', 'phone-a']) {
      await f.use(phone);
      await SyncService.syncNow(manual: true);
      expect(f.status, 'success');
      expect(HiveService.readEntry(_id(11))!['note'], 'edited');
      expect(HiveService.readEntry(_id(12)), isNull);
      expect(HiveService.readEntry(_id(13))!['note'], 'plain only');
    }
    expect(f.server.rows[_id(12)]!['record_type'], 'tombstone');
  });

  test('a plain version of a phone whose clock was more than a day ahead wins '
      'over an unsent edit, which is kept to be looked at', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old');
    await SyncService.syncNow();
    await HiveService.writeTrackerEntry(_id(11), {
      ...HiveService.readEntry(_id(11))!,
      'note': 'edited',
      'updatedAtEpochMs': now,
      'deviceId': f.device,
    }, pendingSync: true);
    final ahead = now + const Duration(hours: 40).inMilliseconds;
    plainEntry(11, tracker: 1, note: 'clock ahead', at: ahead);
    for (var n = 0; n < 2; n++) {
      await SyncService.syncNow(manual: true);
    }
    expect(HiveService.readEntry(_id(11))!['note'], 'clock ahead');
    final kept = HiveService.readConflictAudits().where(
      (a) =>
          '${a['localSnapshot']}'.contains('edited') &&
          a['chosenSide'] == 'remote',
    );
    expect(kept, hasLength(1));
    expect(kept.single['needsReview'], isTrue);
  });

  // The cursor of the older app held the wall clock of a phone for UTC, so it
  // lies hours ahead of an edit that was made after its last run.
  Future<void> editAfterTheLastRun({required int? lastRun}) async {
    final plainAt = ago(const Duration(hours: 2, minutes: 7));
    plainTracker(1, title: 'old', at: plainAt);
    plainEntry(11, tracker: 1, note: 'old', at: plainAt);
    await oldPhone(
      'phone-a',
      ago(const Duration(hours: 1, milliseconds: 77)),
      pulled: false,
    );
    await HiveService.writeTracker(_id(1), {
      ...HiveService.readTracker(_id(1))!,
      'title': 'typed later',
    });
    await HiveService.updateScopedMeta({
      'lastSyncAtEpochMs': plainAt + const Duration(hours: 3).inMilliseconds,
      if (lastRun != null)
        'syncLogs': [
          {'at': now, 'status': 'error'},
          {'at': lastRun, 'status': 'ok'},
          {'at': ago(_day), 'status': 'ok'},
        ],
    });
  }

  test('an edit after the last run of the older app stays, though its cursor '
      'lies ahead', () async {
    await editAfterTheLastRun(lastRun: ago(const Duration(hours: 2)));
    await SyncService.syncNow(manual: true);
    await SyncService.syncNow(manual: true);
    expect(f.status, 'success');
    expect(HiveService.readTracker(_id(1))!['title'], 'typed later');
    expect((await f.payloadOf(_id(1)))['title'], 'typed later');
  });

  for (final known in [true, false]) {
    test('an edit that may have missed the last run of the older app is shown '
        'when it loses (run known: $known)', () async {
      await editAfterTheLastRun(
        lastRun: known ? ago(const Duration(minutes: 58)) : null,
      );
      await SyncService.syncNow(manual: true);
      expect(HiveService.readTracker(_id(1))!['title'], 'old');
      final kept = HiveService.readConflictAudits().where(
        (a) => '${a['localSnapshot']}'.contains('typed later'),
      );
      expect(kept, hasLength(1));
      expect(kept.single['needsReview'], isTrue);
    });
  }

  test('a deletion of the older app stays the later one', () async {
    // Phone B has pulled the entry; phone A deleted it half an hour after it
    // was written. No plain row is left.
    final at = ago(const Duration(hours: 5));
    plainTracker(1, at: at);
    await oldPhone('phone-b', at, pulled: true);
    // Its runs stopped at the row that was gone; its copy may be stamped later.
    await HiveService.updateScopedMeta({
      'syncLogs': [
        {'at': at - 60000, 'status': 'ok'},
      ],
    });
    await oldPhone('phone-a', at, pulled: false);
    await HiveService.writeTrackerEntry(_id(11), {
      ...HiveService.readEntry(_id(11))!,
      'isDeleted': true,
      'updatedAtEpochMs': at + const Duration(minutes: 30).inMilliseconds,
    }, pendingSync: false);
    await HiveService.updateScopedMeta({'lastSyncAtEpochMs': now});
    for (final phone in ['phone-a', 'phone-b', 'phone-a', 'phone-b']) {
      await f.use(phone);
      await SyncService.syncNow(manual: true);
    }
    for (final phone in ['phone-a', 'phone-b']) {
      await f.use(phone);
      final row = HiveService.readEntry(_id(11));
      expect(row == null || row['isDeleted'] == true, isTrue, reason: phone);
    }
  });

  test('the older plain version is not shown in place of a record that cannot '
      'be read', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old');
    await SyncService.syncNow(manual: true);
    f.server.rows[_id(11)]!['ciphertext_b64'] = 'AAAA';
    await f.use('phone-b');
    await SyncService.syncNow(manual: true);
    expect(HiveService.readTracker(_id(1)), isNotNull);
    expect(HiveService.readEntry(_id(11)), isNull);
  });

  test('an edit an older app makes a day after a deletion comes back on every '
      'phone, also on a new one', () async {
    plainTracker(1);
    plainEntry(11, tracker: 1, note: 'old');
    await SyncService.syncNow(manual: true);
    await delete(11, 'entry', at: ago(_day * 3));
    await SyncService.syncNow(manual: true);
    plainEntry(11, tracker: 1, note: 'edited later', at: ago(_day));
    for (final phone in ['phone-b', 'phone-a']) {
      await f.use(phone);
      await SyncService.syncNow(manual: true);
      expect(
        HiveService.readEntry(_id(11))?['note'],
        'edited later',
        reason: phone,
      );
    }
  });

  test('the last good run of an older app: the newest entry, never a time '
      'ahead', () {
    Map<String, dynamic> log(int at, [String status = 'ok']) => {
      'at': at,
      'status': status,
    };
    expect(lastGoodRunAt([log(9, 'error'), log(7), log(8)], 10), 7);
    expect(lastGoodRunAt([log(20), log(7)], 10), isNull);
    expect(lastGoodRunAt([log(9, 'error')], 10), isNull);
    expect(lastGoodRunAt([], 10), isNull);
  });
}
