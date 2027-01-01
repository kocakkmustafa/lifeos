// What has to hold before the copy of the old store may be switched on
// (L2-045, LIFEOS-M18): a deletion whose undo time is over, a money row that
// is only marked, an erasure that was cut, the deletion of a whole account,
// the sentence sweep and an old-form diary. Real gate, real boxes, the real
// moves and the real copy; two accounts and a guest; invented data only.

import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/data/repositories/write/finance_saved_movement_store.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/capture/surface_key.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _a = 'acct-a';
const _b = 'acct-b';
const _ownerA = 'acct:$_a';
const _ownerB = 'acct:$_b';
final _day = DateTime(2026, 12, 1, 9);

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

Cell _cell(String id, String label) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.life,
  kind: id.split(':').first,
  label: label,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: const {'value': 3},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256));
  late Directory dir;
  late AppDatabase db;
  late BrainDatabase brain;
  late BrainPersistenceOwner open;
  late ProviderContainer container;

  /// A start of the app, [later] than now.
  Future<void> start([Duration later = Duration.zero]) async {
    WriteGateRuntime.resetForTest();
    container.read(brainStoreProvider);
    await startWriteGateRuntime(
      db,
      diag: (_) {},
      clock: () => DateTime.now().add(later),
    );
  }

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    WriteGateRuntime.resetForTest();
    dir = await Directory.systemTemp.createTemp('legacy_settled_');
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
    FlutterSecureStorage.setMockInitialValues({'lifeos_device_id': 'fixture'});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
    await HiveService.writeAppMeta({'schemaVersion': 1});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    open = BrainPersistenceOwner(brain, BrainStorageMode.encrypted, null);
    LegacyLiveValues.brain = () => open;
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(brain, mode: BrainStorageMode.encrypted),
        appDatabaseProvider.overrideWithValue(db),
        routineNotificationServiceProvider.overrideWithValue(_Reminders()),
      ],
    );
    await start();
  });

  tearDown(() async {
    LegacyLiveValues.brain = null;
    container.dispose();
    WriteGateRuntime.resetForTest();
    await brain.close();
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    GuestLegacyRows.debugReset();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    ScopeService.setCurrentUserId(null);
    await dir.delete(recursive: true);
  });

  Future<void> copy() async => LegacyCopier(
    db,
    moneyOf: legacyCopyMoney,
  ).run(await legacyCopySources(db, brain: () => open));

  Future<Map<String, String>> held() async => {
    for (final r
        in await db
            .customSelect(
              'SELECT owner_ref, source_ref, payload FROM legacy_holds',
            )
            .get())
      '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}': r
          .read<String>('payload'),
  };

  Future<List<String>> carrying(String words) async => [
    for (final e in (await held()).entries)
      if (e.value.contains(words)) e.key,
  ];

  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await container.read(accountRowsFollowProvider).run();
  }

  /// A day entry of the active person, written or ([note] null) deleted the
  /// ordinary way.
  var writes = 0;
  Future<void> entry(String id, String? note) async {
    final r = await HealthEntryWrites().write(
      HealthEntryWrite(
        ownerRef: RecordErasureHook.currentOwnerRef(),
        idempotencyKey: 'entry-${writes++}',
        op: note == null ? WriteOp.delete : WriteOp.create,
        recordId: id,
        source: WriteSource.ui,
        occurredAt: _day,
        entry: note == null ? null : {'id': id, 'note': note},
      ),
    );
    expect(r.ok, isTrue, reason: '${r.error}');
  }

  /// A plan never moves from the guest to an account.
  Future<void> plan(String id, String title) => HiveService.writeTrackerPlan(
    id,
    {'id': id, 'trackerId': 't-1', 'title': title},
  );

  Map<String, Object?>? stored(String id) => Hive.box<Map>(
    'health_daily_entries',
  ).get('$_a::$id')?.cast<String, Object?>();

  Future<String> lastDelete(String id) async =>
      (await db.select(db.writeJournals).get())
          .lastWhere((r) => r.recordId == id && r.op == 'delete')
          .journalId;

  const month = Duration(days: 31);

  Future<void> money(String id, String owner, String note) => db
      .into(db.financeTransactions)
      .insert(
        FinanceTransactionsCompanion.insert(
          id: id,
          date: '2026-12-01',
          type: 'expense',
          category: 'Invented shop $note',
          amount: 12.5,
          note: Value(note),
          ownerRef: Value(owner),
          createdAt: _day,
          updatedAt: _day,
        ),
      );

  group('1. deleted the ordinary way', () {
    test('the copy stays while the deletion can be undone and goes when the '
        'undo time is over; the other account keeps its own', () async {
      await use(_b);
      await entry('e-1', 'Words of b');
      await use(_a);
      await entry('e-1', 'Words of a');
      await entry('e-2', 'Standing words');
      await copy();
      final before = await held();
      await entry('e-1', null);
      await start(const Duration(days: 29));
      expect(await held(), before);
      await start(month);
      expect(await carrying('Words of a'), isEmpty);
      expect(await carrying('Words of b'), hasLength(1));
      expect(await carrying('Standing words'), hasLength(1));
    });

    test('undone within its time the record is back exactly and its copy '
        'stays', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await copy();
      final before = await held();
      final record = stored('e-1');
      expect(record, isNotNull);
      await entry('e-1', null);
      expect(stored('e-1'), isNull);
      final r = await JournaledWriters.current!.undo(
        await lastDelete('e-1'),
        ownerRef: _ownerA,
      );
      expect(r.status, UndoStatus.undone);
      expect(stored('e-1'), record);
      await start(month);
      expect(await held(), before);
    });

    test('written and deleted again: the copy waits for the last '
        'deletion', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await copy();
      await entry('e-1', null);
      final first = await lastDelete('e-1');
      await db.customStatement('UPDATE write_journals SET ts = ts - ?', [
        const Duration(days: 20).inMilliseconds,
      ]);
      await entry('e-1', 'Words of a');
      await entry('e-1', null);
      expect(await lastDelete('e-1'), isNot(first));
      await start(const Duration(days: 15));
      expect(await carrying('Words of a'), isNotEmpty);
      await start(month);
      expect(await carrying('Words of a'), isEmpty);
    });

    test('a guest\'s own deletion', () async {
      await plan('p-1', 'Words of the guest');
      await copy();
      await TrackerPlanGateWriter.delete('p-1');
      await use(_a);
      expect(await carrying('Words of the guest'), hasLength(1));
      await start(month);
      expect(await carrying('Words of the guest'), isEmpty);
    });

    test('a record that is merely missing keeps its copy', () async {
      await use(_a);
      await entry('e-1', 'Words of a');
      await copy();
      await Hive.box<Map>('health_daily_entries').clear();
      await start(month);
      expect(await carrying('Words of a'), hasLength(1));
    });
  });

  group('2. a money row that is only marked', () {
    Future<String> remove(String id, String owner) async {
      final r = await FinanceSavedMovementStore(db).remove(
        JournaledWriters.current!,
        ownerRef: owner,
        key: 'delete-$id',
        id: id,
      );
      expect(r.ok, isTrue);
      return r.journalId!;
    }

    test('leaves the copy when its undo time is over, and the next copy does '
        'not take it again', () async {
      await use(_a);
      await money('m-1', _ownerA, 'one');
      await money('m-2', _ownerA, 'two');
      await money('m-3', _ownerB, 'three');
      await copy();
      await remove('m-1', _ownerA);
      await start(const Duration(days: 29));
      expect(await carrying('shop one'), hasLength(1));
      await copy();
      expect(await carrying('shop one'), hasLength(1));
      await start(month);
      expect(await carrying('shop one'), isEmpty);
      final r = await LegacyCopier(
        db,
        moneyOf: legacyCopyMoney,
      ).run(await legacyCopySources(db, brain: () => open));
      expect(r.equal, isTrue);
      expect(await carrying('shop one'), isEmpty);
      expect(await carrying('shop two'), hasLength(1));
      expect(await carrying('shop three'), hasLength(1));
    });

    test('undone within its time it is back exactly, and held', () async {
      await use(_a);
      await money('m-1', _ownerA, 'one');
      await copy();
      final before = await held();
      final row = await db.select(db.financeTransactions).getSingle();
      final r = await JournaledWriters.current!.undo(
        await remove('m-1', _ownerA),
        ownerRef: _ownerA,
      );
      expect(r.status, UndoStatus.undone);
      expect(await db.select(db.financeTransactions).getSingle(), row);
      await start(month);
      await copy();
      expect(await held(), before);
    });

    test('erased for good it leaves at once', () async {
      await use(_a);
      await money('m-1', _ownerA, 'one');
      await copy();
      await remove('m-1', _ownerA);
      await RecordErasureHook.erased('m-1');
      expect(await carrying('shop one'), isEmpty);
      await copy();
      expect(await carrying('shop one'), isEmpty);
    });
  });

  group('3. an erasure cut between the record and the copy', () {
    /// Runs [erase] and stops short of the copy; [trace]: also before the
    /// undo data went.
    Future<void> cut(Future<void> Function() erase, {required bool trace}) {
      if (trace) {
        RecordErasureHook.ownedHandler = (_, _) async =>
            throw StateError('cut');
      }
      RecordErasureHook.copyHandler = (_, _) async => throw StateError('cut');
      return erase();
    }

    /// Writes the record 'Gone words' and one that stays; answers its erasure.
    final kinds = <String, Future<Future<void> Function()> Function()>{
      'a lifestyle record': () async {
        await LifestyleGateWriter.write('w-1', {
          'id': 'w-1',
          'n': 'Gone words',
        });
        await LifestyleGateWriter.write('w-2', {
          'id': 'w-2',
          'n': 'Kept words',
        });
        return () => LifestyleGateWriter.erase('w-1');
      },
      'a journal entry': () async {
        await putJournalListInScope(_a, [
          {'id': 'j-1', 'text': 'Gone words'},
          {'id': 'j-2', 'text': 'Kept words'},
        ]);
        return () => JournalGateWriter.erase(_a, (e) => e['id'] == 'j-1');
      },
      'a person': () async {
        await Hive.box<dynamic>('lifeos').put(PeopleCardKeys.keyOf(_a), [
          for (final (id, name) in [
            ('c-1', 'Gone words'),
            ('c-2', 'Kept words'),
          ])
            {'id': id, 'name': name, 'createdAt': '2026-12-01T09:00:00Z'},
        ]);
        return () => const PeopleStore().remove('c-1');
      },
      'a brain cell and its relation': () async {
        final repo = container.read(brainStoreProvider).session.repository;
        await repo.upsertCell(_cell('mood:2026-12-01', 'Gone words'));
        await repo.upsertCell(_cell('mood:2026-12-02', 'Kept words'));
        await repo.upsertEdge(
          Edge(
            id: 'edge-1',
            fromCellId: 'mood:2026-12-01',
            toCellId: 'mood:2026-12-02',
            type: EdgeType.values.first,
            provenance: Provenance.userStated,
            validFrom: _day,
          ),
        );
        return () => repo.removeCell('mood:2026-12-01');
      },
      'the sentence of a record': () async {
        for (final (id, words) in [
          ('s-1', 'Gone words'),
          ('s-2', 'Kept words'),
        ]) {
          await db.customStatement(
            'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, '
            'source, confidence, fingerprint, created_at, confirmed_at) '
            "VALUES (?, ?, 'expense', ?, 'user_manual', 1.0, ?, 1, 1)",
            [id, _ownerA, words, id],
          );
        }
        return () => container
            .read(captureEraseStoresProvider)
            .removeCandidate('s-1', _ownerA);
      },
      'a memory fact whose time is over': () async {
        final facts = container.read(memoryFactsServiceProvider);
        final fact = await facts.add(content: 'Gone words');
        await facts.add(content: 'Kept words');
        final box = HiveService.aiMemoryFactsBox()!;
        final key = box.keys.singleWhere((k) => '$k'.contains(fact.id));
        await box.put(key, {
          ...box.get(key)!,
          'deleted': true,
          'deletedAt': DateTime.now()
              .subtract(const Duration(days: 60))
              .toIso8601String(),
        });
        return () => facts.purgeExpiredDeletions();
      },
    };

    for (final MapEntry(key: name, value: make) in kinds.entries) {
      for (final trace in [true, false]) {
        test('$name, cut ${trace ? 'right after the record' : 'after its undo '
                      'data'}: the next start finishes it, also for somebody '
            'else', () async {
          await use(_a);
          final erase = await make();
          await copy();
          expect(await carrying('Gone words'), hasLength(1));
          final edges = (await held()).keys.where((k) => k.contains('edge'));
          await cut(erase, trace: trace);
          expect(await carrying('Gone words'), hasLength(1));
          ScopeService.setCurrentUserId(_b);
          await start();
          expect(await carrying('Gone words'), isEmpty);
          expect(await carrying('Kept words'), hasLength(1));
          if (edges.isNotEmpty) {
            expect(
              (await held()).keys.where((k) => k.contains('edge')),
              isEmpty,
            );
          }
        });
      }
    }
  });

  test('5. the sweep of sentences tells the copy', () async {
    await use(_a);
    final key = surfaceKey(_ownerA, 'told-1');
    for (final (id, ref, words) in [
      ('s-1', 'told-1', 'Told words'),
      ('s-2', 'told-2', 'Standing sentence'),
    ]) {
      await db.customStatement(
        'INSERT INTO capture_candidates (id, owner_ref, kind, raw_text, '
        'source, confidence, fingerprint, created_at, confirmed_at, '
        "source_ref) VALUES (?, ?, 'expense', ?, 'user_manual', 1.0, ?, 1, 1, "
        '?)',
        [id, _ownerA, words, id, ref],
      );
    }
    await money(key, _ownerA, 'one');
    await copy();
    await db.customStatement(
      "UPDATE finance_transactions SET deleted_at = '2026-12-02' WHERE id = ?",
      [key],
    );
    expect(await CaptureSentences(db).sweep(), 1);
    expect(await carrying('Told words'), isEmpty);
    expect(await carrying('Standing sentence'), hasLength(1));
  });

  test('6. an old-form diary held under its bare key: erasing one entry '
      'leaves the copies of the others', () async {
    final box = Hive.box<dynamic>('lifeos');
    final list = [
      {'id': 'j-1', 'text': 'Gone words'},
      {'id': 'j-2', 'text': 'Kept words'},
      {'id': 'j-3', 'text': 'Other kept words'},
    ];
    await box.put('journal_entries', list);
    await copy();
    expect(await carrying('Gone words'), [' hive/lifeos/s:journal_entries']);
    // Moved at a later start.
    await box.delete('journal_entries');
    await putJournalListInScope('guest', list);
    await JournalGateWriter.erase('guest', (e) => e['id'] == 'j-1');
    expect(await carrying('Gone words'), isEmpty);
    expect(await carrying('"Kept words"'), hasLength(1));
    expect(await carrying('Other kept words'), hasLength(1));
  });
}
