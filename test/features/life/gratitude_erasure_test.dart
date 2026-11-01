import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _journalChannel = MethodChannel(
  'plugins.it_nomads.com/flutter_secure_storage',
);

class _JournalPlatform {
  final values = <String, String>{};
  bool failDelete = false;
  bool ignoreDelete = false;
  bool failRead = false;
  bool failWrite = false;
  String? gatedMethod;
  Completer<void>? entered;
  Completer<void>? release;
  int reads = 0;
  int writes = 0;

  Future<Object?> handle(MethodCall call) async {
    final args = call.arguments as Map;
    final key = args['key'] as String?;
    final captured = values[key];
    if (call.method == gatedMethod && !entered!.isCompleted) {
      entered!.complete();
      await release!.future;
    }
    switch (call.method) {
      case 'write':
        if (failWrite) throw PlatformException(code: 'fixture-write-failure');
        writes++;
        values[key!] = args['value'] as String;
        return null;
      case 'read':
        if (failRead) throw PlatformException(code: 'fixture-read-failure');
        reads++;
        return captured;
      case 'containsKey':
        return values.containsKey(key);
      case 'delete':
        if (failDelete) throw PlatformException(code: 'fixture-delete-failure');
        if (!ignoreDelete) values.remove(key);
        return null;
      case 'readAll':
        return Map.of(values);
      case 'deleteAll':
        values.clear();
        return null;
      default:
        throw UnsupportedError('Unexpected fixture storage method');
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Directory cache;
  late _JournalPlatform platform;
  late ProviderContainer container;
  late AccountDeletionService deletion;
  late String day;
  bool failHive = false;
  int hivePassCalls = 0;

  String key(int line, [String? date]) => 'gratitude_${date ?? day}_l$line';
  bool isJournal(String key) => key.startsWith('gratitude_');

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp(
      'lifeos_gratitude_erasure_',
    );
    cache = await Directory('${fixture.path}/cache').create();
    platform = _JournalPlatform();
    failHive = false;
    hivePassCalls = 0;
    AccountErasureUi.resetForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_journalChannel, platform.handle);
    day = DateTime.now().toIso8601String().substring(0, 10);
    platform.values.addAll({
      key(1): 'current private journal',
      key(2, '2020-01-01'): 'old private journal',
      key(3, '2030-01-01'): 'future dated journal',
      'lifeos_hive_cipher': 'unrelated synthetic key',
      'not_gratitude_2020-01-01_l1': 'unrelated namespace',
    });
    SharedPreferences.setMockInitialValues({
      key(1): 'stale current plaintext',
      key(2): 'current legacy plaintext',
      key(3, '2021-01-01'): 'old legacy plaintext',
      'appearance': 'dark',
    });
    ScopeService.setCurrentUserId('user-a');
    container = ProviderContainer(
      overrides: [
        accountDeletionServiceProvider.overrideWith((ref) {
          return AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => [
              for (final provider in ProviderId.values)
                ProviderDeletionReceipt(
                  provider: provider,
                  localDenyDurable: true,
                  runtimeDenied: true,
                  secureBytesRemoved: true,
                  bindingRemoved: true,
                  retryFrom: ProviderDeletionPhase.complete,
                ),
            ],
            closeDatabase: () async {},
            deleteDatabaseFiles: (_) async => 0,
            resetEncryptionKeys: () async {},
            deleteSyncKeys: (_) async {},
            clearWidget: () async {},
            cancelNotifications: () async {},
            wipeHiveScope: (_) async {
              hivePassCalls++;
              if (failHive) throw StateError('fixture Hive unavailable');
            },
          );
        }),
      ],
    );
    deletion = container.read(accountDeletionServiceProvider);
  });

  tearDown(() async {
    if (platform.release != null && !platform.release!.isCompleted) {
      platform.release!.complete();
    }
    container.dispose();
    ScopeService.setCurrentUserId(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_journalChannel, null);
    await fixture.delete(recursive: true);
  });

  Future<void> expectErased() async {
    expect(platform.values.keys.where(isJournal), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().where(isJournal), isEmpty);
  }

  // Full-device recovery is explicit and confined to the synthetic root.
  Future<void> fullDeviceWipeFixture() => SecureWipeService.wipeAllData(
    documentsDir: fixture,
    tempDir: cache,
    supportDir: Directory('${fixture.path}/support'),
  );

  // INTERNAL JOURNAL MODULE CONTRACT: use the real draining boundary and real
  // targeted store. Full-device recovery's storage.deleteAll intentionally
  // bypasses targeted delete faults, so it cannot prove these module oracles.
  Future<void> eraseJournalInsideProductionBarrier() =>
      BackupLifecycle.wipe(() => const GratitudeJournalStore().deleteAll());

  Future<void> mount(WidgetTester tester, String language) async {
    tester.view.physicalSize = const Size(800, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(),
          home: const GratitudeJournalScreen(),
        ),
      ),
    );
    await tester.runAsync(() async => Future<void>(() {}));
    await tester.pumpAndSettle();
    expect(
      AppLocalizations.of(
        tester.element(find.byType(GratitudeJournalScreen)),
      )!.localeName,
      language,
    );
  }

  List<String> texts(WidgetTester tester) => tester
      .widgetList<TextField>(find.byType(TextField))
      .map((field) => field.controller!.text)
      .toList();

  for (final owner in <String?>['user-a', null]) {
    test(
      'internal journal barrier clears every date and preserves unrelated keys '
      '(scope=$owner)',
      () async {
        ScopeService.setCurrentUserId(owner);
        await eraseJournalInsideProductionBarrier();
        await expectErased();
        expect(
          platform.values['lifeos_hive_cipher'],
          'unrelated synthetic key',
        );
        expect(
          platform.values['not_gratitude_2020-01-01_l1'],
          'unrelated namespace',
        );
        expect(
          (await SharedPreferences.getInstance()).getString('appearance'),
          'dark',
        );
      },
    );
  }

  for (final owner in <String?>['user-a', null]) {
    for (final accountCommand in [false, true]) {
      test('unavailable owner purge preserves journal before any Hive fault '
          '(owner=$owner, account=$accountCommand)', () async {
        failHive = true;
        final values = Map<String, String>.of(platform.values);
        final prefs = await SharedPreferences.getInstance();
        final beforePrefs = {for (final k in prefs.getKeys()) k: prefs.get(k)};
        final beforeUi = AccountErasureUi.state.value;
        final revision = BackupLifecycle.erasureRevision;
        await expectLater(
          accountCommand
              ? deletion.deleteAccountAndWipe(documentsDir: fixture)
              : deletion.wipeLocalDevice(userId: owner, documentsDir: fixture),
          throwsA(isA<AccountOwnerPurgeUnavailable>()),
        );
        expect(platform.values, values);
        expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, beforePrefs);
        expect(AccountErasureUi.state.value, same(beforeUi));
        expect(BackupLifecycle.erasureRevision, revision);
        expect(hivePassCalls, 0);
      });
    }
  }

  for (final mode in ['throws', 'silently retained']) {
    test(
      'internal journal barrier verifies delete failures and readback ($mode)',
      () async {
        platform.failDelete = mode == 'throws';
        platform.ignoreDelete = mode == 'silently retained';
        await expectLater(
          eraseJournalInsideProductionBarrier(),
          throwsA(
            mode == 'throws' ? isA<PlatformException>() : isA<StateError>(),
          ),
        );
        expect(platform.values.keys.where(isJournal), isNotEmpty);
      },
    );
  }

  test(
    'corruption recovery also removes legacy plaintext journal entries',
    () async {
      await SecureWipeService.wipeAllData(
        documentsDir: fixture,
        tempDir: cache,
        supportDir: Directory('${fixture.path}/support'),
      );
      await expectErased();
    },
  );

  for (final language in ['en', 'tr']) {
    testWidgets(
      '$language full-device recovery prevents fresh-screen resurrection',
      (tester) async {
        await tester.runAsync(fullDeviceWipeFixture);
        await mount(tester, language);
        expect(texts(tester), ['', '', '']);
        await tester.runAsync(expectErased);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$language full-device recovery clears the live journal draft',
      (tester) async {
        await mount(tester, language);
        expect(texts(tester), [
          'current private journal',
          'current legacy plaintext',
          '',
        ]);
        await tester.enterText(
          find.byType(TextField).at(2),
          'unsaved private draft',
        );
        await tester.runAsync(fullDeviceWipeFixture);
        await tester.pumpAndSettle();
        expect(texts(tester), ['', '', '']);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final language in ['en', 'tr']) {
    for (final accountCommand in [false, true]) {
      testWidgets('$language unavailable owner purge preserves mounted journal '
          'and unsaved draft (account=$accountCommand)', (tester) async {
        await mount(tester, language);
        await tester.enterText(
          find.byType(TextField).at(2),
          'unsaved private draft',
        );
        final values = Map<String, String>.of(platform.values);
        final prefs = await SharedPreferences.getInstance();
        final beforePrefs = {for (final k in prefs.getKeys()) k: prefs.get(k)};
        final beforeUi = AccountErasureUi.state.value;
        final revision = BackupLifecycle.erasureRevision;
        await tester.runAsync(
          () => expectLater(
            accountCommand
                ? deletion.deleteAccountAndWipe(documentsDir: fixture)
                : deletion.wipeLocalDevice(
                    userId: 'user-a',
                    documentsDir: fixture,
                  ),
            throwsA(isA<AccountOwnerPurgeUnavailable>()),
          ),
        );
        await tester.pumpAndSettle();
        expect(texts(tester), [
          'current private journal',
          'current legacy plaintext',
          'unsaved private draft',
        ]);
        expect(platform.values, values);
        expect({for (final k in prefs.getKeys()) k: prefs.get(k)}, beforePrefs);
        expect(AccountErasureUi.state.value, same(beforeUi));
        expect(BackupLifecycle.erasureRevision, revision);
        expect(hivePassCalls, 0);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'normal migration preserves newer secure content and normal save persists',
    (tester) async {
      await mount(tester, 'en');
      expect(texts(tester), [
        'current private journal',
        'current legacy plaintext',
        '',
      ]);
      await tester.runAsync(() async {
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(key(1)), isNull);
        expect(prefs.getString(key(2)), isNull);
        expect(prefs.getString(key(3, '2021-01-01')), 'old legacy plaintext');
      });
      await tester.enterText(
        find.byType(TextField).at(0),
        '  new private journal  ',
      );
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.runAsync(() async => Future<void>(() {}));
      await tester.pumpAndSettle();
      expect(platform.values[key(1)], 'new private journal');
      expect(platform.values[key(2)], 'current legacy plaintext');
      expect(platform.values[key(3)], '');
      expect(BackupLifecycle.isWiping, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  for (final stage in ['read', 'migration', 'write']) {
    test(
      'full-device recovery drains pending journal $stage and prevents resurrection',
      () async {
        platform.gatedMethod = stage == 'read' ? 'read' : 'write';
        platform.entered = Completer<void>();
        platform.release = Completer<void>();
        if (stage == 'migration') platform.values.remove(key(1));
        const store = GratitudeJournalStore();
        final pending = stage == 'write'
            ? store.writeDay(day, [
                'late private 1',
                'late private 2',
                'late private 3',
              ])
            : store.readDay(day);
        final rejected = expectLater(
          pending,
          throwsA(isA<BackupOperationCancelled>()),
        );
        await platform.entered!.future;
        var wipeCompleted = false;
        final wiping = fullDeviceWipeFixture().then(
          (_) => wipeCompleted = true,
        );
        try {
          await Future<void>(() {});
          expect(BackupLifecycle.isWiping, isTrue);
          expect(wipeCompleted, isFalse);
          await expectLater(
            store.writeDay(day, ['', '', '']),
            throwsA(isA<BackupOperationCancelled>()),
          );
        } finally {
          platform.release!.complete();
          await rejected;
          await wiping;
        }
        await expectErased();
      },
    );
  }

  test('direct erasure without the draining boundary is rejected', () async {
    await expectLater(
      const GratitudeJournalStore().deleteAll(),
      throwsA(isA<StateError>()),
    );
    expect(platform.values.keys.where(isJournal), isNotEmpty);
  });

  testWidgets(
    'read failure cannot enable an empty overwrite and supports retry',
    (tester) async {
      platform.failRead = true;
      await mount(tester, 'en');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .every((field) => field.enabled == false),
        isTrue,
      );
      expect(platform.values[key(1)], 'current private journal');
      final l10n = AppLocalizations.of(
        tester.element(find.byType(GratitudeJournalScreen)),
      )!;
      expect(find.text(l10n.genericError), findsOneWidget);
      platform.failRead = false;
      await tester.tap(find.text(l10n.retry));
      await tester.runAsync(() async => Future<void>(() {}));
      await tester.pumpAndSettle();
      expect(texts(tester), [
        'current private journal',
        'current legacy plaintext',
        '',
      ]);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'save failure reports no success and retains the editable draft',
    (tester) async {
      await mount(tester, 'en');
      await tester.enterText(find.byType(TextField).at(0), 'new draft');
      platform.failWrite = true;
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.runAsync(() async => Future<void>(() {}));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(GratitudeJournalScreen)),
      )!;
      expect(find.text(l10n.genericError), findsOneWidget);
      expect(find.text(l10n.lifeGratitudeSaved), findsNothing);
      expect(texts(tester).first, 'new draft');
      expect(platform.values[key(1)], 'current private journal');
      expect(tester.takeException(), isNull);
    },
  );

  for (final phase in ['read', 'save']) {
    testWidgets('disposed journal safely finishes a pending $phase', (
      tester,
    ) async {
      if (phase == 'save') await mount(tester, 'en');
      await tester.runAsync(() async {
        platform.gatedMethod = phase == 'read' ? 'read' : 'write';
        platform.entered = Completer<void>();
        platform.release = Completer<void>();
      });
      final previousWrites = platform.writes;
      if (phase == 'read') {
        await mount(tester, 'en');
      } else {
        await tester.enterText(
          find.byType(TextField).at(0),
          'keep saving after leaving',
        );
        await tester.ensureVisible(find.byType(FilledButton));
        await tester.tap(find.byType(FilledButton));
        await tester.pump();
      }
      expect(platform.entered!.isCompleted, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        platform.release!.complete();
        await Future<void>(() {});
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (phase == 'read') {
        expect(platform.reads, 3);
      } else {
        expect(platform.writes - previousWrites, 3);
        expect(platform.values[key(1)], 'keep saving after leaving');
      }
    });
  }
}
