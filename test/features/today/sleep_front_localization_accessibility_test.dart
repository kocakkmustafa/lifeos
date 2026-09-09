import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/semantic_colors.dart';

class _MemoryEntries extends DailyEntryRepository {
  final records = <DailyEntry>[];

  @override
  bool get isReady => true;

  @override
  List<DailyEntry> listEntriesByDate(
    DateTime date, {
    String module = 'health',
  }) => records
      .where((entry) => entry.date == date && entry.module == module)
      .toList();

  @override
  List<DailyEntry> listEntriesByDateRange(
    DateTime start,
    DateTime end,
    String trackerType,
  ) => records.where((entry) => entry.trackerType == trackerType).toList();

  @override
  Future<DailyEntry> addEntry(DailyEntry entry) async {
    records.add(entry);
    return entry;
  }
}

Future<AppLocalizations> _pumpSleep(
  WidgetTester tester,
  String language,
  _MemoryEntries repo, {
  double width = 430,
  double scale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = Size(width, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dailyEntryRepositoryProvider.overrideWithValue(repo),
        todayDateProvider.overrideWith((ref) => DateTime(2026, 9, 9)),
      ],
      child: MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        ),
        home: const SleepFrontScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(SleepFrontScreen)))!;
}

Future<void> _action(
  WidgetTester tester,
  SemanticsNode node,
  SemanticsAction action,
) async {
  expect(node.getSemanticsData().hasAction(action), isTrue);
  tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      viewId: tester.view.viewId,
      nodeId: node.id,
      type: action,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final language in ['en', 'tr']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '$language $brightness sleep save label keeps accent contrast',
        (tester) async {
          final repo = _MemoryEntries();
          final l10n = await _pumpSleep(
            tester,
            language,
            repo,
            brightness: brightness,
          );
          final context = tester.element(find.byType(SleepFrontScreen));
          final palette = LifePalette.of(context);
          final button = find.widgetWithText(
            ElevatedButton,
            l10n.todaySleepSave,
          );
          final renderedText = tester.widget<RichText>(
            find.descendant(of: button, matching: find.byType(RichText)),
          );
          final ink = renderedText.text.style!.color!;
          final fill = tester
              .widget<ElevatedButton>(button)
              .style!
              .backgroundColor!
              .resolve({})!;
          final inkLuminance = ink.computeLuminance();
          final fillLuminance = fill.computeLuminance();
          final lighter = inkLuminance > fillLuminance
              ? inkLuminance
              : fillLuminance;
          final darker = inkLuminance > fillLuminance
              ? fillLuminance
              : inkLuminance;
          expect(
            (lighter + .05) / (darker + .05),
            greaterThanOrEqualTo(4.5),
            reason:
                'Measure the rendered label, not only ButtonStyle foreground.',
          );
          expect(ink, palette.onAccent);
          expect(fill, palette.accent);
          await tester.tap(button);
          await tester.pumpAndSettle();
          final saved = find.widgetWithText(ElevatedButton, l10n.todaySaved);
          expect(tester.widget<ElevatedButton>(saved).onPressed, isNull);
          expect(
            tester
                .widget<RichText>(
                  find.descendant(of: saved, matching: find.byType(RichText)),
                )
                .text
                .style!
                .color,
            palette.inkSecondary,
          );
          expect(
            repo.records.map((entry) => entry.trackerType),
            orderedEquals([
              TrackerTypes.sleepTstMin,
              TrackerTypes.sleepTibMin,
              TrackerTypes.sleepSePct,
            ]),
          );
          expect(repo.records[0].value, 470);
          expect(repo.records[1].value, 480);
          expect(repo.records[2].value, closeTo(470 / 480 * 100, .0001));
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('$language sleep metrics display localized hours and minutes', (
      tester,
    ) async {
      final l10n = await _pumpSleep(tester, language, _MemoryEntries());
      expect(find.text('7.8 ${l10n.unitHourShort}'), findsOneWidget);
      expect(find.text('8.0 ${l10n.unitHourShort}'), findsOneWidget);
      expect(find.text(l10n.todayMinutesShort(0)), findsNWidgets(2));
      expect(find.text('7.8s'), findsNothing);
      expect(find.text('0d'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$language sleep explanation keeps formulas in the UI language',
      (tester) async {
        final l10n = await _pumpSleep(tester, language, _MemoryEntries());
        await tester.tap(find.text(l10n.todayHowComputedHeader));
        await tester.pumpAndSettle();
        final explanation = tester
            .widget<Text>(find.textContaining('= (TST / TIB) × 100'))
            .data!;
        expect(explanation, contains('= 07:00 − 23:00'));
        expect(explanation, contains('= 480 − 10 − 0'));
        expect(explanation, contains('= (470 / 480) × 100'));
        expect(explanation, contains('97.9%'));
        expect(explanation, contains('Buysse et al. PSQI 1989; AASM'));
        if (language == 'tr') {
          expect(explanation, contains('Toplam Uyku Süresi'));
          expect(explanation, contains('470 dk'));
          expect(explanation, isNot(contains('Time In Bed')));
          expect(explanation, isNot(contains('Definitions')));
        } else {
          expect(explanation, contains('Total Sleep Time'));
          expect(explanation, contains('470 min'));
        }
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$language sleep sliders announce minutes and preserve saved math',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          final repo = _MemoryEntries();
          final l10n = await _pumpSleep(tester, language, repo);
          final sol = tester.getSemantics(find.byType(Slider).first);
          expect(sol.label, l10n.todaySleepSol);
          expect(sol.getSemanticsData().value, l10n.todayMinutesShort(10));
          await _action(tester, sol, SemanticsAction.increase);
          expect(
            tester
                .getSemantics(find.byType(Slider).first)
                .getSemanticsData()
                .value,
            l10n.todayMinutesShort(15),
          );
          final waso = tester.getSemantics(find.byType(Slider).last);
          expect(waso.label, l10n.todaySleepWaso);
          expect(waso.getSemanticsData().value, l10n.todayMinutesShort(0));
          await _action(tester, waso, SemanticsAction.increase);
          expect(
            tester
                .getSemantics(find.byType(Slider).last)
                .getSemanticsData()
                .value,
            l10n.todayMinutesShort(5),
          );
          await tester.tap(find.text(l10n.todaySleepSave));
          await tester.pumpAndSettle();
          expect(repo.records, hasLength(4));
          final byType = {
            for (final entry in repo.records) entry.trackerType: entry,
          };
          expect(byType[TrackerTypes.sleepTstMin]!.value, 460);
          expect(byType[TrackerTypes.sleepTibMin]!.value, 480);
          expect(byType[TrackerTypes.sleepWasoMin]!.value, 5);
          expect(
            byType[TrackerTypes.sleepSePct]!.value,
            closeTo(460 / 480 * 100, .001),
          );
          expect(byType[TrackerTypes.sleepTstMin]!.unit, 'min');
          expect(find.text(l10n.todaySaved), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets(
      '$language sleep time controls and Back have accessible names',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          final l10n = await _pumpSleep(tester, language, _MemoryEntries());
          final context = tester.element(find.byType(SleepFrontScreen));
          final back = MaterialLocalizations.of(context).backButtonTooltip;
          expect(find.byTooltip(back), findsOneWidget);
          for (final label in [
            l10n.todaySleepBedtime,
            l10n.todaySleepWaketime,
          ]) {
            final node = tester.getSemantics(
              find.bySemanticsLabel(RegExp('^${RegExp.escape(label)}\\n')),
            );
            expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
            expect(
              node.getSemanticsData().hasAction(SemanticsAction.tap),
              isTrue,
            );
          }
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );

    for (final scale in [1.0, 2.0]) {
      testWidgets('$language sleep screen fits 320px at text scale $scale', (
        tester,
      ) async {
        await _pumpSleep(
          tester,
          language,
          _MemoryEntries(),
          width: 320,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
