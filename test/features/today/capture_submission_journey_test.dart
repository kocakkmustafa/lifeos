import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import '../../support/in_memory_capture_candidate_store.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _LocalSinks implements QuickCaptureSinks {
  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    await addFinance('expense', amount, note, date);
    await brainIngest(CaptureType.expense, amount, date);
  }

  _LocalSinks(this.container, this.bridge);
  final ProviderContainer container;
  final CaptureBrainBridge bridge;
  int written = 0;
  int attempts = 0;
  bool failBeforeWrite = false;
  bool failBrain = false;
  @override
  Future<void> addHealthEntry(
    String type,
    double value,
    String? unit,
    DateTime date,
  ) async {
    attempts++;
    if (failBeforeWrite) throw StateError("Fixture before health write");
    final day = DateTime(date.year, date.month, date.day);
    await container
        .read(healthEntriesProvider(day).notifier)
        .addEntry(
          DailyEntry(
            date: day,
            trackerType: type,
            value: value,
            unit: unit,
            source: 'quick_capture',
          ),
        );
    written++;
  }

  @override
  Future<void> brainIngest(CaptureType type, double amount, DateTime date) =>
      failBrain
      ? Future<void>.error(StateError("Fixture after health write"))
      : bridge.ingest(type, amount, date);
  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async => throw StateError('Unselected finance was written');
  @override
  Future<void> setMood(int mood, DateTime date) async =>
      throw StateError('Unselected mood was written');
}

void main() {
  final day = DateTime(2026, 7, 19);
  late Directory fixture;
  late DailyEntryRepository repo;
  late InMemoryBrainRepository brain;
  late ProviderContainer container;
  late _LocalSinks sinks;
  WidgetTester? owner;
  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_capture_submit_');
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (i) => (i * 7 + 11) % 256));
    repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    await EncryptedBoxOpener.open(captureEventsBoxName);
    brain = InMemoryBrainRepository();
    container = ProviderContainer(
      overrides: [
        todayDateProvider.overrideWith((ref) => day),
        dailyEntryRepositoryProvider.overrideWithValue(repo),
        currencySymbolProvider.overrideWith((ref) async => r'$'),
        currencyCodeProvider.overrideWith((ref) async => 'TRY'),
        quickCaptureApplyProvider.overrideWith(
          (ref) => QuickCaptureApplyService(sinks),
        ),
        captureCandidateStoreProvider.overrideWithValue(
          InMemoryCaptureCandidateStore(),
        ),
      ],
    );
    sinks = _LocalSinks(container, CaptureBrainBridge(brain, (_) async {}));
  });
  tearDown(() async {
    container.dispose();
    Future<void> close() async {
      await Hive.close();
      EncryptedBoxOpener.debugCipherProvider = null;
      await fixture.delete(recursive: true);
    }

    if (owner != null) {
      await owner!.runAsync(close);
    } else {
      await close();
    }
    owner = null;
  });
  Future<void> mount(WidgetTester tester, {bool navigator = true}) async {
    owner = tester;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: navigator
              ? null
              : (context, child) => Overlay(
                  initialEntries: [
                    OverlayEntry(
                      builder: (_) => const Scaffold(body: CaptureBar()),
                    ),
                  ],
                ),
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: CaptureBar()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, {bool twice = false}) async {
    final field = tester.widget<TextField>(find.byType(TextField));
    await tester.runAsync(() async {
      field.onSubmitted!(field.controller!.text);
      if (twice) field.onSubmitted!(field.controller!.text);
    });
    await tester.pumpAndSettle();
  }

  Future<void> approve(WidgetTester tester) async {
    await tester.tap(find.text('Add 1 entries'));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (sinks.written == 1 &&
          tester
              .widget<TextField>(find.byType(TextField))
              .controller!
              .text
              .isEmpty) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  testWidgets('repeated keyboard submit opens only one confirmation', (
    tester,
  ) async {
    await mount(tester);
    await tester.enterText(find.byType(TextField), 'water 500 ml');
    await submit(tester, twice: true);
    final pending = find
        .byType(CaptureConfirmSheet, skipOffstage: false)
        .evaluate()
        .length;
    for (var i = 0; i < pending; i++) {
      await tester.tap(find.text('Cancel').last);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pumpAndSettle();
    }
    expect(sinks.written, 0);
    expect(pending, 1);
    // Cancel must release the guard; a corrected retry can still save once.
    await submit(tester);
    await approve(tester);
    expect(sinks.written, 1);
    expect(repo.listEntriesByDate(day), hasLength(1));
    expect((await brain.cellById('water:2026-07-19'))!.data['value'], 500);
  });
  testWidgets('approved capture uses selected date and matching brain bucket', (
    tester,
  ) async {
    final bridge = CaptureBrainBridge(brain, (_) async {});
    for (var i = 1; i < 5; i++) {
      final prior = day.subtract(Duration(days: 5 - i));
      await bridge.ingest(CaptureType.water, i * 100, prior);
      await bridge.ingest(CaptureType.sleep, i.toDouble(), prior);
    }
    await bridge.ingest(CaptureType.sleep, 5, day);
    await mount(tester);
    await tester.enterText(find.byType(TextField), 'water 500 ml');
    await submit(tester);
    expect(sinks.written, 0);
    await approve(tester);
    expect(repo.listEntriesByDate(day), hasLength(1));
    expect(repo.listEntriesByDate(DateTime.now()), isEmpty);
    expect((await brain.cellById('water:2026-07-19'))!.data['value'], 500);
    final insights = await BrainInsightService(brain).scan(['water', 'sleep']);
    expect(insights, hasLength(1));
    expect(insights.single.n, 5);
    expect(insights.single.lastDay, day);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'cancel then corrected mixed input writes only selected water and reopens encrypted',
    (tester) async {
      await mount(tester);
      await tester.enterText(find.byType(TextField), 'water 500 ml');
      await submit(tester);
      await tester.tap(find.text('Cancel'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pumpAndSettle();
      expect(sinks.written, 0);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'water 500 ml',
      );
      await tester.enterText(
        find.byType(TextField),
        'water 750 ml; mood 4; coffee 45 tl; impossible',
      );
      await submit(tester);
      await tester.tap(find.text('"mood 4"'));
      await tester.tap(find.text('"coffee 45 tl"'));
      await tester.pumpAndSettle();
      await approve(tester);
      expect(sinks.written, 1);
      expect(repo.listEntriesByDate(day).single.value, 750);
      expect((await brain.cellById('water:2026-07-19'))!.data['value'], 750);
      final events = Hive.box(captureEventsBoxName);
      expect(events.length, 1);
      expect(events.getAt(0)['written'], 1);
      expect(events.getAt(0)['removedByUser'], 2);
      expect(events.getAt(0)['unknown'], 1);
      await tester.runAsync(() async {
        await Hive.close();
        await repo.ensureBoxOpen();
      });
      expect(repo.listEntriesByDate(day), hasLength(1));
      expect(repo.listEntriesByDate(day).single.value, 750);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'date snapshot survives a date change while confirmation is open',
    (tester) async {
      await mount(tester);
      await tester.enterText(find.byType(TextField), 'water 500 ml');
      await submit(tester);
      final other = day.add(const Duration(days: 1));
      container.read(todayDateProvider.notifier).state = other;
      await approve(tester);
      expect(repo.listEntriesByDate(day), hasLength(1));
      expect(repo.listEntriesByDate(other), isEmpty);
      expect((await brain.cellById('water:2026-07-19'))!.data['value'], 500);
    },
  );
  testWidgets('confirmation exception releases guard and preserves safe draft', (
    tester,
  ) async {
    await mount(tester, navigator: false);
    await tester.enterText(find.byType(TextField), 'water 500 ml');
    await submit(tester);
    expect(sinks.attempts, 0);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'water 500 ml',
    );
    expect(
      find.text(
        'Confirmation could not open. Nothing was saved; your draft is ready to try again.',
      ),
      findsOneWidget,
    );
    await submit(tester);
    expect(sinks.attempts, 0);
    expect(tester.takeException(), isNull);
  });

  for (final partial in [false, true]) {
    testWidgets(
      'apply exception releases editing and blocks replay partial=$partial',
      (tester) async {
        sinks.failBeforeWrite = !partial;
        sinks.failBrain = partial;
        await mount(tester);
        await tester.enterText(find.byType(TextField), 'water 500 ml');
        await submit(tester);
        await approve(tester);
        expect(sinks.attempts, 1);
        expect(repo.listEntriesByDate(day), hasLength(partial ? 1 : 0));
        expect(await brain.cellById('water:2026-07-19'), isNull);
        expect(
          tester.widget<TextField>(find.byType(TextField)).enabled,
          isTrue,
        );
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          'water 500 ml',
        );
        expect(
          find.text(
            'Some entries may have been saved. Check your records before entering a corrected capture. This draft will not be submitted again.',
          ),
          findsOneWidget,
        );
        await submit(tester);
        expect(find.byType(CaptureConfirmSheet), findsNothing);
        expect(sinks.attempts, 1);
        expect(repo.listEntriesByDate(day), hasLength(partial ? 1 : 0));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('local quality log failure cannot lock successful capture', (
    tester,
  ) async {
    await mount(tester);
    await tester.enterText(find.byType(TextField), 'water 500 ml');
    await submit(tester);
    await tester.runAsync(() async {
      await Hive.box(captureEventsBoxName).close();
    });
    EncryptedBoxOpener.debugCipherProvider = () async =>
        throw StateError('Fixture quality log unavailable');
    await approve(tester);
    expect(sinks.written, 1);
    expect(repo.listEntriesByDate(day), hasLength(1));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(Hive.isBoxOpen(captureEventsBoxName), isFalse);
    expect(tester.takeException(), isNull);
  });
  testWidgets('partial A stays blocked after unrelated successful B', (
    tester,
  ) async {
    sinks.failBrain = true;
    await mount(tester);
    await tester.enterText(find.byType(TextField), 'water 500 ml');
    await submit(tester);
    await approve(tester);
    expect(sinks.attempts, 1);
    sinks.failBrain = false;
    await tester.enterText(find.byType(TextField), 'water 750 ml');
    await submit(tester);
    await approve(tester);
    expect(sinks.attempts, 2);
    expect(repo.listEntriesByDate(day), hasLength(2));
    await tester.enterText(find.byType(TextField), '  water 500 ml  ');
    await submit(tester);
    expect(find.byType(CaptureConfirmSheet), findsNothing);
    expect(sinks.attempts, 2);
    expect(repo.listEntriesByDate(day), hasLength(2));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('two uncertain drafts stay blocked independently', (
    tester,
  ) async {
    sinks.failBrain = true;
    await mount(tester);
    for (final text in ['water 500 ml', 'water 750 ml']) {
      await tester.enterText(find.byType(TextField), text);
      await submit(tester);
      await approve(tester);
    }
    expect(sinks.attempts, 2);
    expect(repo.listEntriesByDate(day), hasLength(2));
    for (final text in ['water 500 ml', 'water 750 ml']) {
      await tester.enterText(find.byType(TextField), text);
      await submit(tester);
      expect(find.byType(CaptureConfirmSheet), findsNothing);
      expect(sinks.attempts, 2);
      expect(repo.listEntriesByDate(day), hasLength(2));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('first capture after launch has memory preferences loaded '
      'before suggesting people (FK3)', (tester) async {
    // Fresh launch: nothing has read the async preferences provider yet.
    SharedPreferences.setMockInitialValues({});
    await mount(tester);
    await tester.enterText(find.byType(TextField), 'water 500 ml with Anna');
    await submit(tester);
    expect(find.byType(CaptureConfirmSheet), findsOneWidget);
    expect(find.byKey(const ValueKey('person-Anna')), findsOneWidget);
    final chip = tester.widget<FilterChip>(
      find.byKey(const ValueKey('person-Anna')),
    );
    expect(chip.selected, isFalse);
  });
}
