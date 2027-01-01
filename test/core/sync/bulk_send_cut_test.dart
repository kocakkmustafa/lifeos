// A run that sends new records many at a time and is cut at any request ends,
// once it goes on, like a run that was not cut: what another device deleted or
// changed meanwhile is not written over and does not come back, what was erased
// for good here stays away, and nothing is stored twice. Generated: kind of
// record × where the reading began × whether the server had stored the request
// before the answer was lost × every request of the run; the ways to go on take
// turns. One server in memory; no evidence about a real one.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';

import '../../support/encrypted_sync_server.dart';
import '../../support/sync_devices_fixture.dart';

String _id(int n) => '40000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

final _parent = _id(1);

// Settled on both sides before the run.
final _deletedThere = _id(11);
final _editedHere = _id(12);
final _deletedHere = _id(13);
final _untouched = _id(14);
final _settled = [_deletedThere, _editedHere, _deletedHere, _untouched];

// New here. Another device stores the same ids just before the first write.
final _new = [_id(21), _id(22), _id(23)];
final _laterThere = _id(31);
final _goneThere = _id(32);
final _olderThere = _id(33);
final _erasedHere = _id(41);

enum _GoesOn {
  inTheSameRun, // its own second attempt
  inTheNextRun,
  afterRestart,
  afterAccountChange,
  afterSecondCut,
}

/// A run without its wait of seconds before the second attempt.
Future<void> _run() => runZoned(
  SyncService.syncNow,
  zoneSpecification: ZoneSpecification(
    createTimer: (_, parent, zone, wait, then) => parent.createTimer(
      zone,
      wait == const Duration(seconds: 2) ? Duration.zero : wait,
      then,
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.now().millisecondsSinceEpoch;
  final knownAt = now - 600000, hereAt = now - 60000, newAt = now - 1000;

  Json row(
    String kind,
    String id,
    int at,
    String text, {
    String device = 'phone-a',
  }) => kind == 'tracker'
      ? syncTracker(id, at: at, device: device, title: text)
      : syncEntry(id, at: at, device: device, tracker: _parent, note: text);

  Future<void> writeHere(String kind, Json raw) => kind == 'tracker'
      ? HiveService.writeTracker(raw['id'] as String, raw)
      : HiveService.writeTrackerEntry(
          raw['id'] as String,
          raw,
          pendingSync: true,
          locallyCreated: raw['id'] != _editedHere && raw['id'] != _deletedHere,
        );

  /// What this device shows of [id]; null: nothing, or a deletion.
  Object? here(String kind, String id) {
    if (kind == 'tracker') return HiveService.readTracker(id)?['title'];
    final entry = HiveService.readEntry(id);
    return entry?['isDeleted'] == true ? null : entry?['note'];
  }

  /// One world, cut at request [cutAt]; false when the run has fewer requests
  /// and was therefore not cut.
  Future<bool> live(
    String kind,
    _GoesOn goesOn, {
    required bool fromPlace,
    required bool stored,
    required int cutAt,
  }) async {
    final f = SyncDevicesFixture();
    await f.start('phone-a');
    try {
      Future<void> put(Json raw) async => f.server.put(
        await SyncDevicesFixture.seal(kind, raw, author: 'phone-b'),
      );
      Future<void> putDeletion(String id) async => f.server.put(
        await SyncDevicesFixture.seal(
          'tombstone',
          {
            'id': id,
            'entityType': kind == 'tracker' ? 'tracker' : 'tracker_entry',
            'deletedAtEpochMs': newAt,
          },
          author: 'phone-b',
          deletedAt: DateTime.fromMillisecondsSinceEpoch(newAt, isUtc: true),
        ),
      );
      f.server.put(
        await SyncDevicesFixture.seal(
          'tracker',
          row('tracker', _parent, knownAt, 'Parent', device: 'phone-b'),
          author: 'phone-b',
        ),
      );
      for (final id in _settled) {
        await put(row(kind, id, knownAt, 'Known', device: 'phone-b'));
      }
      await _run();
      await _run();
      expect(f.status, 'success');
      if (!fromPlace) {
        // As after a week: everything is read again.
        await HiveService.updateScopedMeta({
          'syncSentVersions': {
            for (final MapEntry(:key, :value)
                in (f.meta['syncSentVersions'] as Map).entries)
              if (key != 'readUpTo') key: value,
          },
        });
      }

      for (final id in [
        ..._new,
        _laterThere,
        _goneThere,
        _olderThere,
        _erasedHere,
        _editedHere,
      ]) {
        await writeHere(kind, row(kind, id, hereAt, 'Mine'));
      }
      if (kind == 'tracker') {
        await HiveService.writeTombstoneRaw({
          'id': _deletedHere,
          'entityType': 'tracker',
          'deletedAtEpochMs': hereAt,
          'deviceId': 'phone-a',
        });
        await HiveService.deleteTracker(_deletedHere);
      } else {
        await writeHere(kind, {
          ...row(kind, _deletedHere, hereAt, 'Known'),
          'isDeleted': true,
        });
      }

      // What happens elsewhere, and an erasure here, between the reading and
      // the first write; at the latest when the run was cut.
      var happened = false;
      Future<void> meanwhile() async {
        if (happened) return;
        happened = true;
        await putDeletion(_deletedThere);
        await putDeletion(_goneThere);
        await put(row(kind, _laterThere, newAt, 'Theirs', device: 'phone-b'));
        await put(row(kind, _olderThere, knownAt, 'Theirs', device: 'phone-b'));
        await HiveService.writePermanentErasures({_erasedHere: kind});
        await (kind == 'tracker'
            ? HiveService.deleteTracker(_erasedHere)
            : HiveService.deleteTrackerEntry(_erasedHere));
        f.server.put({
          'user_id': SyncDevicesFixture.account,
          'id': _erasedHere,
          'entity_type': kind,
          'deleted_at': DateTime.now().toUtc().toIso8601String(),
        }, table: 'tracker_erasure_markers');
      }

      /// The server without a cut. It takes nothing back that was erased.
      Future<http.Response?> serve(http.Request r) async {
        if (r.url.path.endsWith('erase_tracker_records')) {
          return SyncMemoryServer.reply(r, true);
        }
        if (r.url.path.endsWith(kEncryptedSyncTable) && r.method != 'GET') {
          if (newRowsOf(r) != null) await meanwhile();
          if (happened && r.body.contains(_erasedHere)) {
            return SyncMemoryServer.refuse(r, '23514', 400);
          }
        }
        return null;
      }

      var wasCut = false;
      void cut(int at) {
        var requests = 0;
        var passes = false;
        f.server.answer = (r) async {
          if (passes) return null; // the request a cut one is stored with
          requests++;
          final once = goesOn == _GoesOn.inTheSameRun;
          if (once ? requests != at : requests < at) return serve(r);
          wasCut = true;
          if (stored && requests == at) {
            final refused = await serve(r);
            if (refused == null) {
              passes = true;
              await f.server.send(r);
              passes = false;
            }
          }
          if (goesOn == _GoesOn.afterAccountChange) {
            ScopeService.setCurrentUserId('synthetic-account-b');
          }
          // Not a lost connection: that one the client asks again, for seconds.
          return SyncMemoryServer.refuse(r, 'XX000', 500);
        };
      }

      f.server.pageLimit = 3;
      cut(cutAt);
      await _run();
      final cutOnce = wasCut;
      if (goesOn == _GoesOn.afterAccountChange && cutOnce) {
        expect(HiveService.readTrackers(), isEmpty);
        expect(SyncSendQueue.read().ids, isEmpty);
      }
      if (goesOn == _GoesOn.afterSecondCut) {
        cut(4);
        await _run();
      }
      ScopeService.setCurrentUserId(SyncDevicesFixture.account);
      await meanwhile();
      f.server.answer = serve;
      if (goesOn == _GoesOn.afterRestart) await f.use('phone-a');

      final where =
          'cut at request $cutAt${stored ? ' (stored)' : ''}, ${goesOn.name}';
      for (var run = 1; run <= 3; run++) {
        await _run();
        // Never back, in no run.
        for (final id in [_deletedHere, _erasedHere]) {
          expect(here(kind, id), isNull, reason: '$where, run $run: $id');
        }
        for (final id in [_deletedThere, _goneThere]) {
          expect(
            f.server.rows[id]!['record_type'],
            'tombstone',
            reason: '$where, run $run: $id',
          );
        }
        expect(f.server.rows, isNot(contains(_erasedHere)), reason: where);
      }

      expect(f.status, 'success', reason: '$where ${f.meta['lastSyncError']}');
      expect(SyncSendQueue.read().ids, isEmpty, reason: where);
      final wanted = {
        for (final id in [..._new, _olderThere, _editedHere]) id: 'Mine',
        _untouched: 'Known',
        _laterThere: 'Theirs',
        _deletedThere: null,
        _goneThere: null,
        _deletedHere: null,
        _erasedHere: null,
      };
      for (final MapEntry(key: id, value: text) in wanted.entries) {
        expect(here(kind, id), text, reason: '$where: $id here');
        if (text == null) continue;
        final there = await f.payloadOf(id);
        expect(
          there[kind == 'tracker' ? 'title' : 'note'],
          text,
          reason: '$where: $id on the server',
        );
      }
      for (final id in _new) {
        expect(f.server.rows[id]!['revision'], 1, reason: '$where: $id');
      }
      expect(
        kind == 'tracker'
            ? f.server.rows[_deletedHere]!['record_type'] == 'tombstone'
            : (await f.payloadOf(_deletedHere))['isDeleted'],
        isTrue,
        reason: where,
      );
      // Rows stay with their account.
      expect(
        jsonEncode([for (final r in f.server.rows.values) r['user_id']]),
        isNot(contains('synthetic-account-b')),
      );
      return cutOnce;
    } finally {
      await f.stop();
    }
  }

  for (final (k, kind) in ['tracker', 'entry'].indexed) {
    for (final fromPlace in [true, false]) {
      for (final stored in [false, true]) {
        test('$kind, ${fromPlace ? 'read from the last place' : 'all read'}, '
            'the cut request was ${stored ? '' : 'not '}stored: '
            'cut at every request', () async {
          var cutAt = 1;
          while (await live(
            kind,
            _GoesOn.values[(cutAt + k * 2 + (stored ? 1 : 0)) %
                _GoesOn.values.length],
            fromPlace: fromPlace,
            stored: stored,
            cutAt: cutAt,
          )) {
            cutAt++;
          }
          expect(cutAt, greaterThan(20));
        }, timeout: const Timeout(Duration(minutes: 3)));
      }
    }
  }
}
