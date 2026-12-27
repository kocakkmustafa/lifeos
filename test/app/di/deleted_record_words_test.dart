// L2-080 — the sentence a saved record was made from goes with the record and
// comes back with its undo: over the REAL start of the write gate, the
// production capture commit, stores and record lock. Invented values only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

import 'story_binding_harness.dart';

final _day = DateTime(2026, 12, 24);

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

  /// What Approve in the chat does; the ids of the written captures.
  Future<List<String?>> tell(String text, {int records = 1}) async {
    final now = DateTime(2026, 12, 24, 9).add(Duration(seconds: tellings++));
    final r = await c
        .read(captureCommitProvider)
        .commit(
          [
            for (final x in parseCaptureCandidates(text, now: now))
              x.canPersist ? x : x.confirm(now),
          ],
          day: _day,
          ownerRef: currentCaptureOwnerRef(),
          currencyCode: 'TRY',
        );
    expect(r.outcomes, List.filled(records, CandidateWriteOutcome.written));
    return r.ids;
  }

  Future<List<CaptureCandidateRow>> rows() =>
      h.db.select(h.db.captureCandidates).get();
  Future<int> words() async => (await rows()).length;

  DailyEntry entry(String type) => c
      .read(dailyEntryRepositoryProvider)
      .listEntriesByDate(_day)
      .firstWhere((e) => e.trackerType == type);

  Future<String> movement() async =>
      (await h.db.select(h.db.financeTransactions).get())
          .firstWhere((t) => t.deletedAt == null)
          .id;

  /// Deletes the one record of the telling from its own list.
  Future<RecordChangeAnswer> deleteFromList(String kind) async =>
      switch (kind) {
        'water' =>
          c
              .read(savedDayEntryChangeProvider)
              .delete(entry(TrackerTypes.hydrationMl)),
        'sleep' =>
          c
              .read(savedDayEntryChangeProvider)
              .delete(entry(TrackerTypes.sleepTstMin)),
        _ => c.read(savedMoneyChangeProvider).delete(await movement()),
      };

  /// The records of [kind] that stand now.
  Future<int> standing(String kind) async => switch (kind) {
    'water' || 'sleep' =>
      c.read(dailyEntryRepositoryProvider).listEntriesByDate(_day).length,
    _ =>
      (await h.db.select(h.db.financeTransactions).get())
          .where((t) => t.deletedAt == null)
          .length,
  };

  const said = {
    'water': '300 ml su içtim',
    'sleep': '7 saat uyudum',
    'expense': 'markete 85 lira verdim',
    'income': 'maaşım 30000 lira yattı',
  };

  for (final user in [null, 'user-a']) {
    for (final MapEntry(key: kind, value: text) in said.entries) {
      test('${user ?? 'guest'}, $kind: the sentence goes with the record from '
          'its list and comes back with it', () async {
        ScopeService.setCurrentUserId(user);
        await tell(text);
        final before = (await rows()).single;
        final r = await deleteFromList(kind);
        expect(r.change, RecordChange.done);
        expect(await rows(), isEmpty);
        expect(await r.undo!(), RecordChange.done);
        expect(await rows(), [before]);
        // Pressed once more: nothing doubles.
        await r.undo!();
        expect(await rows(), [before]);
      });
    }
  }

  test('a correction keeps the sentence', () async {
    await tell(said['water']!);
    await c
        .read(savedDayEntryChangeProvider)
        .correct(entry(TrackerTypes.hydrationMl), 500);
    await tell(said['expense']!);
    await c.read(savedMoneyChangeProvider).correct(await movement(), 90);
    expect(await words(), 2);
  });

  test('a message told as two records: each keeps its words until it goes '
      'itself', () async {
    await tell('300 ml su içtim, 7 saat uyudum', records: 2);
    expect(await words(), 2);
    await deleteFromList('water');
    expect((await rows()).single.kind, 'sleep');
    await deleteFromList('sleep');
    expect(await rows(), isEmpty);
  });

  test('of two equal tellings only the words of the deleted one go', () async {
    await tell(said['water']!);
    await tell(said['water']!);
    await deleteFromList('water');
    expect(await words(), 1);
    await deleteFromList('water');
    expect(await words(), 0);
  });

  test('an undo that is refused leaves no sentence behind', () async {
    await tell(said['water']!);
    final e = entry(TrackerTypes.hydrationMl);
    final first = await deleteFromList('water');
    await first.undo!();
    await c.read(savedDayEntryChangeProvider).delete(e);
    expect(await first.undo!(), isNot(RecordChange.notDone));
    expect(await standing('water'), 0);
    expect(await rows(), isEmpty);
  });

  test('another account in front: the undo brings no sentence', () async {
    await tell(said['water']!);
    final r = await deleteFromList('water');
    ScopeService.setCurrentUserId('user-b');
    expect(await r.undo!(), RecordChange.notDone);
    expect(await rows(), isEmpty);
  });

  test('a store that refuses the sentence does not hold back the record, '
      'neither its delete nor its undo', () async {
    await tell(said['water']!);
    Future<void> refuse(String when) => h.db.customStatement(
      'CREATE TRIGGER refuse BEFORE $when ON capture_candidates '
      "BEGIN SELECT RAISE(ABORT, 'refused'); END",
    );
    Future<void> allow() => h.db.customStatement('DROP TRIGGER refuse');
    await refuse('DELETE');
    final r = await deleteFromList('water');
    await allow();
    expect(r.change, RecordChange.done);
    expect(await words(), 1);
    // The next look takes them, and the undo still knows them.
    expect(await c.read(captureSentencesProvider).sweep(), 1);
    expect(await r.undo!(), RecordChange.done);
    expect(await words(), 1);

    final again = await deleteFromList('water');
    await refuse('INSERT');
    expect(await again.undo!(), RecordChange.done);
    await allow();
    expect(await standing('water'), 1);
  });

  test('the undo of a confirmation in the chat takes the words', () async {
    for (final (kind, text, amount) in [
      (EraseKind.water, '300 ml su içtim', 300.0),
      (EraseKind.sleep, '7 saat uyudum', 7.0),
      (EraseKind.mood, 'ruh halim 4', 4.0),
      (EraseKind.expense, 'markete 85 lira verdim', 85.0),
    ]) {
      final id = (await tell(text)).single;
      var told = 0;
      void hear() => told++;
      CaptureSentences.changes.addListener(hear);
      final out = await c
          .read(captureRecordEraserProvider)
          .erase(
            CaptureRecordSpec(
              kind: kind,
              day: _day,
              amount: amount,
              raw: (await rows()).single.rawText,
              candidateId: id,
              ownerRef: currentCaptureOwnerRef(),
            ),
          );
      CaptureSentences.changes.removeListener(hear);
      expect(out, CaptureEraseOutcome.erased, reason: kind.name);
      expect(told, 1, reason: 'the open river reads again');
      expect(await rows(), isEmpty, reason: kind.name);
    }
  });

  test('the river that is open shows the sentence no longer', () async {
    await tell(said['water']!);
    final sub = c.listen(nehirIndeksProvider, (_, _) {});
    addTearDown(sub.close);
    expect((await c.read(nehirIndeksProvider.future)).adaylar, hasLength(1));
    final r = await deleteFromList('water');
    expect((await c.read(nehirIndeksProvider.future)).adaylar, isEmpty);
    await r.undo!();
    expect((await c.read(nehirIndeksProvider.future)).adaylar, hasLength(1));
  });

  group('told as a guest, then moved into the account', () {
    late DailyEntry e;
    setUp(() async {
      ScopeService.setCurrentUserId(null);
      await tell(said['water']!);
      e = entry(TrackerTypes.hydrationMl);
    });

    /// What the claim of the first account does with the entry.
    Future<void> move({bool copy = false}) async {
      final box = Hive.box<Map>('health_daily_entries');
      final from = '${ScopeService.guestScope}::${e.id}';
      ScopeService.setCurrentUserId('user-a');
      await box.put('${ScopeService.currentScope()}::${e.id}', box.get(from)!);
      if (!copy) await box.delete(from);
    }

    test('its words go with it and come back', () async {
      await move();
      final r = await deleteFromList('water');
      expect(await rows(), isEmpty);
      expect(await r.undo!(), RecordChange.done);
      expect(await words(), 1);
    });

    test('a guest who still has the entry keeps the words', () async {
      await move(copy: true);
      await deleteFromList('water');
      expect(await words(), 1);
    });

    test('they are never taken by a search delete of another id', () async {
      await move();
      expect(
        await c
            .read(foundRecordDeleteProvider)
            .forgetCapture('cap-other', owner: currentCaptureOwnerRef()),
        isTrue,
      );
      expect(await words(), 1);
    });
  });

  group('sentences left behind by an earlier delete', () {
    Future<int> sweep() => c.read(captureSentencesProvider).sweep();

    for (final MapEntry(key: kind, value: text) in said.entries) {
      test('$kind: a delete that is written down takes them', () async {
        await tell(text);
        final left = (await rows()).single;
        await deleteFromList(kind);
        // As the earlier version left it.
        await h.db.into(h.db.captureCandidates).insert(left);
        expect(await sweep(), 1);
        expect(await rows(), isEmpty);
      });

      test('$kind: a record that stands keeps them, also after a delete that '
          'was undone', () async {
        await tell(text);
        expect(await sweep(), 0);
        await (await deleteFromList(kind)).undo!();
        expect(await sweep(), 0);
        expect(await standing(kind), 1);
        expect(await words(), 1);
      });
    }

    test('an entry that is merely missing proves nothing', () async {
      await tell(said['water']!);
      await Hive.box<Map>('health_daily_entries').clear();
      expect(await sweep(), 0);
      expect(await words(), 1);
    });

    test('a delete that was taken back is no proof, also when the entry is '
        'missing later', () async {
      await tell(said['water']!);
      await (await deleteFromList('water')).undo!();
      await Hive.box<Map>('health_daily_entries').clear();
      expect(await sweep(), 0);
      expect(await words(), 1);
    });

    test('the start of the app takes them, after the write gate', () async {
      await tell(said['water']!);
      final left = (await rows()).single;
      await deleteFromList('water');
      await h.db.into(h.db.captureCandidates).insert(left);
      WriteGateRuntime.resetForTest();
      await startWriteGateRuntime(h.db, diag: (_) {});
      expect(await rows(), isEmpty);
    });

    test('before the write gate is up nothing is taken', () async {
      await tell(said['expense']!);
      final left = (await rows()).single;
      await deleteFromList('expense');
      await h.db.into(h.db.captureCandidates).insert(left);
      TrackerEntryGateWriter.executor = null;
      expect(await sweep(), 0);
      expect(await words(), 1);
    });

    test('kinds without a list and other accounts are left alone', () async {
      await tell('2 kahve içtim');
      await tell('ruh halim 4');
      await tell(said['water']!);
      final left = (await rows()).singleWhere((x) => x.kind == 'water');
      await deleteFromList('water');
      await h.db.into(h.db.captureCandidates).insert(left);
      ScopeService.setCurrentUserId('user-b');
      expect(await sweep(), 0);
      expect(await words(), 3);
      ScopeService.setCurrentUserId('user-a');
      expect(await sweep(), 1);
      expect(await words(), 2);
    });
  });
}
