// L2-075 — a stand-in for the health family of L2-044 (not built yet): ONE
// journaled steps write per day entry through the real gate and journal
// (in-memory Drift), the entry kept in a memory store. The family's own
// port replaces it; the kinds and their tests stay as they are.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';

String scopeOfOwner(String ownerRef) =>
    ownerRef == 'guest' ? 'guest' : ownerRef.substring('acct:'.length);

/// Cuts once (a process death): before the entry is written ([armed]), or
/// after it is written but before its journal row says applied
/// ([armedApplied]), or before an undo removes it ([armedDelete]).
class CutStore implements StoreExecutor {
  CutStore(this.inner);
  final StoreExecutor inner;
  bool armed = false;
  bool armedApplied = false;
  bool armedDelete = false;

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    if (armed && t.startsWith('health_story/')) {
      armed = false;
      throw SimulatedCrash();
    }
    return inner.write(s, t, p);
  }

  @override
  Future<Map<String, Object?>?> read(StoreKind s, String t) => inner.read(s, t);
  @override
  Future<void> delete(StoreKind s, String t) {
    if (armedDelete && t.startsWith('health_story/')) {
      armedDelete = false;
      throw SimulatedCrash();
    }
    return inner.delete(s, t);
  }

  @override
  Future<void> putJournal(JournalEntry e) {
    if (armedApplied && e.status == JournalStatus.applied) {
      armedApplied = false;
      throw SimulatedCrash();
    }
    return inner.putJournal(e);
  }

  @override
  Future<JournalEntry?> getJournal(String id) => inner.getJournal(id);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) =>
      inner.journalByStatus(s);
  @override
  Future<bool> isStepDone(String k, int n) => inner.isStepDone(k, n);
  @override
  Future<void> markStepDone(String k, int n) => inner.markStepDone(k, n);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The health port over the real gate: target 'health_story/<scope>/<id>'.
class GateHealthPortFake implements HealthStoryPort {
  GateHealthPortFake({
    required this.data,
    required this.exec,
    required this.activeOwner,
    required this.clock,
  });

  final FakeExecutor data;
  final StoreExecutor exec;
  final String Function() activeOwner;
  final DateTime Function() clock;

  @override
  Future<WriteResult> writeDayEntry(
    KindWriteContext c,
    HealthDayEntry e,
  ) async {
    if (activeOwner() != c.ownerRef) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHealthForeignOwner,
      );
    }
    final id = c.op == WriteOp.update ? c.replaces! : c.recordId;
    final target = 'health_story/${scopeOfOwner(c.ownerRef)}/$id';
    // An update keeps what the story does not own (a program session id).
    final saved = data.data['hive/$target'];
    final Object? old = c.op != WriteOp.update || saved == null
        ? null
        : saved['meta'];
    return GateWrites.steps(
      StepsWriteRequest(
        kind: 'health_story',
        op: c.op,
        recordId: id,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: c.key,
        steps: [
          WriteStep(
            stepNo: 0,
            store: StoreKind.hive,
            op: c.op,
            target: target,
            payload: {
              'type': e.type,
              'value': e.value,
              'unit': e.unit,
              'day': e.day,
              'meta': {...?(old as Map?), ...e.meta},
            },
          ),
        ],
      ),
      exec,
      clock: clock,
    );
  }

  @override
  Future<List<HealthDayEntry>> dayEntries(String ownerRef, String day) async {
    if (activeOwner() != ownerRef) return const [];
    final prefix = 'hive/health_story/${scopeOfOwner(ownerRef)}/';
    return [
      for (final MapEntry(:key, :value) in data.data.entries)
        if (key.startsWith(prefix) && value['day'] == day)
          HealthDayEntry(
            recordId: key.substring(prefix.length),
            type: value['type']! as String,
            value: (value['value'] as num?)?.toDouble(),
            unit: value['unit']! as String,
            day: day,
            meta: Map<String, Object?>.from(value['meta']! as Map),
          ),
    ];
  }
}

/// One in-memory journal, store, port and commit for a health kind test.
class HealthHarness {
  HealthHarness(List<StoryKind> Function(HealthStoryPort port) kindsOf) {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    data = FakeExecutor();
    exec = CutStore(
      DriftJournalExecutor(
        journal: DriftWriteJournalStore(db),
        data: data,
        inverseCipher: AesGcmInverseCipher(
          () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 7)),
        ),
      ),
    );
    port = GateHealthPortFake(
      data: data,
      exec: exec,
      activeOwner: () => active,
      clock: () => DateTime(2026, 3, 10, 21),
    );
    kinds = StoryKinds.forTest(kindsOf(port));
  }

  late final AppDatabase db;
  late final FakeExecutor data;
  late final CutStore exec;
  late final GateHealthPortFake port;
  late final StoryKinds kinds;
  String active = 'acct:a';

  JournaledWriter get gate =>
      DriftJournaledWriter(db, families: const {}, planned: exec);

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: () => active,
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => gate,
  );

  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  Future<void> close() => db.close();
}
