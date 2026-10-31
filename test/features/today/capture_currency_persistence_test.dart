import 'dart:io';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// Actual profile read, CaptureBar, modal, apply service, finance dual writer,
// encrypted fixture Hive and SQLite/BrainStore. No parser/profile/apply/sink
// result override. Only storage handles and selected date are fixture-owned.
void main() {
  final day = DateTime(2026, 7, 19);
  late Directory fixture;
  late AppDatabase appDb;
  late BrainDatabase brainDb;
  late DriftBrainRepository brain;
  late BrainStore store;
  late FinanceRepository finance;
  late DailyEntryRepository health;
  late ProviderContainer container;
  WidgetTester? owner;

  Future<void> until(WidgetTester tester, bool Function() ready) async {
    for (var i = 0; i < 80; i++) {
      if (ready()) return;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.takeException(), isNull);
    }
    fail('Owned capture stage did not complete within bounded pumps');
  }

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp(
      'lifeos_currency_contract_',
    );
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256));
    finance = FinanceRepository();
    health = DailyEntryRepository();
    await finance.ensureBoxOpen().timeout(const Duration(seconds: 8));
    await health.ensureBoxOpen().timeout(const Duration(seconds: 8));
    await EncryptedBoxOpener.open(
      captureEventsBoxName,
    ).timeout(const Duration(seconds: 8));
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    await appDb
        .into(appDb.userProfiles)
        .insert(
          UserProfilesCompanion.insert(
            id: 'synthetic-currency-user',
            createdAt: day,
            updatedAt: day,
            name: 'Synthetic fixture',
            age: 30,
            gender: 'unspecified',
            heightCm: 170,
            weightKg: 70,
          ),
        );
    await appDb
        .into(appDb.financeProfiles)
        .insert(
          FinanceProfilesCompanion.insert(
            userId: 'synthetic-currency-user',
            ownerRef: const Value('guest'),
            monthlyIncome: 0,
            monthlyFixedExpense: 0,
            riskProfile: 'low',
            currency: const Value('EUR'),
            createdAt: day,
            updatedAt: day,
          ),
        );
    brainDb = BrainDatabase(NativeDatabase.memory());
    brain = DriftBrainRepository(brainDb);
    store = BrainStore(
      repository: brain,
      index: DriftSemanticIndex(brainDb),
      erase: brainDb.eraseAll,
    );
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(appDb),
        brainStoreProvider.overrideWithValue(store),
        financeRepoProvider.overrideWithValue(finance),
        dailyEntryRepositoryProvider.overrideWithValue(health),
        todayDateProvider.overrideWith((ref) => day),
      ],
    );
  });

  void cleanupMark(String step, String state, {Object? error}) {
    // ignore: avoid_print
    print(
      'LIFEOS_CAPTURE_CLEANUP=${jsonEncode({'step': step, 'state': state, 'binding_active': owner?.binding.inTest, 'error': error?.toString()})}',
    );
  }

  Future<void> closeFixture() async {
    final tester = owner;
    cleanupMark('unmount', 'BEGIN');
    if (tester != null) await tester.pumpWidget(const SizedBox.shrink());
    cleanupMark('unmount', 'DONE');
    cleanupMark('container.dispose', 'BEGIN');
    container.dispose();
    cleanupMark('container.dispose', 'DONE');
    Future<void> close() async {
      try {
        cleanupMark('store.close', 'BEGIN');
        await store.close().timeout(const Duration(seconds: 8));
        cleanupMark('store.close', 'DONE');
      } finally {
        try {
          cleanupMark('brainDb.close', 'BEGIN');
          await brainDb.close().timeout(const Duration(seconds: 8));
          cleanupMark('brainDb.close', 'DONE');
        } finally {
          try {
            cleanupMark('appDb.close', 'BEGIN');
            await appDb.close().timeout(const Duration(seconds: 8));
            cleanupMark('appDb.close', 'DONE');
          } finally {
            cleanupMark('Hive.close', 'BEGIN');
            await Hive.close().timeout(const Duration(seconds: 8));
            cleanupMark('Hive.close', 'DONE');
          }
        }
      }
    }

    // Observe the actual close Future while allowing fake-zone Hive callbacks
    // to run; cleanup is conditional on its successful terminal completion.
    if (tester == null) {
      await close();
    } else {
      var done = false;
      Object? error;
      StackTrace? stack;
      late Future<void> closing;
      await tester.runAsync(() async {
        closing = close().then(
          (_) {
            done = true;
          },
          onError: (Object e, StackTrace s) {
            error = e;
            stack = s;
            done = true;
          },
        );
      });
      await until(tester, () => done);
      await tester.runAsync(() => closing);
      if (error != null) Error.throwWithStackTrace(error!, stack!);
    }
    cleanupMark('actual-close-future', 'DONE');
    EncryptedBoxOpener.debugCipherProvider = null;
    cleanupMark('fixture.delete', 'BEGIN');
    if (tester == null) {
      await fixture.delete(recursive: true).timeout(const Duration(seconds: 8));
    } else {
      Object? deleteError;
      StackTrace? deleteStack;
      await tester.runAsync(() async {
        try {
          await fixture
              .delete(recursive: true)
              .timeout(const Duration(seconds: 8));
        } catch (error, stack) {
          deleteError = error;
          deleteStack = stack;
        }
      });
      if (deleteError != null) {
        cleanupMark('fixture.delete', 'FAIL', error: deleteError);
        Error.throwWithStackTrace(deleteError!, deleteStack!);
      }
    }
    cleanupMark('fixture.delete', 'DONE');
    owner = null;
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

  Future<void> submit(WidgetTester tester, String raw) async {
    await tester.enterText(find.byType(TextField), raw);
    final field = tester.widget<TextField>(find.byType(TextField));
    await tester.runAsync(() async {
      field.onSubmitted!(raw);
    });
    await until(
      tester,
      () => find.byType(CaptureConfirmSheet).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
  }

  Future<void> approve(WidgetTester tester, int count) async {
    await tester.tap(find.text('Add $count entries'));
    await until(
      tester,
      () =>
          find.byType(CaptureConfirmSheet).evaluate().isEmpty &&
          tester.widget<TextField>(find.byType(TextField)).enabled == true,
    );
  }

  testWidgets(
    'unsupported water and USD mismatch remain visible, never stored',
    (tester) async {
      try {
        await mount(tester);
        await submit(
          tester,
          'water 12 oz; coffee 10 USD; income 7 EUR; water 500 ml; coffee 20',
        );
        expect(find.byIcon(Icons.block), findsNWidgets(2));
        expect(find.text('"water 12 oz"'), findsOneWidget);
        expect(find.text('"coffee 10 USD"'), findsOneWidget);
        expect(find.text('Expense · €10'), findsNothing);
        expect(find.text('Income · €7'), findsOneWidget);
        expect(find.text('Expense · €20'), findsOneWidget);
        expect(finance.listEntriesByDate(day), isEmpty);
        expect(health.listEntriesByDate(day), isEmpty);
        expect(await tester.runAsync(() => brain.cellCount()), 0);
        await tester.tap(find.text('"coffee 10 USD"'));
        await tester.pump();
        // F1.3: the low-confidence "coffee 20" price reading starts
        // unselected; the user adds it explicitly.
        expect(find.text('Add 2 entries'), findsOneWidget);
        await tester.tap(find.text('Expense · €20'));
        await tester.pump();
        expect(find.text('Add 3 entries'), findsOneWidget);
        await approve(tester, 3);
        final entries = finance.listEntriesByDate(day);
        expect(entries.map((e) => e.amount).toList()..sort(), [7, 20]);
        final transactions = await tester.runAsync(
          () => appDb.select(appDb.financeTransactions).get(),
        );
        expect(transactions!.map((t) => t.amount).toList()..sort(), [7, 20]);
        expect(
          transactions.map((t) => t.id).toSet(),
          entries.map((e) => e.id).toSet(),
        );
        expect(entries.any((e) => e.note == 'coffee 10 USD'), isFalse);
        expect(health.listEntriesByDate(day).single.value, 500);
        expect(health.listEntriesByDate(day).single.unit, 'ml');
        expect(
          (await tester.runAsync(
            () => brain.cellById('water:2026-07-19'),
          ))!.data['value'],
          500,
        );
        expect(
          (await tester.runAsync(
            () => brain.cellById('spending:guest:2026-07-19'),
          ))!.data['value'],
          20,
        );
        expect(Hive.box(captureEventsBoxName).getAt(0)['unknown'], 2);
        expect(Hive.box(captureEventsBoxName).getAt(0)['written'], 3);
        expect(tester.takeException(), isNull);
      } finally {
        await closeFixture();
      }
    },
  );

  testWidgets('currency changed after preview prevents all finance writes', (
    tester,
  ) async {
    try {
      await mount(tester);
      await submit(tester, 'coffee 10 EUR');
      expect(find.text('Expense · €10'), findsOneWidget);
      await tester.runAsync(() async {
        await appDb
            .update(appDb.financeProfiles)
            .write(const FinanceProfilesCompanion(currency: Value('USD')));
      });
      await approve(tester, 1);
      expect(finance.listEntriesByDate(day), isEmpty);
      expect(
        await tester.runAsync(
          () => appDb.select(appDb.financeTransactions).get(),
        ),
        isEmpty,
      );
      expect(await tester.runAsync(() => brain.cellCount()), 0);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'coffee 10 EUR',
      );
      expect(Hive.box(captureEventsBoxName).length, 0);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(CaptureBar)),
      )!;
      expect(find.text(l10n.todayCaptureBeforeWriteError), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      expect(tester.takeException(), isNull);
    } finally {
      await closeFixture();
    }
  });

  testWidgets('mixed currency change aborts before every sink and retains retry', (
    tester,
  ) async {
    try {
      const raw = 'coffee 10 EUR; water 500 ml';
      await mount(tester);
      await submit(tester, raw);
      expect(find.text('Expense · €10'), findsOneWidget);
      expect(find.text('Water · 500 ml'), findsOneWidget);
      await tester.runAsync(() async {
        await appDb
            .update(appDb.financeProfiles)
            .write(const FinanceProfilesCompanion(currency: Value('USD')));
      });
      await approve(tester, 2);
      expect(finance.listEntriesByDate(day), isEmpty);
      expect(health.listEntriesByDate(day), isEmpty);
      expect(Hive.box<Map>(FinanceRepository.entriesBoxName).length, 0);
      expect(Hive.box<Map>(DailyEntryRepository.boxName).length, 0);
      expect(Hive.box(captureEventsBoxName).length, 0);
      expect(
        await tester.runAsync(
          () => appDb.select(appDb.financeTransactions).get(),
        ),
        isEmpty,
      );
      expect(await tester.runAsync(() => brain.cellCount()), 0);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        raw,
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(CaptureBar)),
      )!;
      expect(find.text(l10n.todayCaptureBeforeWriteError), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Restore only the actual profile, then retry the identical retained draft.
      // No fake profile answer or manual provider invalidation hides stale state.
      await tester.runAsync(() async {
        await appDb
            .update(appDb.financeProfiles)
            .write(const FinanceProfilesCompanion(currency: Value('EUR')));
      });
      await submit(tester, raw);
      expect(find.text('Expense · €10'), findsOneWidget);
      expect(find.text('Add 2 entries'), findsOneWidget);
      expect(finance.listEntriesByDate(day), isEmpty);
      expect(health.listEntriesByDate(day), isEmpty);
      await approve(tester, 2);
      expect(finance.listEntriesByDate(day).single.amount, 10);
      expect(health.listEntriesByDate(day).single.value, 500);
      expect(
        (await tester.runAsync(
          () => appDb.select(appDb.financeTransactions).get(),
        ))!.single.amount,
        10,
      );
      expect(
        (await tester.runAsync(
          () => brain.cellById('water:2026-07-19'),
        ))!.data['value'],
        500,
      );
      expect(
        (await tester.runAsync(
          () => brain.cellById('spending:guest:2026-07-19'),
        ))!.data['value'],
        10,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(Hive.box(captureEventsBoxName).getAt(0)['written'], 2);
      expect(tester.takeException(), isNull);
    } finally {
      await closeFixture();
    }
  });
}
