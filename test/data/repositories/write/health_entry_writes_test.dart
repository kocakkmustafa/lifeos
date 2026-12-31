// L2-044 — Today's health day entries behind the write gate
// (requests/L2-038.md section 6; names in requests/L2-062.md section 15):
// one journaled plan per entry in the real Box<Map>, cut, undo by owner,
// two accounts, no gate, and the chain of the production runtime.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';
import '../../../helpers/health_value_gate_fake.dart';

/// Cuts once before the health step ([beforeStep]), after it before the
/// journal says applied ([beforeApplied]), or runs [onStep] right before the
/// step (an account switch in the middle of a write).
class _Cut implements StoreExecutor, InverseCipherHolder {
  _Cut(this.inner);
  final DriftJournalExecutor inner;

  @override
  InverseCipher? get inverseCipher => inner.inverseCipher;
  bool beforeStep = false;
  bool beforeApplied = false;
  void Function()? onStep;

  bool _health(String t) => t.startsWith('health_daily_entries/');

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) {
    if (_health(t)) {
      onStep?.call();
      onStep = null;
      if (beforeStep) {
        beforeStep = false;
        throw SimulatedCrash();
      }
    }
    return inner.write(s, t, p);
  }

  @override
  Future<void> delete(StoreKind s, String t) {
    if (_health(t) && beforeStep) {
      beforeStep = false;
      throw SimulatedCrash();
    }
    return inner.delete(s, t);
  }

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  late _Cut cut;
  late DriftJournaledWriter gate;
  late HealthEntryWrites writes;
  final day = DateTime(2026, 12, 24);

  Box<Map> box() => Hive.box<Map>(HealthEntryStore.boxName);

  Map<String, Map> snapshot() => {
    for (final k in box().keys) '$k': Map.of(box().get(k)!),
  };

  Map<String, Object?> entry(
    double v, {
    Map<String, dynamic>? meta,
    String? source,
  }) => DailyEntry(
    date: day,
    trackerType: 'cardio_minutes',
    value: v,
    unit: 'min',
    meta: meta,
    source: source ?? 'story',
    createdAt: DateTime(2026, 12, 24, 9),
  ).toJson();

  HealthEntryWrite w(
    String key, {
    String id = 'h1',
    WriteOp op = WriteOp.create,
    Map<String, Object?>? e,
    String owner = 'acct:user-a',
  }) => HealthEntryWrite(
    ownerRef: owner,
    idempotencyKey: key,
    op: op,
    recordId: id,
    source: WriteSource.ui,
    occurredAt: DateTime.fromMillisecondsSinceEpoch(kNow),
    entry: op == WriteOp.delete ? null : (e ?? entry(30)),
  );

  /// What the Today and health screens read, for [owner] only when it is
  /// the active scope (the port's rule).
  Future<List<DailyEntry>> dayEntries(String owner) async {
    if (ownerRefForScope(ScopeService.currentScope()) != owner) return [];
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    return repo.listEntriesByDate(day);
  }

  Future<List<JournalEntry>> journalRows() async => [
    for (final s in JournalStatus.values) ...await exec.journalByStatus(s),
  ];

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_health_gate_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor044(TrackerHiveExecutor(others: FakeExecutor())),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    cut = _Cut(exec);
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    writes = HealthEntryWrites(executor: () => cut);
  });

  tearDown(() async {
    JournaledWriters.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('L2-173: without the consent a value is neither written nor changed; '
      'deleting stays open', () async {
    await writes.write(w('k-c', e: entry(30)));
    final before = snapshot();
    final asked = bindFakeHealthGate();
    for (final op in [WriteOp.create, WriteOp.update]) {
      final r = await writes.write(
        w('k-$op', id: op == WriteOp.create ? 'h2' : 'h1', op: op, e: entry(9)),
      );
      expect(
        (r.status, r.error),
        (WriteStatus.rejected, kHealthValueNotAllowed),
      );
    }
    expect(snapshot(), before);
    expect(await journalRows(), hasLength(1));
    expect(asked.asked, ['user-a', 'user-a']);
    expect(
      (await writes.write(w('k-d', op: WriteOp.delete))).status,
      WriteStatus.applied,
    );
    expect(asked.asked, hasLength(2));
    asked.yes = true;
    expect(
      (await writes.write(w('k-y', id: 'h3', e: entry(5)))).status,
      WriteStatus.applied,
    );
  });

  test('create, update and delete each leave one applied row of the owner, '
      'kind and op, and no value in a plain column', () async {
    final c = await writes.write(w('k-c', e: entry(30)));
    expect(c.status, WriteStatus.applied);
    expect(c.journalId, 'j-k-c');
    expect(box().get('user-a::h1')!['value'], 30);
    expect((await dayEntries('acct:user-a')).map((e) => e.value), [30]);
    expect(
      (await writes.write(w('k-u', op: WriteOp.update, e: entry(45)))).status,
      WriteStatus.applied,
    );
    expect(box().get('user-a::h1')!['value'], 45);
    expect(
      (await writes.write(w('k-d', op: WriteOp.delete))).status,
      WriteStatus.applied,
    );
    expect(box().get('user-a::h1'), isNull);
    final rows = await journalRows();
    expect(rows.map((r) => (r.kind, r.op, r.status, r.ownerRef)).toSet(), {
      (kHealthEntryKind, WriteOp.create, JournalStatus.applied, 'acct:user-a'),
      (kHealthEntryKind, WriteOp.update, JournalStatus.applied, 'acct:user-a'),
      (kHealthEntryKind, WriteOp.delete, JournalStatus.applied, 'acct:user-a'),
    });
    final plain = await db
        .customSelect(
          'SELECT journal_id, kind, op, record_id, owner_ref, source, origin '
          'FROM write_journals',
        )
        .get();
    for (final r in plain) {
      final text = r.data.values.join('|');
      expect(text.contains('cardio'), isFalse);
      expect(text.contains('45'), isFalse);
    }
  });

  test('an update keeps the saved source, creation time and the meta keys '
      'the new entry does not name', () async {
    await writes.write(
      w('k-c', e: entry(30, meta: {'sessionId': 's-7', 'words': 'koşu'})),
    );
    await writes.write(
      w(
        'k-u',
        op: WriteOp.update,
        e: DailyEntry(
          date: day,
          trackerType: 'cardio_minutes',
          value: 40,
          unit: 'min',
          meta: {'words': 'koşu 40'},
          source: 'other',
        ).toJson(),
      ),
    );
    final saved = box().get('user-a::h1')!;
    expect(saved['value'], 40);
    expect(saved['source'], 'story');
    expect(saved['createdAt'], DateTime(2026, 12, 24, 9).toIso8601String());
    expect(Map.of(saved['meta'] as Map), {
      'sessionId': 's-7',
      'words': 'koşu 40',
    });
    // An update of a record that is not there writes nothing.
    final none = await writes.write(w('k-x', id: 'h9', op: WriteOp.update));
    expect(none.status, WriteStatus.rejected);
    expect(box().get('user-a::h9'), isNull);
  });

  test(
    'the same key twice writes once and answers the same journal id',
    () async {
      final a = await writes.write(w('tap'));
      final b = await writes.write(w('tap', e: entry(99)));
      expect(b.duplicate, isTrue);
      expect(b.journalId, a.journalId);
      expect(box().get('user-a::h1')!['value'], 30);
      expect((await journalRows()).length, 1);
    },
  );

  for (final where in ['before the step', 'after the step, before applied']) {
    test('a cut $where leaves the box as before after Recovery, no applied '
        'row', () async {
      await writes.write(w('k-c', e: entry(30)));
      final before = snapshot();
      if (where.startsWith('before')) {
        cut.beforeStep = true;
      } else {
        cut.beforeApplied = true;
      }
      await expectLater(
        writes.write(w('k-u', op: WriteOp.update, e: entry(50))),
        throwsA(isA<SimulatedCrash>()),
      );
      await Recovery.run(exec, (_) async => null);
      expect(snapshot(), before);
      final applied = await exec.journalByStatus(JournalStatus.applied);
      expect(applied.map((r) => r.journalId), ['j-k-c']);
    });
  }

  test('a cut create of a new entry is gone after Recovery', () async {
    cut.beforeApplied = true;
    await expectLater(
      writes.write(w('k-c', e: entry(30))),
      throwsA(isA<SimulatedCrash>()),
    );
    expect(box().get('user-a::h1'), isNotNull);
    await Recovery.run(exec, (_) async => null);
    expect(box().get('user-a::h1'), isNull);
    expect(await dayEntries('acct:user-a'), isEmpty);
  });

  test('undo by the owner restores exactly; another owner is refused; a '
      'second undo is a duplicate', () async {
    await writes.write(w('k-c', e: entry(30, meta: {'sessionId': 's'})));
    final before = snapshot();
    final u = await writes.write(w('k-u', op: WriteOp.update, e: entry(60)));
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-b')).status,
      UndoStatus.foreignOwner,
    );
    expect(box().get('user-a::h1')!['value'], 60);
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(snapshot(), before);
    expect(
      (await gate.undo(u.journalId!, ownerRef: 'acct:user-a')).status,
      UndoStatus.duplicate,
    );
    // Undo of the create removes the entry from what the screens read.
    final c = (await journalRows()).firstWhere((r) => r.op == WriteOp.create);
    expect(
      (await gate.undo(c.journalId, ownerRef: 'acct:user-a')).status,
      UndoStatus.undone,
    );
    expect(await dayEntries('acct:user-a'), isEmpty);
  });

  test(
    'a value saved by hand after a change from chat survives the undo of '
    'the chat change; the undo is refused, newest first goes through',
    () async {
      await writes.write(w('k-c', e: entry(30)));
      final before = snapshot();
      final chat = await writes.write(
        w('k-chat', op: WriteOp.update, e: entry(60)),
      );
      final hand = await writes.write(
        w(
          'k-hand',
          op: WriteOp.update,
          e: entry(75, source: 'manual'),
        ),
      );
      final afterHand = snapshot();
      expect(
        (await gate.undo(chat.journalId!, ownerRef: 'acct:user-a')).status,
        UndoStatus.interfered,
      );
      expect(snapshot(), afterHand);
      expect(box().get('user-a::h1')!['value'], 75);
      expect(
        (await gate.undo(hand.journalId!, ownerRef: 'acct:user-a')).status,
        UndoStatus.undone,
      );
      expect(
        (await gate.undo(chat.journalId!, ownerRef: 'acct:user-a')).status,
        UndoStatus.undone,
      );
      expect(snapshot(), before);
    },
  );

  test('two accounts: a write for A while B is active writes nothing; a '
      'switch in the middle keeps the entry in A', () async {
    ScopeService.setCurrentUserId('user-b');
    final refused = await writes.write(w('k-a'));
    expect(refused.status, WriteStatus.rejected);
    expect(refused.error, kHealthEntryForeignOwner);
    expect(box().keys, isEmpty);
    expect(await dayEntries('acct:user-a'), isEmpty);

    ScopeService.setCurrentUserId('user-a');
    cut.onStep = () => ScopeService.setCurrentUserId('user-b');
    final r = await writes.write(w('k-a2'));
    expect(r.status, WriteStatus.applied);
    expect(box().get('user-a::h1'), isNotNull);
    expect(box().get('user-b::h1'), isNull);
    expect((await exec.getJournal('j-k-a2'))!.ownerRef, 'acct:user-a');
    // B reads nothing of A.
    expect(await dayEntries('acct:user-b'), isEmpty);
    expect(await dayEntries('acct:user-a'), isEmpty);
  });

  test('no gate: nothing is written, the answer is no_gate', () async {
    JournaledWriters.current = null;
    final r = await writes.write(w('k'));
    expect(r.status, WriteStatus.rejected);
    expect(r.error, kHealthEntryNoGate);
    final r2 = await HealthEntryWrites(executor: () => null).write(w('k'));
    expect(r2.error, kHealthEntryNoGate);
    expect(box().keys, isEmpty);
    expect(await journalRows(), isEmpty);
  });

  group('the screens\' repository writes through the gate', () {
    DailyEntry plain(double v) => DailyEntry(
      id: 'h1',
      date: day,
      trackerType: 'cardio_minutes',
      value: v,
      unit: 'min',
      source: 'manual',
      createdAt: DateTime(2026, 12, 24, 9),
    );

    test('add, change, delete: one applied row each of the owner; undo of '
        'the delete brings the entry back', () async {
      final repo = DailyEntryRepository(writes: writes);
      await repo.addEntry(plain(20));
      await repo.updateEntry('h1', value: 25);
      expect(box().get('user-a::h1')!['value'], 25);
      await repo.deleteEntry('h1');
      expect(box().get('user-a::h1'), isNull);
      final rows = await journalRows();
      expect(rows.map((r) => r.op).toSet(), {
        WriteOp.create,
        WriteOp.update,
        WriteOp.delete,
      });
      expect(rows.map((r) => r.ownerRef).toSet(), {'acct:user-a'});
      expect(rows.map((r) => r.status).toSet(), {JournalStatus.applied});
      final del = rows.firstWhere((r) => r.op == WriteOp.delete);
      expect(
        (await gate.undo(del.journalId, ownerRef: 'acct:user-a')).status,
        UndoStatus.undone,
      );
      expect(box().get('user-a::h1')!['value'], 25);
    });

    test('a cut inside the gate stores nothing and throws', () async {
      final repo = DailyEntryRepository(writes: writes);
      cut.beforeApplied = true;
      await expectLater(repo.addEntry(plain(20)), throwsA(anything));
      await Recovery.run(exec, (_) async => null);
      expect(box().get('user-a::h1'), isNull);
    });

    test('without a gate the old way writes the box, no journal row', () async {
      JournaledWriters.current = null;
      final repo = DailyEntryRepository(writes: writes);
      await repo.addEntry(plain(20));
      expect(box().get('user-a::h1')!['value'], 20);
      await repo.deleteEntry('h1');
      expect(box().get('user-a::h1'), isNull);
      expect(await journalRows(), isEmpty);
    });
  });

  test('the health executor keeps other targets for the next executor and '
      'refuses a malformed health target', () async {
    final next = FakeExecutor();
    final ex = wrapExecutor044(next);
    await ex.write(StoreKind.hive, 'tracker_entries/a/x', {'v': 1});
    expect(next.data['hive/tracker_entries/a/x'], {'v': 1});
    expect(box().keys, isEmpty);
    await expectLater(
      ex.write(StoreKind.hive, 'health_daily_entries/a', {'v': 1}),
      throwsFormatException,
    );
    await expectLater(
      ex.write(StoreKind.hive, 'health_daily_entries/a::b/x', {'v': 1}),
      throwsFormatException,
    );
    await ex.write(StoreKind.hive, 'health_daily_entries/a/x', {
      'n': {'k': 1},
    });
    expect(await ex.read(StoreKind.hive, 'health_daily_entries/a/x'), {
      'n': {'k': 1},
    });
    await ex.delete(StoreKind.hive, 'health_daily_entries/a/x');
    expect(await ex.read(StoreKind.hive, 'health_daily_entries/a/x'), isNull);
  });

  test('the production chain routes a health target to the map box (also '
      'for Recovery and undo, which use the same executor)', () async {
    final rt = WriteGateRuntime.forDatabase(db);
    await rt.executor.write(StoreKind.hive, 'health_daily_entries/user-a/z', {
      'id': 'z',
      'value': 1,
    });
    expect(Map.of(box().get('user-a::z')!), {'id': 'z', 'value': 1});
    expect(
      await rt.executor.read(StoreKind.hive, 'health_daily_entries/user-a/z'),
      {'id': 'z', 'value': 1},
    );
  });
}
