// L2-080 — the Today water and sleep tiles are told: after a save in the
// chat, a correction or deletion in the history and an undo, the day entries
// Today shows are read again, over the REAL start of the write gate (measure
// port, history readers) and the REAL Today providers. Invented values only.
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  late ProviderContainer c;
  const a = storyBindingOwnerA;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
    // The day of the records, passed in: never the real clock.
    c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FixedClock(h.now))],
    );
  });
  tearDown(() async {
    c.dispose();
    await h.tearDown();
  });

  String owner() => ownerRefForScope(ScopeService.currentScope());

  StoryHistory history() => StoryHistory(
    kinds: kinds,
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: owner,
  );

  for (final t in [
    (
      name: 'water',
      text: 'dün 2 litre su içtim',
      day: DateTime(2026, 12, 23),
      type: 'hydration_ml',
      was: 2000.0,
      to: 1500.0,
      fix: {'value': const Quantity(1500, 'ml')},
    ),
    (
      name: 'sleep',
      text: 'dün gece 7 saat uyudum',
      day: DateTime(2026, 12, 24),
      type: 'sleep_tst_min',
      was: 420.0,
      to: 360.0,
      fix: {'value': const Quantity(6, 'h')},
    ),
  ]) {
    test('${t.name}: Today is told after the chat save, the history '
        'correction, the deletion and the undo', () async {
      // Today is open on that day: its entries are watched.
      final sub = c.listen(healthEntriesProvider(t.day), (_, _) {});
      addTearDown(sub.close);
      List<double> shown() => [
        for (final DailyEntry e in c.read(healthEntriesProvider(t.day)))
          if (e.trackerType == t.type) e.value,
      ];
      expect(shown(), isEmpty);
      // What the Today tile shows (the day's total of its kind).
      final tileSub = c.listen(healthAggregatesProvider(t.day), (_, _) {});
      addTearDown(tileSub.close);
      // The water row of Today and the sleep figure of the health hub read
      // their own providers: both are checked as well.
      final rowSub = c.listen(hydrationFrontVMProvider(t.day), (_, _) {});
      addTearDown(rowSub.close);
      final pillSub = c.listen(sleepEntriesProvider, (_, _) {});
      addTearDown(pillSub.close);
      double tile() {
        final g = c.read(healthAggregatesProvider(t.day));
        if (t.name == 'water') {
          final row = c.read(hydrationFrontVMProvider(t.day));
          expect(row.totalMl.toDouble(), g.hydrationMl.toDouble());
          return g.hydrationMl.toDouble();
        }
        final pill = [
          for (final e in c.read(sleepEntriesProvider))
            if (DateUtils.isSameDay(e.date, t.day)) e.value,
        ].fold<double>(0, (a, b) => a + b);
        expect(pill, g.sleepTstMinutes);
        return g.sleepTstMinutes;
      }

      final item = h.items(kinds, t.text).single;
      final saved = await h
          .commit(kinds)
          .choose(item, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      expect(shown(), [t.was], reason: 'chat save not told');
      expect(tile(), t.was);

      final r = (await history().list(a)).single;
      final fix = await history().correct(
        r,
        t.fix,
        ownerRefNow: a,
        actionId: 'act-1',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.applied, reason: '$fix');
      expect(shown(), [t.to], reason: 'history correction not told');
      expect(tile(), t.to);

      final del = await history().delete(
        (await history().list(a)).single,
        confirmed: true,
        ownerRefNow: a,
        actionId: 'act-2',
        now: h.now,
      );
      expect(del.status, HistoryStatus.applied, reason: '$del');
      expect(shown(), isEmpty, reason: 'history deletion not told');
      expect(tile(), 0);

      final gone = (await history().list(a)).single;
      final back = await history().undo(gone, del.journalId!, ownerRefNow: a);
      expect(back.status, HistoryStatus.applied, reason: '$back');
      expect(shown(), [t.to], reason: 'undo not told');
      expect(tile(), t.to);
    });
  }
}
