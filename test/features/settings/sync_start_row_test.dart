// L2-228: in a build with the sync, the Settings row of the keys screen is
// there for a signed-in person before the encrypted sync is on, because
// setting up the keys there is what starts it. Invented data.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/provider_credential_test_fakes.dart';

const _person = AuthUser(id: 'person-1', email: 'person@example.invalid');

void main() {
  late Directory dir;

  Future<void> meta(WidgetTester tester, Map<String, dynamic> values) =>
      tester.runAsync(() => HiveService.updateScopedMeta(values));

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    required bool? build,
    AuthUser? user = _person,
    Map<String, dynamic> flags = const {},
  }) async {
    SyncService.debugCloudSyncAvailableOverride = build;
    await tester.runAsync(() async {
      dir = await Directory.systemTemp.createTemp('lifeos_sync_start_row_');
      await HiveService.initForTesting(dir.path);
      if (flags.isNotEmpty) await HiveService.updateScopedMeta(flags);
    });
    addTearDown(() async {
      SyncService.debugCloudSyncAvailableOverride = null;
      await tester.runAsync(() async {
        await Hive.close();
        Hive.resetAdapters();
        HiveService.debugResetInitializedForTesting();
        await dir.delete(recursive: true);
      });
    });
    tester.view.physicalSize = const Size(900, 7000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SettingsScreen()),
        GoRoute(
          path: kSyncKeysPath,
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.pop(),
              child: const Text('KEYS SCREEN'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authUserProvider.overrideWith((ref) => Stream.value(user)),
          aiAvailableProvider.overrideWith((ref) async => false),
          providerCredentialServiceProvider.overrideWithValue(
            CredentialFixture.onlineAccepted().service,
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;
  }

  void expectNoRow(AppLocalizations l) {
    expect(find.text(l.settingsRowExportTitle), findsOneWidget);
    expect(find.text(l.syncKeysTitle), findsNothing);
    expect(find.text(l.syncKeysStartRowSub), findsNothing);
    expect(find.text(l.syncKeysRowTitle), findsNothing);
  }

  testWidgets('before the sync is on, a signed-in person gets the row that '
      'starts it, and it opens the keys screen', (tester) async {
    final l = await pump(tester, build: true);
    expect(find.text(l.syncKeysStartRowSub), findsOneWidget);
    expect(find.text(l.syncKeysRowTitle), findsNothing);
    expect(find.text(l.settingsRowSyncNowTitle), findsNothing);
    await tester.tap(find.text(l.syncKeysTitle));
    await tester.pumpAndSettle();
    expect(find.text('KEYS SCREEN'), findsOneWidget);
  });

  testWidgets('back from the keys screen with the sync on, the row is the one '
      'of the keys at once', (tester) async {
    final l = await pump(tester, build: true);
    await tester.tap(find.text(l.syncKeysTitle));
    await tester.pumpAndSettle();
    await meta(tester, {'syncEnabled': true, 'encryptedSyncEnabled': true});
    await tester.tap(find.text('KEYS SCREEN'));
    await tester.pumpAndSettle();
    expect(find.text(l.syncKeysRowTitle), findsOneWidget);
    expect(find.text(l.syncKeysStartRowSub), findsNothing);
  });

  testWidgets('a person whose sync rests still reaches the keys', (
    tester,
  ) async {
    final l = await pump(
      tester,
      build: true,
      flags: {'syncEnabled': false, 'encryptedSyncEnabled': true},
    );
    expect(find.text(l.syncKeysRowTitle), findsOneWidget);
    expect(find.text(l.syncKeysStartRowSub), findsNothing);
    expect(find.text(l.syncKeysRestRowSub), findsOneWidget);
    expect(find.text(l.syncKeysRowSub), findsNothing);
    expect(find.text(l.settingsRowSyncNowTitle), findsNothing);

    // Turned on again on the keys screen: the row says so at once.
    await tester.tap(find.text(l.syncKeysRowTitle));
    await tester.pumpAndSettle();
    await meta(tester, {'syncEnabled': true});
    await tester.tap(find.text('KEYS SCREEN'));
    await tester.pumpAndSettle();
    expect(find.text(l.syncKeysRestRowSub), findsNothing);
    expect(find.text(l.syncKeysRowSub), findsOneWidget);
  });

  for (final build in [null, false]) {
    for (final on in [true, false]) {
      testWidgets('a build without the sync ($build) shows no row, also when '
          'the phone keeps a switch of before ($on)', (tester) async {
        expectNoRow(
          await pump(
            tester,
            build: build,
            flags: {'syncEnabled': on, 'encryptedSyncEnabled': on},
          ),
        );
      });
    }
  }

  testWidgets('nobody signed in: no row', (tester) async {
    expectNoRow(await pump(tester, build: true, user: null));
  });

  testWidgets('an anonymous session: no row, the sync never starts for it', (
    tester,
  ) async {
    expectNoRow(
      await pump(
        tester,
        build: true,
        user: const AuthUser(id: 'anon-1', email: '', isAnonymous: true),
      ),
    );
  });
}
