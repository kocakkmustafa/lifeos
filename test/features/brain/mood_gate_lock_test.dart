// The mood screen's day lock (`mood:<day>`) and the write gate: the brain
// writes its cells through the gate, and the gate takes the same record key
// (`erase:mood:<day>`). Everything here is the production binding: the
// runtime of write_gate_runtime.dart (locker, executor, journaled writers),
// the brain store's own gate binding and the session repository.
import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

const _limit = Duration(seconds: 5);

void main() {
  late AppDatabase db;
  late BrainDatabase brain;
  late BrainStore store;
  late MoodBrainController mood;
  final day = DateTime(2026, 12, 24, 9);
  const id = 'mood:2026-12-24';

  setUp(() async {
    ScopeService.setCurrentUserId('user-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    final journal = DriftWriteJournalStore(db);
    await startWriteGateRuntime(
      db,
      runtimeOverride: WriteGateRuntime(
        journal: journal,
        executor: DriftJournalExecutor(
          journal: journal,
          data: wrapExecutor044(FakeExecutor()),
          inverseCipher: AesGcmInverseCipher(
            () async => Uint8List.fromList(List<int>.generate(32, (i) => i)),
          ),
        ),
        planFor: (_) async => null,
      ),
      diag: (_) {},
    );
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    final s = store.session;
    mood = MoodBrainController(
      BrainService(repo: s.repository, index: s.index),
    );
    // The gate, not the old way, writes this brain.
    expect(BrainGateWrites.ready(brain), isTrue);
    expect(RecordErasureHook.locker, isNotNull);
  });

  tearDown(() async {
    await store.close();
    WriteGateRuntime.resetForTest();
    ScopeService.setCurrentUserId(null);
    await brain.close();
    await db.close();
    expect(writeGateLock.pendingKeyCount, 0);
  });

  Future<List<JournalEntry>> journalOf(String recordId) async => [
    for (final s in JournalStatus.values)
      ...(await DriftWriteJournalStore(
        db,
      ).journalByStatus(s)).where((j) => j.recordId == recordId),
  ];

  test('the check-in, the quick mood and the import do not wait for '
      'themselves; each leaves an applied journal row', () async {
    await mood
        .submit(MoodEntry(mood: 4, energy: 3, date: day, note: 'iyi'))
        .timeout(_limit);
    expect(await mood.moodOn(day), 4);
    await mood.submitMoodOnly(2, day).timeout(_limit);
    expect(await mood.moodOn(day), 2);
    await mood.importMood(5, day, note: 'eski').timeout(_limit);
    final cell = await store.session.repository.cellById(id);
    expect(cell!.data['value'], 2, reason: 'the import keeps the day');
    expect(cell.data['note'], 'iyi');
    final rows = await journalOf(id);
    expect(rows, isNotEmpty);
    expect(rows.every((r) => r.status == JournalStatus.applied), isTrue);
  });

  test('an erase of the day and a save never cross: the erase waits for '
      'the save and takes it away whole', () async {
    final save = mood.submitMoodOnly(3, day);
    final erase = store.session.repository.removeCell(id);
    await Future.wait([save, erase]).timeout(_limit);
    expect(await store.session.repository.cellById(id), isNull);
  });

  test('a save that starts after the erase holds the day lock waits for it '
      'and writes afterwards', () async {
    await mood.submitMoodOnly(3, day).timeout(_limit);
    final release = Completer<void>();
    final held = Completer<void>();
    final erase = RecordErasureHook.guard<void>([id], () async {
      held.complete();
      await release.future;
      await (store.session.repository as BrainLockedRemoval).removeCellLocked(
        id,
      );
    });
    await held.future;
    var saved = false;
    final save = mood.submitMoodOnly(5, day).then((_) => saved = true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(saved, isFalse, reason: 'the save waits for the erase');
    release.complete();
    await Future.wait([erase, save]).timeout(_limit);
    expect(await mood.moodOn(day), 5);
  });
}
