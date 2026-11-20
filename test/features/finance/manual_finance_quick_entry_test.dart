// LIFE-UI-05: hizli islem formu kalkti; ekran sohbet gecidi + yarida kalmis
// manuel kaydi tamamlama. Gercek ManualFinanceCoordinator/FinanceEntryService,
// sifreli Hive dosyalari ve sentetik dosya SQLite. Cihaz iddiasi yok.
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

  /// Kapalı veritabanıyla gerçek servis üzerinden bekleyen (pending) kayıt
  /// üretir. Eski formun "kaydet başarısız" yolunun aynısıdır, ekransız.
  Future<ManualFinanceIntent> seedPending(
    WidgetTester tester, {
    double amount = 7,
    String type = 'expense',
    String category = 'Synthetic',
  }) async {
    final preparing = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(repository),
      ],
    );
    containers.add(preparing);
    final actual = preparing.read(financeEntryServiceProvider);
    final intent = actual.beginManual(
      type: type,
      amount: amount,
      category: category,
      date: DateTime(2026, 10, 1),
    );
    await tester.runAsync(db.close);
    await tester.runAsync(
      () => expectLater(actual.saveManual(intent), throwsA(anything)),
    );
    return intent;
  }

  testWidgets('gate has no form: chat link only, no TextField/keypad', (
    tester,
  ) async {
    await mount(tester, locale: const Locale('tr'));
    expect(find.text('Sohbette ekle'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(GridView), findsNothing);
    expect(find.text('İşlemi kaydet'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'real save failure remains pending; page restart resumes same ID',
    (tester) async {
      final intent = await seedPending(tester, amount: 7);
      final id = intent.id;
      final box = Hive.box<Map>(FinanceRepository.entriesBoxName);
      expect(ManualFinanceIntent.state(box.get(id)!), 'pending');
      expect(box.get(id)!['amount'], 7.0);
      final first = await mount(tester);
      expect(
        first.$1.read(financeEntryServiceProvider).supportsManualRecovery,
        isTrue,
        reason: 'Production DI must never use compatibility fallback',
      );
      final retry = find.byKey(ValueKey('finance-manual-resume-$id'));
      await until(tester, () => retry.hitTestable().evaluate().length == 1);
      // Gerçek sayfa yeniden denemesi kullanıcı eylemidir; otomatik deneme yok.
      await tester.tap(retry);
      await tester.pump();
      await until(
        tester,
        () =>
            retry.evaluate().length == 1 &&
            tester.widget<TextButton>(retry).onPressed != null &&
            find.byType(SnackBar).evaluate().isNotEmpty,
      );
      expect(box.keys.toList(), [id]);
      expect(ManualFinanceIntent.state(box.get(id)!), 'pending');
      expect(box.get(id)!['date'], DateTime(2026, 10, 1).toIso8601String());
      expect(
        first.$2.routerDelegate.currentConfiguration.uri.path,
        '/finance/quick-entry',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      first.$1.dispose();
      containers.remove(first.$1);
      first.$2.dispose();
      routers.remove(first.$2);
      await completeWithPumps(tester, Hive.close());
      // Reopen starts only after actual close completion.
      await tester.runAsync(() async {
        repository = FinanceRepository();
        await repository.ensureBoxOpen();
        db = AppDatabase.forTesting(NativeDatabase(file));
        await db.select(db.financeTransactions).get();
      });
      expect(
        (await tester.runAsync(() => db.select(db.financeTransactions).get()))!,
        isEmpty,
      );
      final restarted = await mount(tester);
      final resume = find.byKey(ValueKey('finance-manual-resume-$id'));
      await until(tester, () => resume.hitTestable().evaluate().length == 1);
      // Merely reopening the page must not execute the pending operation.
      expect(
        (await tester.runAsync(() => db.select(db.financeTransactions).get()))!,
        isEmpty,
      );
      await tester.tap(resume);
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
      final rows = (await tester.runAsync(
        () => db.select(db.financeTransactions).get(),
      ))!;
      expect(rows.map((row) => row.id), [id]);
      expect(rows.single.amount, 7.0);
      expect(
        ManualFinanceIntent.state(
          Hive.box<Map>(FinanceRepository.entriesBoxName).get(id)!,
        ),
        'complete',
      );
      expect(tester.takeException(), isNull);
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  testWidgets('localized pending summary is shown; no automatic write', (
    tester,
  ) async {
    final intent = await seedPending(
      tester,
      amount: 1234.5,
      category: 'Synthetic immutable',
    );
    final box = Hive.box<Map>(FinanceRepository.entriesBoxName);
    final before = jsonDecode(jsonEncode(box.get(intent.id)));
    await mount(tester, locale: const Locale('tr'));
    final resume = find.byKey(ValueKey('finance-manual-resume-${intent.id}'));
    await until(tester, () => resume.hitTestable().evaluate().length == 1);
    expect(
      find.text('1.234,50 · 01.10.2026'),
      findsOneWidget,
      reason: 'TR display uses the existing locale formatter, no currency',
    );
    expect(find.text('1234.5 · 01.10.2026'), findsNothing);
    expect(find.text('Gider · Synthetic immutable'), findsOneWidget);
    expect(find.text('Tamamlanmamış kayıtlar'), findsOneWidget);
    // Eski "ayrı yeni kayıt" düğmesi ve form yok.
    expect(
      find.byKey(const ValueKey('finance-manual-new-separate')),
      findsNothing,
    );
    expect(jsonDecode(jsonEncode(box.get(intent.id))), before);
    expect(box.keys.toList(), [intent.id]);
    expect(ManualFinanceIntent.state(box.get(intent.id)!), 'pending');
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
    final intent = await seedPending(tester, amount: 9);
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

  testWidgets('A-B transition removes A pending item before B sees the page', (
    tester,
  ) async {
    final intent = await seedPending(
      tester,
      amount: 7,
      type: 'income',
      category: 'Synthetic income',
    );
    final id = intent.id;
    final box = Hive.box<Map>(FinanceRepository.entriesBoxName);
    final a = jsonDecode(jsonEncode(box.get(id))) as Map<String, dynamic>;
    await mount(tester, locale: const Locale('tr'));
    final oldResume = find.byKey(ValueKey('finance-manual-resume-$id'));
    await until(tester, () => oldResume.evaluate().length == 1);
    expect(find.text('Gelir · Synthetic income'), findsOneWidget);
    ScopeService.setCurrentUserId('synthetic-manual-ui-B');
    // First frame matters: retained AsyncValue data must not flash A's item.
    await tester.pump();
    expect(oldResume, findsNothing);
    expect(find.text('Gelir · Synthetic income'), findsNothing);
    expect(find.text('Tamamlanmamış kayıtlar'), findsNothing);
    expect(find.text('Sohbette ekle'), findsOneWidget);
    expect(
      jsonDecode(jsonEncode(box.get(id))),
      a,
      reason: 'Scope change must not mutate or relabel the A record',
    );
    expect(box.length, 1);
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
  });
}
