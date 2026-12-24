// L2-044 — the brain's cell, relation and vector writes behind the write
// gate (requests/L2-038.md sections 4 to 6): one journaled plan per record,
// owner = the session's, record = the logical id; cut, undo by owner, two
// accounts, erasure with the owner, no gate.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

class _Cut implements StoreExecutor, InverseCipherHolder {
  _Cut(this.inner);
  final DriftJournalExecutor inner;
  bool beforeStep = false;
  bool beforeApplied = false;

  @override
  InverseCipher? get inverseCipher => inner.inverseCipher;

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    if (s == StoreKind.brain && beforeStep) {
      beforeStep = false;
      throw SimulatedCrash();
    }
    return inner.write(s, t, p);
  }

  @override
  Future<void> delete(StoreKind s, String t) => inner.delete(s, t);
  @override
  Future<Map<String, Object?>?> read(StoreKind s, String t) => inner.read(s, t);

  @override
  Future<void> putJournal(JournalEntry e) {
    if (beforeApplied && e.status == JournalStatus.applied) {
      beforeApplied = false;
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
}

final _day = DateTime.utc(2026, 12, 24, 8);

Cell _cell(String id, {String label = 'mood', int value = 1}) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.life,
  kind: 'mood',
  label: label,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: {'value': value},
);

Edge _edge(String id, String from, String to) => Edge(
  id: id,
  fromCellId: from,
  toCellId: to,
  type: EdgeType.values.first,
  provenance: Provenance.userStated,
  rationale: 'gizli neden',
);

void main() {
  late AppDatabase db;
  late BrainDatabase brain;
  late DriftJournalExecutor exec;
  late _Cut cut;
  late DriftJournaledWriter gate;
  late BrainStore store;

  Future<List<JournalEntry>> rows() async => [
    for (final s in JournalStatus.values) ...await exec.journalByStatus(s),
  ];

  Future<Map<String, Object?>> snapshot() async => {
    for (final t in BrainRows.tables.keys)
      t: [
        for (final r in await brain.customSelect('SELECT * FROM $t').get())
          r.data,
      ],
  };

  BrainStore open() => BrainStore(
    repository: DriftBrainRepository(brain),
    index: DriftSemanticIndex(brain),
    erase: brain.eraseAll,
    legacyClaimant: (o) => o,
  );

  setUp(() {
    ScopeService.setCurrentUserId('user-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor044(FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 3)),
      ),
    );
    cut = _Cut(exec);
    TrackerEntryGateWriter.executor = cut;
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    // Production binding (write_gate_runtime.dart): erasure of an owner's
    // record empties only that owner's journal rows.
    RecordErasureHook.ownedHandler = (id, owner) =>
        DriftWriteJournalStore(db).eraseRecordTrace(id, ownerRef: owner);
    store = open();
  });

  tearDown(() async {
    await store.close();
    TrackerEntryGateWriter.executor = null;
    JournaledWriters.current = null;
    RecordErasureHook.ownedHandler = null;
    ScopeService.setCurrentUserId(null);
    await brain.close();
    await db.close();
  });

  test('cell, relation and vector each leave one applied row of the session '
      'owner under the logical id, no value in a plain column', () async {
    final s = store.session;
    await s.repository.upsertCell(_cell('mood:a', label: 'çok gizli'));
    await s.repository.upsertCell(_cell('mood:b'));
    await s.repository.upsertEdge(_edge('e1', 'mood:a', 'mood:b'));
    await s.index.put('mood:a', [0.5, 0.25]);
    final r = await rows();
    expect(r.map((j) => (j.kind, j.recordId, j.status, j.ownerRef)).toSet(), {
      (BrainKinds.cell, 'mood:a', JournalStatus.applied, 'acct:user-a'),
      (BrainKinds.cell, 'mood:b', JournalStatus.applied, 'acct:user-a'),
      (BrainKinds.edge, 'e1', JournalStatus.applied, 'acct:user-a'),
      (BrainKinds.vector, 'mood:a', JournalStatus.applied, 'acct:user-a'),
    });
    final plain = await db
        .customSelect(
          'SELECT journal_id, kind, op, record_id, owner_ref, source, origin '
          'FROM write_journals',
        )
        .get();
    for (final p in plain) {
      final text = p.data.values.join('|');
      expect(text.contains('gizli'), isFalse);
    }
    // The stored rows are what the old way wrote.
    final cell = await s.repository.cellById('mood:a');
    expect(cell!.label, 'çok gizli');
    expect(cell.data['ownerRef'], 'acct:user-a');
    expect(
      (await s.repository.edgesOf('mood:a')).single.rationale,
      'gizli neden',
    );
    expect(await DriftSemanticIndex(brain).vectorIds(), ['mood:a']);
  });

  test(
    'a cell update keeps its vector column (the cell does not own it)',
    () async {
      final s = store.session;
      await s.repository.upsertCell(_cell('mood:a'));
      await brain.customUpdate(
        "UPDATE cells SET vector_json = '[1.0]' WHERE id = 'mood:a'",
      );
      await s.repository.upsertCell(_cell('mood:a', value: 2));
      final row = await BrainRows(brain).row('cells', 'mood:a');
      expect(row!['vector_json'], '[1.0]');
      expect(row['data_json'], contains('"value":2'));
    },
  );

  for (final where in ['before the step', 'after the step, before applied']) {
    test('a cut $where leaves the brain as before after Recovery', () async {
      final s = store.session;
      await s.repository.upsertCell(_cell('mood:a'));
      final before = await snapshot();
      if (where.startsWith('before')) {
        cut.beforeStep = true;
      } else {
        cut.beforeApplied = true;
      }
      await expectLater(
        s.repository.upsertCell(_cell('mood:a', value: 9)),
        throwsA(isA<SimulatedCrash>()),
      );
      await Recovery.run(exec, (_) async => null);
      expect(await snapshot(), before);
      expect((await exec.journalByStatus(JournalStatus.applied)).length, 1);
    });
  }

  test('a cut new relation is gone after Recovery', () async {
    final s = store.session;
    await s.repository.upsertCell(_cell('mood:a'));
    await s.repository.upsertCell(_cell('mood:b'));
    final before = await snapshot();
    cut.beforeApplied = true;
    await expectLater(
      s.repository.upsertEdge(_edge('e1', 'mood:a', 'mood:b')),
      throwsA(isA<SimulatedCrash>()),
    );
    await Recovery.run(exec, (_) async => null);
    expect(await snapshot(), before);
  });

  test('undo by the owner restores the row exactly; another owner is '
      'refused; a second undo is a duplicate', () async {
    final s = store.session;
    await s.repository.upsertCell(_cell('mood:a'));
    final before = await snapshot();
    await s.repository.upsertCell(_cell('mood:a', value: 5));
    final j = (await rows()).firstWhere((r) => r.op == WriteOp.update);
    expect(
      (await gate.undo(j.journalId, ownerRef: 'acct:user-b')).status,
      UndoStatus.foreignOwner,
    );
    expect(
      (await gate.undo(j.journalId, ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(await snapshot(), before);
    expect(
      (await gate.undo(j.journalId, ownerRef: 'acct:user-a')).status,
      UndoStatus.duplicate,
    );
  });

  test('two accounts: the same logical id is two records of two owners; '
      'B cannot undo A and erasing B leaves A\'s undo data', () async {
    await store.session.repository.upsertCell(_cell('mood:x'));
    ScopeService.setCurrentUserId('user-b');
    final b = store.session;
    await b.repository.upsertCell(_cell('mood:x', value: 7));
    final r = await rows();
    final a = r.firstWhere((j) => j.ownerRef == 'acct:user-a');
    final bRow = r.firstWhere((j) => j.ownerRef == 'acct:user-b');
    expect(a.recordId, 'mood:x');
    expect(bRow.recordId, 'mood:x');
    // B's row sits in B's slot, A's stays where it was.
    final physical = (await brain.customSelect('SELECT id FROM cells').get())
        .map((x) => x.data['id'])
        .toSet();
    expect(physical, {'mood:x', BrainIdScope.scoped('acct:user-b', 'mood:x')});
    expect(
      (await gate.undo(a.journalId, ownerRef: 'acct:user-b')).status,
      UndoStatus.foreignOwner,
    );
    await b.repository.removeCell('mood:x');
    final aAfter = await exec.getJournal(a.journalId);
    final bAfter = await exec.getJournal(bRow.journalId);
    expect(aAfter!.inverseEnc, isNotEmpty);
    expect(bAfter!.inverseEnc, isEmpty);
    ScopeService.setCurrentUserId('user-a');
    expect(await store.session.repository.cellById('mood:x'), isNotNull);
  });

  test('erasing a cell empties its own, its vector\'s and its relations\' '
      'undo data', () async {
    final s = store.session;
    await s.repository.upsertCell(_cell('mood:a'));
    await s.repository.upsertCell(_cell('mood:b'));
    await s.repository.upsertEdge(_edge('e1', 'mood:a', 'mood:b'));
    await s.index.put('mood:a', [0.5]);
    await s.repository.removeCell('mood:a');
    // An erased row loses its record id and its sealed prior values.
    final after = await rows();
    expect(after.where((j) => j.recordId.isEmpty).length, 3);
    for (final j in after) {
      expect(j.inverseEnc.isEmpty, j.recordId.isEmpty);
      expect(j.recordId, anyOf('', 'mood:b'));
    }
    expect(await s.repository.cellById('mood:a'), isNull);
    expect(await s.repository.edgesOf('mood:b'), isEmpty);
  });

  test('no gate, or the brain store closed: the old way writes, no journal '
      'row', () async {
    TrackerEntryGateWriter.executor = null;
    await store.session.repository.upsertCell(_cell('mood:a'));
    TrackerEntryGateWriter.executor = cut;
    JournaledWriters.current = null;
    await store.session.repository.upsertCell(_cell('mood:b'));
    JournaledWriters.current = gate;
    BrainRows.unbind(brain);
    await store.session.repository.upsertCell(_cell('mood:c'));
    expect(await rows(), isEmpty);
    expect((await brain.customSelect('SELECT id FROM cells').get()).length, 3);
    // The executor answers with BrainRowsClosed (an Exception) while no
    // brain database is open: the gate reads it as a passing read failure,
    // so a write fails whole and Recovery leaves the row for the next run.
    expect(
      () => wrapExecutor044(FakeExecutor()).read(StoreKind.brain, 'cells/x'),
      throwsA(isA<BrainRowsClosed>()),
    );
    store = open();
  });
}
