// L2-040 — the finance part of a capture is written once per capture key:
// failure injection at every boundary of the AD-06 fan-out, a retry with the
// same key (with and without a restart) leaves one entry, one movement, one
// brain contribution and a complete journal row. Synthetic data only.
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/manual_finance_coordinator.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/features/today/domain/capture_finance_once.dart';

final _day = DateTime(2026, 10, 21);
final _cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 11) % 256));

/// Throws once at the Drift sink (Hive pending already durable).
class _FlakyWriter extends FinanceWriteRepositoryImpl {
  _FlakyWriter(
    super.db, {
    required this.fail,
    super.beforeTransactionDelete,
    super.beforeTransactionWrite,
  });
  bool fail;
  @override
  Future<void> ensureNewTransaction(
    FinanceTransaction transaction,
    FinanceEntryWriteToken token,
  ) {
    if (fail) {
      fail = false;
      throw StateError('synthetic drift failure');
    }
    return super.ensureNewTransaction(transaction, token);
  }
}

/// Throws once before the Hive pending intent is written.
class _FlakyHive extends FinanceRepository {
  _FlakyHive({required this.fail});
  bool fail;
  @override
  Future<void> prepareManual(
    ManualFinanceIntent intent,
    FinanceEntryWriteToken token,
  ) {
    if (fail) {
      fail = false;
      throw StateError('synthetic hive failure');
    }
    return super.prepareManual(intent, token);
  }
}

/// Throws once when marking a fan-out complete (crash after the Brain write).
class _FlakyJournal extends FinanceBridgeJournal {
  _FlakyJournal({required this.fail});
  bool fail;
  @override
  Future<void> finish(String id, owner, String state) {
    if (fail && state == FinanceBridgeJournal.complete) {
      fail = false;
      throw StateError('synthetic crash before journal completion');
    }
    return super.finish(id, owner, state);
  }
}

class _World {
  _World(this.root);
  final Directory root;
  late AppDatabase db;
  final brainRepo = InMemoryBrainRepository();
  late final BrainStore brain = BrainStore.memory(repository: brainRepo);
  var brainFailures = 0;

  /// Runs when the capture looks at the movement store (a switch point).
  void Function()? onMovement;

  Future<void> open() async {
    db = AppDatabase.forTesting(NativeDatabase(File('${root.path}/db.sqlite')));
    await db.customSelect('SELECT 1').get();
    Hive.init('${root.path}/hive');
    for (final name in [
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
      FinanceBridgeJournal.boxName,
    ]) {
      await Hive.openBox<Map>(name, encryptionCipher: _cipher);
    }
  }

  Future<void> restart() async {
    await db.close();
    await Hive.close();
    await open();
  }

  CaptureFinanceOnce once({
    bool driftFails = false,
    bool hiveFails = false,
    bool journalFails = false,
  }) {
    final repo = _FlakyHive(fail: hiveFails);
    final writer = _FlakyWriter(
      db,
      fail: driftFails,
      beforeTransactionDelete: repo.cancelManualBeforeDelete,
      beforeTransactionWrite: repo.guardManualTransaction,
    );
    final service = FinanceEntryService.withManual(
      (entry) async => repo.addEntry(entry),
      writer.insertTransaction,
      coordinator: ManualFinanceCoordinator(repo, writer),
    );
    return CaptureFinanceOnce(
      service: service,
      journal: _FlakyJournal(fail: journalFails),
      brain: (amount, day, id) async {
        if (brainFailures > 0) {
          brainFailures--;
          throw StateError('synthetic brain failure');
        }
        await CaptureBrainBridge(
          brain.session.repository,
          (_) async {},
        ).ingest(CaptureType.expense, amount, day, mutationId: id);
      },
      movement: (id) async {
        onMovement?.call();
        final rows = await db
            .customSelect(
              'SELECT deleted_at FROM finance_transactions WHERE id = ?',
              variables: [Variable.withString(id)],
            )
            .get();
        if (rows.isEmpty) return CaptureMovement.none;
        return rows.any((r) => r.data['deleted_at'] == null)
            ? CaptureMovement.live
            : CaptureMovement.erased;
      },
    );
  }

  /// The eraser's finance steps (LIFE-UI-11): movement tombstoned (the
  /// guard cancels the intent), entry deleted, journal row removed.
  Future<void> erase(String id, {bool keepJournal = false}) async {
    final repo = FinanceRepository();
    final writer = FinanceWriteRepositoryImpl(
      db,
      beforeTransactionDelete: repo.cancelManualBeforeDelete,
      beforeTransactionWrite: repo.guardManualTransaction,
    );
    await writer.softDeleteTransaction(id);
    await repo.deleteEntry(id);
    if (keepJournal) return;
    await FinanceBridgeJournal().remove(id, FinanceOwner.capture());
  }

  Future<List<Map<String, Object?>>> sqlRows() async => [
    for (final row
        in await db
            .customSelect(
              'SELECT id, owner_ref, amount FROM finance_transactions',
            )
            .get())
      row.data,
  ];

  List<Map> hiveRows() =>
      Hive.box<Map>(FinanceRepository.entriesBoxName).values.toList();

  Future<Map<String, Object?>> spending() async =>
      (await brainRepo.cellById('spending:acct:fanout-a:2026-10-21'))?.data ??
      const {};

  String? journalState(String id) =>
      Hive.box<Map>(FinanceBridgeJournal.boxName).get(id)?['state'] as String?;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late _World world;
  // A made-up capture id, not a credential.
  const key =
      'cap-'
      '0123456789abcdef';

  setUp(() async {
    ScopeService.setCurrentUserId('fanout-a');
    root = await Directory.systemTemp.createTemp('lifeos_l2040_');
    world = _World(root);
    await world.open();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await world.db.close();
    await Hive.close();
    await root.delete(recursive: true);
  });

  Future<void> expectSingle(double amount) async {
    final hive = world.hiveRows().where((r) => r['id'] == key).toList();
    expect(hive, hasLength(1));
    expect(
      (hive.single[ManualFinanceIntent.metadataKey] as Map)['state'],
      'complete',
    );
    expect(world.hiveRows(), hasLength(1));
    final sql = await world.sqlRows();
    expect(sql, hasLength(1));
    expect(sql.single['id'], key);
    expect(sql.single['amount'], amount);
    final cell = await world.spending();
    expect(cell['contributions'], {key: amount});
    expect(cell['value'], amount);
    expect(world.journalState(key), FinanceBridgeJournal.complete);
  }

  test('an expense of a key, written twice, is one', () async {
    expect(world.once().durable, isTrue);
    await world.once().expense(45, 'coffee', _day, key);
    await world.once().expense(45, 'coffee', _day, key);
    await expectSingle(45);
  });

  test('cut at the movement (Drift): the retry finishes the same id', () async {
    await expectLater(
      world.once(driftFails: true).expense(30, null, _day, key),
      throwsStateError,
    );
    expect(await world.sqlRows(), isEmpty);
    await world.once().expense(30, null, _day, key);
    await expectSingle(30);
  });

  test('cut at the movement, restart, retry: one movement', () async {
    await expectLater(
      world.once(driftFails: true).expense(30, null, _day, key),
      throwsStateError,
    );
    await world.restart();
    await world.once().expense(30, null, _day, key);
    await expectSingle(30);
  });

  test('cut before the entry (Hive): the abandoned row is written by the '
      'retry, nothing lost', () async {
    await expectLater(
      world.once(hiveFails: true).expense(25, null, _day, key),
      throwsStateError,
    );
    expect(world.hiveRows(), isEmpty);
    expect(world.journalState(key), FinanceBridgeJournal.pending);
    await world.once().expense(25, null, _day, key);
    await expectSingle(25);
  });

  test('cut at the brain cell: one contribution after the retry', () async {
    world.brainFailures = 1;
    await expectLater(
      world.once().expense(20, null, _day, key),
      throwsStateError,
    );
    await world.once().expense(20, null, _day, key);
    await expectSingle(20);
  });

  test('cut before the journal is complete: the retry adds nothing', () async {
    await expectLater(
      world.once(journalFails: true).expense(15, null, _day, key),
      throwsStateError,
    );
    await world.once().expense(15, null, _day, key);
    await expectSingle(15);
  });

  test(
    'income of a key: one entry and one movement, also after a cut',
    () async {
      await expectLater(
        world.once(driftFails: true).entry('income', 900, 'salary', _day, key),
        throwsStateError,
      );
      expect(
        await world.once().entry('income', 900, 'salary', _day, key),
        CaptureFinanceState.stands,
      );
      expect(
        await world.once().entry('income', 900, 'salary', _day, key),
        CaptureFinanceState.stands,
      );
      expect(world.hiveRows(), hasLength(1));
      final sql = await world.sqlRows();
      expect(sql.single['id'], key);
      expect(sql.single['amount'], 900);
    },
  );

  test('an erased expense committed again is refused: no entry comes back, '
      'no fan-out is left pending, later expenses still write', () async {
    await world.once().expense(45, 'coffee', _day, key);
    await world.erase(key);
    expect(world.hiveRows(), isEmpty);

    expect(
      await world.once().expense(45, 'coffee', _day, key),
      CaptureFinanceState.refused,
    );
    expect(world.hiveRows(), isEmpty);
    expect(world.journalState(key), isNull);
    final sql = await world.sqlRows();
    expect(sql, hasLength(1)); // the tombstone only

    // The restart repair of the next capture is not blocked.
    expect(
      await world.once().expense(12, null, _day, '$key-next'),
      CaptureFinanceState.stands,
    );
    expect(world.journalState('$key-next'), FinanceBridgeJournal.complete);
    expect(world.hiveRows(), hasLength(1));
  });

  test(
    'an erased income committed again is refused, nothing written',
    () async {
      await world.once().entry('income', 900, 'salary', _day, key);
      await world.erase(key);
      expect(
        await world.once().entry('income', 900, 'salary', _day, key),
        CaptureFinanceState.refused,
      );
      expect(world.hiveRows(), isEmpty);
    },
  );

  test('a journal row of the key that another owner holds is not this '
      "owner's state", () async {
    ScopeService.setCurrentUserId('fanout-b');
    await world.once().expense(45, null, _day, key);
    expect(world.journalState(key), FinanceBridgeJournal.complete);
    ScopeService.setCurrentUserId('fanout-a');
    expect(
      await world.once().expense(45, null, _day, key),
      CaptureFinanceState.refused,
    );
    expect((await world.spending())['value'], isNull);
  });

  test('an expense erased on the finance screen (journal row kept complete) '
      'committed again is refused', () async {
    await world.once().expense(45, null, _day, key);
    await world.erase(key, keepJournal: true);
    expect(world.journalState(key), FinanceBridgeJournal.complete);
    expect(
      await world.once().expense(45, null, _day, key),
      CaptureFinanceState.refused,
    );
    expect(world.hiveRows(), isEmpty);
  });

  test('an account switch inside the finance step writes nothing for the '
      'new owner (income and expense)', () async {
    world.onMovement = () => ScopeService.setCurrentUserId('fanout-b');
    await expectLater(
      world.once().entry('income', 900, 'salary', _day, key),
      throwsA(anything),
    );
    expect(world.hiveRows(), isEmpty);
    expect(await world.sqlRows(), isEmpty);

    ScopeService.setCurrentUserId('fanout-a');
    await expectLater(
      world.once().expense(45, null, _day, '$key-2'),
      throwsA(anything),
    );
    expect(world.hiveRows(), isEmpty);
    expect(world.journalState('$key-2'), isNull);
    expect(await world.sqlRows(), isEmpty);
  });

  test('two keys are two entries (equal amounts stay separate)', () async {
    await world.once().expense(10, null, _day, key);
    await world.once().expense(10, null, _day, '$key-2');
    expect(await world.sqlRows(), hasLength(2));
    expect((await world.spending())['value'], 20);
  });
}
