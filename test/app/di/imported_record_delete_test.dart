// L2-080 — one movement or one mood that came from a file is deleted and
// brought back; its value is never changed, and the same file read again
// does not bring a deleted one back: over the REAL start of the write gate,
// the production import, stores and record lock. Invented values only.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/mood_entry_port_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_import_run_store.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/domain/finance_import_mirror.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:lifeos/features/today/domain/saved_mood_change.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

const _key = '2026-12-24';
const _id = 'mood:$_key';
final _day = DateTime(2026, 12, 24);

ImportRow _money(double amount, {bool income = false}) => ImportRow(
  kind: income ? ImportRowKind.financeIncome : ImportRowKind.financeExpense,
  date: _day,
  sourceLine: 2,
  amount: amount,
  note: 'row $amount',
);

ImportRow _mood(int value, {String? note}) => ImportRow(
  kind: ImportRowKind.mood,
  date: _day,
  sourceLine: 2,
  mood: value,
  note: note,
);

ImportRunRow _run(String rowId, double amount) => ImportRunRow(
  rowId,
  FinanceTransaction(
    id: 'ignored',
    date: _key,
    type: 'expense',
    amount: amount,
    category: 'other',
    note: 'statement $amount',
    createdAt: DateTime.utc(2026, 12, 24, 10),
    updatedAt: DateTime.utc(2026, 12, 24, 10),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late BrainDatabase brain;
  late BrainStore store;
  late ProviderContainer c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): true,
    });
    await h.setUp();
    RecordErasureHook.locker = recordEraseLocker;
    brain = BrainDatabase(NativeDatabase.memory());
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(store),
      ],
    );
  });
  tearDown(() async {
    c.dispose();
    RecordErasureHook.locker = null;
    await store.close();
    await brain.close();
    await h.tearDown();
  });

  /// What the import screen does: a plan, then the yes.
  Future<(List<ImportRowDecision>, ImportApplyResult)> import(
    List<ImportRow> rows, {
    bool duplicatesToo = false,
  }) async {
    final service = c.read(importApplyServiceProvider);
    final plan = await service.planImport(rows);
    return (
      [for (final i in plan.items) i.decision],
      await service.apply(plan, includeDuplicates: duplicatesToo),
    );
  }

  SavedMoneyChange money() => c.read(savedMoneyChangeProvider);
  SavedMoodChange mood() => c.read(savedMoodChangeProvider);

  Future<List<FinanceTransactionData>> movements() async => [
    for (final t in await h.db.select(h.db.financeTransactions).get())
      if (t.deletedAt == null && t.ownerRef == currentCaptureOwnerRef()) t,
  ]..sort((a, b) => a.amount.compareTo(b.amount));

  Future<List<double>> strip() async {
    final repo = c.read(financeRepoProvider);
    await repo.ensureBoxOpen();
    return [for (final e in repo.listEntriesByDate(_day)) e.amount]..sort();
  }

  Future<num?> spending() async =>
      (await store.session.repository.cellById(
            'spending:${currentCaptureOwnerRef()}:$_key',
          ))?.data['value']
          as num?;

  Future<void> expectAll(List<double> amounts, num? spent) async {
    expect([for (final t in await movements()) t.amount], amounts);
    expect(await strip(), amounts);
    expect(await spending(), spent);
    expect(
      await FinanceBridgeJournal().follows(FinanceOwner.capture()),
      isEmpty,
    );
  }

  Future<Map<String, Object?>?> cell() async {
    final x = await store.session.repository.cellById(_id);
    return x == null
        ? null
        : {
            'at': x.occurredAt.millisecondsSinceEpoch,
            'recordedAt': x.recordedAt.millisecondsSinceEpoch,
            'data': x.data,
          };
  }

  Future<ShownMood> shown() async => (await mood().on(_key))!;

  const apply = ImportRowDecision.apply;
  const duplicate = ImportRowDecision.duplicate;

  for (final user in [null, 'user-a']) {
    group(user == null ? 'guest' : 'account', () {
      setUp(() => ScopeService.setCurrentUserId(user));

      test('an expense of a file: deleted alone, brought back whole', () async {
        await import([_money(85), _money(40)]);
        await expectAll([40, 85], 125);
        final before = (await movements()).last;
        expect(before.id, startsWith('imp-'));

        final r = await money().delete(before.id, shown: 85);
        expect(r.change, RecordChange.done);
        await expectAll([40], 40);

        expect(await r.undo!(), RecordChange.done);
        await expectAll([40, 85], 125);
        expect((await movements()).last, before);
      });

      test('the only expense of a file leaves no spending behind', () async {
        await import([_money(85)]);
        final r = await money().delete((await movements()).single.id);
        await expectAll([], 0);
        expect(await r.undo!(), RecordChange.done);
        await expectAll([85], 85);
      });

      test('an income of a file never touches the spending', () async {
        await import([_money(40), _money(900, income: true)]);
        await expectAll([40, 900], 40);
        final r = await money().delete((await movements()).last.id);
        await expectAll([40], 40);
        expect(await r.undo!(), RecordChange.done);
        await expectAll([40, 900], 40);
      });

      test('the same file again leaves a deleted expense out', () async {
        final file = [_money(85), _money(85), _money(40)];
        await import(file);
        final r = await money().delete((await movements()).last.id);
        final (plan, again) = await import(file);
        expect(plan, [duplicate, duplicate, duplicate]);
        expect(again.written, 0);
        await expectAll([40, 85], 125);

        expect(await r.undo!(), RecordChange.done);
        expect((await import(file)).$1, [duplicate, duplicate, duplicate]);
        await expectAll([40, 85, 85], 210);
      });

      test('a mood of a file: deleted and brought back whole', () async {
        await import([_mood(4, note: 'from the file')]);
        final before = await cell();
        final r = await mood().delete(await shown());
        expect(r.change, RecordChange.done);
        expect(await cell(), isNull);
        expect(await mood().on(_key), isNull);
        expect(await r.undo!(), RecordChange.done);
        expect(await cell(), before);
      });

      test('the same file again leaves a deleted mood out', () async {
        // Two entries of one day: the day has one mood.
        final file = [_mood(4), _mood(2, note: 'later that day')];
        await import(file);
        final r = await mood().delete(await shown());
        final (plan, again) = await import(file);
        expect(plan, [duplicate, duplicate]);
        expect(again.written, 0);
        expect(await cell(), isNull);

        // Brought back, it is a mood like any other again.
        expect(await r.undo!(), RecordChange.done);
        final back = await cell();
        expect((await import(file)).$1, [apply, apply]);
        expect(await cell(), back);
      });
    });
  }

  test('the amount of a movement of a file is never changed', () async {
    await import([_money(85)]);
    final before = (await movements()).single;
    expect((await money().correct(before.id, 90)).change, RecordChange.notDone);
    expect((await movements()).single, before);
    await expectAll([85], 85);
  });

  test('the value of a mood of a file is never changed', () async {
    await import([_mood(4)]);
    final before = await cell();
    expect(
      (await mood().correct(await shown(), 2)).change,
      RecordChange.notDone,
    );
    expect(await cell(), before);
  });

  test('a row the person picks again is written again', () async {
    await import([_money(85), _mood(4)]);
    await money().delete((await movements()).single.id);
    await mood().delete(await shown());
    final (_, again) = await import([
      _money(85),
      _mood(4),
    ], duplicatesToo: true);
    expect(again.written, 2);
    await expectAll([85], 85);
    expect((await cell())?['data'], containsPair('value', 4));
  });

  test(
    'a deleted mood of the person does not hold back one of a file',
    () async {
      await c.read(moodBrainControllerProvider).submitMoodOnly(2, _day);
      await mood().delete(await shown());
      expect((await import([_mood(4)])).$1, [apply]);
      expect((await cell())?['data'], containsPair('value', 4));
    },
  );

  test('a mood told after the delete takes nothing from the file', () async {
    final file = [_mood(4, note: 'from the file')];
    await import(file);
    await mood().delete(await shown());
    await c.read(moodBrainControllerProvider).submitMoodOnly(2, _day);
    final own = await cell();
    await import(file);
    expect(await cell(), own);
  });

  test(
    'another account: nothing of it is touched, nothing is known of it',
    () async {
      await import([_money(85), _mood(4)]);
      final (tx, m) = ((await movements()).single.id, await shown());
      final (r, s) = (await money().delete(tx), await mood().delete(m));

      ScopeService.setCurrentUserId('user-b');
      expect(await r.undo!(), RecordChange.notDone);
      expect(await s.undo!(), RecordChange.notDone);
      expect((await import([_money(85), _mood(4)])).$1, [apply, apply]);
      await expectAll([85], 85);
      final other = (await movements()).single.id;

      ScopeService.setCurrentUserId('user-a');
      expect((await money().delete(other)).change, RecordChange.notDone);
      await expectAll([], 0);
      ScopeService.setCurrentUserId('user-b');
      await expectAll([85], 85);
    },
  );

  test('a delete cut before the day followed is finished, once', () async {
    await import([_money(85), _money(40)]);
    final id = (await movements()).last.id;
    final r = await money().delete(id);
    Future<void> mark() => FinanceBridgeJournal().markFollow(
      FinanceFollowMark(id: id, day: _day, inList: true, inBrain: true),
      FinanceOwner.capture(),
    );
    await mark();
    await money().finishPending();
    await expectAll([40], 40);
    expect(await r.undo!(), RecordChange.done);
    await expectAll([40, 85], 125);
  });

  group('a statement', () {
    FinanceImportRunStore runs() => FinanceImportRunStore(h.db, () {
      final o = FinanceOwner.capture();
      return (ref: o.ref, check: o.check);
    });
    Future<ImportRunResult> write(String file, List<ImportRunRow> rows) =>
        runs().recordImportRun(
          currentCaptureOwnerRef(),
          batchId: file,
          rows: rows,
        );

    /// What the list does when a day is read.
    Future<void> read() async => FinanceImportMirror(
      c.read(financeRepoProvider),
      FinanceWriteRepositoryImpl(h.db),
    ).mirrorDay(_day);

    test('one row deleted and brought back; the others stay', () async {
      await write('b1', [_run('r1', 85), _run('r2', 40)]);
      await read();
      await expectAll([40, 85], null);
      final before = (await movements()).last;
      final r = await money().delete(before.id);
      expect(r.change, RecordChange.done);
      await expectAll([40], null);
      await read();
      await expectAll([40], null);
      expect(await r.undo!(), RecordChange.done);
      await expectAll([40, 85], null);
      expect((await movements()).last, before);
    });

    test('its delete takes nothing of another file of the day', () async {
      await import([_money(100)]);
      await write('b1', [_run('r1', 85)]);
      await read();
      await expectAll([85, 100], 100);
      final r = await money().delete((await movements()).first.id);
      expect(r.change, RecordChange.done);
      await expectAll([100], 100);
      expect(await r.undo!(), RecordChange.done);
      await expectAll([85, 100], 100);
    });

    test('neither the same file nor a newer one brings it back', () async {
      await write('b1', [_run('r1', 85), _run('r2', 40)]);
      await money().delete((await movements()).last.id);
      await write('b1', [_run('r1', 85), _run('r2', 40)]);
      final newer = await write('b2', [_run('r1', 85), _run('r3', 7)]);
      expect(newer.writtenRowIds, ['r3']);
      await read();
      await expectAll([7, 40], null);
      // Nor the same rows by the other way in.
      expect((await import([_money(85)])).$1, [duplicate]);
    });

    test('taken back as a whole after one delete: nothing is lost', () async {
      final run = await write('b1', [_run('r1', 85), _run('r2', 40)]);
      final r = await money().delete((await movements()).last.id);
      final undo = await JournaledWriters.current!.undo(
        run.journalId!,
        ownerRef: currentCaptureOwnerRef(),
      );
      expect(undo.status, UndoStatus.interfered);
      expect(await r.undo!(), RecordChange.done);
      expect([for (final t in await movements()) t.amount], [40, 85]);
    });
  });

  test('a mood of a source stays known after its delete', () async {
    final ref = SourceRecordRef(
      sourceId: 'file:daylio',
      externalId: 'e1',
      readAt: h.now,
    );
    final owner = currentCaptureOwnerRef();
    final w = await GateMoodEntryPort(store: () => store).writeMood(
      KindWriteContext(
        ownerRef: owner,
        recordId: _id,
        key: 'src:$owner:file:daylio:e1:1',
        op: WriteOp.create,
        source: WriteSource.import,
        occurredAt: h.now,
        gate: JournaledWriters.current!,
      ),
      value: 4,
      day: _key,
      source: ref,
    );
    expect(w.ok, isTrue, reason: '${w.error}');
    final before = await cell();
    final r = await mood().delete(await shown());
    expect(await cell(), isNull);
    final trace = (await JournalSourceMemory(h.db).traces(owner, [ref]))[ref]!;
    expect((trace.written, trace.undone), (true, false));
    expect((await import([_mood(4)])).$1, [duplicate]);
    expect(await r.undo!(), RecordChange.done);
    expect(await cell(), before);
  });
}
