// PREPARED / UNRUN. Actual quick-entry pointer interactions + production DI,
// encrypted Hive files and unencrypted synthetic file SQLite. No device claim.
import 'dart:async' show unawaited;
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  void phase(String value) =>
      debugPrintSynchronously('MANUAL_UI_DIAGNOSTIC:$value');

  late Directory directory;
  late File file;
  late AppDatabase db;
  late FinanceRepository repository;
  final containers = <ProviderContainer>[];
  final routers = <GoRouter>[];
  final cipher = HiveAesCipher(List.generate(32, (i) => 31 - i));

  setUp(() async {
    phase('await-site-2');
    directory = await Directory.systemTemp.createTemp('lifeos_manual_ui_');
    phase('await-site-3');
    Hive.init((await Directory('${directory.path}/hive').create()).path);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    phase('await-site-5');
    await EncryptedBoxOpener.registerExternallyEncrypted([
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
    ]);
    ScopeService.setCurrentUserId('synthetic-manual-ui-A');
    repository = FinanceRepository();
    phase('await-site-12');
    await repository.ensureBoxOpen();
    file = File('${directory.path}/manual.sqlite');
    db = AppDatabase.forTesting(NativeDatabase(file));
    phase('await-site-15');
    await db.select(db.financeTransactions).get();
  });

  tearDown(() async {
    for (final container in containers) {
      container.dispose();
    }
    for (final router in routers) {
      router.dispose();
    }
    containers.clear();
    routers.clear();
    phase('await-site-27');
    await db.close();
    phase('await-site-28');
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    phase('await-site-31');
    if (await directory.exists()) await directory.delete(recursive: true);
  });

  Future<void> until(WidgetTester tester, bool Function() predicate) async {
    // Drive actual file IO and rendered frames; bounded, no pumpAndSettle.
    for (var i = 0; i < 100 && !predicate(); i++) {
      phase('await-site-92');
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      phase('await-site-95');
      await tester.pump(const Duration(milliseconds: 25));
    }
    phase('await-site-97');
    expect(predicate(), isTrue, reason: 'Bounded real IO/UI condition');
  }

  Future<void> completeWithPumps(WidgetTester tester, Future<void> work) async {
    var completed = false;
    Object? failure;
    StackTrace? failureStack;
    phase('observed-future:start');
    // UI writes create Hive's queue tails in the fake zone. Observe close in
    // that zone and advance both queues; awaiting it inside runAsync stalls
    // late listeners on those tails even when the write already completed.
    unawaited(
      work.then<void>(
        (_) {
          phase('observed-future:complete');
          completed = true;
        },
        onError: (Object error, StackTrace stack) {
          phase('observed-future:error');
          failure = error;
          failureStack = stack;
          completed = true;
        },
      ),
    );
    await until(tester, () => completed);
    if (failure != null) {
      Error.throwWithStackTrace(failure!, failureStack!);
    }
  }

  Future<(ProviderContainer, GoRouter)> mount(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    addTearDown(() async {
      phase('await-site-39');
      await tester.pumpWidget(const SizedBox.shrink());
      for (final container in containers) {
        container.dispose();
      }
      for (final router in routers) {
        router.dispose();
      }
      containers.clear();
      routers.clear();
      // Finish Hive close before postTest leaves the fake clock and before
      // global cleanup can delete this fixture's own temporary directory.
      await completeWithPumps(tester, Hive.close());
    });
    // Same explicit synthetic layout as the existing quick-entry fixtures.
    // This is a host widget viewport, not physical-device/render acceptance.
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(repository),
        currencySymbolProvider.overrideWith((_) async => r'$'),
        financeTodayDateProvider.overrideWith((_) => DateTime(2026, 10, 1)),
        todayTransactionsProvider.overrideWith(
          (_) async => const <FinanceTransactionData>[],
        ),
      ],
    );
    containers.add(container);
    final router = GoRouter(
      initialLocation: '/finance/quick-entry',
      routes: [
        GoRoute(
          path: '/finance',
          builder: (_, _) =>
              const Scaffold(body: Text('Synthetic finance destination')),
        ),
        GoRoute(
          path: '/finance/quick-entry',
          builder: (_, _) => const FinanceQuickEntryScreen(),
        ),
      ],
    );
    routers.add(router);
    phase('await-site-74');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: locale,
          routerConfig: router,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    phase('await-site-85');
    await tester.pump();
    return (container, router);
  }

  testWidgets(
    'real save failure remains pending; page restart resumes same ID',
    (tester) async {
      phase('await-site-103');
      await tester.runAsync(db.close);
      phase('await-site-104');
      final first = await mount(tester);
      phase('await-site-105');
      expect(
        first.$1.read(financeEntryServiceProvider).supportsManualRecovery,
        isTrue,
        reason: 'Production DI must never use compatibility fallback',
      );
      final keypad = find.descendant(
        of: find.byType(GridView).last,
        matching: find.text('7'),
      );
      phase('await-site-114');
      expect(keypad.hitTestable(), findsOneWidget);
      phase('await-site-115');
      await tester.tap(keypad);
      phase('await-site-116');
      await tester.pump();
      final saveLabel = AppLocalizations.of(
        tester.element(find.byType(FinanceQuickEntryScreen)),
      )!.financeQuickSaveButton;
      phase('await-site-120');
      expect(find.text(saveLabel).hitTestable(), findsOneWidget);
      phase('await-site-121');
      await tester.tap(find.text(saveLabel));
      phase('await-site-122');
      await until(
        tester,
        () =>
            Hive.box<Map>(FinanceRepository.entriesBoxName).length == 1 &&
            find.byType(SnackBar).evaluate().isNotEmpty &&
            find
                .byKey(const ValueKey('finance-manual-new-separate'))
                .evaluate()
                .isNotEmpty,
      );
      final box = Hive.box<Map>(FinanceRepository.entriesBoxName);
      final id = box.keys.single as String;
      phase('await-site-134');
      expect(ManualFinanceIntent.state(box.get(id)!), 'pending');
      phase('await-site-135');
      expect(box.get(id)!['amount'], 7.0);
      phase('await-site-136');
      expect(
        first.$2.routerDelegate.currentConfiguration.uri.path,
        '/finance/quick-entry',
      );
      phase('await-site-140');
      expect(find.byType(FinanceQuickEntryScreen), findsOneWidget);
      // Pending form truth: real taps cannot change the visible draft while
      // retry still refers to the immutable original amount/type/category.
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FinanceQuickEntryScreen)),
      )!;
      final keyEight = find.descendant(
        of: find.byType(GridView).last,
        matching: find.text('8'),
      );
      phase('await-site-150');
      await tester.tap(keyEight);
      phase('await-site-151');
      await tester.tap(find.text(l10n.financeQuickSegmentIncome));
      phase('await-site-152');
      await tester.tap(find.text(l10n.financeCategoryFood));
      phase('await-site-153');
      await tester.pump();
      phase('await-site-154');
      expect(find.text('78'), findsNothing);
      phase('await-site-155');
      expect(find.text('7'), findsNWidgets(2));
      phase('await-site-156');
      expect(box.get(id)!['amount'], 7.0);
      phase('await-site-157');
      expect(box.get(id)!['type'], 'expense');
      phase('await-site-158');
      expect(box.get(id)!['category'], l10n.financeCategoryGroceries);
      first.$1.read(financeTodayDateProvider.notifier).state = DateTime(
        2026,
        11,
        2,
      );
      phase('await-site-164');
      await tester.pump();
      phase('await-site-165');
      expect(find.text('October 1, 2026'), findsOneWidget);
      phase('await-site-166');
      expect(find.text('November 2, 2026'), findsNothing);
      phase('await-site-167');
      expect(box.get(id)!['date'], DateTime(2026, 10, 1).toIso8601String());
      final income = find.ancestor(
        of: find.text(l10n.financeQuickSegmentIncome),
        matching: find.byType(GestureDetector),
      );
      phase('await-site-172');
      expect(income, findsOneWidget);
      phase('await-site-173');
      expect(tester.widget<GestureDetector>(income).onTap, isNull);
      // Real page save/retry targets remain user actions; no automatic retry.
      final retry = find.byKey(ValueKey('finance-manual-resume-$id'));
      phase('await-site-176');
      await until(tester, () => retry.hitTestable().evaluate().length == 1);
      phase('await-site-177');
      await tester.tap(retry);
      phase('await-site-178');
      await tester.pump();
      phase('await-site-179');
      await until(
        tester,
        () =>
            retry.evaluate().length == 1 &&
            tester.widget<TextButton>(retry).onPressed != null,
      );
      phase('await-site-185');
      expect(box.keys.toList(), [id]);
      phase('await-site-186');
      expect(ManualFinanceIntent.state(box.get(id)!), 'pending');
      phase('await-site-187');
      expect(
        first.$2.routerDelegate.currentConfiguration.uri.path,
        '/finance/quick-entry',
      );
      phase('await-site-191');
      await tester.pumpWidget(const SizedBox.shrink());
      first.$1.dispose();
      containers.remove(first.$1);
      first.$2.dispose();
      routers.remove(first.$2);
      phase('await-site-196');
      phase('await-site-197');
      await completeWithPumps(tester, Hive.close());
      // Reopen starts only after actual close completion. A failed bounded
      // close does not start a reopen callback during directory cleanup.
      await tester.runAsync(() async {
        repository = FinanceRepository();
        phase('await-site-199');
        await repository.ensureBoxOpen();
        db = AppDatabase.forTesting(NativeDatabase(file));
        phase('await-site-201');
        await db.select(db.financeTransactions).get();
      });
      phase('await-site-203');
      expect(
        (await tester.runAsync(() => db.select(db.financeTransactions).get()))!,
        isEmpty,
      );
      phase('await-site-207');
      final restarted = await mount(tester);
      final resume = find.byKey(ValueKey('finance-manual-resume-$id'));
      phase('await-site-209');
      await until(tester, () => resume.hitTestable().evaluate().length == 1);
      // Merely reopening the page must not execute the pending operation.
      phase('await-site-211');
      expect(
        (await tester.runAsync(() => db.select(db.financeTransactions).get()))!,
        isEmpty,
      );
      phase('await-site-215');
      await tester.tap(resume);
      phase('await-site-216');
      await until(
        tester,
        () =>
            restarted.$2.routerDelegate.currentConfiguration.uri.path ==
                '/finance' &&
            find
                .byType(FinanceQuickEntryScreen, skipOffstage: false)
                .evaluate()
                .isEmpty &&
            find
                    .text('Synthetic finance destination')
                    .hitTestable()
                    .evaluate()
                    .length ==
                1,
      );
      phase('await-site-232');
      final rows = (await tester.runAsync(
        () => db.select(db.financeTransactions).get(),
      ))!;
      phase('await-site-235');
      expect(rows.map((row) => row.id), [id]);
      phase('await-site-236');
      expect(rows.single.amount, 7.0);
      phase('await-site-237');
      expect(
        ManualFinanceIntent.state(
          Hive.box<Map>(FinanceRepository.entriesBoxName).get(id)!,
        ),
        'complete',
      );
      phase('await-site-243');
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  testWidgets('localized pending summary and explicit new keep original row', (
    tester,
  ) async {
    final preparing = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(repository),
      ],
    );
    containers.add(preparing);
    final actual = preparing.read(financeEntryServiceProvider);
    final intent = actual.beginManual(
      type: 'expense',
      amount: 1234.5,
      category: 'Synthetic immutable',
      date: DateTime(2026, 10, 1),
    );
    await tester.runAsync(db.close);
    await tester.runAsync(
      () => expectLater(actual.saveManual(intent), throwsA(anything)),
    );
    final box = Hive.box<Map>(FinanceRepository.entriesBoxName);
    final before = jsonDecode(jsonEncode(box.get(intent.id)));
    final current = await mount(tester, locale: const Locale('tr'));
    final resume = find.byKey(ValueKey('finance-manual-resume-${intent.id}'));
    await until(tester, () => resume.hitTestable().evaluate().length == 1);
    expect(
      find.text('1.234,50 · 01.10.2026'),
      findsOneWidget,
      reason: 'TR display uses the existing locale formatter, no currency',
    );
    expect(find.text('1234.5 · 01.10.2026'), findsNothing);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(FinanceQuickEntryScreen)),
    )!;
    expect(
      l10n.financeManualPendingNotice,
      'Önceki bir kayıt tamamlanmamış olabilir. Bu kayda devam edin veya '
      'ayrı bir kayıt başlatmak için “Finans · Yeni işlem” seçeneğini seçin.',
    );
    expect(find.text(l10n.financeManualPendingNotice), findsOneWidget);
    final separate = find.byKey(const ValueKey('finance-manual-new-separate'));
    expect(separate.hitTestable(), findsOneWidget);
    expect(tester.widget<TextButton>(separate).onPressed, isNotNull);
    expect(
      find.descendant(
        of: separate,
        matching: find.text(l10n.financeTopBarNewEntry),
      ),
      findsOneWidget,
    );
    await tester.tap(separate);
    await tester.pump();
    expect(
      current.$2.routerDelegate.currentConfiguration.uri.path,
      '/finance/quick-entry',
    );
    expect(jsonDecode(jsonEncode(box.get(intent.id))), before);
    expect(box.keys.toList(), [intent.id]);
    expect(ManualFinanceIntent.state(box.get(intent.id)!), 'pending');
    expect(
      find.text('0'),
      findsNWidgets(2),
      reason: 'Explicit New resets the form without replacing the intent',
    );
    final eight = find.descendant(
      of: find.byType(GridView).last,
      matching: find.text('8'),
    );
    expect(eight.hitTestable(), findsOneWidget);
    await tester.tap(eight);
    await tester.pump();
    expect(find.text('8'), findsNWidgets(2));
    expect(jsonDecode(jsonEncode(box.get(intent.id))), before);
    expect(box.length, 1, reason: 'A new draft is not an automatic new UUID');
    expect(
      (await tester.runAsync(() async {
        final read = AppDatabase.forTesting(NativeDatabase(file));
        try {
          return await read.select(read.financeTransactions).get();
        } finally {
          await read.close();
        }
      }))!,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('B opening actual page cannot see/replay pending A intent', (
    tester,
  ) async {
    // Setup uses actual coordinator + closed real DB; no fake persistence.
    final preparing = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(repository),
      ],
    );
    containers.add(preparing);
    final actual = preparing.read(financeEntryServiceProvider);
    final intent = actual.beginManual(
      type: 'expense',
      amount: 9,
      category: 'Synthetic',
      date: DateTime(2026, 10, 1),
    );
    await tester.runAsync(db.close);
    await tester.runAsync(
      () => expectLater(actual.saveManual(intent), throwsA(anything)),
    );
    ScopeService.setCurrentUserId('synthetic-manual-ui-B');
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase(file));
      await db.select(db.financeTransactions).get();
    });
    final second = await mount(tester);
    // This future was created while the real page built in the fake zone.
    await completeWithPumps(
      tester,
      second.$1.read(manualFinancePendingProvider.future).then<void>((_) {}),
    );
    await tester.pump();
    expect(
      find.byKey(ValueKey('finance-manual-resume-${intent.id}')),
      findsNothing,
    );
    expect(
      (await tester.runAsync(() => db.select(db.financeTransactions).get()))!,
      isEmpty,
    );
    expect(
      ManualFinanceIntent.state(
        Hive.box<Map>(FinanceRepository.entriesBoxName).get(intent.id)!,
      ),
      'pending',
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'pre-put key failure offers explicit new entry without auto write',
    (tester) async {
      await tester.runAsync(Hive.close);
      repository = FinanceRepository();
      EncryptedBoxOpener.debugCipherProvider = () async => null;
      final current = await mount(tester);
      final keySeven = find.descendant(
        of: find.byType(GridView).last,
        matching: find.text('7'),
      );
      await tester.tap(keySeven);
      await tester.pump();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FinanceQuickEntryScreen)),
      )!;
      await tester.tap(find.text(l10n.financeQuickSaveButton));
      final abandon = find.byKey(const ValueKey('finance-manual-new-separate'));
      await until(
        tester,
        () =>
            abandon.hitTestable().evaluate().length == 1 &&
            tester.widget<TextButton>(abandon).onPressed != null &&
            find.byType(SnackBar).evaluate().isNotEmpty,
      );
      EncryptedBoxOpener.debugCipherProvider = () async => cipher;
      phase('key-restored-open:start');
      await completeWithPumps(tester, repository.ensureBoxOpen());
      phase('key-restored-open:complete');
      expect(Hive.box<Map>(FinanceRepository.entriesBoxName).isEmpty, isTrue);
      expect(
        (await tester.runAsync(() => db.select(db.financeTransactions).get()))!,
        isEmpty,
      );
      // This explicit user action abandons only the in-memory handle. It must
      // neither silently retry with another UUID nor delete/relabel any row.
      await tester.tap(abandon);
      await tester.pump();
      final keyEight = find.descendant(
        of: find.byType(GridView).last,
        matching: find.text('8'),
      );
      await tester.tap(keyEight);
      await tester.pump();
      expect(find.text('78'), findsNothing);
      expect(find.text('8'), findsNWidgets(2));
      expect(
        find.byKey(const ValueKey('finance-manual-new-separate')),
        findsNothing,
      );
      expect(
        current.$2.routerDelegate.currentConfiguration.uri.path,
        '/finance/quick-entry',
      );
      expect(Hive.box<Map>(FinanceRepository.entriesBoxName).isEmpty, isTrue);
      expect(
        (await tester.runAsync(() => db.select(db.financeTransactions).get()))!,
        isEmpty,
        reason: 'Only a later explicit Save may start a new intent',
      );
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  testWidgets(
    'A-B transition removes old handle and private recovery before new draft',
    (tester) async {
      await tester.runAsync(db.close);
      await mount(tester);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FinanceQuickEntryScreen)),
      )!;
      await tester.tap(find.text(l10n.financeQuickSegmentIncome));
      await tester.tap(find.text(l10n.financeCategoryFood));
      final seven = find.descendant(
        of: find.byType(GridView).last,
        matching: find.text('7'),
      );
      await tester.tap(seven);
      await tester.pump();
      await tester.tap(find.text(l10n.financeQuickSaveButton));
      final separate = find.byKey(
        const ValueKey('finance-manual-new-separate'),
      );
      await until(
        tester,
        () =>
            separate.evaluate().length == 1 &&
            tester.widget<TextButton>(separate).onPressed != null &&
            Hive.box<Map>(FinanceRepository.entriesBoxName).length == 1,
      );
      final box = Hive.box<Map>(FinanceRepository.entriesBoxName);
      final id = box.keys.single as String;
      final a = jsonDecode(jsonEncode(box.get(id))) as Map<String, dynamic>;
      expect(a['amount'], 7.0);
      expect(a['type'], 'income');
      expect(a['category'], l10n.financeCategoryFood);
      final oldResume = find.byKey(ValueKey('finance-manual-resume-$id'));
      await until(tester, () => oldResume.evaluate().length == 1);
      ScopeService.setCurrentUserId('synthetic-manual-ui-B');
      // First frame matters: retained AsyncValue data must not flash A's item.
      await tester.pump();
      expect(oldResume, findsNothing);
      expect(
        separate,
        findsNothing,
        reason: 'A handle action must disappear rather than retarget to B',
      );
      expect(
        find.text(
          '${l10n.financeQuickSegmentIncome} · '
          '${l10n.financeCategoryFood}',
        ),
        findsNothing,
      );
      expect(
        find.text('7'),
        findsOneWidget,
        reason: 'Only the keypad key remains',
      );
      expect(
        find.text('0'),
        findsNWidgets(2),
        reason: 'B amount starts at zero',
      );
      final expense = tester
          .element(find.text(l10n.financeQuickSegmentExpense))
          .findAncestorWidgetOfExactType<AnimatedContainer>()!;
      expect(
        (expense.decoration as BoxDecoration).color,
        isNot(Colors.transparent),
      );
      final groceries = tester
          .element(find.text(l10n.financeCategoryGroceries))
          .findAncestorWidgetOfExactType<Container>()!;
      final food = tester
          .element(find.text(l10n.financeCategoryFood))
          .findAncestorWidgetOfExactType<Container>()!;
      expect(
        (groceries.decoration as BoxDecoration).color,
        isNot(Colors.transparent),
      );
      expect((food.decoration as BoxDecoration).color, Colors.transparent);
      final nine = find.descendant(
        of: find.byType(GridView).last,
        matching: find.text('9'),
      );
      expect(nine.hitTestable(), findsOneWidget);
      await tester.tap(nine);
      await tester.pump();
      expect(find.text('9'), findsNWidgets(2));
      expect(find.text('79'), findsNothing);
      expect(
        jsonDecode(jsonEncode(box.get(id))),
        a,
        reason: 'Scope reset/new B draft must not mutate or relabel A record',
      );
      expect(box.length, 1, reason: 'A B draft is not an automatic new intent');
      expect(
        (await tester.runAsync(() async {
          // The existing closed connection remains closed; inspect through a new
          // real file reader without resuming either scope's pending intent.
          final read = AppDatabase.forTesting(NativeDatabase(file));
          try {
            return await read.select(read.financeTransactions).get();
          } finally {
            await read.close();
          }
        }))!,
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
