// An ordinary file import that is cut after any of its steps: after the next
// start the day's list and the day's spending hold the same standing
// movements again, each once. Over the REAL start of the write gate, the
// production import, stores, repair and record lock. Invented values only.
//
// "Cut" means the app is gone: from that step on every store refuses, until
// the next start ([_Cut.revive]) with new providers over the same stores.
import 'dart:async' show Completer, unawaited;
import 'dart:math' show Random;

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor;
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
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType, CapturedEntry;
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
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
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart'
    show FinanceOwnerMutationDenied;
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/money_entries_handover.dart';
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
  _Repo(this._cut, AppDatabase db) : super(money: MoneyEntryRows(db));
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

/// Two accounts, and the time when nobody is signed in.
const _accounts = ['user-a', 'user-b', null];

/// One file of the model: its rows, and which of them stand or were deleted.
class _Run {
  _Run(this.rows, this.plan);
  final List<_Row> rows;
  final ImportPlan plan;
  final standing = <int>{};
  final deleted = <int>{};
  Iterable<int> get all => Iterable.generate(rows.length);
}

/// What the days must hold, from the steps alone.
class _Model {
  _Model(this.random, this.days);
  final Random random;
  final List<DateTime> days;
  final runs = <_Run>[];
  final others = <_Row>[];

  double amount() => const [85.0, 40.25, 12.0][random.nextInt(3)];
  List<_Row> file() => [
    for (var i = 0; i < 2 + random.nextInt(2); i++)
      random.nextInt(4) == 0
          ? _in(amount(), random.nextInt(2))
          : _out(amount(), random.nextInt(2)),
  ];

  Iterable<_Row> _on(int day) => [
    ...others,
    for (final r in runs)
      for (final i in r.standing) r.rows[i],
  ].where((r) => r.day == day);
  double spending(int day) =>
      _on(day).where((r) => !r.income).fold(0, (s, r) => s + r.amount);
  List<double> rows(int day) => [for (final r in _on(day)) r.amount]..sort();
}

String _key(DateTime d) => d.toIso8601String().substring(0, 10);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The same demands of both stores (L2-229).
  group('old stores', () => _demands(records: false));
  group('records', () => _demands(records: true));
}

void _demands({required bool records}) {
  final h = StoryBindingHarness();
  final cut = _Cut();
  late BrainDatabase brain;
  late BrainStore store;
  late ProviderContainer c;
  var used = 0;
  var made = 0;
  var oldStoresUsed = false;

  /// The next start of the app: new providers, the same stores.
  void start() {
    cut.revive();
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(store),
        financeBridgeJournalProvider.overrideWithValue(_Journal(cut)),
        financeRepoProvider.overrideWith((ref) => _Repo(cut, h.db)),
        financeWriteRepositoryProvider.overrideWith(
          (ref) => _Writer(h.db, cut, ref.watch(financeRepoProvider)),
        ),
      ],
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await h.setUp();
    if (records) {
      await moneyEntriesMoved(h.db, ['acct:user-a', 'acct:user-b', 'guest']);
    }
    RecordErasureHook.locker = recordEraseLocker;
    brain = BrainDatabase(NativeDatabase.memory().interceptWith(_Brain(cut)));
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    used = made = 0;
    oldStoresUsed = false;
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
    if (records && !oldStoresUsed) await oldMoneyStoresEmpty(h.db);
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
      MoneyEntryRows(
        h.db,
      ).movements(currentCaptureOwnerRef(), from: _key(day), to: _key(day));

  /// Every movement of every account, deleted ones too.
  Future<List<FinanceTransactionData>> everyones() async => [
    for (final o in const ['acct:user-a', 'acct:user-b', 'guest'])
      ...await MoneyEntryRows(h.db).movements(o, deletedToo: true),
  ];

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
        for (final e in await c.read(financeRepoProvider).entriesOn(day))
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
    }, timeout: const Timeout(Duration(minutes: 3)));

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
  Future<void> undoLastRun([String batch = '']) async {
    final run = (await h.db.select(h.db.writeJournals).get()).lastWhere(
      (j) =>
          j.kind == 'finance_import' &&
          j.undoOf == null &&
          RegExp('$batch(\\D|\$)').hasMatch(j.recordId),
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

  if (records) {
    for (final before in _Before.values) {
      test('a run from before the ids, handed over, then taken back, cut at '
          'every step, before: ${before.name}', () async {
        // Such a run is from before the records: nothing was written yet, so
        // the way back is open.
        final back = await LegacyHandover(h.db, enabled: true).rollback(
          'acct:user-a',
          'test',
          family: SingleStoreFamily.moneyEntries,
        );
        expect(back.step, LegacyHandoverStep.rolledBack);
        oldStoresUsed = true;
        final old = <(String, List<DateTime>)>[];
        for (var i = 0; i < 12; i++) {
          final on = days();
          await prepare(before, on.first, 85);
          await readOld(on.first, 85);
          old.add(('old${made - 1}', on));
        }
        await moneyEntriesMoved(h.db, ['acct:user-a']);
        var gone = true;
        for (final (at, (batch, on)) in old.indexed) {
          expect(await look('handed over', on), isEmpty);
          await undoLastRun(batch);
          gone = await followCutAt(at, on);
          await boot();
          expect(await look('cut at $at', on), isEmpty);
          expect(await look('cut at $at, read again', on), isEmpty);
        }
        expect(gone, isFalse, reason: 'every step was cut');
      });
    }
  }
  // Without records, as it always was.
  if (!records) {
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
  }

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

  /// Lets the work that runs beside go [n] turns on.
  Future<void> turns(int n) async {
    for (var i = 0; i < n; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('a run applied again while a screen still takes it back', () async {
    for (final before in _Before.values) {
      for (var wait = 0; wait < 40; wait++) {
        final on = days();
        await prepare(before, on.first, 85);
        final plan = await c.read(importApplyServiceProvider).planImport([
          for (final r in files.values.last) rowOf(r, on),
        ]);
        Future<void> apply() => c
            .read(importApplyServiceProvider)
            .apply(plan, includeDuplicates: true);
        await apply();
        await undoLastRun();
        final reading = [
          for (final day in on)
            c.read(financeImportMirrorProvider)!.mirrorDay(day),
        ];
        await turns(wait);
        await apply();
        await Future.wait(reading);
        final at = '${before.name}, after $wait turns';
        if (wait.isEven) expect(await look('$at, again', on), isEmpty);
        // The list holds it again, also when no screen read the day since, so
        // it can be taken back again.
        await undoLastRun();
        expect(await look('$at, taken back again', on), isEmpty);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('a movement erased by its id while its run is stored', () async {
    for (var wait = 0; wait < 30; wait++) {
      final on = days();
      final running = read(
        [for (var i = 0; i < 12; i++) _out(10.0 + i)],
        on,
        anyway: true,
      );
      while ((await movements(on.first)).isEmpty) {
        await turns(1);
      }
      await turns(wait);
      final id = (await movements(
        on.first,
      )).firstWhere((t) => t.amount == 21).id;
      // An amount not counted yet is erased as a movement only.
      final counted = await c
          .read(captureRecordEraserProvider)
          .countsSpending(on.first, id);
      await c
          .read(captureRecordEraserProvider)
          .erase(
            CaptureRecordSpec(
              kind: counted ? EraseKind.expense : EraseKind.income,
              day: on.first,
              entryId: id,
            ),
          );
      await running;
      expect(await look('after $wait turns', on), isEmpty);
    }
  });

  /// Every movement of the two days, whoever it belongs to, by its owner.
  Future<Map<String, List<double>>> byOwner(List<DateTime> on) async {
    final out = <String, List<double>>{};
    for (final t in await everyones()) {
      if (on.any((d) => t.date.startsWith(_key(d)))) {
        (out[t.ownerRef] ??= []).add(t.amount);
      }
    }
    return out;
  }

  // WHOSE, the second rule of `import_spending.dart`.
  for (final (from, to) in [
    ('user-a', 'user-b'),
    ('user-a', null),
    (null, 'user-a'),
  ]) {
    final name = '${from ?? 'guest'} to ${to ?? 'guest'}';
    for (final how in ['waiting', 'plain', 'forced']) {
      test('$name, $how: a file belongs to the one who applied it', () async {
        for (var wait = 0; wait < 40; wait++) {
          await AccountSwitchBarrier.switchTo(from);
          final mine = currentCaptureOwnerRef();
          final on = days();
          final service = c.read(importApplyServiceProvider);
          final plan = await service.planImport([
            rowOf(_out(85), on),
            rowOf(_out(40, 1), on),
          ]);
          final work = Completer<void>();
          Future<void>? asked;
          if (how == 'waiting') {
            // Asked for before the tap; the first account is still shown.
            unawaited(AccountSwitchBarrier.hold(() => work.future));
            asked = Future.value(AccountSwitchBarrier.switchTo(to));
            expect(currentCaptureOwnerRef(), mine);
          }
          final storing = service
              .apply(plan)
              .then<void>((_) {}, onError: (_) {});
          await turns(wait);
          work.complete();
          if (how == 'forced') {
            AccountSwitchBarrier.timeout = const Duration(milliseconds: 1);
          }
          await (asked ?? Future.value(AccountSwitchBarrier.switchTo(to)));
          AccountSwitchBarrier.timeout = const Duration(seconds: 3);
          await storing;
          await boot();
          final at = 'after $wait turns';
          expect((await byOwner(on)).keys.toSet().difference({mine}), isEmpty);
          expect(await look('$at, the next one', on), isEmpty);
          for (final day in on) {
            expect(await cell(day), isNull, reason: at);
          }
          await AccountSwitchBarrier.switchTo(from);
          await boot();
          expect(await look('$at, back', on), isEmpty);
        }
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  }

  test('a plan of another account leaves its cut run as it is', () async {
    for (var at = 0; ; at++) {
      await AccountSwitchBarrier.switchTo('user-a');
      final on = days();
      final plan = await c.read(importApplyServiceProvider).planImport([
        rowOf(_out(85), on),
        rowOf(_out(40), on),
      ]);
      cut.after(at);
      try {
        await c.read(importApplyServiceProvider).apply(plan);
      } catch (_) {
        expect(cut.gone, isTrue);
      }
      if (!cut.gone) break;
      again();
      final owed = await open();
      if (owed.isEmpty) continue;
      await AccountSwitchBarrier.switchTo('user-b');
      await expectLater(
        c.read(importApplyServiceProvider).apply(plan),
        throwsA(isA<FinanceOwnerMutationDenied>()),
      );
      expect(await look('the other one, cut at $at', on), isEmpty);
      await AccountSwitchBarrier.switchTo('user-a');
      expect(await open(), owed);
      await boot();
      expect(await look('cut at $at', on), isEmpty);
    }
  });

  // THE RULE of `import_spending.dart` against a model that knows nothing of
  // the stores: histories of random steps, the day read before, after or
  // beside any of them. Longer: --dart-define=HISTORIES=200, other ones with
  // HISTORIES_FROM.
  const histories = int.fromEnvironment('HISTORIES', defaultValue: 100);
  const from = int.fromEnvironment('HISTORIES_FROM');
  for (var part = 0; part < 4; part++) {
    test(
      'random histories, part $part: a day is the sum of its movements',
      () async {
        final seen = <String>{};
        for (var seed = from + part; seed < from + histories; seed += 4) {
          final random = Random(seed);
          final on = days();
          // Each account, and nobody signed in, with what it stored itself.
          final models = {for (final w in _accounts) w: _Model(random, on)};
          String? who = 'user-a';
          _Model model() => models[who]!;
          final log = <String>[];
          void note(String what) {
            log.add(what);
            seen.add(what.split(' ').first);
          }

          final beside = <Future<void>>[];
          final backs =
              <(String?, _Run, int, Future<RecordChange> Function())>[];
          Future<void> joined() async {
            await Future.wait(beside);
            beside.clear();
          }

          // The next start goes on later: steps may come before its repair.
          var started = true;
          Future<void> restart() async {
            await joined();
            await quiet();
            again();
            AccountSwitchBarrier.onSwitched = null;
            backs.clear();
            started = false;
          }

          Future<void> atStart() async {
            await boot();
            started = true;
          }

          /// Waits for the repair that a change of account began.
          Future<void> finished() async {
            for (var i = 0; i < 500 && (await open()).isNotEmpty; i++) {
              await turns(1);
            }
            await quiet();
          }

          /// Another account, or nobody. [forced]: work that goes on is given
          /// up after a moment, and then runs on under the next account.
          Future<void> change(String? next, {bool forced = false}) async {
            note('account ${next ?? 'guest'}, forced: $forced');
            if (forced) {
              AccountSwitchBarrier.timeout = const Duration(milliseconds: 1);
            }
            await AccountSwitchBarrier.switchTo(next);
            AccountSwitchBarrier.timeout = const Duration(seconds: 3);
            who = next;
          }

          String? other() =>
              (_accounts.toList()
                ..remove(who))[random.nextInt(_accounts.length - 1)];

          Future<void> compare(String at) async {
            await joined();
            if (!started) await atStart();
            await finished();
            final wrong = await look(at, on);
            for (final (i, day) in on.indexed) {
              final due = model().spending(i);
              final spent =
                  ((await cell(day))?.data['value'] as num?)?.toDouble() ?? 0;
              if ((spent - due).abs() > 1e-6) {
                wrong.add('$at, day $i: spending $spent, model $due');
              }
              final rows = [
                for (final e
                    in await c.read(financeRepoProvider).entriesOn(day))
                  e.amount,
              ]..sort();
              if ('$rows' != '${model().rows(i)}') {
                wrong.add('$at, day $i: list $rows, model ${model().rows(i)}');
              }
            }
            expect(wrong, isEmpty, reason: 'seed $seed: $log');
          }

          // Whoever they belong to: the comparison of the others finds them.
          Future<bool> stands(_Run run) async => (await everyones()).any(
            (t) =>
                financeImportBatchOf(t.id) == run.plan.batchId &&
                t.deletedAt == null,
          );

          Future<void> apply(_Run run) => c
              .read(importApplyServiceProvider)
              .apply(run.plan, includeDuplicates: true);

          Future<void> undoRun(_Run run) async {
            final rows = (await h.db.select(h.db.writeJournals).get()).where(
              (j) =>
                  j.kind == 'finance_import' &&
                  j.undoOf == null &&
                  j.recordId.contains(run.plan.batchId),
            );
            if (rows.isEmpty) return note('undo-none');
            final undo = await JournaledWriters.current!.undo(
              rows.last.journalId,
              ownerRef: currentCaptureOwnerRef(),
            );
            note('undo-${undo.status.name}');
            if (undo.status == UndoStatus.undone) run.standing.clear();
          }

          final r = random;

          /// A screen reads the days; nobody waits for it.
          Future<void> readBeside() async {
            note('read-beside');
            final mirror = c.read(financeImportMirrorProvider)!;
            for (final day in on) {
              final reading = mirror.mirrorDay(day).then<void>((_) {});
              beside.add(reading.catchError((Object _) {}));
            }
            await turns(r.nextInt(40));
          }

          Future<_Run> newRun() async {
            final rows = model().file();
            final it = _Run(
              rows,
              await c.read(importApplyServiceProvider).planImport([
                for (final x in rows) rowOf(x, on),
              ]),
            );
            model().runs.add(it);
            return it;
          }

          for (var step = 0; step < 18; step++) {
            final run = model().runs.isEmpty
                ? null
                : model().runs[r.nextInt(model().runs.length)];
            switch (r.nextInt(15)) {
              case 0:
                final (day, a) = (r.nextInt(2), model().amount());
                final old = r.nextBool();
                note(old ? 'old $a on $day' : 'chat $a on $day');
                await prepare(old ? _Before.oldFile : _Before.chat, on[day], a);
                model().others.add(_out(a, day));
              case 1 || 2 || 3 || 4 || 5:
                // A new file, or a plan from before once more.
                var it = run;
                if (it == null || r.nextInt(3) == 0) {
                  it = await newRun();
                }
                final name = 'run${model().runs.indexOf(it)}';
                switch (r.nextInt(3)) {
                  case 0 when it.deleted.isEmpty && it.standing.isEmpty:
                    // Still being stored when it is taken back.
                    note('beside $name ${it.rows}');
                    final storing = apply(it);
                    it.standing.addAll(it.all);
                    await turns(r.nextInt(60));
                    await undoRun(it);
                    await storing;
                  case 1:
                    final (at, once) = (r.nextInt(24), r.nextBool());
                    note('cut $name ${it.rows} at $at, error only: $once');
                    await joined();
                    cut.after(at, once: once);
                    try {
                      await apply(it);
                    } catch (_) {
                      // Told by the screen.
                    }
                    if (cut.gone) {
                      await restart();
                    } else {
                      cut.revive();
                      // The repair failed too: the next start does it.
                      if ((await open()).isNotEmpty) started = false;
                    }
                    // Written as one unit, so all of it or what stood before.
                    if (it.deleted.isEmpty && await stands(it)) {
                      it.standing.addAll(it.all);
                    }
                  default:
                    try {
                      await apply(it);
                      note('apply $name ${it.rows}');
                      expect(it.deleted, isEmpty);
                      it.standing.addAll(it.all);
                    } on FinanceTransactionConflict {
                      // A movement of it was deleted by the person.
                      note('refused $name');
                      expect(it.deleted, isNotEmpty);
                    }
                }
              case 6 || 7:
                if (run == null) continue;
                await undoRun(run);
                // Often the next things that happen: its days are read, and
                // the person wants it after all.
                if (r.nextBool()) await readBeside();
                if (run.standing.isEmpty &&
                    run.deleted.isEmpty &&
                    r.nextBool()) {
                  note('anew run${model().runs.indexOf(run)}');
                  await apply(run);
                  run.standing.addAll(run.all);
                }
              case 8:
                await readBeside();
              case 9:
                note('compare');
                await compare('step $step');
              case 10:
                if (run == null || run.standing.isEmpty) continue;
                final i = run.standing.elementAt(
                  r.nextInt(run.standing.length),
                );
                final gone = await money().delete(
                  financeImportTxId(run.plan.batchId, i),
                );
                note('delete-${gone.change.name} $i');
                if (gone.change != RecordChange.done) continue;
                if (r.nextInt(3) == 0) {
                  // At once, as from the message that offers it.
                  final change = await gone.undo!();
                  note('back-${change.name} $i');
                  expect(change, RecordChange.done);
                  continue;
                }
                run.standing.remove(i);
                run.deleted.add(i);
                backs.add((who, run, i, gone.undo!));
              case 11:
                if (backs.isEmpty || r.nextInt(3) == 0) {
                  note('start');
                  await restart();
                  await atStart();
                  continue;
                }
                final at = r.nextInt(backs.length);
                final (whose, of, i, back) = backs[at];
                final change = await back();
                note('back-${change.name} $i');
                if (whose != who) {
                  expect(change, RecordChange.notDone);
                  continue;
                }
                backs.removeAt(at);
                if (change != RecordChange.done) continue;
                of.deleted.remove(i);
                of.standing.add(i);
              case 12:
                // Also while days are read or a repair goes on.
                if (r.nextBool()) await readBeside();
                await change(other(), forced: r.nextBool());
                if (backs.isNotEmpty && r.nextBool()) {
                  final (whose, _, i, back) = backs[r.nextInt(backs.length)];
                  if (whose != who) {
                    // Another account's delete is not taken back from here.
                    final change = await back();
                    note('foreign-${change.name} $i');
                    expect(change, RecordChange.notDone);
                  }
                }
                // And back again before anything else.
                if (r.nextInt(3) == 0) {
                  await change(other(), forced: r.nextBool());
                }
              case 13 || 14:
                // The account changes while a file is stored.
                await joined();
                final it = run == null || r.nextBool() ? await newRun() : run;
                note('crossed run${model().runs.indexOf(it)} ${it.rows}');
                final next = other();
                final work = Completer<void>();
                Future<void>? asked;
                if (r.nextBool()) {
                  // Asked for before the tap, and waiting for other work.
                  unawaited(AccountSwitchBarrier.hold(() => work.future));
                  asked = change(next);
                }
                final storing = apply(it).then<void>((_) {}, onError: (_) {});
                await turns(r.nextInt(40));
                work.complete();
                await (asked ?? change(next, forced: r.nextBool()));
                // Sometimes the first one is back before it ended.
                if (r.nextInt(4) == 0) {
                  await change(other(), forced: r.nextBool());
                }
                await storing;
                // One unit, for the one who tapped, or nothing.
                if (it.deleted.isEmpty && await stands(it)) {
                  it.standing.addAll(it.all);
                }
            }
          }
          await compare('before the last start');
          await restart();
          for (final w in _accounts) {
            await change(w);
            await compare('end, ${w ?? 'guest'}');
          }
          await change('user-a');
        }
        // Every kind of step did happen.
        expect(
          seen,
          containsAll([
            'apply',
            'cut',
            'beside',
            'undo-undone',
            'read-beside',
            'anew',
            'delete-done',
            'back-done',
            'start',
            'account',
            'crossed',
          ]),
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }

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
