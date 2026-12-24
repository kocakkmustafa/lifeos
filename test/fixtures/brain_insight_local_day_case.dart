import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

const List<int> _base = [6, 9, 4, 8, 3, 7, 10, 5, 2, 9, 6, 4, 8, 3, 7, 5];

// Invoked in a fresh test process for each timezone by the matrix test.
// Real SQLite and production aggregation; no insight/model/provider answer fake.
void main() {
  test(
    'Drift UTC instants preserve local insight days and UI daily series',
    () async {
      final offset = int.parse(
        Platform.environment['LIFEOS_TEST_OFFSET_HOURS']!,
      );
      final first = DateTime(2026, 6, 1);
      expect(first.timeZoneOffset, Duration(hours: offset));
      final db = BrainDatabase(NativeDatabase.memory());
      final repo = DriftBrainRepository(db);
      ProviderContainer? container;
      try {
        Future<void> write(String id, String kind, DateTime at, num value) =>
            repo.upsertCell(
              Cell(
                id: id,
                family: CellFamily.measurement,
                domain: LifeDomain.health,
                kind: kind,
                label: kind,
                occurredAt: at,
                recordedAt: at,
                provenance: Provenance.userStated,
                data: {'value': value},
              ),
            );
        // L2-098: a card needs 14 matched days and a passing level, so 16
        // days (was 5); the values jump so no lagged pair passes the gate.
        for (var i = 0; i < _base.length; i++) {
          final day = DateTime(2026, 6, i + 1);
          final key = '2026-06-${(i + 1).toString().padLeft(2, '0')}';
          await write('sleep:$key', 'sleep', day, _base[i] + 4);
          await write('mood:$key', 'mood', day, _base[i]);
          final stored = (await repo.cellById('sleep:$key'))!;
          expect(stored.id, 'sleep:$key');
          expect(stored.occurredAt.isUtc, isTrue);
          expect(stored.occurredAt, day.toUtc());
          expect(stored.occurredAt.toLocal(), day);
        }
        Future<void> checkWindow() async {
          final insights = await BrainInsightService(
            repo,
          ).scan(['sleep', 'mood']);
          expect(insights, hasLength(1));
          final insight = insights.single;
          expect(insight.n, _base.length);
          expect(insight.r, closeTo(1, 1e-12));
          expect(insight.firstDay, first);
          expect(insight.lastDay, DateTime(2026, 6, _base.length));
        }

        await checkWindow();
        // A later observation on each SAME local day must replace that day's
        // value. Its UTC date differs from midnight in both nonzero zones.
        for (var i = 0; i < _base.length; i++) {
          await write(
            'sleep-late-$i',
            'sleep',
            DateTime(2026, 6, i + 1, 23, 30),
            _base[i] + 5,
          );
        }
        await checkWindow();
        container = ProviderContainer(
          overrides: [brainRepositoryProvider.overrideWithValue(repo)],
        );
        final view = await container.read(
          brainCrossMetricInsightsProvider.future,
        );
        expect(view.series['sleep'], [for (final v in _base) v + 5.0]);
        expect(view.series['mood'], [for (final v in _base) v.toDouble()]);
        expect(view.insights.single.n, _base.length);
        expect(view.insights.single.r, closeTo(1, 1e-12));
        expect(view.insights.single.firstDay, first);
        expect(view.insights.single.lastDay, DateTime(2026, 6, _base.length));
      } finally {
        try {
          container?.dispose();
        } finally {
          await db.close();
        }
      }
    },
  );

  test(
    'real mood history uses local days, pairs energy and preserves journal',
    () async {
      final offset = int.parse(
        Platform.environment['LIFEOS_TEST_OFFSET_HOURS']!,
      );
      final first = DateTime(2026, 6, 1);
      final second = DateTime(2026, 6, 2);
      expect(first.timeZoneOffset, Duration(hours: offset));
      final db = BrainDatabase(NativeDatabase.memory());
      final repo = DriftBrainRepository(db);
      final index = DriftSemanticIndex(db);
      final container = ProviderContainer(
        overrides: [
          brainRepositoryProvider.overrideWithValue(repo),
          semanticIndexProvider.overrideWithValue(index),
        ],
      );
      try {
        // Actual production controller/provider and default no-model fallback.
        final controller = container.read(moodBrainControllerProvider);
        await controller.submit(
          MoodEntry(
            mood: 4,
            energy: 2,
            date: first,
            factors: const ['synthetic-rest'],
            note: 'Synthetic June1 journal',
            gratitude: 'Synthetic June1 gratitude',
          ),
        );
        await controller.submitMoodOnly(
          3,
          second,
          note: 'Synthetic June2 journal',
        );
        final mood = (await repo.cellById('mood:2026-06-01'))!;
        expect(mood.occurredAt.isUtc, isTrue);
        expect(mood.occurredAt, first.toUtc());
        expect(await repo.cellById('energy:2026-06-02'), isNull);

        // Real persisted measurement at a different time on the SAME local day.
        // This exposes wrong UTC-day pairing in BOTH positive and negative zones.
        final late = DateTime(2026, 6, 1, 23, 30);
        await repo.upsertCell(
          Cell(
            id: 'energy:2026-06-01',
            family: CellFamily.measurement,
            domain: LifeDomain.health,
            kind: 'energy',
            label: 'Energy',
            occurredAt: late,
            recordedAt: late,
            provenance: Provenance.userStated,
            data: const {'value': 4},
          ),
        );
        expect(
          (await repo.cellById('energy:2026-06-01'))!.occurredAt,
          late.toUtc(),
        );
        final history = await container.read(moodHistoryProvider.future);
        expect(history, hasLength(2));
        expect(history.map((entry) => entry.date), [second, first]);
        expect(history.every((entry) => !entry.date.isUtc), isTrue);
        expect(history.first.mood, 3);
        expect(
          history.first.energy,
          0,
          reason: 'Mood-only day must not acquire another day energy',
        );
        expect(history.last.mood, 4);
        expect(history.last.energy, 4);
        expect(history.last.factors, ['synthetic-rest']);
        expect(history.last.note, 'Synthetic June1 journal');
        expect(history.last.gratitude, 'Synthetic June1 gratitude');
        expect(history.first.note, 'Synthetic June2 journal');
        expect((await controller.history(days: 1)).single.date, second);

        // A real quick-capture-style mood correction keeps the same IDs, energy
        // and imported/check-in text, not a fake history response.
        await controller.submitMoodOnly(1, first);
        container.invalidate(moodHistoryProvider);
        final corrected = await container.read(moodHistoryProvider.future);
        expect(corrected.map((entry) => entry.date), [second, first]);
        expect(corrected.last.mood, 1);
        expect(corrected.last.energy, 4);
        expect(corrected.last.note, 'Synthetic June1 journal');
        expect(corrected.last.gratitude, 'Synthetic June1 gratitude');
        expect(corrected.last.factors, ['synthetic-rest']);
        final selectedDay = (await controller.entryFor(first))!;
        expect(selectedDay.date, first);
        expect(selectedDay.mood, corrected.last.mood);
        expect(selectedDay.energy, corrected.last.energy);
        expect(await repo.cellCount(), 3);
        expect(await index.size(), 0);

        // Two DISTINCT persisted IDs on one local day must select the latest
        // occurredAt, even when the earlier instant is inserted LAST. Keep the
        // original overwrite/journal assertions above as a separate regression.
        final third = DateTime(2026, 6, 3);
        final earlyThird = DateTime(2026, 6, 3, 0, 30);
        final lateThird = DateTime(2026, 6, 3, 23, 30);
        await controller.submitMoodOnly(2, third);
        for (final sample in [
          (
            id: 'energy-late:2026-06-03',
            at: lateThird,
            recorded: DateTime(2026, 6, 4, 10),
            value: 5,
          ),
          (
            id: 'energy:2026-06-03',
            at: earlyThird,
            recorded: DateTime(2026, 6, 4, 11),
            value: 1,
          ),
        ]) {
          await repo.upsertCell(
            Cell(
              id: sample.id,
              family: CellFamily.measurement,
              domain: LifeDomain.health,
              kind: 'energy',
              label: 'Synthetic energy',
              occurredAt: sample.at,
              recordedAt: sample.recorded,
              provenance: Provenance.userStated,
              data: {'value': sample.value},
            ),
          );
          final stored = (await repo.cellById(sample.id))!;
          expect(stored.id, sample.id);
          expect(stored.occurredAt.isUtc, isTrue);
          expect(stored.occurredAt, sample.at.toUtc());
          expect(stored.recordedAt, sample.recorded.toUtc());
        }
        final pair = await repo.queryCells(
          family: CellFamily.measurement,
          kind: 'energy',
          since: third,
          until: DateTime(2026, 6, 4),
        );
        expect(pair.map((cell) => cell.id), [
          'energy:2026-06-03',
          'energy-late:2026-06-03',
        ]);
        expect(pair.map((cell) => cell.occurredAt), [
          earlyThird.toUtc(),
          lateThird.toUtc(),
        ]);
        expect(pair.map((cell) => cell.data['value']), [1, 5]);
        container.invalidate(moodHistoryProvider);
        final withPair = await container.read(moodHistoryProvider.future);
        expect(withPair.map((entry) => entry.date), [third, second, first]);
        expect(withPair.map((entry) => entry.energy), [
          5,
          0,
          4,
        ], reason: 'Latest instant wins among distinct IDs on the local day');
        expect(withPair.last.note, 'Synthetic June1 journal');
        expect(await repo.cellCount(), 6);
        expect(await index.size(), 0);
      } finally {
        try {
          container.dispose();
        } finally {
          await db.close();
        }
      }
    },
  );

  testWidgets('actual MoodTracker renders persisted local note dates and bars', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final offset = int.parse(Platform.environment['LIFEOS_TEST_OFFSET_HOURS']!);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final lateToday = DateTime(now.year, now.month, now.day, 23, 30);
    expect(today.timeZoneOffset, Duration(hours: offset));
    final db = BrainDatabase(NativeDatabase.memory());
    final repo = DriftBrainRepository(db);
    final index = DriftSemanticIndex(db);
    final store = BrainStore(
      repository: repo,
      index: index,
      erase: db.eraseAll,
    );
    final container = ProviderContainer(
      overrides: [
        brainStoreProvider.overrideWith((ref) {
          ref.onDispose(store.dispose);
          return store;
        }),
      ],
    );
    String key(DateTime day) =>
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    String label(DateTime day) =>
        '${day.day.toString().padLeft(2, '0')}.${day.month.toString().padLeft(2, '0')}.${day.year}';
    final semantics = tester.ensureSemantics();
    try {
      await tester.runAsync(() async {
        await (() async {
          // Real controller, store/session, Drift and history/today providers.
          // No mood/history/AI answer override. All text is synthetic.
          final controller = container.read(moodBrainControllerProvider);
          await controller.submitMoodOnly(
            2,
            yesterday,
            note: 'Synthetic previous-day widget journal',
          );
          await controller.submitMoodOnly(
            5,
            today,
            note: 'Synthetic current-day widget journal',
          );
          // A valid non-midnight observation exposes the NEGATIVE offset;
          // yesterday's midnight exposes the POSITIVE offset. Preserve all
          // actual controller-written data while changing only fixture time.
          final current = (await repo.cellById('mood:${key(today)}'))!;
          await repo.upsertCell(
            Cell(
              id: current.id,
              family: current.family,
              domain: current.domain,
              kind: current.kind,
              label: current.label,
              occurredAt: lateToday,
              recordedAt: current.recordedAt,
              provenance: current.provenance,
              confidence: current.confidence,
              data: current.data,
            ),
          );
          expect(
            (await repo.cellById('mood:${key(yesterday)}'))!.occurredAt,
            yesterday.toUtc(),
          );
          expect(
            (await repo.cellById(current.id))!.occurredAt,
            lateToday.toUtc(),
          );
          final history = await container.read(moodHistoryProvider.future);
          expect(history.map((entry) => entry.date), [lateToday, yesterday]);
          expect(history.every((entry) => !entry.date.isUtc), isTrue);
          await container.read(moodTodayProvider.future);
          expect(await repo.cellCount(), 2);
          expect(await index.size(), 0);
        })().timeout(const Duration(seconds: 8));
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('tr'),
            theme: buildAppTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            // Use actual production typography at normal scale. The chart gets
            // additional phone-size/scaling probes below; no font shrink cap.
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child!,
            ),
            home: const MoodTrackerScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle(
        const Duration(milliseconds: 50),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 2),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(label(yesterday)), findsOneWidget);
      expect(find.text(label(today)), findsOneWidget);
      expect(
        find.text('Synthetic previous-day widget journal'),
        findsOneWidget,
      );
      expect(find.text('Synthetic current-day widget journal'), findsWidgets);
      for (final rawUtc in [yesterday.toUtc(), lateToday.toUtc()]) {
        if (label(rawUtc) != label(yesterday) &&
            label(rawUtc) != label(today)) {
          expect(
            find.text(label(rawUtc)),
            findsNothing,
            reason: 'Rendered notes must not use a shifted UTC calendar day',
          );
        }
      }

      // Inspect the actual rendered seven-day chart, including EMPTY days.
      // Emoji/height inside its specific day column avoids matching the mood
      // selector or note emoji and proves correct positions, not just presence.
      Finder weekChart() => find.byKey(const ValueKey('mood-week-trend'));
      Finder dayBar(Finder chart, int i) => find.descendant(
        of: chart,
        matching: find.byKey(ValueKey('mood-trend-bar-$i')),
      );
      Finder dayEmoji(Finder chart, int i) => find.descendant(
        of: chart,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.key == ValueKey('mood-trend-emoji-$i') &&
              const ['😞', '😔', '😐', '😊', '😄'].contains(widget.data),
        ),
      );
      final chart = weekChart();
      expect(chart, findsOneWidget);
      expect(
        tester
            .widget<Row>(find.byKey(const ValueKey('mood-trend-bars')))
            .children,
        hasLength(7),
      );
      for (var i = 0; i < 7; i++) {
        final bar = dayBar(chart, i);
        expect(bar, findsOneWidget);
        expect(
          tester.getSize(bar).height,
          closeTo(i == 5 ? 22.4 : (i == 6 ? 56.0 : 8.0), 1e-6),
        );
        final emoji = dayEmoji(chart, i);
        expect(emoji, i >= 5 ? findsOneWidget : findsNothing);
        if (i >= 5) {
          expect(tester.widget<Text>(emoji).data, i == 5 ? '😔' : '😄');
        }
      }

      // Lift the actual production trend card from the mounted route, with
      // its real provider/Drift data. Probe only this card at phone widths so
      // unrelated mood-selector/slider layouts cannot hide chart failures.
      // The full-route date/journal/chart/overflow checks above are retained.
      // This does not establish whole-screen or native accessibility closure.
      final cardFinder = find.ancestor(
        of: chart,
        matching: find.byType(GlassSection),
      );
      expect(cardFinder, findsOneWidget);
      final actualTrendCard = tester.widget<GlassSection>(cardFinder);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(MoodTrackerScreen)),
      )!;
      final weekdays = [
        l10n.todayWeekdayShortMon,
        l10n.todayWeekdayShortTue,
        l10n.todayWeekdayShortWed,
        l10n.todayWeekdayShortThu,
        l10n.todayWeekdayShortFri,
        l10n.todayWeekdayShortSat,
        l10n.todayWeekdayShortSun,
      ];
      for (final viewport in [const Size(375, 812), const Size(390, 844)]) {
        for (final scale in [1.0, 2.0]) {
          tester.view.physicalSize = viewport;
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('tr'),
              theme: buildAppTheme(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [actualTrendCard],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle(
            const Duration(milliseconds: 50),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 2),
          );
          expect(
            tester.takeException(),
            isNull,
            reason:
                'Actual trend card viewport=$viewport scale=$scale must fit',
          );
          final phoneChart = weekChart();
          expect(phoneChart, findsOneWidget);
          await tester.ensureVisible(phoneChart);
          await tester.pump();
          final phoneContext = tester.element(phoneChart);
          expect(MediaQuery.textScalerOf(phoneContext).scale(14), 14 * scale);
          final chartRect = tester.getRect(phoneChart);
          final viewportRect = tester.getRect(find.byType(ListView));
          expect(chartRect.left, greaterThanOrEqualTo(viewportRect.left + 36));
          expect(chartRect.right, lessThanOrEqualTo(viewportRect.right - 36));
          expect(chartRect.top, greaterThanOrEqualTo(viewportRect.top));
          expect(chartRect.bottom, lessThanOrEqualTo(viewportRect.bottom));
          expect(
            chartRect.height,
            greaterThan(80),
            reason: 'Tallest bar and readable labels must grow beyond 80px',
          );
          expect(
            tester
                .widget<Row>(find.byKey(const ValueKey('mood-trend-bars')))
                .children,
            hasLength(7),
          );
          double? baseline;
          for (var i = 0; i < 7; i++) {
            final bar = dayBar(phoneChart, i);
            expect(bar, findsOneWidget);
            expect(
              tester.getSize(bar).height,
              closeTo(i == 5 ? 22.4 : (i == 6 ? 56.0 : 8.0), 1e-6),
            );
            final emoji = dayEmoji(phoneChart, i);
            expect(emoji, i >= 5 ? findsOneWidget : findsNothing);
            if (i >= 5) {
              expect(tester.widget<Text>(emoji).data, i == 5 ? '😔' : '😄');
            }
            final labels = find.descendant(
              of: phoneChart,
              matching: find.byKey(ValueKey('mood-trend-label-$i')),
            );
            expect(labels, findsOneWidget);
            final day = DateTime(today.year, today.month, today.day - 6 + i);
            expect(tester.widget<Text>(labels).data, weekdays[day.weekday - 1]);
            final barRect = tester.getRect(bar);
            expect(
              barRect.center.dx,
              closeTo(chartRect.left + (i + 0.5) * chartRect.width / 7, 0.1),
            );
            baseline ??= barRect.bottom;
            expect(barRect.bottom, closeTo(baseline, 0.1));
            expect(
              tester.getRect(labels).center.dx,
              closeTo(barRect.center.dx, 0.1),
            );
            if (i >= 5) {
              expect(
                tester.getRect(emoji).center.dx,
                closeTo(barRect.center.dx, 0.1),
              );
            }
            final observation = find.byKey(
              ValueKey('mood-trend-observation-$i'),
            );
            final accessible = tester
                .getSemantics(observation)
                .getSemanticsData();
            expect(accessible.label, tester.widget<Text>(labels).data);
            expect(accessible.value, i == 5 ? '😔' : (i == 6 ? '😄' : ''));
            for (final child in [bar, labels, if (i >= 5) emoji]) {
              final childRect = tester.getRect(child);
              expect(
                childRect.left,
                greaterThanOrEqualTo(chartRect.left - 0.1),
              );
              expect(childRect.right, lessThanOrEqualTo(chartRect.right + 0.1));
              expect(childRect.top, greaterThanOrEqualTo(chartRect.top - 0.1));
              expect(
                childRect.bottom,
                lessThanOrEqualTo(chartRect.bottom + 0.1),
              );
            }
          }
          expect(tester.takeException(), isNull);
        }
      }
      final after = DateTime.now();
      expect(
        DateTime(after.year, after.month, after.day),
        today,
        reason: 'A fixture crossing local midnight must be rerun',
      );
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
      try {
        await tester.pumpWidget(const SizedBox.shrink());
      } finally {
        container.dispose();
        await tester.runAsync(() async {
          try {
            await store.close().timeout(const Duration(seconds: 8));
          } finally {
            await db.close().timeout(const Duration(seconds: 8));
          }
        });
      }
    }
  }, timeout: const Timeout(Duration(seconds: 65)));
}
