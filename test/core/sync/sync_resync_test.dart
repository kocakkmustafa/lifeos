// "Yeniden eşitle" karar mantığı (saf): yedek seçimi ve çekim sonrası plan.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_resync.dart';

ResyncLocal _l(
  String id,
  int updated, {
  bool pending = false,
  ResyncKind kind = ResyncKind.entry,
}) => ResyncLocal(
  id: id,
  kind: kind,
  updatedAtEpochMs: updated,
  pendingLocalChange: pending,
);

void main() {
  const cursor = 1000;

  test('selection backs up held and unsent records, nothing else', () {
    final s = selectResyncBackup(
      local: [
        _l('held', 10),
        _l('edited-after-cursor', 2000),
        _l('pending', 10, pending: true),
        _l('clean-old', 10),
      ],
      heldIds: {'held'},
      cursorEpochMs: cursor,
    );
    expect(s.heldIds, {'held'});
    expect(s.unsentIds, {'edited-after-cursor', 'pending'});
    expect(s.backupIds, {'held', 'edited-after-cursor', 'pending'});
  });

  test(
    'plan: server authority, tombstoned updates discarded, rest requeued',
    () {
      final s = selectResyncBackup(
        local: [
          _l('held-gone', 10),
          _l('held-back-on-server', 10),
          _l('edit-tombstoned', 2000),
          _l('edit-ok', 2000),
        ],
        heldIds: {'held-gone', 'held-back-on-server'},
        cursorEpochMs: cursor,
      );
      final plan = planResyncAfterPull(
        selection: s,
        remoteIds: {'held-back-on-server', 'edit-tombstoned'},
        remoteTombstoneIds: {'edit-tombstoned'},
      );
      expect(plan.removeAbsent, {'held-gone'});
      expect(plan.discardTombstoned, {'edit-tombstoned'});
      expect(plan.requeue, {'edit-ok'});
    },
  );

  test('absent-and-unchanged records share the held fate', () {
    final ids = absentUnchangedAfterPull(
      local: [_l('old-absent', 10), _l('old-present', 10), _l('new', 5000)],
      remoteIds: {'old-present'},
      cursorEpochMs: cursor,
      nowEpochMs: 10 * 86400000 * 10,
    );
    expect(ids, {'old-absent'});
  });
}
