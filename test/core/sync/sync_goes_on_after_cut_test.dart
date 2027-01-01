// A run that is cut at any request and goes on later ends like a run that was
// not cut: what another device deleted stays away, what it changed is not shown
// in the older form that still lies in a plain table, and nothing of it is
// written over. Generated: kind of record × form of the row on the server ×
// where the reading began × every request of the run; the ways to go on take
// turns. One server in memory; no evidence about a real one.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../support/sync_devices_fixture.dart';

String _id(int n) => '30000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

/// How this app finds the row another device wrote.
enum _Form {
  readable,
  newer, // of a newer app version
  damaged,
  foreign, // a deletion of a type this app does not know
  laterKind, // of the kind `record`; deleted: erased for good as one
}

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

/// A record of the server: deleted or changed there, known here before or not.
typedef _Case = ({String id, bool deleted, bool known});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final parent = _id(1), last = _id(99);
  final now = DateTime.now().millisecondsSinceEpoch;
  final knownAt = now - 600000, newAt = now - 1000, oldAt = now - 90000000;

  List<_Case> casesOf(_Form form, {required bool fromPlace}) {
    var n = 10;
    return [
      for (final known in [if (fromPlace) true, false])
        for (final deleted in [true, if (form != _Form.foreign) false])
          (id: _id(n++), deleted: deleted, known: known),
    ];
  }

  Json row(String kind, String id, int at, String text) => kind == 'tracker'
      ? syncTracker(id, at: at, device: 'phone-b', title: text)
      : syncEntry(id, at: at, device: 'phone-b', tracker: parent, note: text);

  Json plain(String kind, String id) {
    final at = DateTime.fromMillisecondsSinceEpoch(
      oldAt,
      isUtc: true,
    ).toIso8601String();
    return {
      'id': id,
      'user_id': SyncDevicesFixture.account,
      if (kind == 'tracker') ...{
        'title': 'Old',
        'value_type': 'number',
        'is_archived': false,
      } else ...{
        'tracker_id': parent,
        'occurred_at': at,
        'entry_date': '2026-12-01',
        'value_num': 1,
        'note': 'Old',
        'is_deleted': false,
      },
      'created_at': at,
      'updated_at': at,
    };
  }

  /// null: the server has only the marker that the record was erased for good.
  Future<Json?> theirs(String kind, _Form form, _Case c) async {
    if (form == _Form.laterKind) {
      if (c.deleted) return null;
      return {
        ...await SyncDevicesFixture.seal(
          'record',
          row(kind, c.id, newAt, 'New'),
          author: 'phone-b',
          format: 2,
        ),
      };
    }
    final format = form == _Form.newer ? 99 : 1;
    final sealed = c.deleted
        ? await SyncDevicesFixture.seal(
            'tombstone',
            {
              'id': c.id,
              'entityType': form == _Form.foreign
                  ? 'later_type'
                  : kind == 'tracker'
                  ? 'tracker'
                  : 'tracker_entry',
              'deletedAtEpochMs': newAt,
            },
            author: 'phone-b',
            format: format,
            deletedAt: DateTime.fromMillisecondsSinceEpoch(newAt, isUtc: true),
          )
        : await SyncDevicesFixture.seal(
            kind,
            row(kind, c.id, newAt, 'New'),
            author: 'phone-b',
            format: format,
          );
    return {...sealed, if (form == _Form.damaged) 'ciphertext_b64': '%'};
  }

  /// One world, cut at request [cutAt]; false when the run has fewer requests
  /// and was therefore not cut.
  Future<bool> live(
    String kind,
    _Form form,
    _GoesOn goesOn, {
    required bool fromPlace,
    required int cutAt,
  }) async {
    final f = SyncDevicesFixture();
    await f.start('phone-a');
    try {
      final cases = casesOf(form, fromPlace: fromPlace);
      Future<void> put(String kind, Json payload) async => f.server.put(
        await SyncDevicesFixture.seal(kind, payload, author: 'phone-b'),
      );
      if (fromPlace) {
        await put('tracker', row('tracker', parent, knownAt, 'Parent'));
        for (final c in cases.where((c) => c.known)) {
          await put(kind, row(kind, c.id, knownAt, 'Known'));
        }
        await _run();
        await _run();
        expect(f.status, 'success');
        expect((f.meta['syncSentVersions'] as Map)['readUpTo'], isPositive);
      } else {
        await put('tracker', row('tracker', parent, knownAt, 'Parent'));
      }
      for (final c in cases) {
        if (await theirs(kind, form, c) case final next?) {
          f.server.put(next);
        } else {
          f.server.rows.remove(c.id);
          f.server.put({
            'user_id': SyncDevicesFixture.account,
            'id': c.id,
            'entity_type': 'record',
            'deleted_at': DateTime.now().toUtc().toIso8601String(),
          }, table: 'tracker_erasure_markers');
        }
        f.server.put(
          plain(kind, c.id),
          table: kind == 'tracker' ? 'trackers' : 'tracker_entries',
        );
      }
      await put(kind, row(kind, last, newAt, 'Last'));
      final onServer = {for (final c in cases) c.id: f.server.rows[c.id]};

      f.server.pageLimit = 1;
      var requests = 0;
      var wasCut = false;
      void cut(int at) {
        requests = 0;
        f.server.answer = (request) async {
          requests++;
          final once = goesOn == _GoesOn.inTheSameRun;
          if (once ? requests != at : requests < at) return null;
          wasCut = true;
          if (goesOn == _GoesOn.afterAccountChange) {
            ScopeService.setCurrentUserId('synthetic-account-b');
            return null;
          }
          // Not a lost connection: that one the client asks again, for seconds.
          return SyncMemoryServer.refuse(request, 'XX000', 500);
        };
      }

      cut(cutAt);
      await _run();
      final cutOnce = wasCut;
      if (goesOn == _GoesOn.afterSecondCut) {
        cut(3);
        await _run();
      }
      f.server.answer = null;
      ScopeService.setCurrentUserId(SyncDevicesFixture.account);
      if (goesOn == _GoesOn.afterRestart) await f.use('phone-a');
      for (var run = 1; run <= 2; run++) {
        await _run();
        Object? here(String id) {
          if (kind == 'tracker') return HiveService.readTracker(id)?['title'];
          return HiveService.readEntry(id)?['note'];
        }

        final where =
            'cut at request $cutAt, ${goesOn.name}, run $run after it';
        for (final c in cases) {
          final wanted = form == _Form.readable
              ? (c.deleted ? null : 'New')
              : (c.known && !(form == _Form.laterKind && c.deleted)
                    ? 'Known'
                    : null);
          expect(here(c.id), wanted, reason: '$where: $c');
          expect(
            f.server.rows[c.id],
            onServer[c.id],
            reason: '$where: $c on the server',
          );
        }
        expect(here(last), 'Last', reason: where);
      }
      return cutOnce;
    } finally {
      await f.stop();
    }
  }

  for (final (k, kind) in ['tracker', 'entry'].indexed) {
    for (final form in _Form.values) {
      for (final fromPlace in [true, false]) {
        test('$kind, row ${form.name}, '
            '${fromPlace ? 'read from the last place' : 'first reading'}: '
            'cut at every request', () async {
          var cutAt = 1;
          while (await live(
            kind,
            form,
            _GoesOn.values[(cutAt + k * 2 + form.index) %
                _GoesOn.values.length],
            fromPlace: fromPlace,
            cutAt: cutAt,
          )) {
            cutAt++;
          }
          // Every page of both tables was a place to cut.
          expect(cutAt, greaterThan(8));
        });
      }
    }
  }
}
