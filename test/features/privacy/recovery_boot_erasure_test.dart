import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _BootPaths extends PathProviderPlatform {
  _BootPaths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationSupportPath() async => '${root.path}/support';
  @override
  Future<String?> getApplicationDocumentsPath() async =>
      '${root.path}/documents';
  @override
  Future<String?> getTemporaryPath() async => '${root.path}/cache';
}

/// Counts the starts of the store listener; the plugin has no host here.
class _CountingSubscription extends Fake implements SubscriptionService {
  int starts = 0;
  @override
  Future<void> initialize() async => starts++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late PathProviderPlatform previousPaths;
  late ProviderContainer container;
  late AppDatabase database;
  late _CountingSubscription subscription;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_recovery_boot_');
    for (final name in ['support', 'documents', 'cache']) {
      await Directory('${fixture.path}/$name').create();
    }
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _BootPaths(fixture);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    // Match the real runtime opener's cipher; this is not OS keychain proof.
    final cipher = await HiveEncryptionService.getEncryptionCipher();
    await HiveService.initForTesting('${fixture.path}/support', cipher: cipher);
    ScopeService.setCurrentUserId(null);
    await Hive.box<Map>(
      'vehicles_data',
    ).put('private', {'plate': 'private-plate'});
    database = AppDatabase.forTesting(NativeDatabase.memory());
    subscription = _CountingSubscription();
    container = ProviderContainer(
      overrides: [
        subscriptionServiceProvider.overrideWithValue(subscription),
        appDatabaseProvider.overrideWith((ref) {
          ref.onDispose(database.close);
          return database;
        }),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
    await Hive.close();
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    PathProviderPlatform.instance = previousPaths;
    await fixture.delete(recursive: true);
  });

  for (final locale in ['en', 'tr']) {
    for (final interrupted in [false, true]) {
      testWidgets(
        '$locale cold boot resumes legacy Hive-only wipe=$interrupted',
        (tester) async {
          await tester.runAsync(() async {
            if (interrupted) {
              await HiveService.writeSecureSetting(
                'integrity_wipe_state',
                'started',
              );
            }
            await Hive.close();
            HiveService.debugResetInitializedForTesting();
            expect(await FailureJournal.getWipeState(), isNull);
          });
          await tester.runAsync(
            () => tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: MaterialApp(
                  locale: Locale(locale),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: const BootScreen(
                    child: Scaffold(body: Text('ready-fixture')),
                  ),
                ),
              ),
            ),
          );
          try {
            for (
              var i = 0;
              i < 500 && find.text('ready-fixture').evaluate().isEmpty;
              i++
            ) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 10)),
              );
              await tester.pump(const Duration(milliseconds: 16));
            }
            expect(find.text('ready-fixture'), findsOneWidget);
            expect(tester.takeException(), isNull);
            expect(HiveService.isInitialized, isTrue);
            expect(
              Hive.box<Map>('vehicles_data').containsKey('private'),
              !interrupted,
            );
            // The wipe closes the store listener, so this start opens it again.
            expect(subscription.starts, interrupted ? 1 : 0);
            await tester.runAsync(() async {
              expect(
                await FailureJournal.getWipeState(),
                interrupted ? 'completed' : isNull,
              );
            });
          } finally {
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
          }
        },
      );
    }
  }
}
