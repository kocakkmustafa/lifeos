// L2-084: the gate families of a life plan keep the owner the rows belong to
// NOW, so an undo of the device guest never removes rows an account took
// over. In-memory SQLite; synthetic values only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_084.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

const _a = 'synthetic-a';

void main() {
  late AppDatabase db;
  late Directory dir;
  late DriftJournaledWriter gate;
  final key = List<int>.generate(32, (i) => i + 5);
  final now = DateTime.utc(2026, 12, 3, 9);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_084_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    await HiveService.writeAppMeta({'schemaVersion': 1});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(
      db,
      families: writeFamilies(
        db,
        extra: [LifePlanFamily(db), LifePlanProgressFamily(db)],
      ),
    );
  });

  tearDown(() async {
    await db.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> claimBy(String scope) => HiveService.writeAppMeta({
    'schemaVersion': 1,
    GuestDataClaim.metaKey: {GuestDataClaim.ownerField: scope},
  });

  LifePlanStoryWrite w(String id) => LifePlanStoryWrite(
    gate: gate,
    owner: OwnerAtWrite(ScopeService.guestScope),
    key: 'k-$id',
    storyRecordId: id,
    source: WriteSource.chat,
    occurredAt: now,
  );

  Future<(String, String)> guestPlanWithStep() async {
    final writes = LifePlanStoryWrites(db);
    final plan = await writes.writePlan(
      w('s-1'),
      type: 'project',
      title: 'garden shed',
      keyOf: (s) => s.toLowerCase(),
      horizon: '',
      targetDate: '',
      now: now,
    );
    expect(plan.ok, isTrue);
    final goal = (await db.select(db.longTermGoals).get()).single;
    expect(goal.ownerRef, FinanceOwnerRefs.unclaimed);
    final step = await writes.writeProgress(
      w('s-2'),
      goalId: goal.id,
      percent: 30,
      day: '2026-12-03',
      now: now,
    );
    expect(step.ok, isTrue);
    return (plan.journalId!, step.journalId!);
  }

  Future<(int, int)> counts() async => (
    (await db.select(db.longTermGoals).get()).length,
    (await db.select(db.goalProgressLogs).get()).length,
  );

  test('a claim of the bare rows keeps the guest\'s undo of the step and '
      'of the plan away from them', () async {
    final (planJ, stepJ) = await guestPlanWithStep();
    await claimBy(_a);
    for (final j in [stepJ, planJ]) {
      final undo = await gate.undo(j, ownerRef: 'guest');
      expect(undo.status, UndoStatus.interfered, reason: j);
    }
    expect(await counts(), (1, 1));
  });

  test('after the rows were adopted the guest\'s undo removes nothing of '
      'the account', () async {
    final (planJ, stepJ) = await guestPlanWithStep();
    await claimBy(_a);
    await OwnedRows.adopt(db);
    final goal = (await db.select(db.longTermGoals).get()).single;
    expect(goal.ownerRef, FinanceOwnerRefs.forScope(_a));
    for (final j in [stepJ, planJ]) {
      final undo = await gate.undo(j, ownerRef: 'guest');
      expect(undo.status, isNot(UndoStatus.undone), reason: j);
    }
    expect(await counts(), (1, 1));
  });

  test('without a claim the guest\'s undo works, step first', () async {
    final (planJ, stepJ) = await guestPlanWithStep();
    for (final j in [stepJ, planJ]) {
      final undo = await gate.undo(j, ownerRef: 'guest');
      expect(undo.status, UndoStatus.undone, reason: j);
    }
    expect(await counts(), (0, 0));
  });
}
