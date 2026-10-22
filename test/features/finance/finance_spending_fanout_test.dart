// AD-06 acceptance: one captured expense fans out to Hive, Drift and the
// Brain spending series under one durable mutation ID. Failure injection at
// every boundary, then a real restart (close/reopen Hive + SQLite) and repair:
// one ID per sink, one Brain contribution, two legitimate equal entries stay
// separate. Synthetic data only.
import 'dart:io';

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
import 'package:lifeos/features/finance/domain/finance_spending_fanout.dart';
import 'package:lifeos/features/finance/domain/manual_finance_coordinator.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';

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

  FinanceSpendingFanout fanout({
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
    return FinanceSpendingFanout(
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
    );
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

  setUp(() async {
    ScopeService.setCurrentUserId('fanout-a');
    root = await Directory.systemTemp.createTemp('lifeos_ad06_');
    world = _World(root);
    await world.open();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await world.db.close();
    await Hive.close();
    await root.delete(recursive: true);
  });

  /// Exactly one entry, one transaction, one Brain contribution for [id].
  Future<void> expectSingle(String id, double amount) async {
    final hive = world.hiveRows().where((r) => r['id'] == id).toList();
    expect(hive, hasLength(1));
    expect(
      (hive.single[ManualFinanceIntent.metadataKey] as Map)['state'],
      'complete',
    );
    final sql = (await world.sqlRows()).where((r) => r['id'] == id).toList();
    expect(sql, hasLength(1));
    expect(sql.single['owner_ref'], 'acct:fanout-a');
    expect(sql.single['amount'], amount);
    final cell = await world.spending();
    expect((cell['contributions'] as Map)[id], amount);
    expect(world.journalState(id), FinanceBridgeJournal.complete);
  }

  test('normal fan-out writes every sink once under one ID', () async {
    final id = await world.fanout().record(
      amount: 45,
      note: 'coffee',
      date: _day,
    );
    await expectSingle(id, 45);
    expect((await world.spending())['value'], 45);
  });

  test('Hive -> Drift failure, restart, repair: same ID, one row', () async {
    await expectLater(
      world.fanout(driftFails: true).record(amount: 30, date: _day),
      throwsStateError,
    );
    expect(await world.sqlRows(), isEmpty);
    final id = world.hiveRows().single['id'] as String;
    expect(world.journalState(id), FinanceBridgeJournal.pending);
    await world.restart();
    final report = await world.fanout().repair();
    expect((report.repaired, report.abandoned), (1, 0));
    await expectSingle(id, 30);
    expect((await world.spending())['value'], 30);
  });

  test('Drift -> Brain failure, restart, repair: one contribution', () async {
    world.brainFailures = 1;
    await expectLater(
      world.fanout().record(amount: 20, date: _day),
      throwsStateError,
    );
    final id = world.hiveRows().single['id'] as String;
    expect((await world.sqlRows()).single['id'], id);
    expect(await world.spending(), isEmpty);
    await world.restart();
    await world.fanout().repair();
    await expectSingle(id, 20);
    expect((await world.spending())['value'], 20);
  });

  test('crash after the Brain write: repair never double counts', () async {
    await expectLater(
      world.fanout(journalFails: true).record(amount: 12.5, date: _day),
      throwsStateError,
    );
    final id = world.hiveRows().single['id'] as String;
    expect((await world.spending())['value'], 12.5);
    expect(world.journalState(id), FinanceBridgeJournal.pending);
    await world.restart();
    await world.fanout().repair();
    await expectSingle(id, 12.5);
    expect((await world.spending())['value'], 12.5, reason: 'idempotent');
    final again = await world.fanout().repair();
    expect((again.repaired, again.abandoned), (0, 0));
    expect((await world.spending())['value'], 12.5);
  });

  test('failure before the Hive intent: abandoned, no sink touched', () async {
    await expectLater(
      world.fanout(hiveFails: true).record(amount: 9, date: _day),
      throwsStateError,
    );
    expect(world.hiveRows(), isEmpty);
    await world.restart();
    final report = await world.fanout().repair();
    expect((report.repaired, report.abandoned), (0, 1));
    expect(world.hiveRows(), isEmpty);
    expect(await world.sqlRows(), isEmpty);
    expect(await world.spending(), isEmpty);
  });

  test(
    'two legitimate equal expenses stay two entries and contributions',
    () async {
      final first = await world.fanout().record(amount: 40, date: _day);
      final second = await world.fanout().record(amount: 40, date: _day);
      expect(first, isNot(second));
      await expectSingle(first, 40);
      await expectSingle(second, 40);
      expect(await world.sqlRows(), hasLength(2));
      expect((await world.spending())['value'], 80);
    },
  );

  test("another owner's pending fan-out is not repaired under B", () async {
    await expectLater(
      world.fanout(driftFails: true).record(amount: 15, date: _day),
      throwsStateError,
    );
    final id = world.hiveRows().single['id'] as String;
    await world.restart();
    ScopeService.setCurrentUserId('fanout-b');
    final asB = await world.fanout().repair();
    expect((asB.repaired, asB.abandoned), (0, 0));
    expect(await world.sqlRows(), isEmpty);
    expect(world.journalState(id), FinanceBridgeJournal.pending);
    ScopeService.setCurrentUserId('fanout-a');
    await world.fanout().repair();
    await expectSingle(id, 15);
  });
}
