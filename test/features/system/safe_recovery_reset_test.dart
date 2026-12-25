import 'dart:async';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications_method_channel.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/error/error_handler.dart';
import 'package:lifeos/core/error/global_error_notifier.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/system/presentation/safe_recovery_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecoveryPaths extends PathProviderPlatform {
  _RecoveryPaths(this.documents, this.cache);

  final Directory documents;
  final Directory cache;
  int documentReads = 0;
  bool fail = false;
  Completer<void>? gate;

  @override
  Future<String?> getApplicationDocumentsPath() async {
    documentReads++;
    await gate?.future;
    if (fail) throw const FileSystemException('fixture-private-path');
    return documents.path;
  }

  @override
  Future<String?> getTemporaryPath() async => cache.path;

  @override
  Future<String?> getApplicationSupportPath() async =>
      '${documents.parent.path}/support';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Directory documents;
  late Directory cache;
  late _RecoveryPaths paths;
  late PathProviderPlatform previousPaths;
  late List<File> privateFiles;
  var exits = 0;
  var erasedAtExit = false;
  const storage = FlutterSecureStorage();

  Future<void> waitUntil(bool Function() condition) async {
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) fail('fixture operation timed out');
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  }

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_fatal_reset_');
    documents = await Directory('${fixture.path}/documents').create();
    cache = await Directory('${fixture.path}/cache').create();
    privateFiles = [
      for (final name in DatabaseFileWipe.fileNames)
        await File(
          '${documents.path}/$name',
        ).writeAsString('synthetic private'),
      await File('${cache.path}/private.tmp').writeAsString('synthetic cache'),
    ];
    await File('${documents.path}/user-saved.json').writeAsString('preserve');
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'fixture-key': 'synthetic-key'});
    previousPaths = PathProviderPlatform.instance;
    paths = _RecoveryPaths(documents, cache);
    PathProviderPlatform.instance = paths;
    exits = 0;
    erasedAtExit = false;
  });

  tearDown(() async {
    if (paths.gate != null && !paths.gate!.isCompleted) paths.gate!.complete();
    await waitUntil(() => !BackupLifecycle.isWiping);
    PathProviderPlatform.instance = previousPaths;
    await fixture.delete(recursive: true);
  });

  void exitApp() {
    exits++;
    erasedAtExit = privateFiles.every((file) => !file.existsSync());
  }

  Future<AppLocalizations> mount(WidgetTester tester, String locale) async {
    tester.platformDispatcher.localeTestValue = Locale(locale);
    tester.platformDispatcher.localesTestValue = [Locale(locale)];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(SafeRecoveryScreen(onExit: exitApp));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(Scaffold)))!;
    expect(
      l10n.localeName,
      locale,
      reason: 'verify the actual mounted language',
    );
    return l10n;
  }

  Future<void> openFirst(WidgetTester tester, AppLocalizations l10n) async {
    // The dialog future and its wipe continuation must share the real IO zone.
    await tester.runAsync(
      () => tester.tap(find.text(l10n.safeRecoveryResetLocal)),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.safeRecoveryResetDialogBody), findsOneWidget);
  }

  /// Opens both steps; [word] is typed but not yet confirmed.
  Future<void> openReset(
    WidgetTester tester,
    AppLocalizations l10n, {
    String word = 'RESET',
  }) async {
    await openFirst(tester, l10n);
    await tester.runAsync(
      () => tester.tap(find.text(l10n.safeRecoveryResetDialogConfirm)),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.sysRecoveryTypeToConfirm('RESET')), findsOneWidget);
    await tester.enterText(find.byType(TextField), word);
    await tester.pump();
  }

  for (final locale in ['en', 'tr']) {
    testWidgets('$locale confirmed reset erases real files before exit', (
      tester,
    ) async {
      // This screen ends the process: reminders and the home-screen summary
      // must be gone before that (L2-013).
      var cancels = 0;
      final widgetData = <String, Object?>{'summary': 'old', 'date': 'old'};
      AwesomeNotificationsPlatform.instance =
          MethodChannelAwesomeNotifications();
      final channels = {
        const MethodChannel('awesome_notifications'): (MethodCall call) async {
          if (call.method == 'cancelAllNotifications') cancels++;
          return null;
        },
        const MethodChannel('home_widget'): (MethodCall call) async {
          if (call.method == 'saveWidgetData') {
            widgetData[call.arguments['id'] as String] = call.arguments['data'];
          }
          return true;
        },
      };
      for (final MapEntry(key: channel, value: handler) in channels.entries) {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          handler,
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            null,
          ),
        );
      }
      final l10n = await mount(tester, locale);
      await openReset(tester, l10n);
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.sysRecoveryConfirm));
        await waitUntil(() => exits != 0);
      });
      await tester.pumpAndSettle();
      expect(exits, 1);
      expect(cancels, 1);
      expect(widgetData, {'summary': null, 'date': null, 'owner': null});
      expect(erasedAtExit, isTrue);
      await tester.runAsync(() async {
        expect(await storage.readAll(), isEmpty);
        expect(await FailureJournal.getWipeState(), 'completed');
        expect(
          await File('${documents.path}/user-saved.json').readAsString(),
          'preserve',
        );
      });
      expect(tester.takeException(), isNull);
    });

    testWidgets('$locale cancel never starts erasure or exit', (tester) async {
      final l10n = await mount(tester, locale);
      await openFirst(tester, l10n);
      await tester.tap(find.text(l10n.safeRecoveryResetDialogCancel));
      await tester.pumpAndSettle();
      expect(exits, 0);
      expect(paths.documentReads, 0);
      expect(privateFiles.every((file) => file.existsSync()), isTrue);
    });

    testWidgets(
      '$locale wipe failure stays open with a generic retryable error',
      (tester) async {
        paths.fail = true;
        final l10n = await mount(tester, locale);
        await openReset(tester, l10n);
        await tester.runAsync(() async {
          await tester.tap(find.text(l10n.sysRecoveryConfirm));
          await waitUntil(() => paths.documentReads > 0 || exits > 0);
          await Future<void>.delayed(const Duration(milliseconds: 10));
        });
        await tester.pumpAndSettle();
        expect(exits, 0);
        expect(find.text(l10n.genericError), findsOneWidget);
        expect(find.textContaining('fixture-private-path'), findsNothing);
        expect(
          tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
          isNotNull,
        );
        expect(tester.takeException(), isNull);
        expect(privateFiles.every((file) => file.existsSync()), isTrue);
        await tester.runAsync(() async {
          expect(await FailureJournal.getWipeState(), 'started');
        });
        paths.fail = false;
        await openReset(tester, l10n);
        await tester.runAsync(() async {
          await tester.tap(find.text(l10n.sysRecoveryConfirm));
          await waitUntil(() => exits > 0);
        });
        await tester.pumpAndSettle();
        expect(exits, 1);
        expect(erasedAtExit, isTrue);
      },
    );
  }

  testWidgets('one confirmation, a wrong word or cancel never erases', (
    tester,
  ) async {
    final l10n = await mount(tester, 'en');
    for (final (word, button) in [
      ('reset', l10n.sysRecoveryConfirm),
      ('', l10n.sysRecoveryConfirm),
      ('RESET', l10n.sysRecoveryCancel),
    ]) {
      await openReset(tester, l10n, word: word);
      await tester.runAsync(() => tester.tap(find.text(button)));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    }
    expect(exits, 0);
    expect(paths.documentReads, 0);
    expect(privateFiles.every((file) => file.existsSync()), isTrue);
  });

  for (final (error, fatal) in [
    ('SqliteException(5): database is locked', false),
    ('SqliteException(11): sqlite database corrupt', true),
  ]) {
    test('fatal screen for "$error": $fatal', () {
      GlobalErrorNotifier.reset();
      addTearDown(GlobalErrorNotifier.reset);
      ErrorHandler.handle(StateError(error), null);
      expect(GlobalErrorNotifier.isFatalError.value, fatal);
    });
  }

  testWidgets('ordinary restart exits without deleting local data', (
    tester,
  ) async {
    final l10n = await mount(tester, 'en');
    await tester.tap(find.text(l10n.safeRecoveryRestart));
    expect(exits, 1);
    expect(paths.documentReads, 0);
    expect(privateFiles.every((file) => file.existsSync()), isTrue);
  });

  testWidgets('pending wipe blocks duplicate reset and early restart', (
    tester,
  ) async {
    await tester.runAsync(() async => paths.gate = Completer<void>());
    final l10n = await mount(tester, 'en');
    await openReset(tester, l10n);
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.sysRecoveryConfirm));
      await waitUntil(() => paths.documentReads > 0 || exits > 0);
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(exits, 0);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.runAsync(() async {
      paths.gate!.complete();
      await waitUntil(() => exits > 0);
    });
    await tester.pumpAndSettle();
    expect(exits, 1);
    expect(erasedAtExit, isTrue);
  });

  testWidgets(
    'dialog dismissal never starts a wipe and permits another attempt',
    (tester) async {
      final l10n = await mount(tester, 'en');
      await openFirst(tester, l10n);
      await tester.runAsync(() async {
        Navigator.of(tester.element(find.byType(AlertDialog))).pop();
        await Future<void>(() {});
      });
      await tester.pumpAndSettle();
      expect(exits, 0);
      expect(paths.documentReads, 0);
      await openFirst(tester, l10n);
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text(l10n.safeRecoveryResetDialogCancel));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('repeated reset presses create only one confirmation dialog', (
    tester,
  ) async {
    final l10n = await mount(tester, 'en');
    final press = tester
        .widget<OutlinedButton>(find.byType(OutlinedButton))
        .onPressed!;
    await tester.runAsync(() async {
      press();
      press();
    });
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(paths.documentReads, 0);
    await tester.tap(find.text(l10n.safeRecoveryResetDialogCancel));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(exits, 0);
  });

  for (final fail in [false, true]) {
    testWidgets('disposed pending reset handles completion (failure=$fail)', (
      tester,
    ) async {
      await tester.runAsync(() async => paths.gate = Completer<void>());
      paths.fail = fail;
      final l10n = await mount(tester, 'en');
      await openReset(tester, l10n);
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.sysRecoveryConfirm));
        await waitUntil(() => paths.documentReads > 0);
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        paths.gate!.complete();
        await waitUntil(() => !BackupLifecycle.isWiping);
      });
      await tester.pumpAndSettle();
      expect(
        exits,
        0,
        reason: 'an obsolete screen must not close its replacement',
      );
      expect(tester.takeException(), isNull);
      expect(privateFiles.every((file) => file.existsSync()), fail);
    });
  }
}
