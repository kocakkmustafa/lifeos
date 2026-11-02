// LOS-03 pre-fix: with no UI able to enable sync, SyncService.syncNow()
// returned early and Settings still reported "Sync complete". The Sync now
// row is shown only while sync is actually enabled.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/provider_credential_test_fakes.dart';

void main() {
  // Senkron motoru testleri: yayında kapalı olan bulut senkronu burada açık.
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  for (final storage in ['uninitialized', 'flag-on-signed-out']) {
    testWidgets(
      'Settings hides Sync now while sync is not enabled ($storage)',
      (tester) async {
        Directory? dir;
        if (storage != 'uninitialized') {
          await tester.runAsync(() async {
            dir = await Directory.systemTemp.createTemp('lifeos_sync_now_');
            await HiveService.initForTesting(dir!.path);
            await HiveService.updateScopedMeta({'syncEnabled': true});
          });
        }
        addTearDown(() async {
          await tester.runAsync(() async {
            await Hive.close();
            Hive.resetAdapters();
            HiveService.debugResetInitializedForTesting();
            await dir?.delete(recursive: true);
          });
        });
        expect(SyncService.isEnabled, isFalse);
        tester.view.physicalSize = const Size(900, 6000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              aiAvailableProvider.overrideWith((ref) async => false),
              providerCredentialServiceProvider.overrideWithValue(
                CredentialFixture.onlineAccepted().service,
              ),
            ],
            child: const MaterialApp(
              locale: Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(SettingsScreen)),
        )!;
        expect(find.text(l10n.settingsRowExportTitle), findsOneWidget);
        expect(find.text(l10n.settingsRowSyncNowTitle), findsNothing);
        expect(find.text(l10n.settingsSyncDoneSnack), findsNothing);
      },
    );
  }
}
