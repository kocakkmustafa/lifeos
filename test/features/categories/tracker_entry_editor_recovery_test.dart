import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/trackers/tracker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  registerTrackerEntryEditorRecoveryTests();
}

void registerTrackerEntryEditorRecoveryTests({
  bool useSyntheticViewport = true,
  Future<void> Function(WidgetTester tester, String name)? onEvidence,
}) {
  late Directory fixture;
  late String trackerId;
  ProviderContainer? container;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 17 + 9) % 256));

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async {
            expect(call.method, 'read');
            return 'synthetic-editor-qa-device';
          },
        );
    fixture = await Directory.systemTemp.createTemp('lifeos_editor_recovery_');
    await HiveService.initForTesting(fixture.path, cipher: cipher);
    trackerId = await TrackerWriter.createTracker(
      title: 'Synthetic editor tracker',
      unit: 'unit',
      valueType: TrackerValueType.numeric,
    );
    expect(SyncService.isEnabled, isFalse);
  });
  tearDown(() async {
    container?.dispose();
    container = null;
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    // Keep only this task's synthetic fixture as diagnostic evidence.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          null,
        );
    debugPrint('EDITOR_FIXTURE_CLOSED ${fixture.path}');
  });

  Future<void> io(WidgetTester tester, Future<void> Function() action) async {
    var done = false;
    Object? error;
    StackTrace? stack;
    await tester.runAsync(() async {
      unawaited(
        action().then<void>(
          (_) => done = true,
          onError: (Object e, StackTrace s) {
            error = e;
            stack = s;
            done = true;
          },
        ),
      );
    });
    final clock = Stopwatch()..start();
    while (!done && clock.elapsed < const Duration(seconds: 5)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(done, isTrue);
    if (error != null) Error.throwWithStackTrace(error!, stack!);
  }

  Future<AppLocalizations> mount(WidgetTester tester, String language) async {
    if (useSyntheticViewport) {
      tester.view.physicalSize = const Size(430, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    container = ProviderContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container!,
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TrackerDetailScreen(trackerId: trackerId),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(
      tester.element(find.byType(TrackerDetailScreen)),
    )!;
  }

  Future<void> waitForWrite(WidgetTester tester, int refresh) async {
    final clock = Stopwatch()..start();
    while (container!.read(appRefreshProvider) == refresh &&
        clock.elapsed < const Duration(seconds: 5)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(container!.read(appRefreshProvider), greaterThan(refresh));
    await tester.pumpAndSettle();
  }

  for (final language in ['en', 'tr']) {
    testWidgets(
      '$language edit preserves classification metadata and identity on disk',
      (tester) async {
        await io(tester, () async {
          await TrackerEntryWriter.addEntry(
            trackerId: trackerId,
            occurredAt: DateTime(2026, 10, 10, 8, 15),
            valueNum: 4,
            note: 'Synthetic original',
            meta: {
              'source': 'quick_add',
              'classification': {
                'area': 'health',
                'tags': ['synthetic'],
              },
            },
          );
        });
        final original = HiveService.readTrackerEntries().single;
        final labels = await mount(tester, language);
        debugPrint('EDITOR_PHASE mounted $language');
        await tester.tap(
          find.byWidgetPredicate((widget) => widget is PopupMenuButton),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(labels.trackerDetailMenuEdit));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('entry_value_input')),
          '7,25',
        );
        await tester.enterText(
          find.byKey(const Key('entry_note_input')),
          'Synthetic edited',
        );
        final refresh = container!.read(appRefreshProvider);
        await tester.tap(find.byKey(const Key('entry_save_button')));
        await waitForWrite(tester, refresh);
        final edited = HiveService.readTrackerEntries().single;
        expect(edited['meta'], original['meta']);
        expect(edited['id'], original['id']);
        expect(edited['createdAtEpochMs'], original['createdAtEpochMs']);
        expect(edited['occurredAtEpochMs'], original['occurredAtEpochMs']);
        expect(edited['valueNum'], 7.25);
        expect(edited['note'], 'Synthetic edited');
        if (onEvidence != null) {
          await onEvidence(tester, '${language}_edited_record');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        container!.dispose();
        container = null;
        debugPrint('EDITOR_PHASE before close $language');
        await io(tester, () async {
          await Hive.close();
          HiveService.debugResetInitializedForTesting();
          await HiveService.initForTesting(fixture.path, cipher: cipher);
        });
        expect(HiveService.readTrackerEntries().single, edited);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$language local write failure retains editable draft and supports one corrected save',
      (tester) async {
        final labels = await mount(tester, language);
        debugPrint('EDITOR_PHASE mounted $language');
        await tester.tap(find.byKey(const Key('tracker_add_entry')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('entry_value_input')),
          '9,5',
        );
        await tester.enterText(
          find.byKey(const Key('entry_note_input')),
          'Keep synthetic draft',
        );
        debugPrint('EDITOR_PHASE before close $language');
        await io(tester, () async {
          await Hive.close();
          HiveService.debugResetInitializedForTesting();
        });
        await tester.tap(find.byKey(const Key('entry_save_button')));
        await tester.pumpAndSettle();
        debugPrint('EDITOR_PHASE after failed save $language');
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('entry_value_input')), findsOneWidget);
        expect(find.text(labels.categoriesActionFailed), findsOneWidget);
        if (onEvidence != null) {
          await onEvidence(tester, '${language}_retained_draft');
        }
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('entry_note_input')))
              .controller!
              .text,
          'Keep synthetic draft',
        );
        await io(
          tester,
          () => HiveService.initForTesting(fixture.path, cipher: cipher),
        );
        debugPrint('EDITOR_PHASE reopened $language');
        expect(HiveService.readTrackerEntries(), isEmpty);
        final refresh = container!.read(appRefreshProvider);
        await tester.tap(find.byKey(const Key('entry_save_button')));
        // A second event arrives before the first disk write has completed.
        await tester.tap(find.byKey(const Key('entry_save_button')));
        debugPrint('EDITOR_PHASE tapped twice $language');
        await waitForWrite(tester, refresh);
        debugPrint('EDITOR_PHASE saved $language');
        expect(HiveService.readTrackerEntries(), hasLength(1));
        expect(HiveService.readTrackerEntries().single['valueNum'], 9.5);
        expect(
          HiveService.readTrackerEntries().single['note'],
          'Keep synthetic draft',
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        container!.dispose();
        container = null;
        await io(tester, () async {
          await Hive.close();
          HiveService.debugResetInitializedForTesting();
        });
        debugPrint('EDITOR_PHASE cleaned $language');
      },
    );
  }
}
