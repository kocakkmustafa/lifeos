// L2-080 — an expense or income saved by the released chat (every switch off)
// is corrected, deleted and brought back by its own id: over the REAL start
// of the write gate, the production capture commit, stores and record lock.
// The movement, the day's list and the day's spending always say the same.
// Invented values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart'
    show StoryHistoryIndexes;

import 'story_binding_harness.dart';

final _day = DateTime(2026, 12, 24);
const _key = '2026-12-24';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer c;
  var tellings = 0;

  setUp(() async {
    await h.setUp();
    RecordErasureHook.locker = recordEraseLocker;
    c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
  });
  tearDown(() async {
    c.dispose();
    RecordErasureHook.locker = null;
    await h.tearDown();
  });

  SavedMoneyChange change() => c.read(savedMoneyChangeProvider);

  /// What Approve in the chat does.
  Future<void> tell(String text) async {
    final now = DateTime(2026, 12, 24, 9).add(Duration(seconds: tellings++));
    final cands = [
      for (final x in parseCaptureCandidates(text, now: now))
        x.canPersist ? x : x.confirm(now),
    ];
    final r = await c
        .read(captureCommitProvider)
        .commit(
          cands,
          day: _day,
          ownerRef: currentCaptureOwnerRef(),
          currencyCode: 'TRY',
        );
    expect(r.outcomes, [CandidateWriteOutcome.written]);
  }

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
      (await c
                  .read(brainServiceProvider)
                  .repo
                  .cellById('spending:${currentCaptureOwnerRef()}:$_key'))
              ?.data['value']
          as num?;

  /// Movement, the day's list and the day's spending in one look.
  Future<void> expectAll(List<double> amounts, num? spent) async {
    expect([for (final t in await movements()) t.amount], amounts);
    expect(await strip(), amounts);
    expect(await spending(), spent);
    expect(
      await FinanceBridgeJournal().follows(FinanceOwner.capture()),
      isEmpty,
    );
  }

  for (final user in [null, 'user-a']) {
    group(user == null ? 'guest' : 'account', () {
      setUp(() => ScopeService.setCurrentUserId(user));

      test('expense: corrected in place, taken back', () async {
        await tell('markete 85 lira verdim');
        final before = (await movements()).single;
        await expectAll([85], 85);

        final r = await change().correct(before.id, 90);
        expect(r.change, RecordChange.done);
        await expectAll([90], 90);
        final now = (await movements()).single;
        expect(
          (now.id, now.date, now.type),
          (before.id, before.date, before.type),
        );
        expect((now.note, now.category), (before.note, before.category));

        expect(await r.undo!(), RecordChange.done);
        await expectAll([85], 85);
      });

      test('expense: deleted and brought back', () async {
        await tell('markete 85 lira verdim');
        final r = await change().delete((await movements()).single.id);
        expect(r.change, RecordChange.done);
        await expectAll([], null);
        expect(await r.undo!(), RecordChange.done);
        await expectAll([85], 85);
      });

      test(
        'income: corrected, deleted and brought back, never a spending',
        () async {
          await tell('maaşım 30000 lira yattı');
          final id = (await movements()).single.id;
          expect((await change().correct(id, 31000)).change, RecordChange.done);
          await expectAll([31000], null);
          final r = await change().delete(id);
          await expectAll([], null);
          expect(await r.undo!(), RecordChange.done);
          await expectAll([31000], null);
        },
      );
    });
  }

  test('of two equal expenses exactly the tapped one changes', () async {
    await tell('markete 85 lira verdim');
    await tell('markete 85 lira verdim');
    final two = await movements();
    expect(two, hasLength(2));
    await change().correct(two.last.id, 90);
    await expectAll([85, 90], 175);
    await change().delete(two.last.id);
    await expectAll([85], 85);
    expect((await movements()).single.id, two.first.id);
  });

  test('an undo after a later correction takes nothing back', () async {
    await tell('markete 85 lira verdim');
    final id = (await movements()).single.id;
    final first = await change().correct(id, 90);
    await change().correct(id, 95);
    expect(await first.undo!(), RecordChange.changedSince);
    await expectAll([95], 95);
  });

  test('a record changed since it was shown is left as it is', () async {
    await tell('markete 85 lira verdim');
    final id = (await movements()).single.id;
    await change().correct(id, 90, shown: 85);
    expect(
      (await change().correct(id, 95, shown: 85)).change,
      RecordChange.notDone,
    );
    expect((await change().delete(id, shown: 85)).change, RecordChange.notDone);
    await expectAll([90], 90);
  });

  test('no number, zero or less: nothing is written', () async {
    await tell('markete 85 lira verdim');
    final id = (await movements()).single.id;
    for (final v in [0.0, -5.0, double.nan, double.infinity]) {
      final r = await change().correct(id, v);
      expect((r.change, r.undo), (RecordChange.notDone, null));
    }
    await expectAll([85], 85);
  });

  test(
    'another account: neither the movement nor its undo is touched',
    () async {
      await tell('markete 85 lira verdim');
      final id = (await movements()).single.id;
      final r = await change().correct(id, 90);
      ScopeService.setCurrentUserId('user-b');
      expect(await r.undo!(), RecordChange.notDone);
      expect((await change().correct(id, 95)).change, RecordChange.notDone);
      expect((await change().delete(id)).change, RecordChange.notDone);
      ScopeService.setCurrentUserId('user-a');
      expect([for (final t in await movements()) t.amount], [90]);
    },
  );

  test(
    'a change cut before the list and the spending followed is finished',
    () async {
      await tell('markete 85 lira verdim');
      final id = (await movements()).single.id;
      // What a cut leaves: the mark and the new movement, nothing derived.
      await FinanceBridgeJournal().markFollow(
        FinanceFollowMark(id: id, day: _day, inList: true, inBrain: true),
        FinanceOwner.capture(),
      );
      await (h.db.update(h.db.financeTransactions)
            ..where((t) => t.id.equals(id)))
          .write(const FinanceTransactionsCompanion(amount: Value(90)));
      expect(await strip(), [85]);
      expect(await spending(), 85);
      await change().finishPending();
      await expectAll([90], 90);
    },
  );

  test('a refused undo keeps the mark of a change not yet followed', () async {
    await tell('markete 85 lira verdim');
    final id = (await movements()).single.id;
    final first = await change().correct(id, 90);
    await change().correct(id, 95);
    final owner = FinanceOwner.capture();
    await FinanceBridgeJournal().markFollow(
      FinanceFollowMark(id: id, day: _day, inList: true, inBrain: true),
      owner,
    );
    expect(await first.undo!(), RecordChange.changedSince);
    expect(await FinanceBridgeJournal().follows(owner), hasLength(1));
    await change().finishPending();
    await expectAll([95], 95);
  });

  for (final user in [null, 'user-a']) {
    group(
      'told in a story while it was on, ${user == null ? 'guest' : 'account'}',
      () {
        setUp(() => ScopeService.setCurrentUserId(user));

        Future<Map<String, Object?>> origins() async => {
          for (final MapEntry(:key, :value)
              in (await StoryHistoryIndexes.current!.entriesOf(
                currentCaptureOwnerRef(),
              )).entries)
            key: value.toJson(),
        };

        /// Two sentences, each saved as one movement of [_day].
        Future<void> story() async {
          final kinds = StoryKinds.forTest([ExpenseKind()]);
          final owner = currentCaptureOwnerRef();
          for (final n in [85, 40]) {
            final item = h
                .items(
                  kinds,
                  'markete $n dolar verdim',
                  id: 'in-$n',
                  profileCurrency: 'USD',
                  ownerRef: owner,
                )
                .single;
            final saved = await h
                .commit(kinds)
                .choose(item, ownerRefNow: owner, now: h.now);
            expect(saved.state, StripItemState.saved, reason: '${saved.note}');
          }
          // What the finance screens do when they read next.
          await c.read(financeStoryExpenseProvider).settlePending(owner);
          await expectAll([40, 85], 125);
          expect(await origins(), hasLength(2));
        }

        test('corrected in place, what was said stays, taken back', () async {
          await story();
          final (before, told) = ((await movements()).last, await origins());
          expect(before.id, startsWith('stx-'));
          final r = await change().correct(before.id, 90);
          expect(r.change, RecordChange.done);
          await expectAll([40, 90], 130);
          expect(await origins(), told);
          expect((await movements()).last.note, before.note);
          expect(await r.undo!(), RecordChange.done);
          await expectAll([40, 85], 125);
        });

        test('deleted with its own sentence only, both back', () async {
          await story();
          final (before, told) = ((await movements()).last, await origins());
          final r = await change().delete(before.id);
          expect(r.change, RecordChange.done);
          await expectAll([40], 40);
          expect(
            [for (final o in (await origins()).values) (o! as Map)['story']],
            ['markete 40 dolar verdim'],
          );
          expect(await r.undo!(), RecordChange.done);
          await expectAll([40, 85], 125);
          expect((await movements()).last.note, before.note);
          expect(await origins(), told);
        });

        test('cut after the delete: the sentence goes later', () async {
          await story();
          final id = (await movements()).last.id;
          await FinanceBridgeJournal().markFollow(
            FinanceFollowMark(id: id, day: _day, inList: true, inBrain: true),
            FinanceOwner.capture(),
          );
          await (h.db.update(h.db.financeTransactions)
                ..where((t) => t.id.equals(id)))
              .write(FinanceTransactionsCompanion(deletedAt: Value(h.now)));
          expect(await origins(), hasLength(2));
          await change().finishPending();
          await expectAll([40], 40);
          expect(await origins(), hasLength(1));
        });
      },
    );
  }

  test('an imported row is deleted alone and never corrected', () async {
    for (final id in ['imp-x-1', 'imr-x-1']) {
      await h.db
          .into(h.db.financeTransactions)
          .insert(
            FinanceTransactionsCompanion.insert(
              id: id,
              ownerRef: Value(currentCaptureOwnerRef()),
              date: _key,
              type: 'expense',
              amount: 85,
              category: 'general',
              createdAt: h.now,
              updatedAt: h.now,
            ),
          );
      expect((await change().correct(id, 90)).change, RecordChange.notDone);
    }
    expect([for (final t in await movements()) t.amount], [85, 85]);
    for (final id in ['imp-x-1', 'imr-x-1']) {
      final r = await change().delete(id);
      expect(r.change, RecordChange.done);
      expect([for (final t in await movements()) t.id], isNot(contains(id)));
      expect(await r.undo!(), RecordChange.done);
      expect([for (final t in await movements()) t.amount], [85, 85]);
    }
  });

  test('of a file only the delete is offered, of other kinds nothing', () {
    expect(SavedMoneyChange.covers('a', 'expense'), isTrue);
    expect(SavedMoneyChange.covers('a', 'income'), isTrue);
    expect(SavedMoneyChange.covers('stx-2026-12-24:k', 'expense'), isTrue);
    expect(SavedMoneyChange.covers('a', 'savings'), isFalse);
    expect(SavedMoneyChange.covers('imp-x-1', 'expense'), isFalse);
    expect(SavedMoneyChange.covers('imr-x-1', 'expense'), isFalse);
    expect(SavedMoneyChange.deletes('expense'), isTrue);
    expect(SavedMoneyChange.deletes('income'), isTrue);
    expect(SavedMoneyChange.deletes('savings'), isFalse);
  });
}
