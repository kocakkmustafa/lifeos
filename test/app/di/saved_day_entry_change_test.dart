// L2-080 — water and sleep saved by the released chat (every switch off) are
// corrected, deleted and brought back by their own id: over the REAL start of
// the write gate, the production capture commit, stores and record lock.
// Invented values only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

import 'story_binding_harness.dart';
import '../../helpers/health_value_gate_fake.dart';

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

  /// What Approve in the chat does.
  Future<void> tell(String text) async {
    final now = DateTime(2026, 12, 24, 9).add(Duration(seconds: tellings++));
    final cands = [
      for (final x in parseCaptureCandidates(text, now: now))
        x.canPersist ? x : x.confirm(now),
    ];
    final r = await c
        .read(captureCommitProvider)
        .commit(cands, day: _day, ownerRef: currentCaptureOwnerRef());
    expect(r.outcomes, [CandidateWriteOutcome.written]);
  }

  List<DailyEntry> entries(String type) => [
    for (final e
        in c.read(dailyEntryRepositoryProvider).listEntriesByDate(_day))
      if (e.trackerType == type) e,
  ]..sort((a, b) => a.value.compareTo(b.value));

  Future<num?> cell(String kind) async =>
      (await c.read(brainServiceProvider).repo.cellById('$kind:$_key'))
              ?.data['value']
          as num?;

  for (final user in [null, 'user-a']) {
    group(user == null ? 'guest' : 'account', () {
      setUp(() => ScopeService.setCurrentUserId(user));

      test('water: corrected in place, the day follows, taken back', () async {
        await tell('300 ml su içtim');
        final e = entries(TrackerTypes.hydrationMl).single;
        expect(await cell('water'), 300);

        final r = await c.read(savedDayEntryChangeProvider).correct(e, 500);
        expect(r.change, RecordChange.done);
        final now = entries(TrackerTypes.hydrationMl).single;
        expect((now.id, now.value, now.source), (e.id, 500, e.source));
        expect(now.createdAt, e.createdAt);
        expect(await cell('water'), 500);

        expect(await r.undo!(), RecordChange.done);
        expect(entries(TrackerTypes.hydrationMl).single.value, 300);
        expect(await cell('water'), 300);
      });

      test('water: the last entry deleted takes the day cell with it; the '
          'undo brings both back', () async {
        await tell('300 ml su içtim');
        final e = entries(TrackerTypes.hydrationMl).single;
        final r = await c.read(savedDayEntryChangeProvider).delete(e);
        expect(r.change, RecordChange.done);
        expect(entries(TrackerTypes.hydrationMl), isEmpty);
        expect(await cell('water'), isNull);
        expect(await r.undo!(), RecordChange.done);
        expect(entries(TrackerTypes.hydrationMl).single.toJson(), e.toJson());
        expect(await cell('water'), 300);
      });

      test('sleep: corrected, deleted and brought back', () async {
        await tell('7 saat uyudum');
        final e = entries(TrackerTypes.sleepTstMin).single;
        final change = c.read(savedDayEntryChangeProvider);
        expect((await change.correct(e, 360)).change, RecordChange.done);
        expect(await cell('sleep'), 6);
        final r = await change.delete(entries(TrackerTypes.sleepTstMin).single);
        expect(entries(TrackerTypes.sleepTstMin), isEmpty);
        expect(await cell('sleep'), isNull);
        expect(await r.undo!(), RecordChange.done);
        expect(entries(TrackerTypes.sleepTstMin).single.value, 360);
        expect(await cell('sleep'), 6);
      });
    });
  }

  test('of two equal entries exactly the tapped one goes', () async {
    await tell('300 ml su içtim');
    await tell('300 ml su içtim');
    final two = entries(TrackerTypes.hydrationMl);
    expect(two, hasLength(2));
    await c.read(savedDayEntryChangeProvider).delete(two.last);
    expect(entries(TrackerTypes.hydrationMl).single.id, two.first.id);
    expect(await cell('water'), 300);
  });

  test(
    'L2-173: without the consent a value is not corrected, but deleted',
    () async {
      await tell('300 ml su içtim');
      final e = entries(TrackerTypes.hydrationMl).single;
      bindFakeHealthGate();
      final change = c.read(savedDayEntryChangeProvider);
      expect((await change.correct(e, 500)).change, RecordChange.notDone);
      expect(entries(TrackerTypes.hydrationMl).single.value, 300);
      expect((await change.delete(e)).change, RecordChange.done);
      expect(entries(TrackerTypes.hydrationMl), isEmpty);
    },
  );

  test('L2-173: without the consent the sum of the day follows a deletion '
      'and its undo', () async {
    await tell('300 ml su içtim');
    await tell('200 ml su içtim');
    final gate = bindFakeHealthGate();
    final r = await c
        .read(savedDayEntryChangeProvider)
        .delete(entries(TrackerTypes.hydrationMl).first);
    expect(await cell('water'), 300);
    expect(await r.undo!(), RecordChange.done);
    expect(await cell('water'), 500);
    expect(gate.asked, isEmpty);
  });

  test('an undo after a later correction takes nothing back', () async {
    await tell('300 ml su içtim');
    final change = c.read(savedDayEntryChangeProvider);
    final first = await change.correct(
      entries(TrackerTypes.hydrationMl).single,
      500,
    );
    await change.correct(entries(TrackerTypes.hydrationMl).single, 700);
    expect(await first.undo!(), RecordChange.changedSince);
    expect(entries(TrackerTypes.hydrationMl).single.value, 700);
    expect(await cell('water'), 700);
  });

  test('an entry already gone is not said to be deleted', () async {
    await tell('300 ml su içtim');
    final change = c.read(savedDayEntryChangeProvider);
    final e = entries(TrackerTypes.hydrationMl).single;
    await change.delete(e);
    final again = await change.delete(e);
    expect((again.change, again.undo), (RecordChange.notDone, null));
    expect((await change.correct(e, 500)).change, RecordChange.notDone);
    expect(entries(TrackerTypes.hydrationMl), isEmpty);
  });

  test('a list older than the store changes the value only', () async {
    await tell('300 ml su içtim');
    final e = entries(TrackerTypes.hydrationMl).single;
    final old = e.copyWith(unit: 'cup');
    await c.read(savedDayEntryChangeProvider).correct(old, 500);
    final now = entries(TrackerTypes.hydrationMl).single;
    expect((now.value, now.unit), (500, e.unit));
  });

  test('no number, zero or less: nothing is written', () async {
    await tell('300 ml su içtim');
    final e = entries(TrackerTypes.hydrationMl).single;
    for (final v in [0.0, -5.0, double.nan, double.infinity]) {
      final r = await c.read(savedDayEntryChangeProvider).correct(e, v);
      expect((r.change, r.undo), (RecordChange.notDone, null));
    }
    expect(entries(TrackerTypes.hydrationMl).single.value, 300);
  });

  test('sleep longer than a day: nothing is written', () async {
    await tell('7 saat uyudum');
    final e = entries(TrackerTypes.sleepTstMin).single;
    final change = c.read(savedDayEntryChangeProvider);
    expect((await change.correct(e, 1441)).change, RecordChange.notDone);
    expect(entries(TrackerTypes.sleepTstMin).single.value, 420);
  });

  test("another account: neither the entry nor its undo is touched", () async {
    await tell('300 ml su içtim');
    final change = c.read(savedDayEntryChangeProvider);
    final e = entries(TrackerTypes.hydrationMl).single;
    final r = await change.correct(e, 500);
    ScopeService.setCurrentUserId('user-b');
    expect(await r.undo!(), RecordChange.notDone);
    expect((await change.correct(e, 900)).change, RecordChange.notDone);
    ScopeService.setCurrentUserId('user-a');
    expect(entries(TrackerTypes.hydrationMl).single.value, 500);
  });
}
