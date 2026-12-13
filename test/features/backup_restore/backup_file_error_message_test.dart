import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

// LIFE-177d: a corrupt backup file shows the backup-specific headline; the raw
// cause stays behind "Details". All files are synthetic, inside a temp dir.
const _raw = 'RAW_BOOM_7731_corrupt';

class _NoLegacyFiles implements LegacyBackupGateway {
  const _NoLegacyFiles();
  @override
  Future<LegacyBackupSummary> scan() async => LegacyBackupSummary.none;
  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) async {}
}

// Without a fake path provider the unmocked method channel never answers and
// setUp hangs forever (the screen's controller asks for app directories).
class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final String root;
  @override
  Future<String?> getApplicationDocumentsPath() async => root;
  @override
  Future<String?> getApplicationSupportPath() async => root;
  @override
  Future<String?> getTemporaryPath() async => root;
}

void main() {
  late Directory fixture;
  late PathProviderPlatform previousPaths;
  late ProviderContainer container;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_177d_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('l177d-fixture');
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
    PathProviderPlatform.instance = previousPaths;
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  testWidgets('corrupt backup preview: backupFileUnusable headline, raw only '
      'under Details', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Real file I/O never completes inside the fake-async test body, so the
    // corrupt file is created synchronously.
    final bad = File('${fixture.path}/bad.json')..writeAsStringSync('{ $_raw');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BackupRestoreScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(BackupRestoreScreen)),
    )!;

    await tester.enterText(find.byType(TextField), bad.path);
    final button = find.widgetWithText(FilledButton, l10n.backupLoadPreview);
    await tester.ensureVisible(button);
    // The tap handler does a real file read, so tap inside runAsync and wait
    // in real time until the controller reports the failure; never
    // pumpAndSettle here (the busy state shows an endless progress bar).
    await tester.runAsync(() async {
      await tester.tap(button);
      for (var i = 0; i < 100; i++) {
        final s = container.read(backupRestoreControllerProvider).value;
        if (s?.error != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(
      container.read(backupRestoreControllerProvider).value?.error,
      isNotNull,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.backupFileUnusable), findsWidgets);
    expect(find.textContaining(_raw), findsNothing);
    expect(find.textContaining(l10n.appFailureUnknownWhat), findsNothing);

    await tester.tap(find.byType(SnackBarAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining(_raw), findsOneWidget);
  });
}
