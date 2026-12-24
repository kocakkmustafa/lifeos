// L2-077 — a stand-in for the body measure door of the health family (it has
// no gated writer for biometrics and body measurements yet): ONE journaled
// steps write per measure through the real gate and journal (in-memory
// Drift), the measure kept in a memory store. The family's own port replaces
// it; the kind and its tests stay as they are.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';
import 'health_port_fake.dart';

/// The body port over the real gate: target 'health_story/<scope>/<id>' (so
/// [CutStore] cuts it like a health entry).
class GateBodyPortFake implements BodyStoryPort {
  GateBodyPortFake({
    required this.data,
    required this.exec,
    required this.activeOwner,
    required this.clock,
  });

  final FakeExecutor data;
  final CutStore exec;
  final String Function() activeOwner;
  final DateTime Function() clock;

  @override
  Future<WriteResult> writeBodyEntry(KindWriteContext c, BodyEntry e) async {
    if (activeOwner() != c.ownerRef) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHealthForeignOwner,
      );
    }
    final id = c.op == WriteOp.update ? c.replaces! : c.recordId;
    final target = 'health_story/${scopeOfOwner(c.ownerRef)}/$id';
    return GateWrites.steps(
      StepsWriteRequest(
        kind: 'body_story',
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
              'metric': e.metric,
              'value': e.value,
              'unit': e.unit,
              'day': e.day,
            },
          ),
        ],
      ),
      exec,
      clock: clock,
    );
  }

  @override
  Future<List<BodyEntry>> bodyEntries(String ownerRef, String day) async {
    if (activeOwner() != ownerRef) return const [];
    final prefix = 'hive/health_story/${scopeOfOwner(ownerRef)}/';
    return [
      for (final MapEntry(:key, :value) in data.data.entries)
        if (key.startsWith(prefix) && value['day'] == day)
          BodyEntry(
            recordId: key.substring(prefix.length),
            metric: value['metric']! as String,
            value: (value['value']! as num).toDouble(),
            unit: value['unit']! as String,
            day: day,
          ),
    ];
  }
}

/// One in-memory journal, store, port and commit for the body kind test.
class BodyHarness {
  BodyHarness(List<StoryKind> Function(BodyStoryPort port) kindsOf) {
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
    port = GateBodyPortFake(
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
  late final GateBodyPortFake port;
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
