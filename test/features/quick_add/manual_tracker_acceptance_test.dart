import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/quick_add/presentation/quick_add_provider.dart';
import 'package:lifeos/features/quick_add/quick_add_screen.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// Only synthetic Hive files and a fixture AES key. No production main, account,
// Keychain, provider, cloud or app-owned data container is opened by this suite.
void main() => registerManualTrackerAcceptanceTests();

void registerManualTrackerAcceptanceTests({
  bool useSyntheticViewport = true,
  Future<void> Function(WidgetTester tester, String name)? onEvidence,
}) {
  late Directory directory;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256));

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async {
            expect(call.method, 'read');
            return 'synthetic-manual-qa-device';
          },
        );
    directory = await Directory.systemTemp.createTemp('lifeos_manual_qa_');
    await HiveService.initForTesting(directory.path, cipher: cipher);
    expect(SyncService.isEnabled, isFalse);
  });
  tearDown(() async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          null,
        );
    // Preserve the owned fixture for inspection; never delete user data.
    debugPrint('MANUAL_FIXTURE_CLOSED ${directory.path}');
  });

  Future<void> ioWithPumps(
    WidgetTester tester,
    Future<void> Function() action,
  ) async {
    var done = false;
    Object? failure;
    StackTrace? stack;
    await tester.runAsync(() async {
      unawaited(
        action().then<void>(
          (_) => done = true,
          onError: (Object e, StackTrace s) {
            failure = e;
            stack = s;
            done = true;
          },
        ),
      );
    });
    final clock = Stopwatch()..start();
    while (!done && clock.elapsed < const Duration(seconds: 10)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(done, isTrue, reason: 'Actual Hive IO must finish before reopening');
    if (failure != null) Error.throwWithStackTrace(failure!, stack!);
  }

  Future<void> unmount(WidgetTester tester) async {
    final messenger = find.byType(ScaffoldMessenger);
    if (messenger.evaluate().isNotEmpty) {
      tester.state<ScaffoldMessengerState>(messenger.first)
        ..clearSnackBars()
        ..removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());
  }

  Future<void> tapWrite(
    WidgetTester tester,
    ProviderContainer container,
    Finder button,
  ) async {
    await tester.pumpAndSettle();
    final before = container.read(appRefreshProvider);
    await tester.runAsync(() => tester.tap(button));
    // Route futures can resume in the fake widget zone while Hive IO completes
    // in the real zone. Alternate both until the writer refresh is observed.
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
      if (i > 5 && container.read(appRefreshProvider) > before) break;
    }
    await tester.pumpAndSettle();
  }

  Future<String> seed(TrackerValueType type) => TrackerWriter.createTracker(
    title: 'Synthetic ${type.name}',
    unit: 'unit',
    valueType: type,
    pinnedRank: 0,
    scaleMin: type == TrackerValueType.scale ? 2 : null,
    scaleMax: type == TrackerValueType.scale ? 8 : null,
  );
  Future<void> reopen() async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await HiveService.initForTesting(directory.path, cipher: cipher);
  }

  Widget app(Widget child, String language, ProviderContainer container) =>
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      );

  for (final language in ['en', 'tr']) {
    testWidgets(
      '$language quick add boolean, detail navigation, undo and reopen',
      (tester) async {
        if (useSyntheticViewport) {
          tester.view.physicalSize = const Size(430, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
        }
        final id = (await tester.runAsync(
          () => seed(TrackerValueType.boolean),
        ))!;
        final protectedId = (await tester.runAsync(() async {
          final other = await seed(TrackerValueType.numeric);
          await TrackerEntryWriter.addEntry(
            trackerId: other,
            occurredAt: DateTime(2026, 10, 1),
            valueNum: 17,
            note: 'Protected',
          );
          return other;
        }))!;
        final protected = jsonEncode(HiveService.readTrackerEntries());
        final container = ProviderContainer();
        addTearDown(() async {
          await unmount(tester);
          container.dispose();
        });
        await tester.pumpWidget(
          app(const QuickAddScreen(), language, container),
        );
        await tester.pumpAndSettle();
        final labels = AppLocalizations.of(
          tester.element(find.byType(QuickAddScreen)),
        )!;
        final card = find.ancestor(
          of: find.byType(SwitchListTile),
          matching: find.byType(Card),
        );
        await tester.tap(find.byType(SwitchListTile));
        await tapWrite(
          tester,
          container,
          find.descendant(
            of: card,
            matching: find.widgetWithText(
              FilledButton,
              labels.quickAddAddButton,
            ),
          ),
        );
        final raw = HiveService.readTrackerEntries().singleWhere(
          (row) => row['trackerId'] == id,
        );
        expect(
          raw['valueBool'],
          isTrue,
          reason: 'Boolean entry must retain its type',
        );
        expect(raw['valueNum'], isNull);
        final entryId = raw['id'] as String;
        // Push and pop the actual detail route, preserving the undo snackbar.
        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => TrackerDetailScreen(trackerId: id),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(labels.trackerDetailValueDone), findsOneWidget);
        await onEvidence?.call(tester, '${language}_boolean_detail');
        nav.pop();
        await tester.pumpAndSettle();
        await tapWrite(tester, container, find.text(labels.quickAddUndo));
        expect(HiveService.readEntry(entryId)!['isDeleted'], isTrue);
        await unmount(tester);
        await ioWithPumps(tester, reopen);
        expect(HiveService.readEntry(entryId)!['isDeleted'], isTrue);
        expect(
          jsonEncode(
            HiveService.readTrackerEntries()
                .where((row) => row['trackerId'] == protectedId)
                .toList(),
          ),
          protected,
        );
        final fresh = ProviderContainer();
        addTearDown(fresh.dispose);
        await tester.pumpWidget(
          app(TrackerDetailScreen(trackerId: id), language, fresh),
        );
        await tester.pumpAndSettle();
        expect(find.text(labels.trackerDetailEmptyEntries), findsOneWidget);
        expect(SyncService.isEnabled, isFalse);
        await unmount(tester);
      },
    );

    testWidgets(
      '$language invalid numeric edit keeps sheet, draft and saved row',
      (tester) async {
        final id = (await tester.runAsync(() async {
          final id = await seed(TrackerValueType.numeric);
          await TrackerEntryWriter.addEntry(
            trackerId: id,
            occurredAt: DateTime(2026, 10, 1),
            valueNum: 12.5,
            note: 'Original',
          );
          return id;
        }))!;
        final before = jsonEncode(HiveService.readTrackerEntries());
        final container = ProviderContainer();
        addTearDown(() async {
          await unmount(tester);
          container.dispose();
        });
        await tester.pumpWidget(
          app(TrackerDetailScreen(trackerId: id), language, container),
        );
        await tester.pumpAndSettle();
        final labels = AppLocalizations.of(
          tester.element(find.byType(TrackerDetailScreen)),
        )!;
        await tester.tap(find.byWidgetPredicate((w) => w is PopupMenuButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(labels.trackerDetailMenuEdit));
        await tester.pumpAndSettle();
        for (final input in [
          '',
          'not-a-number',
          'NaN',
          'Infinity',
          '-Infinity',
          '1e999',
        ]) {
          await tester.enterText(
            find.byKey(const Key('entry_value_input')),
            input,
          );
          await tester.enterText(
            find.byKey(const Key('entry_note_input')),
            'Draft kept',
          );
          await tapWrite(
            tester,
            container,
            find.byKey(const Key('entry_save_button')),
          );
          expect(
            find.byKey(const Key('entry_value_input')),
            findsOneWidget,
            reason: 'Invalid input must remain editable: $input',
          );
          expect(jsonEncode(HiveService.readTrackerEntries()), before);
          expect(find.text(labels.quickAddInvalidNumber), findsOneWidget);
          expect(
            tester
                .widget<TextField>(find.byKey(const Key('entry_note_input')))
                .controller!
                .text,
            'Draft kept',
          );
        }
        await tester.enterText(
          find.byKey(const Key('entry_value_input')),
          '7,25',
        );
        await tapWrite(
          tester,
          container,
          find.byKey(const Key('entry_save_button')),
        );
        expect(find.text('7.25 unit'), findsOneWidget);
        await onEvidence?.call(tester, '${language}_numeric_edit');
        await unmount(tester);
        await ioWithPumps(tester, reopen);
        expect(HiveService.readTrackerEntries().single['valueNum'], 7.25);
        expect(HiveService.readTrackerEntries().single['note'], 'Draft kept');
        expect(tester.takeException(), isNull);
      },
    );
  }

  test(
    'manual batch keeps numeric, boolean and text in their selected trackers; undo isolates its IDs',
    () async {
      final numeric = await seed(TrackerValueType.numeric);
      final boolean = await seed(TrackerValueType.boolean);
      final text = await seed(TrackerValueType.text);
      final protectedId = await seed(TrackerValueType.numeric);
      await TrackerEntryWriter.addEntry(
        trackerId: protectedId,
        occurredAt: DateTime(2026, 9, 1),
        valueNum: 99,
        note: 'Protected',
      );
      final protected = jsonEncode(HiveService.readTrackerEntries());
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(quickAddControllerProvider.notifier);
      controller.updateValue(numeric, '12,5');
      controller.setBool(boolean, true);
      controller.updateValue(text, 'Synthetic text');
      controller.updateNote(text, 'Synthetic note');
      final result = await controller.addAll(
        trackers: container.read(pinnedTrackersProvider),
        date: DateTime(2026, 10, 1),
      );
      expect(result.entryIds, hasLength(3));
      expect(result.hadInvalid, isFalse);
      await reopen();
      final rows = HiveService.readTrackerEntries();
      final number = rows.singleWhere((r) => r['trackerId'] == numeric);
      final flag = rows.singleWhere((r) => r['trackerId'] == boolean);
      final words = rows.singleWhere((r) => r['trackerId'] == text);
      expect(number['valueNum'], 12.5);
      expect(flag['valueBool'], isTrue);
      expect(words['valueText'], 'Synthetic text');
      expect(words['note'], 'Synthetic note');
      expect(words['meta'], {'source': 'quick_add'});
      await controller.undo(result.entryIds);
      await reopen();
      expect(
        HiveService.readTrackerEntries()
            .where((r) => result.entryIds.contains(r['id']))
            .every((r) => r['isDeleted'] == true),
        isTrue,
      );
      expect(
        jsonEncode(
          HiveService.readTrackerEntries()
              .where((r) => r['trackerId'] == protectedId)
              .toList(),
        ),
        protected,
      );
      expect(SyncService.isEnabled, isFalse);
    },
  );

  test(
    'quick add rejects nonfinite numbers and values outside scale bounds',
    () async {
      final id = await seed(TrackerValueType.scale);
      final tracker = Tracker.fromMap(HiveService.readTracker(id)!);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(quickAddControllerProvider.notifier);
      for (final input in [
        'NaN',
        'Infinity',
        '-Infinity',
        '1e999',
        '1.9',
        '8.1',
      ]) {
        controller.updateValue(id, input);
        final result = await controller.addOne(
          tracker: tracker,
          date: DateTime(2026, 10, 1),
        );
        expect(result.entryId, isNull, reason: 'Invalid scale input: $input');
        expect(HiveService.readTrackerEntries(), isEmpty);
        expect(
          container.read(quickAddControllerProvider).rows[id]!.value,
          input,
        );
      }
      for (final input in ['2', '5,5', '8']) {
        controller.updateValue(id, input);
        final result = await controller.addOne(
          tracker: tracker,
          date: DateTime(2026, 10, 1),
        );
        expect(result.error, isNull);
      }
      await reopen();
      expect(
        HiveService.readTrackerEntries().map((r) => r['valueNum']),
        unorderedEquals([2.0, 5.5, 8.0]),
      );
    },
  );

  testWidgets('legacy quick-add boolean remains done in detail', (
    tester,
  ) async {
    final id = (await tester.runAsync(() async {
      final id = await seed(TrackerValueType.boolean);
      await CategoryEntryWriter.addEntry(
        categoryId: id,
        date: DateTime(2026, 10, 1),
        value: 1,
        source: 'quick_add',
      );
      return id;
    }))!;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      app(TrackerDetailScreen(trackerId: id), 'en', container),
    );
    await tester.pumpAndSettle();
    final labels = AppLocalizations.of(
      tester.element(find.byType(TrackerDetailScreen)),
    )!;
    expect(find.text(labels.trackerDetailValueDone), findsOneWidget);
    await unmount(tester);
  });
}
