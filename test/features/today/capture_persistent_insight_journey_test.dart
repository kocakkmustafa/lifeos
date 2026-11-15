import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/in_memory_capture_candidate_store.dart';

// Synthetic observations entered through the actual UI, never a real user's
// health history. Hive uses a fixture AES key; Drift uses actual SQLite FILES.
// This proves local service persistence, not native Keychain/SQLCipher, app
// boot factory, real account/cloud, model/provider or personalized benefit.
void main() {
  final firstDay = DateTime(2026, 6, 1);
  late Directory fixture;
  BrainDatabase? database;
  BrainStore? store;
  ProviderContainer? container;
  Future<void>? closing;
  Future<void>? hiveClosing;
  final boxClosing = <String, Future<void>>{};
  var closeCompleted = false;
  var cleanupAttempted = false;

  void mark(
    String stage,
    String state, {
    String? error,
    Map<String, Object?>? detail,
  }) {
    // Synthetic fixture stage receipts must survive a blocked IO await.
    // ignore: avoid_print
    print(
      'PERSISTENCE_STAGE=${jsonEncode({'stage': stage, 'state': state, 'utc': DateTime.now().toUtc().toIso8601String(), 'error': error, 'detail': detail})}',
    );
  }

  // IO callers invoke this inside tester.runAsync (or real-zone setup). The
  // timeout therefore runs on a real timer, not the widget's fake clock.
  Future<T> ioStage<T>(
    String stage,
    Future<T> Function() action, {
    Duration limit = const Duration(seconds: 8),
  }) async {
    mark(stage, 'BEGIN');
    final elapsed = Stopwatch()..start();
    try {
      final value = await action().timeout(
        limit,
        onTimeout: () => throw TimeoutException(
          'Persistence stage $stage did not finish within ${limit.inSeconds}s',
          limit,
        ),
      );
      expectSync(
        elapsed.elapsed,
        lessThan(limit + const Duration(seconds: 2)),
        reason: 'Stage $stage must complete within its real-time bound',
      );
      mark(stage, 'DONE');
      return value;
    } catch (error) {
      mark(stage, 'FAIL', error: '$error');
      rethrow;
    }
  }

  Future<void> open() async {
    // A reopen resets lifecycle state only after the previous actual close.
    closing = null;
    hiveClosing = null;
    boxClosing.clear();
    closeCompleted = false;
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (i) => (i * 11 + 17) % 256));
    final db = BrainDatabase(
      NativeDatabase(File('${fixture.path}/brain.sqlite')),
    );
    database = db;
    final activeStore = BrainStore(
      repository: DriftBrainRepository(db),
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
    );
    store = activeStore;
    container = ProviderContainer(
      overrides: [
        captureCandidateStoreProvider.overrideWithValue(
          InMemoryCaptureCandidateStore(),
        ),
        brainStoreProvider.overrideWith((ref) {
          ref.onDispose(activeStore.dispose);
          return activeStore;
        }),
        currencySymbolProvider.overrideWith((ref) async => r'$'),
      ],
    );
    await ioStage(
      'open.health-box',
      container!.read(dailyEntryRepositoryProvider).ensureBoxOpen,
    );
    await ioStage(
      'open.capture-events-box',
      () => EncryptedBoxOpener.open(captureEventsBoxName),
    );
    // No apply/sink, health repository, BrainService, insight/provider or AI
    // override. The normal no-model fallback cannot fabricate embeddings.
  }

  BoxBase<dynamic> fixtureBox(String name) =>
      name == DailyEntryRepository.boxName
      ? Hive.box<Map>(name)
      : Hive.box<dynamic>(name);

  Future<void> close() => closing ??= () async {
    final activeContainer = container;
    final activeStore = store;
    final activeDatabase = database;
    container = null;
    store = null;
    database = null;
    try {
      mark('container.dispose', 'BEGIN');
      activeContainer?.dispose();
      mark('container.dispose', 'DONE');
    } finally {
      try {
        await ioStage<void>('store.close', () async {
          await activeStore?.close();
        });
      } finally {
        try {
          await ioStage<void>('drift.close', () async {
            await activeDatabase?.close();
          });
        } finally {
          // Inventory only the actual fixture's files and real Hive handles.
          final names =
              fixture
                  .listSync()
                  .whereType<File>()
                  .where((file) => file.path.endsWith('.hive'))
                  .map(
                    (file) => file.uri.pathSegments.last.replaceFirst(
                      RegExp(r'\.hive$'),
                      '',
                    ),
                  )
                  .toList()
                ..sort();
          try {
            for (final name in names) {
              final isOpen = Hive.isBoxOpen(name);
              mark(
                'hive.box.$name',
                'SNAPSHOT',
                detail: {
                  'isOpen': isOpen,
                  'length': isOpen ? fixtureBox(name).length : null,
                  'path': isOpen ? fixtureBox(name).path : null,
                },
              );
              if (isOpen) {
                await ioStage('hive.flush.$name', fixtureBox(name).flush);
              }
            }
          } finally {
            // Keep EACH real box's FIRST close Future. _open=false precedes
            // backend close, so neither isOpen nor a repeated no-op close can
            // prove closure. This also names the particular pending queue/box.
            for (final name in names) {
              if (Hive.isBoxOpen(name)) {
                boxClosing.putIfAbsent(name, fixtureBox(name).close);
              }
            }
            // Global close is still required for any remaining Hive handles.
            // Its completion alone is insufficient after named closes start;
            // acceptance awaits it AND every retained actual box-close future.
            hiveClosing ??= Hive.close();
            await Future.wait<void>([
              for (final entry in boxClosing.entries)
                ioStage('hive.close.box.${entry.key}', () => entry.value),
              ioStage('hive.close.global', () => hiveClosing!),
            ]);
          }
        }
      }
    }
    closeCompleted = true;
  }();

  Future<void> closeWithPumps(WidgetTester tester) async {
    Object? failure;
    StackTrace? failureStack;
    var completed = false;
    await tester.runAsync(() async {
      // Keep and observe the actual future; do not await it while fake-zone
      // Hive callbacks are starved. No replacement/mock close is supplied.
      unawaited(
        close().then<void>(
          (_) {
            completed = true;
          },
          onError: (Object error, StackTrace stack) {
            failure = error;
            failureStack = stack;
            completed = true;
          },
        ),
      );
    });
    final elapsed = Stopwatch()..start();
    while (!completed && elapsed.elapsed < const Duration(seconds: 45)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(
      completed,
      isTrue,
      reason: 'Actual fixture close must finish, not merely start',
    );
    if (failure != null) {
      Error.throwWithStackTrace(failure!, failureStack!);
    }
    expect(closeCompleted, isTrue);
  }

  setUp(() async {
    ScopeService.setCurrentUserId('synthetic-persistence-owner');
    SharedPreferences.setMockInitialValues({});
    cleanupAttempted = false;
    fixture = await Directory.systemTemp.createTemp('lifeos_capture_persist_');
    await open();
  });

  Future<void> cleanupFixture(WidgetTester? tester) async {
    cleanupAttempted = true;
    try {
      if (tester != null) {
        try {
          mark('teardown.unmount', 'BEGIN');
          await tester.pumpWidget(const SizedBox.shrink());
          mark('teardown.unmount', 'DONE');
        } finally {
          await closeWithPumps(tester);
        }
      } else {
        await close();
      }
    } finally {
      mark('fixture.reset', 'BEGIN');
      EncryptedBoxOpener.debugCipherProvider = null;
      ScopeService.setCurrentUserId(null);
      mark('fixture.reset', 'DONE');
      if (closeCompleted) {
        if (tester != null) {
          await tester.runAsync(
            () => ioStage(
              'fixture.delete',
              () => fixture.delete(recursive: true),
            ),
          );
        } else {
          await ioStage(
            'fixture.delete',
            () => fixture.delete(recursive: true),
          );
        }
      } else {
        // Never unlink a fixture whose actual close future failed/pends.
        mark('fixture.files', 'PRESERVED', detail: {'path': fixture.path});
      }
    }
  }

  tearDown(() async {
    // Normal widget cleanup runs in each body's finally, while inTest is true.
    // Fallback only covers setup/body entry failures; never pumps postTest.
    if (!cleanupAttempted) await cleanupFixture(null);
  });

  Future<void> drain(WidgetTester tester) async {
    mark('widget.drain', 'BEGIN');
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(
          const Duration(milliseconds: 10),
        ).timeout(const Duration(seconds: 2)),
      );
      mark('widget.pump.$i', 'BEGIN');
      final elapsed = Stopwatch()..start();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        elapsed.elapsed,
        lessThan(const Duration(seconds: 2)),
        reason: 'A fixed widget pump must finish promptly',
      );
      mark('widget.pump.$i', 'DONE');
    }
    // The insight screen contains a continuously animated Twin orb.
    // Bounded pumps drain IO without waiting for that animation to stop.
    mark('widget.drain', 'DONE');
  }

  /// Koşula bağlı bekleme (LIFE-QA-01): sabit [drain] yalnız ≈200 ms gerçek IO
  /// penceresi tanır; yük altında Drift/Hive yazımı bunu aşabilir. Burada
  /// koşul olana dek (en çok [timeout] gerçek zaman) küçük adımlarla gerçek IO
  /// beklenir ve çerçeve pompalanır. Süre dolarsa neden açıkça yazılır.
  Future<void> drainUntil(
    WidgetTester tester,
    bool Function() condition, {
    required String reason,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    mark('widget.drainUntil', 'BEGIN', detail: {'reason': reason});
    final elapsed = Stopwatch()..start();
    while (!condition() && elapsed.elapsed < timeout) {
      await tester.runAsync(
        () => Future<void>.delayed(
          const Duration(milliseconds: 10),
        ).timeout(const Duration(seconds: 2)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    mark(
      'widget.drainUntil',
      condition() ? 'DONE' : 'TIMEOUT',
      detail: {'reason': reason, 'ms': elapsed.elapsedMilliseconds},
    );
    expect(
      condition(),
      isTrue,
      reason: '$reason (bekleme ${timeout.inSeconds} sn içinde olmadı)',
    );
  }

  Future<void> mount(WidgetTester tester, Widget screen) async {
    mark('widget.mount', 'BEGIN');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container!,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    mark('widget.mount', 'DONE');
    await drain(tester);
  }

  Future<void> capture(
    WidgetTester tester,
    DateTime day,
    String input,
    int entryCount,
  ) async {
    container!.read(todayDateProvider.notifier).state = day;
    await mount(tester, const Scaffold(body: CaptureBar()));
    await tester.enterText(find.byType(TextField), input);
    final field = tester.widget<TextField>(find.byType(TextField));
    await tester.runAsync(() async {
      field.onSubmitted!(input);
    });
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 2),
    );
    expect(find.byType(CaptureConfirmSheet), findsOneWidget);
    await tester.tap(find.text('Add $entryCount entries'));
    // Onay yazımı gerçek IO'dur: sabit tur yerine, sheet kapanıp taslak
    // temizlenene dek bekle (LIFE-QA-01). Ardından eski sabit drain, sonraki
    // adımların okuyacağı yazımın oturması için aynen korunur.
    await drainUntil(
      tester,
      () =>
          find.byType(CaptureConfirmSheet).evaluate().isEmpty &&
          tester.widget<TextField>(find.byType(TextField)).controller!.text ==
              '',
      reason: 'onay sonrası sheet kapanmalı ve taslak temizlenmeli',
    );
    await drain(tester);
    expect(find.byType(CaptureConfirmSheet), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(tester.takeException(), isNull);
  }

  Future<void> reopen(WidgetTester tester) async {
    final previousDb = database;
    final previousContainer = container;
    mark('reopen.unmount', 'BEGIN');
    await tester.pumpWidget(const SizedBox.shrink());
    mark('reopen.unmount', 'DONE');
    mark('reopen.close', 'BEGIN');
    await closeWithPumps(tester);
    mark('reopen.close', 'DONE');
    await tester.runAsync(() async {
      expect(Hive.isBoxOpen(DailyEntryRepository.boxName), isFalse);
      expect(
        await ioStage(
          'fixture.drift.file-length',
          () => File('${fixture.path}/brain.sqlite').length(),
        ),
        greaterThan(0),
      );
      expect(
        await ioStage(
          'fixture.hive.file-length',
          () => File('${fixture.path}/health_daily_entries.hive').length(),
        ),
        greaterThan(0),
      );
      await ioStage('reopen.open', open, limit: const Duration(seconds: 20));
    });
    expect(database, isNot(same(previousDb)));
    expect(container, isNot(same(previousContainer)));
  }

  Future<void> expectRows(
    WidgetTester tester, {
    required int days,
    bool constantSleep = false,
    bool correctedMood = false,
  }) async {
    await tester.runAsync(() async {
      final repo = container!.read(brainRepositoryProvider);
      mark('records.$days-days', 'BEGIN');
      expect(await ioStage('records.cell-count', repo.cellCount), days * 2);
      for (var i = 0; i < days; i++) {
        final day = firstDay.add(Duration(days: i));
        final key = '2026-06-${(i + 1).toString().padLeft(2, '0')}';
        final entries = container!
            .read(dailyEntryRepositoryProvider)
            .listEntriesByDate(day);
        expect(entries, hasLength(1));
        expect(entries.single.trackerType, TrackerTypes.sleepTstMin);
        expect(entries.single.dateBucket, day);
        expect(entries.single.source, 'quick_capture');
        final sleep = await ioStage(
          'records.sleep.$key',
          () => repo.cellById('sleep:$key'),
        );
        final mood = await ioStage(
          'records.mood.$key',
          () => repo.cellById('mood:$key'),
        );
        expect(entries.single.value, (constantSleep ? 7 : i + 5) * 60);
        expect(sleep!.data['value'], constantSleep ? 7 : i + 5);
        expect(mood!.data['value'], correctedMood && i == 4 ? 1 : i + 1);
        expect(sleep.occurredAt.toLocal(), day);
        expect(mood.occurredAt.toLocal(), day);
        expect(sleep.provenance, Provenance.userStated);
        expect(mood.provenance, Provenance.userStated);
        expect(entries.single.value, (sleep.data['value'] as num) * 60);
        expect(
          await ioStage(
            'records.energy.$key',
            () => repo.cellById('energy:$key'),
          ),
          isNull,
          reason: 'Mood-only capture must not invent energy',
        );
      }
      expect(
        await ioStage(
          'records.index-size',
          container!.read(semanticIndexProvider).size,
        ),
        0,
      );
      expect(
        await ioStage(
          'records.model-availability',
          container!.read(localAiServiceProvider).isAvailable,
        ),
        isFalse,
      );
      expect(
        (await ioStage(
          'records.active-model',
          container!.read(localAiServiceProvider).activeModel,
        )).loaded,
        isFalse,
      );
      mark('records.$days-days', 'DONE');
    });
  }

  Future<void> showInsights(WidgetTester tester, {required bool strong}) async {
    await tester.runAsync(() async {
      await ioStage(
        'insight.provider-load',
        () => container!.read(brainCrossMetricInsightsProvider.future),
      );
    });
    mark('insight.widget', 'BEGIN');
    await mount(tester, const BrainInsightsScreen());
    expect(tester.takeException(), isNull);
    if (!strong) {
      expect(find.textContaining('No patterns yet.'), findsOneWidget);
      expect(find.text('SLEEP × MOOD'), findsNothing);
      mark('insight.widget', 'DONE');
      return;
    }
    expect(find.text('SLEEP × MOOD'), findsOneWidget);
    expect(find.text('Strong · 1'), findsOneWidget);
    await tester.tap(find.text('SLEEP × MOOD'));
    await drain(tester);
    final loc = AppLocalizations.of(
      tester.element(find.byType(BrainInsightsScreen)),
    )!;
    expect(
      find.textContaining(loc.brainInsightDetailStats(5, '1.00')),
      findsOneWidget,
    );
    expect(find.textContaining('Jun 1, 2026'), findsOneWidget);
    expect(find.textContaining('Jun 5, 2026'), findsOneWidget);
    expect(find.textContaining('Correlation, not causation'), findsOneWidget);
    mark('insight.widget', 'DONE');
  }

  testWidgets(
    'actual capture survives reopen and corrected mood recomputes insight UI',
    (tester) async {
      try {
        tester.view.physicalSize = const Size(1200, 7000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (var i = 0; i < 4; i++) {
          await capture(
            tester,
            firstDay.add(Duration(days: i)),
            'sleep ${i + 5}h; mood ${i + 1}',
            2,
          );
        }
        await expectRows(tester, days: 4);
        await showInsights(tester, strong: false);
        await capture(
          tester,
          firstDay.add(const Duration(days: 4)),
          'sleep 9h; mood 5',
          2,
        );
        await expectRows(tester, days: 5);
        await showInsights(tester, strong: true);
        final initial = await tester.runAsync(
          () => ioStage(
            'insight.view-snapshot',
            () => container!.read(brainCrossMetricInsightsProvider.future),
          ),
        );
        expect(initial!.insights, hasLength(1));
        expect(initial.insights.single.n, 5);
        expect(initial.insights.single.r, closeTo(1, 1e-12));
        expect(initial.insights.single.verdict, CorrelationVerdict.strong);
        expect(initial.insights.single.firstDay, firstDay);
        expect(
          initial.insights.single.lastDay,
          firstDay.add(const Duration(days: 4)),
        );
        await reopen(tester);
        await expectRows(tester, days: 5);
        await showInsights(tester, strong: true);
        expect(Hive.box(captureEventsBoxName).length, 5);

        // A real UI correction replaces this day's Brain value, not a direct seed
        // or fake insight. These synthetic values now fall below the insight threshold.
        await capture(
          tester,
          firstDay.add(const Duration(days: 4)),
          'mood 1',
          1,
        );
        await expectRows(tester, days: 5, correctedMood: true);
        await showInsights(tester, strong: false);
        await reopen(tester);
        await expectRows(tester, days: 5, correctedMood: true);
        await showInsights(tester, strong: false);
        await tester.runAsync(() async {
          final cell = await ioStage(
            'records.corrected-mood',
            () => container!
                .read(brainRepositoryProvider)
                .cellById('mood:2026-06-05'),
          );
          expect(cell!.data['value'], 1);
        });
        expect(Hive.box(captureEventsBoxName).length, 6);
      } finally {
        await cleanupFixture(tester);
      }
    },
  );

  testWidgets(
    'five persisted days with constant sleep do not manufacture a pattern',
    (tester) async {
      try {
        tester.view.physicalSize = const Size(1200, 7000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (var i = 0; i < 5; i++) {
          await capture(
            tester,
            firstDay.add(Duration(days: i)),
            'sleep 7h; mood ${i + 1}',
            2,
          );
        }
        await reopen(tester);
        await expectRows(tester, days: 5, constantSleep: true);
        await showInsights(tester, strong: false);
        final view = await tester.runAsync(
          () => ioStage(
            'insight.view-snapshot',
            () => container!.read(brainCrossMetricInsightsProvider.future),
          ),
        );
        expect(view!.series['sleep'], [7, 7, 7, 7, 7]);
        expect(view.series['mood'], [1, 2, 3, 4, 5]);
        expect(view.insights, isEmpty);
      } finally {
        await cleanupFixture(tester);
      }
    },
  );
}
