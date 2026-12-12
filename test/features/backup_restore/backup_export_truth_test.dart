import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

// LIFE-142 PR3: the screen no longer writes a plain JSON file. These tests
// lock what the screen now says and offers: a pointer to the encrypted
// transfer file, no export button, and the (unchanged) restore surface.
class _NoLegacyFiles implements LegacyBackupGateway {
  const _NoLegacyFiles();
  @override
  Future<LegacyBackupSummary> scan() async => LegacyBackupSummary.none;
  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) async {}
}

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
    container = ProviderContainer(
      overrides: [
        legacyBackupGatewayProvider.overrideWithValue(const _NoLegacyFiles()),
      ],
    );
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

  testWidgets('YENİ-58: tam kopya düğmesi taşıma rotasına gider', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const BackupRestoreScreen()),
        GoRoute(
          path: '/settings/transfer',
          builder: (_, _) => const Text('transfer-route-reached'),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: buildAppTheme(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('backup-open-transfer')));
    await tester.pumpAndSettle();
    expect(find.text('transfer-route-reached'), findsOneWidget);
  });

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '$language backup screen $width x$scale offers no plain export',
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
            final notice = find.text(
              l10n.xferBackupNotice(l10n.xferFeatureName),
            );
            _textFits(tester, notice);
            expect(find.text(l10n.backupExportToFile), findsNothing);
            final open = find.byKey(const ValueKey('backup-open-transfer'));
            expect(open, findsOneWidget);
            _textFits(tester, find.text(l10n.xferFeatureName).last);
            expect(
              tester.getTopLeft(notice).dy,
              lessThan(tester.getTopLeft(open).dy),
            );
            // Keep the real restore surface in the layout test; never invoke it.
            final previewButton = find.text(l10n.backupLoadPreview);
            await tester.scrollUntilVisible(
              previewButton,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            _textFits(tester, previewButton);
            // YENİ-58: kısmi kapsam uyarısı geri yükleme kartında görünür.
            expect(find.text(l10n.backupPartialScopeNotice), findsOneWidget);
            _textFits(
              tester,
              find.byKey(const ValueKey('backup-partial-notice')),
            );
            _textFits(tester, find.text(l10n.backupModeReplace));
            expect(tester.takeException(), isNull);
            expect(paths.documentCalls, 0);
            expect(documents.listSync(), isEmpty);
            expect(HiveService.readTrackerEntries().single['value'], 51);
          },
        );
      }
    }

    // LIFE-142 PR3: düz yedek yazım yolu kaldırıldı; test kaldırıldı.
    // (Removed: successful export then failure shows no stale success, first
    // failed export has no last-path metadata, mobile export then path failure
    // retains only history; they all drove the deleted export button.)
  }
}
