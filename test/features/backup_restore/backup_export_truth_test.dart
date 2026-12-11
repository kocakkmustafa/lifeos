import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

const _scopeNotice = {
  'en':
      'Includes tracker categories, tracker entries, tracker plans, journal entries and deletion records only. Module databases and other app data are not included. This is not a complete LifeOS backup.',
  'tr':
      'Yalnızca takip kategorileri, takip kayıtları, takip planları, günlük girişleri ve silinme kayıtlarını içerir. Modül veritabanları ve uygulamanın diğer verileri dahil değildir. Bu, eksiksiz bir LifeOS yedeği değildir.',
};
const _localNotice = {
  'en':
      'The exported JSON file is not encrypted. It is saved inside LifeOS on this device; this screen does not share files or transfer them to iCloud or Google Drive. Uninstalling the app or losing the device can remove this copy.',
  'tr':
      "Aktarılan JSON dosyası şifrelenmez. Bu cihazda LifeOS içinde saklanır; bu ekran dosya paylaşmaz, iCloud veya Google Drive'a aktarım yapmaz. Uygulamayı kaldırmak veya cihazı kaybetmek bu kopyayı silebilir.",
};

class _BackupPaths extends PathProviderPlatform {
  _BackupPaths(this.documents);

  final String documents;
  int documentCalls = 0;
  Object? failure;

  @override
  Future<String?> getApplicationDocumentsPath() async {
    documentCalls++;
    if (failure != null) throw failure!;
    return documents;
  }
}

void _textFits(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);
  final widget = tester.widget<Text>(finder);
  expect(widget.maxLines, isNull);
  expect(widget.overflow, isNot(TextOverflow.ellipsis));
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(paragraph.didExceedMaxLines, isFalse);
  final painter =
      TextPainter(
        text: paragraph.text,
        textAlign: paragraph.textAlign,
        textDirection: paragraph.textDirection,
        textScaler: paragraph.textScaler,
        locale: paragraph.locale,
        strutStyle: paragraph.strutStyle,
        textWidthBasis: paragraph.textWidthBasis,
        textHeightBehavior: paragraph.textHeightBehavior,
      )..layout(
        minWidth: paragraph.constraints.minWidth,
        maxWidth: paragraph.constraints.maxWidth,
      );
  expect(paragraph.size.height + .1, greaterThanOrEqualTo(painter.height));
  for (final line in painter.computeLineMetrics()) {
    expect(line.width, lessThanOrEqualTo(paragraph.size.width + .1));
  }
  painter.dispose();
}

void main() {
  late Directory fixture;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  late _BackupPaths paths;
  late ProviderContainer container;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_r49_widget_');
    documents = await Directory('${fixture.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    paths = _BackupPaths(documents.path);
    PathProviderPlatform.instance = paths;
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('r49-fixture');
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = '${fixture.path}/fake-home';
    await Directory(HiveService.debugBackupHomeDirectory!).create();
    await HiveService.writeTracker('r49-t', {
      'id': 'r49-t',
      'name': 'Şeker 🌙',
      'unit': 'puan',
    });
    await HiveService.writeTrackerEntry('r49-e', {
      'id': 'r49-e',
      'trackerId': 'r49-t',
      'value': 51,
    });
    container = ProviderContainer();
    await container.read(backupRestoreControllerProvider.future);
  });

  tearDown(() async {
    container.dispose();
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    PathProviderPlatform.instance = previousPaths;
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    required String language,
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const BackupRestoreScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(
      tester.element(find.byType(BackupRestoreScreen)),
    )!;
  }

  Future<void> export(WidgetTester tester, AppLocalizations l10n) async {
    final button = find.text(l10n.backupExportToFile);
    await tester.ensureVisible(button);
    // Start the real file-writing callback in the real-async zone too, not
    // only the waiter. Otherwise Hive IO continuations remain in fake time.
    await tester.runAsync(() => tester.tap(button));
    // The controller clears isBusy before its awaited error-log write. Wait
    // for the actual screen callback's snackbar, not only that earlier state.
    for (var attempt = 0; attempt < 200; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
      final state = container
          .read(backupRestoreControllerProvider)
          .requireValue;
      if (!state.isBusy && find.byType(SnackBar).evaluate().isNotEmpty) {
        await tester.pumpAndSettle();
        return;
      }
    }
    throw TestFailure('export screen callback did not finish');
  }

  Future<void> clearSnackbars(WidgetTester tester) async {
    ScaffoldMessenger.of(
      tester.element(find.byType(BackupRestoreScreen)),
    ).clearSnackBars();
    await tester.pumpAndSettle();
  }

  Finder snackbar(String text) =>
      find.descendant(of: find.byType(SnackBar), matching: find.text(text));

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '$language full backup screen $width x$scale discloses limits',
          (tester) async {
            final l10n = await pump(
              tester,
              language: language,
              width: width,
              scale: scale,
            );
            expect(
              l10n.settingsRowBackupSub,
              language == 'en' ? 'Local partial backup' : 'Kısmi yerel yedek',
            );
            final scope = find.text(_scopeNotice[language]!);
            final local = find.text(_localNotice[language]!);
            _textFits(tester, scope);
            _textFits(tester, local);
            final button = find.text(l10n.backupExportToFile);
            expect(
              tester.getTopLeft(scope).dy,
              lessThan(tester.getTopLeft(button).dy),
            );
            expect(
              tester.getTopLeft(local).dy,
              lessThan(tester.getTopLeft(button).dy),
            );
            await tester.ensureVisible(button);
            _textFits(tester, button);
            // Keep the real restore surface in the layout test; never invoke it.
            final previewButton = find.text(l10n.backupLoadPreview);
            await tester.scrollUntilVisible(
              previewButton,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            _textFits(tester, previewButton);
            _textFits(tester, find.text(l10n.backupModeReplace));
            expect(tester.takeException(), isNull);
            expect(paths.documentCalls, 0);
            expect(HiveService.readTrackerEntries().single['value'], 51);
          },
        );
      }
    }

    testWidgets(
      '$language real successful export then failure shows no stale success',
      (tester) async {
        // This independently reproduces the snackbar bug before mobile support
        // exists: real unchanged macOS path selection, entirely in fixture HOME.
        HiveService.debugBackupOperatingSystem = 'macos';
        final l10n = await pump(tester, language: language);
        await export(tester, l10n);
        final successful = container
            .read(backupRestoreControllerProvider)
            .requireValue;
        expect(successful.error, isNull);
        expect(successful.lastExportPath, isNotNull);
        expect(
          await tester.runAsync(
            () => File(successful.lastExportPath!).exists(),
          ),
          isTrue,
        );
        expect(
          snackbar(l10n.backupExportedTo(successful.lastExportPath!)),
          findsOneWidget,
        );
        await clearSnackbars(tester);
        HiveService.debugBackupHomeDirectory = '';
        await export(tester, l10n);
        final failed = container
            .read(backupRestoreControllerProvider)
            .requireValue;
        expect(failed.error!.detail, contains('Export not supported'));
        expect(failed.lastExportPath, successful.lastExportPath);
        expect(failed.lastExportAtEpochMs, successful.lastExportAtEpochMs);
        expect(
          snackbar(l10n.backupExportedTo(successful.lastExportPath!)),
          findsNothing,
        );
        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          HiveService.readScopedMeta()['lastBackupPath'],
          successful.lastExportPath,
        );
        expect(paths.documentCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '$language first failed export has no success or last-path metadata',
      (tester) async {
        HiveService.debugBackupOperatingSystem = 'macos';
        HiveService.debugBackupHomeDirectory = '';
        final l10n = await pump(tester, language: language);
        await export(tester, l10n);
        final failed = container
            .read(backupRestoreControllerProvider)
            .requireValue;
        expect(failed.error!.detail, contains('Export not supported'));
        expect(failed.lastExportPath, isNull);
        expect(failed.lastExportAtEpochMs, isNull);
        expect(HiveService.readScopedMeta()['lastBackupPath'], isNull);
        expect(HiveService.readScopedMeta()['lastBackupAtEpochMs'], isNull);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    for (final os in ['ios', 'android']) {
      testWidgets(
        '$language $os actual mobile export then path failure retains only history',
        (tester) async {
          HiveService.debugBackupOperatingSystem = os;
          final l10n = await pump(tester, language: language);
          await export(tester, l10n);
          final successful = container
              .read(backupRestoreControllerProvider)
              .requireValue;
          expect(successful.error, isNull);
          expect(
            successful.lastExportPath,
            startsWith('${documents.path}/lifeos_backups/'),
          );
          final bytes = await tester.runAsync(
            () => File(successful.lastExportPath!).readAsString(),
          );
          final data = (jsonDecode(bytes!) as Map)['data'] as Map;
          expect((data['entries'] as List).single['value'], 51);
          expect(paths.documentCalls, 1);
          expect(HiveService.debugBackupExportDirectory, isNull);
          await clearSnackbars(tester);
          paths.failure = StateError('fixture-path-failed');
          await export(tester, l10n);
          final failed = container
              .read(backupRestoreControllerProvider)
              .requireValue;
          expect(failed.error!.detail, contains('fixture-path-failed'));
          expect(failed.lastExportPath, successful.lastExportPath);
          expect(failed.lastExportAtEpochMs, successful.lastExportAtEpochMs);
          expect(
            snackbar(l10n.backupExportedTo(successful.lastExportPath!)),
            findsNothing,
          );
          expect(find.byType(SnackBar), findsOneWidget);
          expect(paths.documentCalls, 2);
          expect(
            await tester.runAsync(
              () => File(successful.lastExportPath!).readAsString(),
            ),
            bytes,
          );
          expect(HiveService.readTrackerEntries().single['value'], 51);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
