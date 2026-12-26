// L2-132: an undo is a new edit. What was undone after it had been sent stays
// undone, here and on the other devices, whatever time the version had.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/tracker_undo_versions.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/undo_versions.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';
import '../../support/sync_devices_fixture.dart';

const _t = '10000000-0000-4000-8000-000000000001';
const _p = '10000000-0000-4000-8000-000000000002';
const _e = '10000000-0000-4000-8000-000000000003';

String _owner() => ownerRefForScope(HiveService.currentScope());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  late TrackerHiveExecutor ex;
  late int now;

  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    f = SyncDevicesFixture();
    await f.start('phone-a');
    ex = TrackerHiveExecutor(others: FakeExecutor());
    TrackerUndoVersions.bind();
  });
  tearDown(() async {
    UndoVersions.reset();
    await f.stop();
  });

  for (final (kind, box, entity, id, title) in [
    ('tracker', 'trackers', 'tracker', _t, 'title'),
    ('plan', 'tracker_plans', 'tracker_plan', _p, 'title'),
    ('entry', 'tracker_entries', 'tracker_entry', _e, 'note'),
  ]) {
    group(kind, () {
      Json row(int at, String text) => switch (kind) {
        'tracker' => syncTracker(_t, at: at, device: 'phone-a', title: text),
        'plan' => syncPlan(
          _p,
          at: at,
          device: 'phone-a',
          tracker: _t,
          title: text,
        ),
        _ => {
          ...syncEntry(_e, at: at, device: 'phone-a', tracker: _t, note: text),
          'localSyncPending': true,
          'localSyncCreated': true,
        },
      };
      String target([String? other]) =>
          '${other ?? box}/${HiveService.currentScope()}/$id';
      Json? stored() => HiveService.readTrackerRecordInScope(
        box,
        HiveService.currentScope(),
        id,
      );

      Future<void> commit(String key, WriteOp op, List<WriteStep> steps) async {
        final plan = WriteGate.planSteps(
          StepsWriteRequest(
            kind: 'tracker',
            op: op,
            recordId: id,
            ownerRef: _owner(),
            source: WriteSource.ui,
            occurredAt: kNow - 10,
            idempotencyKey: key,
            steps: steps,
          ),
          kCtx,
        ).plan!;
        expect((await WriteGate.commit(plan, ex)).ok, isTrue);
      }

      Future<void> put(String key, WriteOp op, Json payload) =>
          commit(key, op, [
            WriteStep(
              stepNo: 0,
              store: StoreKind.hive,
              op: op,
              target: target(),
              payload: payload,
            ),
          ]);

      Future<void> undo(String key) async => expect(
        (await undoPlanned(
          ex,
          'j-$key',
          ownerRef: _owner(),
          nowMs: DateTime.now().millisecondsSinceEpoch,
        )).status,
        UndoStatus.undone,
      );

      Future<void> sync() async {
        await SyncService.syncNow();
        expect(f.status, 'success');
      }

      Future<void> everywhere(String? text) async {
        for (final device in ['phone-a', 'phone-b', 'phone-a']) {
          await f.use(device);
          await sync();
          await sync();
          expect(stored()?[title], text, reason: device);
        }
        expect(
          HiveService.readConflictAudits().where((a) => a['needsReview']),
          isEmpty,
        );
      }

      setUp(() async {
        if (kind != 'tracker') {
          await HiveService.writeTracker(
            _t,
            syncTracker(_t, at: now - 900000, device: 'phone-a', title: 'T'),
          );
        }
        await put('new', WriteOp.create, row(now - 600000, 'First'));
        await sync();
        await f.use('phone-b');
        await sync();
        await f.use('phone-a');
      });

      for (final (name, ahead) in [
        ('', 0),
        (', the clock was ahead', 86400000),
      ]) {
        test('corrected, sent, undone, sent$name', () async {
          await put('fix', WriteOp.update, row(now + ahead, 'Second'));
          await sync();
          await undo('fix');
          expect(stored()![title], 'First');
          expect(stored()!['updatedAtEpochMs'], greaterThan(now + ahead));
          await everywhere('First');
        });

        test('deleted, sent, undone, sent$name', () async {
          await commit('del', WriteOp.delete, [
            WriteStep(
              stepNo: 0,
              store: StoreKind.hive,
              op: WriteOp.create,
              target: target('tombstones'),
              payload: {
                'id': id,
                'entityType': entity,
                'deletedAtEpochMs': now + ahead,
                'deviceId': 'phone-a',
              },
            ),
            WriteStep(
              stepNo: 1,
              store: StoreKind.hive,
              op: WriteOp.delete,
              target: target(),
            ),
          ]);
          await sync();
          expect(f.server.rows[id]!['deleted_at'], isNotNull);
          await undo('del');
          expect(HiveService.readTombstone(id), isNull);
          await everywhere('First');
        });
      }

      test('created, sent, undone, sent', () async {
        await undo('new');
        expect(stored(), isNull);
        await everywhere(null);
      });

      if (kind == 'tracker') {
        test('created, then something was written under it: the undo is '
            'refused', () async {
          await HiveService.writeTrackerEntry(
            _e,
            syncEntry(_e, at: now, device: 'phone-a', tracker: _t, note: 'x'),
          );
          final r = await undoPlanned(
            ex,
            'j-new',
            ownerRef: _owner(),
            nowMs: now,
          );
          expect(r.status, UndoStatus.interfered);
          expect(stored()![title], 'First');
          expect(HiveService.readTombstone(id), isNull);
        });
      }

      test(
        'two edits are undone one after the other, sent in between',
        () async {
          await put('one', WriteOp.update, row(now, 'Second'));
          await put('two', WriteOp.update, row(now + 1, 'Third'));
          await sync();
          await undo('two');
          await sync();
          await undo('one');
          await everywhere('First');
        },
      );

      test('an edit in between is still not undone', () async {
        await put('one', WriteOp.update, row(now, 'Second'));
        await put('two', WriteOp.update, row(now + 1, 'Third'));
        final r = await undoPlanned(
          ex,
          'j-one',
          ownerRef: _owner(),
          nowMs: now + 2,
        );
        expect(r.status, UndoStatus.interfered);
        expect(stored()![title], 'Third');
      });
    });
  }
}
