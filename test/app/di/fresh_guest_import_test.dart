// L2-156 — a fresh guest imports a file as the FIRST thing they do. The app
// starts through its real start screen (BootScreen) with the real encrypted
// databases, nothing is opened by hand and no port has a stand-in: whatever
// a file of Daylio, Loop, Day One, Streaks or Monarch or a bank statement
// (table or PDF) needs must be there by then.
// Only the release of the sources is given on. All files are invented.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/di/source_file_import_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/monarch_adapter.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/sources/streaks_adapter.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_writes.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async =>
      '${root.path}/documents';
  @override
  Future<String?> getTemporaryPath() async => '${root.path}/cache';
  @override
  Future<String?> getApplicationSupportPath() async => '${root.path}/support';
}

class _IdleSubscription extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async {}
}

const _daylio =
    'full_date,date,weekday,time,mood,activities,note_title,note\n'
    '2026-12-06,6 Dec,Sunday,21:00,good,walk,,A calm day\n'
    '2026-12-05,5 Dec,Saturday,19:00,rad,,,\n'
    '2026-12-05,5 Dec,Saturday,09:00,bad,,,\n'
    'not-a-day,?,?,10:00,good,,,\n';

const _loop = 'Date,Read,\n2026-12-06,YES_MANUAL,\n2026-12-05,YES_MANUAL,\n';

const _streaks =
    'entry_date,entry_type,title,task_id\n'
    '20261203,completed_manually,Read,t-1\n'
    '20261202,completed_manually,Read,t-1\n';

final _dayOne = jsonEncode({
  'metadata': {'version': '1.0'},
  'entries': [
    {
      'uuid': 'U-1',
      'creationDate': '2026-12-05T20:15:00Z',
      'timeZone': 'UTC',
      'text': 'A quiet evening, a long walk.',
    },
    {
      'uuid': 'U-2',
      'creationDate': '2026-12-04T07:30:00Z',
      'timeZone': 'UTC',
      'text': 'Early start, fresh coffee.',
    },
  ],
});

const _statement =
    'Date,Description,Amount,Currency\n'
    '2026-12-05,MARKET,-12.50,USD\n'
    '2026-12-06,SALARY,1500.00,USD\n';

const _monarch =
    'Date,Merchant,Category,Account,Original Statement,Notes,Amount,Tags\n'
    '2026-12-05,Market,Groceries,Checking,MARKET 1,,-12.50,\n'
    '2026-12-06,Employer,Paychecks,Checking,PAYROLL,,1500.00,\n';

/// A real PDF with its text, one line per movement.
Future<Uint8List> _statementPdf() {
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Statement of the month'),
            pw.Text('05.12.2026 MARKET -12.50 USD'),
            pw.Text('06.12.2026 SALARY 1500.00 USD'),
          ],
        ),
      ),
    );
  return doc.save();
}

const _statementAnswers = {
  BankOption.sign: 'negative_out',
  BankOption.account: 'My account',
};

SourceFile _file(String name, String text, [Map<String, String>? options]) =>
    SourceFile(
      name: name,
      bytes: Uint8List.fromList(utf8.encode(text)),
      options: options ?? const {},
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late PathProviderPlatform previousPaths;
  late ProviderContainer container;

  setUp(() {
    WriteGateRuntime.resetForTest();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    BackupLifecycle.debugResetForTesting();
    DeviceIdService.debugResetCacheForTesting();
    DbInstanceGuard.reset();
    ScopeService.setCurrentUserId(null);
    root = Directory.systemTemp.createTempSync('lifeos_guest_import_');
    for (final d in ['documents', 'support', 'cache']) {
      Directory('${root.path}/$d').createSync();
    }
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
  });

  tearDown(() async {
    WriteGateRuntime.resetForTest();
    await Hive.close();
    PathProviderPlatform.instance = previousPaths;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    root.deleteSync(recursive: true);
  });

  /// The start of `main.dart` for a guest: the brain's database is opened,
  /// its overrides are given, the start screen does the rest.
  Future<void> start(WidgetTester tester) async {
    final brain = (await tester.runAsync(openEncryptedBrainDatabase))!;
    expect(brain.mode, BrainStorageMode.encrypted);
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(
          brain.db,
          mode: brain.mode,
          reopen: openEncryptedBrainDatabase,
        ),
        subscriptionServiceProvider.overrideWithValue(_IdleSubscription()),
        transferBootGateProvider.overrideWithValue(
          () async => TransferGateOutcome.proceed,
        ),
      ],
    );
    container.read(privateDataErasureProvider);
    await tester.runAsync(
      () => tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BootScreen(child: Scaffold(body: Text('ready-fixture'))),
          ),
        ),
      ),
    );
    final clock = Stopwatch()..start();
    while ((find.text('ready-fixture').evaluate().isEmpty ||
            SourceFileImports.current == null) &&
        clock.elapsed < const Duration(seconds: 60)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('ready-fixture'), findsOneWidget);
  }

  /// Runs [body] in real time while the screen is pumped (writes begun in
  /// the test's time end only then).
  Future<T> real<T>(WidgetTester tester, Future<T> Function() body) async {
    T? out;
    Object? error;
    var done = false;
    await tester.runAsync(() async {
      body().then(
        (v) {
          out = v;
          done = true;
        },
        onError: (Object e) {
          error = e;
          done = true;
        },
      );
    });
    final clock = Stopwatch()..start();
    while (!done && clock.elapsed < const Duration(seconds: 60)) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
    expect(error, isNull);
    expect(done, isTrue);
    return out as T;
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await real(tester, () async {
      await container.read(privateDataErasureProvider).closeForErasure();
    });
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  /// The way in of the start again, with the release of its sources on.
  SourceFileImport importer(AppDatabase db) {
    bindSourceFileImport(
      db,
      sources: Sources.forTest(const [
        DaylioAdapter(release: KindRelease.on),
        LoopAdapter(release: KindRelease.on),
        DayOneAdapter(release: KindRelease.on),
        StreaksAdapter(release: KindRelease.on),
        BankStatementAdapter(
          sourceId: kBankCsvSourceId,
          release: KindRelease.on,
        ),
        BankStatementAdapter(
          sourceId: kBankPdfSourceId,
          release: KindRelease.on,
        ),
        MonarchAdapter(release: KindRelease.on),
      ]),
      kinds: StoryKinds.forTest([
        MeasureKind(),
        HabitCheckKind(),
        JournalEntryKind(),
        ExpenseKind(),
      ]),
    );
    return SourceFileImports.current!;
  }

  void guestTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          await start(tester);
          await body(tester);
          await stop(tester);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });

  final files = <SourceId, SourceFile>{
    kDaylioSourceId: _file('daylio_export.csv', _daylio),
    kLoopSourceId: _file('Checkmarks.csv', _loop, {
      loopHabitOption('Read'): 'r-read',
    }),
    kDayOneSourceId: _file('Journal.json', _dayOne),
    kStreaksSourceId: _file('streaks.csv', _streaks, {
      loopHabitOption('Read'): 'r-read',
    }),
    kBankCsvSourceId: _file('statement.csv', _statement, _statementAnswers),
    // Its bytes are made in the test: a real PDF ([_statementPdf]).
    kBankPdfSourceId: _file('statement.pdf', '', _statementAnswers),
    kMonarchSourceId: _file('transactions.csv', _monarch, {
      BankOption.currency: 'USD',
    }),
  };

  test('every file source has its case here', () {
    expect(files.keys.toSet(), kFileImportSources.toSet());
  });

  guestTest('after an erasure the mood has its store again', (tester) async {
    expect(BrainStore.current, isNotNull);
    final erasure = container.read(privateDataErasureProvider);
    await real(tester, erasure.closeForErasure);
    expect(BrainStore.current, isNull);
    await real(tester, erasure.reopenAfterErasure);
    erasure.invalidatePrivateState();
    final again = BrainStore.current;
    expect(again, isNotNull);
    expect(
      await real(
        tester,
        () => again!.session.repository.cellById('mood:2026-12-06'),
      ),
      isNull,
    );
    // A renewed provider alone leaves no disposed store behind.
    container.invalidate(brainStoreProvider);
    await tester.pump();
    expect(BrainStore.current, isNot(same(again)));
    expect(BrainStore.current, isNotNull);
  });

  guestTest('the import screen\'s own way saves a mood, an expense and an '
      'income as the first thing too', (tester) async {
    final way = container.read(importApplyServiceProvider);
    final day = DateTime(2026, 12, 6);
    final r = await real(
      tester,
      () async => way.apply(
        await way.planImport([
          ImportRow(
            kind: ImportRowKind.mood,
            date: day,
            sourceLine: 1,
            mood: 4,
            note: 'A calm day',
          ),
          ImportRow(
            kind: ImportRowKind.financeExpense,
            date: day,
            sourceLine: 2,
            amount: 12.5,
            category: 'Food',
          ),
          ImportRow(
            kind: ImportRowKind.financeIncome,
            date: day,
            sourceLine: 3,
            amount: 100,
          ),
        ]),
      ),
    );
    expect((r.written, r.skippedDuplicates, r.skippedNoTarget), (3, 0, 0));
    final mood = await real(
      tester,
      () => container.read(moodBrainControllerProvider).entryFor(day),
    );
    expect((mood?.mood, mood?.note), (4, 'A calm day'));
    final db = container.read(appDatabaseProvider);
    expect(
      await real(tester, () => db.select(db.financeTransactions).get()),
      hasLength(2),
    );
  });

  for (final MapEntry(key: id, value: given) in files.entries) {
    guestTest('$id: the first thing a fresh guest does saves two records and '
        'takes them back', (tester) async {
      final db = container.read(appDatabaseProvider);
      final way = importer(db);
      final file = id != kBankPdfSourceId
          ? given
          : SourceFile(
              name: given.name,
              bytes: await real(tester, _statementPdf),
              options: given.options,
            );
      await real(tester, () async {
        if (id != kLoopSourceId && id != kStreaksSourceId) return;
        final at = DateTime.utc(2026, 11, 1);
        await RoutineWrites(db).createRoutine(
          OwnerAtWrite.now(),
          RoutinesCompanion.insert(
            id: 'r-read',
            moduleType: 'life',
            name: 'Read',
            frequency: 'daily',
            createdAt: at,
            updatedAt: at,
          ),
        );
      });
      final p = await real(tester, () => way.preview(id, file));
      expect(p.error, isNull);
      expect(p.toAdd, 2);
      final s = await real(tester, () => way.save(p));
      expect(
        (s.saved, s.notSaved),
        (2, 0),
        reason: [
          for (final i in s.batch.items) '${i.state} ${i.note} ${i.refusal}',
        ].join(', '),
      );
      if (id == kDaylioSourceId) {
        // Where the mood screen reads it.
        final day = await real(
          tester,
          () => container
              .read(moodBrainControllerProvider)
              .entryFor(DateTime(2026, 12, 6)),
        );
        expect((day?.mood, day?.note), (4, 'A calm day'));
      }
      final u = await real(tester, () => way.undo(s));
      expect(u?.undone, 2);
    });
  }
}
