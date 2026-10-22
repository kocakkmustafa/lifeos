// PREPARED / UNRUN. Real encrypted Hive + real file SQLite, synthetic data only.
// SQLite is not production SQLCipher; no device/power-loss/provider acceptance.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/manual_finance_coordinator.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

enum _Corruption {
  nullValue,
  nonMap,
  futureVersion,
  unknownState,
  malformedPayload,
  wrongPayloadType,
  wrongScopeType,
  inactiveWithPayload,
  changedPayload,
  missingPayload,
}

const _a = 'synthetic-manual-A';
const _b = 'synthetic-manual-B';
const _boxes = [
  FinanceRepository.entriesBoxName,
  FinanceRepository.assetsBoxName,
  FinanceRepository.snapshotsBoxName,
];

// Fault AFTER the real SQL commit and BEFORE the real Hive ACK. Closing a
// real box is deliberate injection, not evidence of a spontaneous host fault.
final class _CloseHiveAfterCommit
    implements FinanceConditionalTransactionWriter {
  _CloseHiveAfterCommit(this.real);
  final FinanceWriteRepositoryImpl real;
  @override
  bool get manualDeleteGuardInstalled => real.manualDeleteGuardInstalled;
  @override
  bool get manualWriteGuardInstalled => real.manualWriteGuardInstalled;
  @override
  Future<void> ensureNewTransaction(
    FinanceTransaction tx,
    FinanceEntryWriteToken token,
  ) async {
    await real.ensureNewTransaction(tx, token);
    await Hive.box<Map>(FinanceRepository.entriesBoxName).close();
  }
}

// Controlled scheduling only. SQL and Hive mutations still use real modules.
final class _HeldWriter implements FinanceConditionalTransactionWriter {
  _HeldWriter(this.real);
  final FinanceWriteRepositoryImpl real;
  final entered = Completer<void>();
  final release = Completer<void>();
  @override
  bool get manualDeleteGuardInstalled => real.manualDeleteGuardInstalled;
  @override
  bool get manualWriteGuardInstalled => real.manualWriteGuardInstalled;
  @override
  Future<void> ensureNewTransaction(
    FinanceTransaction tx,
    FinanceEntryWriteToken token,
  ) async {
    if (!entered.isCompleted) entered.complete();
    await release.future;
    await real.ensureNewTransaction(tx, token);
  }

  void unblock() {
    if (!release.isCompleted) release.complete();
  }
}

final class _ObservedLegacy extends FinanceEntryService {
  _ObservedLegacy(this.hive, this.drift)
    : super(
        (entry) async {
          hive.add(entry);
        },
        (tx) async {
          drift.add(tx);
        },
      );
  final List<DailyFinanceEntry> hive;
  final List<FinanceTransaction> drift;
  int calls = 0;
  @override
  Future<String> record({
    required String type,
    required double amount,
    String? category,
    String? note,
    String? targetAssetId,
    DateTime? date,
  }) {
    calls++;
    return super.record(
      type: type,
      amount: amount,
      category: category,
      note: note,
      targetAssetId: targetAssetId,
      date: date,
    );
  }
}

// Observes which real repository a retained production writer uses. These
// overrides delegate every storage operation; they do not replace persistence.
final class _GuardObservedRepository extends FinanceRepository {
  final writes = <String>[];
  final deletes = <String>[];
  final acknowledgements = <String>[];

  @override
  Future<bool> guardManualTransaction(
    FinanceTransaction transaction,
    FinanceEntryWriteToken token,
  ) {
    writes.add(transaction.id);
    return super.guardManualTransaction(transaction, token);
  }

  @override
  Future<void> cancelManualBeforeDelete(
    String id,
    FinanceEntryWriteToken token,
  ) {
    deletes.add(id);
    return super.cancelManualBeforeDelete(id, token);
  }

  @override
  Future<void> acknowledgeManual(
    ManualFinanceIntent intent,
    FinanceEntryWriteToken token,
  ) {
    acknowledgements.add(intent.id);
    return super.acknowledgeManual(intent, token);
  }
}

final class _HeldFlushRepository extends FinanceRepository {
  final entered = Completer<void>();
  final release = Completer<void>();
  int acknowledgements = 0;

  @override
  Future<void> flushManual(String id, FinanceEntryWriteToken token) async {
    await super.flushManual(id, token);
    if (!entered.isCompleted) entered.complete();
    await release.future;
  }

  @override
  Future<void> acknowledgeManual(
    ManualFinanceIntent intent,
    FinanceEntryWriteToken token,
  ) {
    acknowledgements++;
    return super.acknowledgeManual(intent, token);
  }
}

final class _RefreshObservedEntries extends FinanceEntriesNotifier {
  _RefreshObservedEntries(FinanceRepository repository, DateTime date)
    : super(repository, date);
  int refreshes = 0;

  @override
  void refresh() {
    refreshes++;
    super.refresh();
  }
}

Future<Object?> _outcome<T>(Future<T> future) => future.then<Object?>(
  (_) => null,
  onError: (Object error, StackTrace _) => error,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late File sqlite;
  late AppDatabase db;
  late FinanceRepository repo;
  final cipher = HiveAesCipher(List.generate(32, (i) => i + 1));
  final gates = <_HeldWriter>[];
  final futures = <Future<Object?>>[];

  FinanceWriteRepositoryImpl writer() => FinanceWriteRepositoryImpl(
    db,
    beforeTransactionDelete: repo.cancelManualBeforeDelete,
    beforeTransactionWrite: repo.guardManualTransaction,
  );

  FinanceEntryService service([FinanceConditionalTransactionWriter? sink]) {
    final real = writer();
    return FinanceEntryService.withManual(
      (entry) async {
        await repo.addEntry(entry);
      },
      real.insertTransaction,
      coordinator: ManualFinanceCoordinator(repo, sink ?? real),
    );
  }

  ManualFinanceIntent draft(FinanceEntryService service) => service.beginManual(
    type: FinanceEntryType.expense,
    amount: 12.5,
    category: 'Synthetic groceries',
    date: DateTime(2026, 10, 1),
  );

  Future<void> reopen() async {
    await db.close();
    await Hive.close();
    repo = FinanceRepository();
    db = AppDatabase.forTesting(NativeDatabase(sqlite));
    await repo.ensureBoxOpen();
    await db.select(db.financeTransactions).get();
  }

  Map<dynamic, dynamic> raw(String id) => Map<dynamic, dynamic>.from(
    Hive.box<Map>(FinanceRepository.entriesBoxName).get(id)!,
  );

  setUp(() async {
    gates.clear();
    futures.clear();
    temp = await Directory.systemTemp.createTemp('lifeos_manual_durable_');
    final directory = await Directory('${temp.path}/hive').create();
    Hive.init(directory.path);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await EncryptedBoxOpener.registerExternallyEncrypted(_boxes);
    ScopeService.setCurrentUserId(_a);
    repo = FinanceRepository();
    await repo.ensureBoxOpen();
    sqlite = File('${temp.path}/finance.sqlite');
    db = AppDatabase.forTesting(NativeDatabase(sqlite));
    await db.select(db.financeTransactions).get();
  });

  tearDown(() async {
    for (final gate in gates) {
      gate.unblock();
    }
    try {
      await Future.wait(futures).timeout(const Duration(seconds: 15));
      await db.close();
      await Hive.close();
    } finally {
      ScopeService.setCurrentUserId(null);
      EncryptedBoxOpener.debugCipherProvider = null;
      if (await temp.exists()) await temp.delete(recursive: true);
    }
  });

  test(
    'closed real SQLite leaves one pending row; reopen/resume keeps same ID',
    () async {
      final first = service();
      final intent = draft(first);
      await db.close();
      final error = await _outcome(first.saveManual(intent));
      expect(error, isNotNull);
      expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
      expect(repo.listEntriesByDate(intent.entry.date).single.id, intent.id);
      await reopen();
      final next = service();
      expect((await next.pendingManual()).single.id, intent.id);
      expect(await next.resumeManual(intent.id), intent.id);
      await reopen();
      final rows = await db.select(db.financeTransactions).get();
      expect(rows.map((row) => row.id), [intent.id]);
      expect(rows.single.amount, 12.5);
      expect(rows.single.category, 'Synthetic groceries');
      expect(ManualFinanceIntent.state(raw(intent.id)), 'complete');
      expect(
        (raw(intent.id)[ManualFinanceIntent.metadataKey] as Map).containsKey(
          'payload',
        ),
        isFalse,
      );
      expect(await service().resumeManual(intent.id), intent.id);
      expect((await db.select(db.financeTransactions).get()).length, 1);
    },
  );

  test(
    'SQL committed/real Hive ACK fault resumes after restart without replace',
    () async {
      final first = service(_CloseHiveAfterCommit(writer()));
      final intent = draft(first);
      expect(intent.entry.createdAt.isUtc, isTrue);
      final error = await _outcome(first.saveManual(intent));
      expect(error, isNotNull);
      final committed = (await db.select(db.financeTransactions).get()).single;
      expect(committed.id, intent.id);
      await reopen();
      expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
      expect(await service().resumeManual(intent.id), intent.id);
      final after = (await db.select(db.financeTransactions).get()).single;
      expect(
        after,
        committed,
        reason: 'ACK-only resume must not replace SQL row',
      );
      expect(ManualFinanceIntent.state(raw(intent.id)), 'complete');
    },
  );

  test(
    'explicit UTC subsecond timestamp matches actual SQLite second mapping',
    () async {
      final intent = ManualFinanceIntent.capture(
        DailyFinanceEntry(
          id: 'synthetic-utc-precision',
          date: DateTime(2026, 10, 1),
          type: FinanceEntryType.expense,
          amount: 12.5,
          createdAt: DateTime.utc(2026, 10, 1, 12, 34, 56, 789, 123),
        ),
      );
      final first = service(_CloseHiveAfterCommit(writer()));
      expect(await _outcome(first.saveManual(intent)), isNotNull);
      await reopen();
      final stored = (await db.select(db.financeTransactions).get()).single;
      expect(
        stored.createdAt.millisecondsSinceEpoch ~/ 1000,
        intent.entry.createdAt.millisecondsSinceEpoch ~/ 1000,
      );
      expect(await service().resumeManual(intent.id), intent.id);
      expect(raw(intent.id)['createdAt'], '2026-10-01T12:34:56.789123Z');
    },
  );

  test(
    'different SQL payload is preserved and cannot be acknowledged',
    () async {
      final real = writer();
      final intent = draft(service());
      await real.insertTransaction(
        FinanceTransaction(
          id: intent.id,
          date: intent.transaction.date,
          type: 'income',
          amount: 99,
          category: 'Different',
          note: 'Keep me',
          createdAt: intent.entry.createdAt,
          updatedAt: intent.entry.createdAt,
        ),
      );
      final before = (await db.select(db.financeTransactions).get()).single;
      final error = await _outcome(service().saveManual(intent));
      expect(error, isA<FinanceTransactionConflict>());
      expect((await db.select(db.financeTransactions).get()).single, before);
      expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
    },
  );

  test('soft-deleted SQL row is never resurrected by pending resume', () async {
    final real = writer();
    final intent = draft(service());
    await real.insertTransaction(intent.transaction);
    await real.softDeleteTransaction(intent.id);
    final before = (await db.select(db.financeTransactions).get()).single;
    expect(before.deletedAt, isNotNull);
    expect(
      await _outcome(service().saveManual(intent)),
      isA<FinanceTransactionConflict>(),
    );
    expect((await db.select(db.financeTransactions).get()).single, before);
  });

  test('missing Hive intent cannot be recreated by explicit resume', () async {
    final first = service();
    final intent = draft(first);
    await db.close();
    expect(await _outcome(first.saveManual(intent)), isNotNull);
    await reopen();
    await repo.deleteEntry(intent.id);
    expect(
      await _outcome(service().saveManual(intent)),
      isA<ManualFinanceConflict>(),
    );
    expect(
      await _outcome(service().resumeManual(intent.id)),
      isA<ManualFinanceConflict>(),
    );
    expect(
      Hive.box<Map>(FinanceRepository.entriesBoxName).get(intent.id),
      isNull,
    );
    expect(await db.select(db.financeTransactions).get(), isEmpty);
  });

  test(
    'pending edit/colliding intent cannot mutate immutable payload',
    () async {
      final first = service();
      final intent = draft(first);
      await db.close();
      expect(await _outcome(first.saveManual(intent)), isNotNull);
      await reopen();
      final before = jsonEncode(raw(intent.id));
      final changed = DailyFinanceEntry(
        id: intent.id,
        date: intent.entry.date,
        type: intent.entry.type,
        amount: 99,
        createdAt: intent.entry.createdAt,
      );
      expect(
        await _outcome(repo.addEntry(changed)),
        isA<ManualFinanceConflict>(),
      );
      expect(
        await _outcome(
          service().saveManual(ManualFinanceIntent.capture(changed)),
        ),
        isA<ManualFinanceConflict>(),
      );
      expect(jsonEncode(raw(intent.id)), before);
      expect(await db.select(db.financeTransactions).get(), isEmpty);
    },
  );

  test(
    'same-ID duplicate resumes serialize across coordinator instances',
    () async {
      final gate = _HeldWriter(writer());
      gates.add(gate);
      final first = service(gate);
      final intent = draft(first);
      final save = first.saveManual(intent);
      futures.add(_outcome(save));
      await gate.entered.future.timeout(const Duration(seconds: 10));
      final resume = service().resumeManual(intent.id);
      futures.add(_outcome(resume));
      gate.unblock();
      expect(await save, intent.id);
      expect(await resume, intent.id);
      expect((await db.select(db.financeTransactions).get()).length, 1);
      expect(Hive.box<Map>(FinanceRepository.entriesBoxName).length, 1);
    },
  );

  test('two intentional equal-value entries keep two different IDs', () async {
    final first = service();
    final a = draft(first);
    final b = draft(first);
    expect(a.id, isNot(b.id));
    await Future.wait([first.saveManual(a), first.saveManual(b)]);
    await reopen();
    expect(
      (await db.select(db.financeTransactions).get()).map((r) => r.id).toSet(),
      {a.id, b.id},
    );
    expect(repo.listEntriesByDate(a.entry.date).length, 2);
  });

  test(
    'queued delete cannot race a real in-flight insert into resurrection',
    () async {
      final real = writer();
      final gate = _HeldWriter(real);
      gates.add(gate);
      final first = service(gate);
      final intent = draft(first);
      final save = first.saveManual(intent);
      futures.add(_outcome(save));
      await gate.entered.future.timeout(const Duration(seconds: 10));
      final deleting = () async {
        await real.softDeleteTransaction(intent.id);
        await repo.deleteEntry(intent.id);
      }();
      futures.add(_outcome(deleting));
      gate.unblock();
      await save;
      await deleting;
      expect(
        Hive.box<Map>(FinanceRepository.entriesBoxName).get(intent.id),
        isNull,
      );
      expect(
        (await db.select(db.financeTransactions).get()).single.deletedAt,
        isNotNull,
      );
      expect(
        await _outcome(service().resumeManual(intent.id)),
        isA<ManualFinanceConflict>(),
      );
    },
  );

  test(
    'delete before first SQL insert durably cancels intent, including restart',
    () async {
      final first = service();
      final intent = draft(first);
      await db.close();
      expect(await _outcome(first.saveManual(intent)), isNotNull);
      await reopen();
      await writer().softDeleteTransaction(intent.id);
      expect(ManualFinanceIntent.state(raw(intent.id)), 'cancelled');
      await reopen();
      expect(
        await _outcome(service().resumeManual(intent.id)),
        isA<ManualFinanceConflict>(),
      );
      expect(await db.select(db.financeTransactions).get(), isEmpty);
    },
  );

  test(
    'queued A attempts and legacy edit reject A-B-A before action starts',
    () async {
      final gate = _HeldWriter(writer());
      gates.add(gate);
      final first = service(gate);
      final intent = draft(first);
      final save = _outcome(first.saveManual(intent));
      futures.add(save);
      await gate.entered.future.timeout(const Duration(seconds: 10));
      final resume = _outcome(service().resumeManual(intent.id));
      futures.add(resume);
      final edit = _outcome(repo.addEntry(intent.entry));
      futures.add(edit);
      ScopeService.setCurrentUserId(_b);
      ScopeService.setCurrentUserId(_a);
      gate.unblock();
      expect(await save, isA<BackupOperationCancelled>());
      expect(await resume, isA<BackupOperationCancelled>());
      expect(await edit, isA<BackupOperationCancelled>());
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
      // A new, explicit A resume may progress; no old call was re-attributed.
      expect(await service().resumeManual(intent.id), intent.id);
    },
  );

  test(
    'other scope sees no pending items and cannot resume A intent',
    () async {
      final first = service();
      final intent = draft(first);
      await db.close();
      expect(await _outcome(first.saveManual(intent)), isNotNull);
      await reopen();
      ScopeService.setCurrentUserId(_b);
      expect(await service().pendingManual(), isEmpty);
      expect(
        await _outcome(service().resumeManual(intent.id)),
        isA<ManualFinanceConflict>(),
      );
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      ScopeService.setCurrentUserId(_a);
      expect((await service().pendingManual()).single.id, intent.id);
    },
  );

  test(
    'wipe drains active and queued leases; explicit resume cannot recreate',
    () async {
      final gate = _HeldWriter(writer());
      gates.add(gate);
      final first = service(gate);
      final intent = draft(first);
      final save = _outcome(first.saveManual(intent));
      futures.add(save);
      await gate.entered.future.timeout(const Duration(seconds: 10));
      final queued = _outcome(service().resumeManual(intent.id));
      futures.add(queued);
      var cleared = false;
      final wipe = BackupLifecycle.wipe(() async {
        await Hive.close();
        for (final box in _boxes) {
          await Hive.deleteBoxFromDisk(box);
        }
        cleared = true;
      });
      futures.add(_outcome(wipe));
      expect(cleared, isFalse);
      gate.unblock();
      expect(await save, isA<BackupOperationCancelled>());
      expect(await queued, isA<BackupOperationCancelled>());
      await wipe;
      repo = FinanceRepository();
      await repo.ensureBoxOpen();
      expect(
        await _outcome(service().resumeManual(intent.id)),
        isA<ManualFinanceConflict>(),
      );
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      expect(Hive.box<Map>(FinanceRepository.entriesBoxName).isEmpty, isTrue);
    },
  );

  test(
    'public same-ID reentrance rejects; different ID is not globally blocked',
    () async {
      await FinanceEntryWriteLock.run('synthetic-lock-A', (token) async {
        await expectLater(
          FinanceEntryWriteLock.run('synthetic-lock-A', (_) async {}),
          throwsStateError,
        );
        var progressed = false;
        await FinanceEntryWriteLock.run('synthetic-lock-B', (_) async {
          progressed = true;
        });
        expect(progressed, isTrue);
        token.check('synthetic-lock-A');
      });
    },
  );

  test(
    'legacy rows remain ownerless; DTO/projection omit internal metadata',
    () async {
      final legacy = DailyFinanceEntry(
        id: 'synthetic-legacy',
        date: DateTime(2026, 10, 1),
        type: 'income',
        amount: 4,
      );
      await repo.addEntry(legacy);
      expect(await service().pendingManual(), isEmpty);
      expect(
        await _outcome(service().resumeManual(legacy.id)),
        isA<ManualFinanceConflict>(),
      );
      expect(raw(legacy.id), {
        ...legacy.toJson(),
        FinanceOwnerEnvelope.key: FinanceOwnerRefs.forScope(
          ScopeService.currentScope(),
        ),
      });
      final intent = draft(service());
      await service().saveManual(intent);
      expect(
        raw(intent.id).containsKey(ManualFinanceIntent.metadataKey),
        isTrue,
      );
      expect(
        repo
            .listEntriesByDate(intent.entry.date)
            .singleWhere((r) => r.id == intent.id)
            .toJson()
            .containsKey(ManualFinanceIntent.metadataKey),
        isFalse,
      );
      expect(
        (await db.select(db.financeTransactions).get()).single.id,
        intent.id,
      );
    },
  );

  test('actual production DI enables durable path and deletion hook', () async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    final actual = container.read(financeEntryServiceProvider);
    final actualWriter = container.read(financeWriteRepositoryProvider);
    expect(actual.supportsManualRecovery, isTrue);
    expect(
      (actualWriter as FinanceConditionalTransactionWriter)
          .manualDeleteGuardInstalled,
      isTrue,
    );
    final intent = draft(actual);
    await actual.saveManual(intent);
    expect(ManualFinanceIntent.state(raw(intent.id)), 'complete');
    await actualWriter.softDeleteTransaction(intent.id);
    expect(ManualFinanceIntent.state(raw(intent.id)), 'cancelled');
  });

  test(
    'same container DB/repo rebuild resumes pending with a fresh service',
    () async {
      var currentDatabase = db;
      var currentRepository = repo;
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((_) => currentDatabase),
          financeRepoProvider.overrideWith((_) => currentRepository),
        ],
      );
      addTearDown(container.dispose);
      final first = container.read(financeEntryServiceProvider);
      final firstWriter = container.read(financeWriteRepositoryProvider);
      final intent = draft(first);
      await db.close();
      expect(await _outcome(first.saveManual(intent)), isNotNull);
      expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
      expect((await first.pendingManual()).single.id, intent.id);

      // Selective recovery in the SAME container, not a whole-container restart.
      db = AppDatabase.forTesting(NativeDatabase(sqlite));
      repo = FinanceRepository();
      await repo.ensureBoxOpen();
      await db.select(db.financeTransactions).get();
      currentDatabase = db;
      currentRepository = repo;
      container.invalidate(appDatabaseProvider);
      container.invalidate(financeRepoProvider);
      final next = container.read(financeEntryServiceProvider);
      final nextWriter = container.read(financeWriteRepositoryProvider);
      expect(identical(next, first), isFalse);
      expect(identical(nextWriter, firstWriter), isFalse);
      expect(next.supportsManualRecovery, isTrue);
      expect((await next.pendingManual()).single.id, intent.id);
      expect(
        await db.select(db.financeTransactions).get(),
        isEmpty,
        reason: 'Rebuilding providers must not replay automatically',
      );
      expect(await next.resumeManual(intent.id), intent.id);
      expect(
        (await db.select(db.financeTransactions).get()).single.id,
        intent.id,
      );
      expect(ManualFinanceIntent.state(raw(intent.id)), 'complete');
      await reopen();
      expect(
        (await db.select(db.financeTransactions).get()).single.id,
        intent.id,
      );
      expect(ManualFinanceIntent.state(raw(intent.id)), 'complete');
    },
  );

  test(
    'queued pre-rebuild production writer keeps its original DB and repo',
    () async {
      final oldDatabase = db;
      final oldRepository = _GuardObservedRepository();
      await oldRepository.ensureBoxOpen();
      var currentDatabase = oldDatabase;
      FinanceRepository currentRepository = oldRepository;
      final container = ProviderContainer(
        overrides: [
          // Deliberately keep the old synthetic DB open: successful old-DB writes
          // distinguish a captured sink from silent retargeting to the new DB.
          appDatabaseProvider.overrideWith((_) => currentDatabase),
          financeRepoProvider.overrideWith((_) => currentRepository),
        ],
      );
      addTearDown(container.dispose);
      final oldService = container.read(financeEntryServiceProvider);
      final oldWriter = container.read(financeWriteRepositoryProvider);
      final transaction = draft(oldService).transaction;
      final entered = Completer<void>();
      final release = Completer<void>();
      final held = _outcome(
        FinanceEntryWriteLock.run(transaction.id, (_) async {
          entered.complete();
          await release.future;
        }),
      );
      await entered.future;
      final queued = _outcome(oldWriter.insertTransaction(transaction));
      futures.addAll([held, queued]);
      try {
        expect(oldRepository.writes, isEmpty);
        final nextRepository = _GuardObservedRepository();
        await nextRepository.ensureBoxOpen();
        db = AppDatabase.forTesting(
          NativeDatabase(File('${temp.path}/replacement.sqlite')),
        );
        await db.select(db.financeTransactions).get();
        repo = nextRepository;
        currentDatabase = db;
        currentRepository = nextRepository;
        container.invalidate(appDatabaseProvider);
        container.invalidate(financeRepoProvider);
        final newService = container.read(financeEntryServiceProvider);
        final newWriter = container.read(financeWriteRepositoryProvider);
        expect(identical(newService, oldService), isFalse);
        expect(identical(newWriter, oldWriter), isFalse);
        release.complete();
        expect(await held, isNull);
        expect(await queued, isNull);
        expect(oldRepository.writes, [transaction.id]);
        expect(nextRepository.writes, isEmpty);
        expect(
          (await oldDatabase.select(oldDatabase.financeTransactions).get())
              .single
              .id,
          transaction.id,
        );
        expect(await db.select(db.financeTransactions).get(), isEmpty);

        // Both retained guard callbacks must stay bound to the original repo.
        await oldWriter.softDeleteTransaction(transaction.id);
        expect(oldRepository.deletes, [transaction.id]);
        expect(nextRepository.deletes, isEmpty);
        expect(
          (await oldDatabase.select(oldDatabase.financeTransactions).get())
              .single
              .deletedAt,
          isNotNull,
        );
        expect(await db.select(db.financeTransactions).get(), isEmpty);
      } finally {
        if (!release.isCompleted) release.complete();
        await held;
        await queued;
        await oldDatabase.close();
      }
    },
  );

  test(
    'retired active service keeps storage and skips disposed-ref UI refresh',
    () async {
      final oldDatabase = db;
      final oldRepository = _HeldFlushRepository();
      await oldRepository.ensureBoxOpen();
      var currentDatabase = oldDatabase;
      FinanceRepository currentRepository = oldRepository;
      final container = ProviderContainer(
        overrides: [
          // Retain the old synthetic DB to observe successful old-sink completion.
          // This is scheduling isolation, not the production onDispose contract.
          appDatabaseProvider.overrideWith((_) => currentDatabase),
          financeRepoProvider.overrideWith((_) => currentRepository),
          financeEntriesProvider.overrideWith(
            (ref, date) =>
                _RefreshObservedEntries(ref.watch(financeRepoProvider), date),
          ),
        ],
      );
      addTearDown(container.dispose);
      final oldService = container.read(financeEntryServiceProvider);
      final intent = draft(oldService);
      final saving = _outcome(oldService.saveManual(intent));
      futures.add(saving);
      try {
        await oldRepository.entered.future;
        expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
        final oldEntries =
            container.read(financeEntriesProvider(intent.entry.date).notifier)
                as _RefreshObservedEntries;
        expect(oldEntries.refreshes, 1);
        final newRepository = _GuardObservedRepository();
        await newRepository.ensureBoxOpen();
        db = AppDatabase.forTesting(
          NativeDatabase(File('${temp.path}/new-active-sink.sqlite')),
        );
        await db.select(db.financeTransactions).get();
        repo = newRepository;
        currentDatabase = db;
        currentRepository = newRepository;
        container.invalidate(appDatabaseProvider);
        container.invalidate(financeRepoProvider);
        final next = container.read(financeEntryServiceProvider);
        expect(identical(next, oldService), isFalse);
        final newEntries =
            container.read(financeEntriesProvider(intent.entry.date).notifier)
                as _RefreshObservedEntries;
        expect(identical(newEntries, oldEntries), isFalse);
        expect(newEntries.refreshes, 0);
        oldRepository.release.complete();
        expect(
          await saving,
          isNull,
          reason: 'No disposed Ref error after the real SQL/Hive commit',
        );
        expect(oldRepository.acknowledgements, 1);
        expect(newRepository.acknowledgements, isEmpty);
        expect(
          newEntries.refreshes,
          0,
          reason: 'Retired service must not publish into the new UI graph',
        );
        expect(
          (await oldDatabase.select(oldDatabase.financeTransactions).get())
              .single
              .id,
          intent.id,
        );
        expect(await db.select(db.financeTransactions).get(), isEmpty);
        expect(ManualFinanceIntent.state(raw(intent.id)), 'complete');
      } finally {
        if (!oldRepository.release.isCompleted) {
          oldRepository.release.complete();
        }
        await saving;
        await oldDatabase.close();
      }
    },
  );
  for (final sqlFirst in [false, true]) {
    test(
      'completed legitimate edit supersedes receipt (SQL first=$sqlFirst)',
      () async {
        final first = service();
        final intent = draft(first);
        await first.saveManual(intent);
        final changed = DailyFinanceEntry(
          id: intent.id,
          date: intent.entry.date,
          type: 'income',
          amount: 88,
          category: 'Edited',
          note: 'Legitimate edit',
          createdAt: intent.entry.createdAt,
        );
        final tx = ManualFinanceIntent.capture(changed).transaction;
        if (sqlFirst) {
          await writer().insertTransaction(tx);
          expect(ManualFinanceIntent.state(raw(intent.id)), 'superseded');
          await repo.addEntry(changed);
        } else {
          await repo.addEntry(changed);
          expect(ManualFinanceIntent.state(raw(intent.id)), 'superseded');
          await writer().insertTransaction(tx);
        }
        await reopen();
        expect(
          await _outcome(service().resumeManual(intent.id)),
          isA<ManualFinanceConflict>(),
        );
        expect(
          repo.listEntriesByDate(changed.date).single.toJson(),
          changed.toJson(),
        );
        final stored = (await db.select(db.financeTransactions).get()).single;
        expect(stored.id, intent.id);
        expect(stored.amount, 88);
        expect(stored.type, 'income');
        expect(stored.note, 'Legitimate edit');
      },
    );
  }

  test('legacy SQL edit cannot replace a pending immutable intent', () async {
    final first = service();
    final intent = draft(first);
    await db.close();
    expect(await _outcome(first.saveManual(intent)), isNotNull);
    await reopen();
    final original = intent.transaction;
    final edited = FinanceTransaction(
      id: original.id,
      date: original.date,
      type: original.type,
      amount: 99,
      category: original.category,
      note: original.note,
      createdAt: original.createdAt,
      updatedAt: original.updatedAt,
    );
    expect(
      await _outcome(writer().insertTransaction(edited)),
      isA<ManualFinanceConflict>(),
    );
    expect(await db.select(db.financeTransactions).get(), isEmpty);
    expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
  });

  test(
    'scope change after before-delete await prevents SQL mutation',
    () async {
      final first = service();
      final intent = draft(first);
      await first.saveManual(intent);
      final before = (await db.select(db.financeTransactions).get()).single;
      final guarded = FinanceWriteRepositoryImpl(
        db,
        beforeTransactionWrite: repo.guardManualTransaction,
        beforeTransactionDelete: (id, token) async {
          await repo.cancelManualBeforeDelete(id, token);
          ScopeService.setCurrentUserId(_b);
        },
      );
      expect(
        await _outcome(guarded.softDeleteTransaction(intent.id)),
        isA<BackupOperationCancelled>(),
      );
      expect((await db.select(db.financeTransactions).get()).single, before);
      ScopeService.setCurrentUserId(_a);
      expect(ManualFinanceIntent.state(raw(intent.id)), 'cancelled');
    },
  );

  test(
    'explicit legacy compatibility invokes dynamic record observation',
    () async {
      final hive = <DailyFinanceEntry>[];
      final drift = <FinanceTransaction>[];
      final legacy = _ObservedLegacy(hive, drift);
      final intent = draft(legacy);
      expect(legacy.supportsManualRecovery, isFalse);
      expect(intent.durable, isFalse);
      final id = await legacy.saveManual(intent);
      expect(legacy.calls, 1);
      expect(hive.single.id, id);
      expect(drift.single.id, id);
      expect(hive.single.amount, 12.5);
      expect(drift.single.amount, 12.5);
      expect(await legacy.pendingManual(), isEmpty);
      expect(() => legacy.resumeManual(id), throwsUnsupportedError);
      // Recording callbacks are explicitly NOT a durable storage assertion.
      expect(Hive.box<Map>(FinanceRepository.entriesBoxName).isEmpty, isTrue);
      expect(await db.select(db.financeTransactions).get(), isEmpty);
    },
  );

  test('manual coordinator rejects missing production guard wiring', () {
    expect(
      () => ManualFinanceCoordinator(repo, FinanceWriteRepositoryImpl(db)),
      throwsStateError,
    );
  });

  for (final driftDelete in [false, true]) {
    test(
      'queued A delete keeps original lifetime (Drift=$driftDelete)',
      () async {
        final real = writer();
        final gate = _HeldWriter(real);
        gates.add(gate);
        final first = service(gate);
        final intent = draft(first);
        final save = _outcome(first.saveManual(intent));
        futures.add(save);
        await gate.entered.future.timeout(const Duration(seconds: 10));
        final deleting = _outcome(
          driftDelete
              ? real.softDeleteTransaction(intent.id)
              : repo.deleteEntry(intent.id),
        );
        futures.add(deleting);
        ScopeService.setCurrentUserId(_b);
        ScopeService.setCurrentUserId(_a);
        gate.unblock();
        expect(await save, isA<BackupOperationCancelled>());
        expect(await deleting, isA<BackupOperationCancelled>());
        expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
        expect(await db.select(db.financeTransactions).get(), isEmpty);
      },
    );
  }

  test(
    'pre-put key failure never recreates old handle; explicit new intent works',
    () async {
      await Hive.close();
      repo = FinanceRepository();
      EncryptedBoxOpener.debugCipherProvider = () async => null;
      final first = service();
      final intent = draft(first);
      expect(await _outcome(first.saveManual(intent)), isNotNull);
      EncryptedBoxOpener.debugCipherProvider = () async => cipher;
      repo = FinanceRepository();
      await repo.ensureBoxOpen();
      expect(
        Hive.box<Map>(FinanceRepository.entriesBoxName).get(intent.id),
        isNull,
      );
      expect(
        await _outcome(service().saveManual(intent)),
        isA<ManualFinanceConflict>(),
      );
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      final separate = draft(service());
      expect(separate.id, isNot(intent.id));
      await service().saveManual(separate);
      expect(
        (await db.select(db.financeTransactions).get()).single.id,
        separate.id,
      );
    },
  );

  test(
    'post-prepare publication error plus delete cannot recreate same handle',
    () async {
      final real = writer();
      final first = FinanceEntryService.withManual(
        (entry) async {
          await repo.addEntry(entry);
        },
        real.insertTransaction,
        coordinator: ManualFinanceCoordinator(
          repo,
          real,
          onLocalChanged: (_) =>
              throw StateError('Synthetic publication fault'),
        ),
      );
      final intent = draft(first);
      expect(await _outcome(first.saveManual(intent)), isA<StateError>());
      expect(ManualFinanceIntent.state(raw(intent.id)), 'pending');
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      await repo.deleteEntry(intent.id);
      expect(
        await _outcome(service().saveManual(intent)),
        isA<ManualFinanceConflict>(),
      );
      expect(
        Hive.box<Map>(FinanceRepository.entriesBoxName).get(intent.id),
        isNull,
      );
      expect(await db.select(db.financeTransactions).get(), isEmpty);
    },
  );

  for (final kind in _Corruption.values) {
    test('present reserved metadata fails closed: $kind', () async {
      final first = service();
      final intent = draft(first);
      await db.close();
      expect(await _outcome(first.saveManual(intent)), isNotNull);
      await reopen();
      final box = Hive.box<Map>(FinanceRepository.entriesBoxName);
      final row = Map<String, dynamic>.from(raw(intent.id));
      final metadata = Map<String, dynamic>.from(
        row[ManualFinanceIntent.metadataKey] as Map,
      );
      Object? corrupt = metadata;
      switch (kind) {
        case _Corruption.nullValue:
          corrupt = null;
          break;
        case _Corruption.nonMap:
          corrupt = 'broken';
          break;
        case _Corruption.futureVersion:
          metadata['version'] = 2;
          break;
        case _Corruption.unknownState:
          metadata['state'] = 'future-state';
          break;
        case _Corruption.malformedPayload:
          metadata['payload'] = '{bad-json';
          break;
        case _Corruption.wrongPayloadType:
          metadata['payload'] = 12;
          break;
        case _Corruption.wrongScopeType:
          metadata['scope'] = 12;
          break;
        case _Corruption.inactiveWithPayload:
          metadata['state'] = 'complete';
          break;
        case _Corruption.changedPayload:
          final changed = jsonDecode(metadata['payload'] as String) as Map;
          changed['amount'] = 99.0;
          metadata['payload'] = jsonEncode(changed);
          break;
        case _Corruption.missingPayload:
          metadata.remove('payload');
          break;
      }
      row[ManualFinanceIntent.metadataKey] = corrupt;
      expect(row.containsKey(ManualFinanceIntent.metadataKey), isTrue);
      await box.put(intent.id, row);
      await box.flush();
      final before = jsonEncode(box.get(intent.id));
      expect(
        await _outcome(repo.addEntry(intent.entry)),
        isA<ManualFinanceConflict>(),
      );
      expect(
        await _outcome(writer().insertTransaction(intent.transaction)),
        isA<ManualFinanceConflict>(),
      );
      expect(
        await _outcome(writer().softDeleteTransaction(intent.id)),
        isA<ManualFinanceConflict>(),
      );
      expect(
        await _outcome(service().resumeManual(intent.id)),
        isA<ManualFinanceConflict>(),
      );
      expect(
        await _outcome(service().saveManual(intent)),
        isA<ManualFinanceConflict>(),
      );
      expect(
        await _outcome(service().pendingManual()),
        isA<ManualFinanceConflict>(),
      );
      expect(jsonEncode(box.get(intent.id)), before);
      expect(await db.select(db.financeTransactions).get(), isEmpty);
      await reopen();
      expect(jsonEncode(raw(intent.id)), before);
      expect(await db.select(db.financeTransactions).get(), isEmpty);
    });
  }
}
