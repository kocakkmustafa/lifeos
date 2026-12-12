import 'dart:async';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// Pause a real completed local IO or real repository read. No fake apply/sinks.
class _Gate {
  bool enabled = false;
  final entered = Completer<void>();
  final release = Completer<void>();
  Future<void> pause() async {
    if (!enabled) return;
    enabled = false;
    entered.complete();
    await release.future;
  }

  void finish() {
    if (!release.isCompleted) release.complete();
  }
}

class _Health extends DailyEntryRepository {
  final gate = _Gate();
  @override
  Future<DailyEntry> addEntry(DailyEntry entry) async {
    final saved = await super.addEntry(entry);
    await gate.pause();
    return saved;
  }
}

class _Finance extends FinanceRepository {
  final gate = _Gate();
  @override
  Future<DailyFinanceEntry> addEntry(DailyFinanceEntry entry) async {
    final saved = await super.addEntry(entry);
    await gate.pause();
    return saved;
  }

  // AD-06: a captured expense commits its Hive row as a durable pending
  // intent; pause right after that commit, before the Drift sink.
  @override
  Future<void> prepareManual(
    ManualFinanceIntent intent,
    FinanceEntryWriteToken token,
  ) async {
    await super.prepareManual(intent, token);
    await gate.pause();
  }
}

class _Brain extends DriftBrainRepository {
  _Brain(super.db);
  final gate = _Gate();
  @override
  Future<Cell?> cellById(String id) async {
    final value = await super.cellById(id);
    await gate.pause();
    return value;
  }
}

class _ModelBoundary extends LocalAiServiceStub {
  final gate = _Gate();
  List<double> output = const [];
  @override
  Future<List<double>> embed(String text) async {
    await gate.pause();
    return output; // Controlled async output, not real model/provider acceptance.
  }
}

void main() {
  final day = DateTime(2026, 7, 19);
  late Directory fixture;
  late _Health health;
  late _Finance finance;
  late BrainDatabase brainDb;
  late AppDatabase appDb;
  late _Brain brain;
  late _ModelBoundary model;
  late BrainStore store;
  late ProviderContainer container;
  WidgetTester? owner;
  setUp(() async {
    ScopeService.setCurrentUserId('capture-user-a');
    fixture = await Directory.systemTemp.createTemp('lifeos_capture_owner_');
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (i) => (i * 13 + 7) % 256));
    health = _Health();
    finance = _Finance();
    await health.ensureBoxOpen();
    await finance.ensureBoxOpen();
    await EncryptedBoxOpener.open(captureEventsBoxName);
    brainDb = BrainDatabase(NativeDatabase.memory());
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    brain = _Brain(brainDb);
    model = _ModelBoundary();
    store = BrainStore(
      repository: brain,
      index: DriftSemanticIndex(brainDb),
      erase: brainDb.eraseAll,
    );
    container = ProviderContainer(
      overrides: [
        todayDateProvider.overrideWith((ref) => day),
        currencySymbolProvider.overrideWith((ref) async => r'$'),
        currencyCodeProvider.overrideWith((ref) async => 'TRY'),
        dailyEntryRepositoryProvider.overrideWithValue(health),
        financeRepoProvider.overrideWithValue(finance),
        appDatabaseProvider.overrideWithValue(appDb),
        brainStoreProvider.overrideWith((ref) {
          ref.onDispose(store.dispose);
          return store;
        }),
        localAiServiceProvider.overrideWithValue(model),
      ],
    );
    // quickCaptureApplyProvider, _RiverpodSinks, BrainService, Mood controller,
    // finance dual writer and generation-bound BrainSession are production DI.
  });
  tearDown(() async {
    Future<void> close() async {
      for (final g in [health.gate, finance.gate, brain.gate, model.gate]) {
        g.finish();
      }
      await Future<void>.delayed(const Duration(milliseconds: 30));
      container.dispose();
      await store.close();
      await brainDb.close();
      await appDb.close();
      await Hive.close();
      EncryptedBoxOpener.debugCipherProvider = null;
      ScopeService.setCurrentUserId(null);
      await fixture.delete(recursive: true);
    }

    if (owner != null) {
      await owner!.runAsync(close);
    } else {
      await close();
    }
    owner = null;
  });
  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
  }

  Future<void> mount(WidgetTester tester) async {
    owner = tester;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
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

  Future<void> submit(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    final field = tester.widget<TextField>(find.byType(TextField));
    await tester.runAsync(() async {
      field.onSubmitted!(text);
    });
    await tester.pumpAndSettle();
  }

  Future<void> approve(WidgetTester tester, [int count = 1]) async {
    await tester.tap(find.text('Add $count entries'));
    await tester.pumpAndSettle();
  }

  Future<void> entered(WidgetTester tester, _Gate gate) async {
    await tester.runAsync(
      () => gate.entered.future.timeout(const Duration(seconds: 5)),
    );
  }

  String draft(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;
  void noLateFeedback(WidgetTester tester) {
    expect(Hive.box(captureEventsBoxName).length, 0);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    expect(draft(tester), isEmpty);
    expect(tester.takeException(), isNull);
  }

  for (final transition in ['sign-out', 'a-to-b', 'a-to-b-to-a']) {
    testWidgets('pending confirmation is revoked on $transition', (
      tester,
    ) async {
      await mount(tester);
      await submit(tester, 'water 500 ml');
      // Same synchronous scope signal emitted by LifeOSApp's auth listener.
      // No live Supabase session/provider acceptance is inferred.
      ScopeService.setCurrentUserId(
        transition == 'sign-out' ? null : 'capture-user-b',
      );
      if (transition == 'a-to-b-to-a') {
        ScopeService.setCurrentUserId('capture-user-a');
      }
      await drain(tester);
      if (find.byType(CaptureConfirmSheet).evaluate().isNotEmpty) {
        await approve(tester);
        await drain(tester);
      }
      expect(health.listEntriesByDate(day), isEmpty);
      expect(await brain.cellCount(), 0);
      expect(find.byType(CaptureConfirmSheet), findsNothing);
      noLateFeedback(tester);
    });
  }

  testWidgets(
    'owner change after real health commit stops bridge and late UI',
    (tester) async {
      health.gate.enabled = true;
      await mount(tester);
      await submit(tester, 'water 500 ml');
      await approve(tester);
      await entered(tester, health.gate);
      ScopeService.setCurrentUserId('capture-user-b');
      health.gate.finish();
      await drain(tester);
      // Already committed device-local data is intentionally retained on
      // sign-out, under the OLD owner's key (LIFE-246: health journal is
      // account-scoped, so the new owner cannot read it).
      expect(health.listEntriesByDate(day), isEmpty);
      expect(
        Hive.box<Map>(
          'health_daily_entries',
        ).keys.where((k) => k.toString().startsWith('capture-user-a::')).single,
        isNotNull,
      );
      expect(await brain.cellCount(), 0);
      noLateFeedback(tester);
      await submit(tester, 'caffeine 2');
      await approve(tester);
      await drain(tester);
      expect((await brain.cellById('caffeine:2026-07-19'))!.data['value'], 2);
      expect(Hive.box(captureEventsBoxName).length, 1);
    },
  );

  testWidgets('owner change during real Brain read stops subsequent upsert', (
    tester,
  ) async {
    brain.gate.enabled = true;
    await mount(tester);
    await submit(tester, 'caffeine 1');
    await approve(tester);
    await entered(tester, brain.gate);
    ScopeService.setCurrentUserId('capture-user-b');
    brain.gate.finish();
    await drain(tester);
    expect(await brain.cellCount(), 0);
    noLateFeedback(tester);
  });

  testWidgets(
    'owner change during controlled model completion stops index and next entry',
    (tester) async {
      model.gate.enabled = true;
      model.output = const [1, 0, 0];
      await mount(tester);
      await submit(tester, 'water 500 ml; mood 4');
      await approve(tester, 2);
      await entered(tester, model.gate);
      ScopeService.setCurrentUserId('capture-user-b');
      model.gate.finish();
      await drain(tester);
      expect(
        health.listEntriesByDate(day),
        isEmpty,
      ); // LIFE-246: yeni hesap göremez
      expect(
        Hive.box<Map>(
          'health_daily_entries',
        ).keys.where((k) => k.toString().startsWith('capture-user-a::')),
        hasLength(1),
      );
      expect((await brain.cellById('water:2026-07-19'))!.data['value'], 500);
      expect(await brain.cellById('mood:2026-07-19'), isNull);
      noLateFeedback(tester);
    },
  );

  testWidgets(
    'owner change after real finance Hive commit stops Drift and bridge',
    (tester) async {
      finance.gate.enabled = true;
      await mount(tester);
      await submit(tester, 'coffee 45 tl');
      await approve(tester);
      await entered(tester, finance.gate);
      ScopeService.setCurrentUserId('capture-user-b');
      finance.gate.finish();
      await drain(tester);
      // A's committed Hive row stays A's: invisible to B, intact for A.
      expect(finance.listEntriesByDate(day), isEmpty);
      ScopeService.setCurrentUserId('capture-user-a');
      expect(finance.listEntriesByDate(day), hasLength(1));
      ScopeService.setCurrentUserId('capture-user-b');
      expect(await appDb.select(appDb.financeTransactions).get(), isEmpty);
      expect(
        await brain.cellById('spending:acct:capture-user-a:2026-07-19'),
        isNull,
      );
      noLateFeedback(tester);
    },
  );
  testWidgets('owner change during real mood read stops its upsert', (
    tester,
  ) async {
    brain.gate.enabled = true;
    await mount(tester);
    await submit(tester, 'mood 4');
    await approve(tester);
    await entered(tester, brain.gate);
    ScopeService.setCurrentUserId('capture-user-b');
    brain.gate.finish();
    await drain(tester);
    expect(await DriftSemanticIndex(brainDb).size(), 0);
    expect(await brain.cellById('mood:2026-07-19'), isNull);
    noLateFeedback(tester);
  });

  testWidgets(
    'old completion cannot unlock or clear a new owner confirmation',
    (tester) async {
      health.gate.enabled = true;
      await mount(tester);
      await submit(tester, 'water 500 ml');
      await approve(tester);
      await entered(tester, health.gate);
      ScopeService.setCurrentUserId('capture-user-b');
      await drain(tester);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      await submit(tester, 'caffeine 2');
      health.gate.finish();
      await drain(tester);
      expect(find.byType(CaptureConfirmSheet), findsOneWidget);
      expect(draft(tester), 'caffeine 2');
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(await brain.cellCount(), 0);
      expect(Hive.box(captureEventsBoxName).length, 0);
      await tester.tap(find.text('Cancel'));
      await drain(tester);
      expect(draft(tester), 'caffeine 2');
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
