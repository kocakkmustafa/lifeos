// An ordinary file import that is cut after any of its steps: after the next
// start the day's list and the day's spending hold the same standing
// movements again, each once. Over the REAL start of the write gate, the
// production import, stores, repair and record lock. Invented values only.
//
// "Cut" means the app is gone: from that step on every store refuses, until
// the next start ([_Cut.revive]) with new providers over the same stores.
import 'package:drift/drift.dart'
    show
        ApplyInterceptor,
        QueryExecutor,
        QueryInterceptor,
        StringExpressionOperators;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType, CapturedEntry;
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

class _Gone implements Exception {}

/// Counts the steps of the stores; at step [_at] the app is gone, or (with
/// [_once]) that one step fails and the app goes on.
class _Cut {
  int steps = 0;
  int? _at;
  bool _once = false;
  bool gone = false;

  void after(int n, {bool once = false}) {
    steps = 0;
    _at = n;
    _once = once;
  }

  void revive() {
    steps = 0;
    _at = null;
    gone = false;
  }

  void step() {
    if (gone) throw _Gone();
    if (steps++ == _at) {
      gone = !_once;
      throw _Gone();
    }
  }

  void alive() {
    if (gone) throw _Gone();
  }

  Future<T> around<T>(Future<T> Function() write) async {
    step();
    final r = await write();
    step();
    return r;
  }
}

class _Journal extends FinanceBridgeJournal {
  _Journal(this._cut);
  final _Cut _cut;
  @override
  Future<void> beginImport(String batchId, FinanceOwner owner) =>
      _cut.around(() => super.beginImport(batchId, owner));
  @override
  Future<void> endImport(String batchId, FinanceOwner owner) =>
      _cut.around(() => super.endImport(batchId, owner));
  @override
  Future<Map<String, DateTime>> openImports(FinanceOwner owner) async {
    _cut.alive();
    return super.openImports(owner);
  }
}

class _Repo extends FinanceRepository {
  _Repo(this._cut);
  final _Cut _cut;
  @override
  Future<DailyFinanceEntry> addEntryAs(
    DailyFinanceEntry entry,
    FinanceOwner owner,
  ) => _cut.around(() => super.addEntryAs(entry, owner));
  @override
  Future<void> deleteEntryAs(String id, FinanceOwner owner) =>
      _cut.around(() => super.deleteEntryAs(id, owner));
}

class _Writer extends FinanceWriteRepositoryImpl {
  _Writer(super.db, this._cut, FinanceRepository repo)
    : super(
        beforeTransactionDelete: repo.cancelManualBeforeDelete,
        beforeTransactionWrite: repo.guardManualTransaction,
      );
  final _Cut _cut;
  @override
  Future<void> insertImportBatch(
    String batchId,
    List<FinanceTransaction> transactions,
  ) => _cut.around(() => super.insertImportBatch(batchId, transactions));
}

/// Under the brain's own ways of writing: every write of a cell.
class _Brain extends QueryInterceptor {
  _Brain(this._cut);
  final _Cut _cut;
  Future<T> _write<T>(String sql, Future<T> Function() run) =>
      RegExp(r'^\s*(INSERT|UPDATE|REPLACE).*\bcells\b').hasMatch(sql)
      ? _cut.around(run)
      : run();
  @override
  Future<int> runInsert(QueryExecutor e, String sql, List<Object?> args) =>
      _write(sql, () => super.runInsert(e, sql, args));
  @override
  Future<int> runUpdate(QueryExecutor e, String sql, List<Object?> args) =>
      _write(sql, () => super.runUpdate(e, sql, args));
  @override
  Future<void> runCustom(QueryExecutor e, String sql, List<Object?> args) =>
      _write(sql, () => super.runCustom(e, sql, args));
}

typedef _Row = ({int day, double amount, bool income});
_Row _out(double a, [int day = 0]) => (day: day, amount: a, income: false);
_Row _in(double a, [int day = 0]) => (day: day, amount: a, income: true);

/// What the first day already holds.
enum _Before { nothing, chat, file, oldFile }

String _key(DateTime d) => d.toIso8601String().substring(0, 10);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  final cut = _Cut();
  late BrainDatabase brain;
  late BrainStore store;
  late ProviderContainer c;
  var used = 0;
  var made = 0;

  /// The next start of the app: new providers, the same stores.
  void start() {
    cut.revive();
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(store),
        financeBridgeJournalProvider.overrideWithValue(_Journal(cut)),
        financeRepoProvider.overrideWith((ref) => _Repo(cut)),
        financeWriteRepositoryProvider.overrideWith(
          (ref) => _Writer(h.db, cut, ref.watch(financeRepoProvider)),
        ),
      ],
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await h.setUp();
    RecordErasureHook.locker = recordEraseLocker;
    brain = BrainDatabase(NativeDatabase.memory().interceptWith(_Brain(cut)));
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    used = made = 0;
    start();
  });

  /// The end of the work nobody waits for: it holds the account.
  Future<void> quiet() async {
    while (AccountSwitchBarrier.activeCount > 0) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  }

  tearDown(() async {
    cut.revive();
    await quiet();
    c.dispose();
    AccountSwitchBarrier.onSwitched = null;
    RecordErasureHook.locker = null;
    await store.close();
    await brain.close();
    await h.tearDown();
  });

  void again() {
    c.dispose();
    start();
  }

  SavedMoneyChange money() => c.read(savedMoneyChangeProvider);
  Future<Set<String>> open() async => (await FinanceBridgeJournal().openImports(
    FinanceOwner.capture(),
  )).keys.toSet();

  /// What the boot screen does, and the end of the work it does not wait for.
  Future<void> boot() async {
    await c.read(captureEraseRecoveryProvider).start();
    for (var i = 0; i < 500 && !cut.gone && (await open()).isNotEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    await quiet();
  }

  Future<List<FinanceTransactionData>> movements(DateTime day) =>
      (h.db.select(h.db.financeTransactions)
            ..where((t) => t.date.like('${_key(day)}%'))
            ..where((t) => t.ownerRef.equals(currentCaptureOwnerRef()))
            ..where((t) => t.deletedAt.isNull()))
          .get();

  Future<Cell?> cell(DateTime day) => store.session.repository.cellById(
    'spending:${currentCaptureOwnerRef()}:${_key(day)}',
  );

  /// List and spending of [days] are the standing movements.
  Future<List<String>> look(String step, List<DateTime> days) async {
    final wrong = <String>[];
    for (final (i, day) in days.indexed) {
      // What a screen does when it reads the day.
      await c.read(financeImportMirrorProvider)!.mirrorDay(day);
      final standing = await movements(day);
      final all = {for (final t in standing) t.id: t.amount};
      final listed = {
        for (final e in c.read(financeRepoProvider).listEntriesByDate(day))
          e.id: e.amount,
      };
      final due = standing
          .where((t) => t.type == 'expense')
          .fold<double>(0, (s, t) => s + t.amount);
      final spent = ((await cell(day))?.data['value'] as num?)?.toDouble() ?? 0;
      if (!mapEquals(all, listed)) {
        wrong.add('$step, day $i: list ${listed.values}, due ${all.values}');
      }
      if ((spent - due).abs() > 1e-6) {
        wrong.add('$step, day $i: spending $spent, due $due');
      }
    }
    if ((await open()).isNotEmpty) wrong.add('$step: still marked');
    return wrong;
  }

  ImportRow rowOf(_Row r, List<DateTime> days) => ImportRow(
    kind: r.income ? ImportRowKind.financeIncome : ImportRowKind.financeExpense,
    date: days[r.day],
    sourceLine: 2,
    amount: r.amount,
    note: 'row ${r.amount}',
  );

  Future<ImportApplyResult> read(
    List<_Row> file,
    List<DateTime> days, {
    bool anyway = false,
  }) async {
    final service = c.read(importApplyServiceProvider);
    return service.apply(
      await service.planImport([for (final r in file) rowOf(r, days)]),
      includeDuplicates: anyway,
    );
  }

  /// A file of an app version that did not name its amounts.
  Future<void> readOld(DateTime day, double amount) async {
    await c
        .read(financeEntryServiceProvider)
        .recordImportBatch('old${made++}', [
          (
            index: 0,
            type: 'expense',
            amount: amount,
            category: null,
            note: null,
            date: day,
          ),
        ]);
    await CaptureBrainBridge.fromService(
      c.read(brainServiceProvider),
    ).ingest(CaptureType.expense, amount, day);
  }

  Future<void> prepare(_Before before, DateTime day, double amount) =>
      switch (before) {
        _Before.nothing => Future.value(),
        _Before.chat => c.read(quickCaptureApplyProvider).apply([
          CapturedEntry(type: CaptureType.expense, amount: amount, raw: 'told'),
        ], day),
        _Before.file => read([_out(amount)], [day], anyway: true),
        _Before.oldFile => readOld(day, amount),
      };

  List<DateTime> days() {
    final d = DateTime(2024, 1, 1 + used);
    used += 2;
    return [d, DateTime(d.year, d.month, d.day + 1)];
  }

  /// Fresh days with [before], and [file] read over them, gone at step [at].
  /// Answers the days, or null when the file was read before that step.
  Future<List<DateTime>?> cutAt(int at, _Before before, List<_Row> file) async {
    final on = days();
    await prepare(before, on.first, file.first.amount);
    cut.after(at);
    try {
      await read(file, on, anyway: true);
      expect(cut.gone, isFalse);
      cut.revive();
      return null;
    } catch (_) {
      expect(cut.gone, isTrue);
    }
    return on;
  }

  /// [body] after a cut at every single step of the reading of [file].
  Future<List<String>> everyCut(
    _Before before,
    List<_Row> file,
    Future<List<String>> Function(String at, List<DateTime> on) body,
  ) async {
    final wrong = <String>[];
    for (var at = 0; ; at++) {
      final on = await cutAt(at, before, file);
      if (on == null) {
        // The mark, the unit, each row in the list, each day's amount, the
        // mark again: before and after each.
        final writes = 3 + file.length + file.where((r) => !r.income).length;
        expect(at, greaterThanOrEqualTo(2 * writes));
        return wrong;
      }
      again();
      wrong.addAll(await body('${before.name} $file, cut at $at', on));
      again();
    }
  }

  /// Deletes and brings back each movement of [on], looking after each.
  Future<List<String>> deleteEach(String at, List<DateTime> on) async {
    final wrong = <String>[];
    for (final day in on) {
      for (final t in await movements(day)) {
        final r = await money().delete(t.id);
        expect(r.change, RecordChange.done);
        wrong.addAll(await look('$at, ${t.amount} deleted', on));
        expect(await r.undo!(), RecordChange.done);
        wrong.addAll(await look('$at, ${t.amount} back', on));
      }
    }
    return wrong;
  }

  final files = {
    'equal amounts and an income': [_out(85), _in(900), _out(85)],
    'two days': [_out(85), _out(40.25, 1), _out(12, 1)],
  };

  for (final MapEntry(key: name, value: file) in files.entries) {
    for (final before in _Before.values) {
      final on = '$name, before: ${before.name}';
      test('$on: finished at the next start, each row deletable', () async {
        final wrong = await everyCut(before, file, (at, on) async {
          await boot();
          final out = await look(at, on);
          await read(file, on);
          expect((await read(file, on)).written, 0);
          out.addAll(await look('$at, read again', on));
          return out..addAll(await deleteEach(at, on));
        });
        expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
      });

      test('$on: a row deleted before the repair', () async {
        final wrong = await everyCut(before, file, (at, on) async {
          final out = <String>[];
          final t = [
            for (final m in await movements(on.first))
              if (m.id.startsWith('imp-')) m,
          ].lastOrNull;
          if (t == null) return out;
          final r = await money().delete(t.id);
          expect(r.change, RecordChange.done);
          await boot();
          out.addAll(await look('$at, deleted', on));
          expect(await r.undo!(), RecordChange.done);
          return out..addAll(await look('$at, back', on));
        });
        expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
      });
    }

    test('$name: cut again at every step of the repair', () async {
      final wrong = <String>[];
      for (var second = 0, done = false; !done; second++) {
        done = true;
        wrong.addAll(
          await everyCut(_Before.chat, file, (at, on) async {
            cut.after(second);
            await boot();
            if (cut.gone) done = false;
            again();
            await boot();
            return look('$at, repair cut at $second', on);
          }),
        );
      }
      expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
    });

    test('$name: the same file read again before the repair', () async {
      final wrong = await everyCut(_Before.nothing, file, (at, on) async {
        final stood = (await movements(on.first)).isNotEmpty;
        expect((await read(file, on)).written, stood ? 0 : file.length);
        await boot();
        final out = await look(at, on);
        expect((await read(file, on)).written, 0);
        return out..addAll(await look('$at, read again', on));
      });
      expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
    });

    test('$name: another account first; its days stay its own', () async {
      final wrong = await everyCut(_Before.nothing, file, (at, on) async {
        final owed = await open();
        await AccountSwitchBarrier.switchTo('user-b');
        await boot();
        final out = await look('$at, other account', on);
        for (final day in on) {
          expect(await movements(day), isEmpty);
          expect(await cell(day), isNull);
        }
        expect((await read(file, on)).written, file.length);
        out.addAll(await look('$at, other account read it', on));
        final theirs = [for (final d in on) (await cell(d))?.data['value']];

        await AccountSwitchBarrier.switchTo('user-a');
        expect(await open(), owed);
        for (var i = 0; i < 500 && (await open()).isNotEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 1));
        }
        out.addAll(await look('$at, back', on));
        await AccountSwitchBarrier.switchTo('user-b');
        expect([for (final d in on) (await cell(d))?.data['value']], theirs);
        await AccountSwitchBarrier.switchTo('user-a');
        return out;
      });
      expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
    });

    test('$name: an error at any step, the app goes on', () async {
      final wrong = <String>[];
      for (var at = 0, failed = true; failed; at++) {
        final on = days();
        cut.after(at, once: true);
        try {
          await read(file, on);
          failed = false;
        } on Object {
          // The screen tells it and plans the file anew.
        }
        cut.revive();
        wrong.addAll(await look('error at $at', on));
        await read(file, on);
        wrong.addAll(await look('error at $at, read again', on));
        for (final day in on) {
          expect(
            await movements(day),
            hasLength(file.where((r) => on[r.day] == day).length),
          );
        }
      }
      expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
    });
  }

  /// Undoes the run read last as a whole. The list and the spending of its
  /// days follow when a day is read.
  Future<void> undoLastRun() async {
    final run = (await h.db.select(h.db.writeJournals).get()).lastWhere(
      (j) => j.kind == 'finance_import' && j.undoOf == null,
    );
    final undo = await JournaledWriters.current!.undo(
      run.journalId,
      ownerRef: currentCaptureOwnerRef(),
    );
    expect(undo.status, UndoStatus.undone);
  }

  /// Reads the days of an undone run, gone at step [at]; false when they were
  /// read before that step.
  Future<bool> followCutAt(int at, List<DateTime> on) async {
    cut.after(at);
    try {
      for (final day in on) {
        await c.read(financeImportMirrorProvider)!.mirrorDay(day);
      }
    } catch (e) {
      expect(cut.gone, isTrue, reason: '$e');
    }
    final was = cut.gone;
    again();
    return was;
  }

  for (final MapEntry(key: name, value: file) in files.entries) {
    for (final before in _Before.values) {
      final title = '$name, before: ${before.name}';

      test('$title: taken back, cut at every step', () async {
        final wrong = <String>[];
        for (var at = 0, gone = true; gone; at++) {
          final on = days();
          await prepare(before, on.first, 85);
          final kept = {for (final t in await movements(on.first)) t.id};
          await read(file, on, anyway: true);
          await undoLastRun();
          gone = await followCutAt(at, on);
          await boot();
          wrong.addAll(await look('taken back, cut at $at', on));
          expect({for (final t in await movements(on.first)) t.id}, kept);
          // Each of the others is still taken out as itself.
          wrong.addAll(await deleteEach('taken back, cut at $at', on));
          await read(file, on, anyway: true);
          wrong.addAll(await look('cut at $at, read once more', on));
        }
        expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
      });
    }
  }

  // Every step of the import with every step of its being taken back.
  for (final before in _Before.values) {
    final file = [_out(85), _out(85)];
    for (final finished in [true, false]) {
      test(
        'before: ${before.name}: import cut, ${finished ? '' : 'not '}finished, taken '
        'back, cut again',
        () async {
          final wrong = <String>[];
          var follows = 0;
          for (var second = 0, more = true; more; second++) {
            more = false;
            wrong.addAll(
              await everyCut(before, file, (at, on) async {
                final own = before == _Before.nothing ? 0 : 1;
                final stands = (await movements(on.first)).length > own;
                if (finished) await boot();
                if (stands) await undoLastRun();
                if (await followCutAt(second, on)) {
                  more = true;
                  follows++;
                }
                await boot();
                final out = await look('$at, taken back, cut at $second', on);
                await read(file, on, anyway: true);
                return out..addAll(await look('$at, $second, read anew', on));
              }),
            );
          }
          expect(follows, greaterThan(0));
          expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
        },
        timeout: const Timeout(Duration(minutes: 3)),
      );
    }
  }

  test('a run from before the ids taken back, cut at every step', () async {
    for (final before in _Before.values) {
      for (var at = 0, gone = true; gone; at++) {
        final on = days();
        await prepare(before, on.first, 85);
        await readOld(on.first, 85);
        await undoLastRun();
        gone = await followCutAt(at, on);
        await boot();
        expect(await look('${before.name}, cut at $at', on), isEmpty);
      }
    }
  });

  test('a run taken back and the same plan applied again', () async {
    for (final before in _Before.values) {
      for (var at = 0, gone = true; gone; at++) {
        final on = days();
        await prepare(before, on.first, 85);
        final plan = await c.read(importApplyServiceProvider).planImport([
          for (final r in files.values.first) rowOf(r, on),
        ]);
        Future<void> apply() => c
            .read(importApplyServiceProvider)
            .apply(plan, includeDuplicates: true);
        await apply();
        await undoLastRun();
        expect(await look('taken back', on), isEmpty);
        cut.after(at);
        try {
          await apply();
        } catch (_) {
          expect(cut.gone, isTrue);
        }
        gone = cut.gone;
        again();
        await boot();
        expect(await look('${before.name}, again, cut at $at', on), isEmpty);
      }
    }
  });

  test('a run taken back while it is finished', () async {
    for (final before in _Before.values) {
      final wrong = await everyCut(before, files.values.first, (at, on) async {
        final own = before == _Before.nothing ? 0 : 1;
        final stands = (await movements(on.first)).length > own;
        final mirror = c.read(financeImportMirrorProvider)!;
        await Future.wait([
          c.read(importSpendingProvider).finishPending(),
          if (stands) undoLastRun(),
          mirror.mirrorDay(on.first),
          mirror.mirrorDay(on.first),
        ]);
        await boot();
        return look(at, on);
      });
      expect(wrong, isEmpty, reason: '${wrong.length} are wrong');
    }
  });

  test('a movement deleted in the list, then erased by its id', () async {
    for (final before in _Before.values) {
      final on = days();
      await prepare(before, on.first, 85);
      await read([_out(40)], on, anyway: true);
      final id = (await movements(
        on.first,
      )).firstWhere((t) => t.amount == 40).id;
      expect((await money().delete(id)).change, RecordChange.done);
      await c
          .read(captureRecordEraserProvider)
          .erase(
            CaptureRecordSpec(
              kind: EraseKind.expense,
              day: on.first,
              entryId: id,
            ),
          );
      expect(await look(before.name, on), isEmpty);
    }
  });

  test('a cut run from before a reset of the brain adds nothing', () async {
    final on = (await cutAt(6, _Before.nothing, [_out(85)]))!;
    again();
    expect(await movements(on.first), hasLength(1));
    expect(await open(), isNotEmpty);
    await StoryShareReset.mark(DateTime.now().add(const Duration(seconds: 1)));
    await boot();
    expect(await open(), isEmpty);
    expect(await cell(on.first), isNull);
  });

  test('a day with both forms: each is taken out as itself', () async {
    for (final newFirst in [true, false]) {
      final on = days();
      await readOld(on.first, 85);
      await read([_out(85), _out(85)], on, anyway: true);
      expect(await look('read', on), isEmpty);
      final all = await movements(on.first);
      final ids = [
        for (final t in all)
          if (!t.id.startsWith('imp-old')) t.id,
      ];
      final old = all.map((t) => t.id).singleWhere((id) => !ids.contains(id));
      final order = newFirst ? [...ids, old] : [old, ...ids];
      final undos = <Future<RecordChange> Function()>[];
      for (final id in order) {
        final r = await money().delete(id);
        expect(r.change, RecordChange.done);
        undos.add(r.undo!);
        expect(await look('$id deleted', on), isEmpty);
      }
      for (final undo in undos) {
        expect(await undo(), RecordChange.done);
        expect(await look('back', on), isEmpty);
      }
    }
  });

  test('a movement of a file erased by its id leaves the spending', () async {
    final on = days();
    await prepare(_Before.chat, on.first, 85);
    await read([_out(85), _out(40)], on, anyway: true);
    final id = (await movements(on.first)).firstWhere((t) => t.amount == 40).id;
    final r = await c
        .read(captureRecordEraserProvider)
        .erase(
          CaptureRecordSpec(
            kind: EraseKind.expense,
            day: on.first,
            entryId: id,
          ),
        );
    expect(r, CaptureEraseOutcome.erased);
    expect(await look('erased', on), isEmpty);
    expect((await cell(on.first))!.data['value'], 170);
  });

  test('the same plan applied twice counts each amount once', () async {
    final on = days();
    final service = c.read(importApplyServiceProvider);
    final plan = await service.planImport([
      rowOf(_out(85), on),
      rowOf(_out(85), on),
    ]);
    await service.apply(plan);
    await service.apply(plan);
    expect(await look('twice', on), isEmpty);
    expect((await cell(on.first))!.data['value'], 170);
  });
}
