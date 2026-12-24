import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

// LIFE-229A · «Tekrar dene» önbellekteki başarısız `appDatabaseProvider`
// örneğini tazeler: yeniden deneme TAZE bir örnek kurar (sağlayıcı yeniden
// çalışır) ve eski örnek kapatılır.

class _Paths extends PathProviderPlatform {
  _Paths(this.dir);
  final String dir;
  @override
  Future<String?> getApplicationSupportPath() async => dir;
  @override
  Future<String?> getApplicationDocumentsPath() async => dir;
  @override
  Future<String?> getTemporaryPath() async => dir;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late PathProviderPlatform previousPaths;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_boot_retry_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(fixture.path);
    SharedPreferences.setMockInitialValues({
      'integrity_wipe_state': 'completed',
    });
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveService.debugCipherProvider = () async =>
        HiveAesCipher(List<int>.generate(32, (i) => i));
  });

  // Not: `Hive.close()` burada ÇAĞRILMAZ (widget testinde takılır).
  tearDown(() {
    HiveService.debugCipherProvider = null;
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    PathProviderPlatform.instance = previousPaths;
    SharedPreferences.setMockInitialValues({});
    fixture.deleteSync(recursive: true);
  });

  testWidgets('Tekrar dene sağlayıcıyı tazeler: taze örnek kurulur', (
    tester,
  ) async {
    var builds = 0;
    var opens = 0;
    // First waits for [until] (a busy machine needs longer than the fixed
    // rounds); the rounds after it stay, so one build or opening too many is
    // still seen.
    Future<void> settle(bool Function() until) async {
      Future<void> round() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }

      for (var i = 0; !until() && i < 3000; i++) {
        await round();
      }
      for (var i = 0; i < 100; i++) {
        await round();
      }
    }

    bool shown() => find.byType(RecoveryScreen).evaluate().isNotEmpty;

    await tester.runAsync(
      () => tester.pumpWidget(
        ProviderScope(
          overrides: [
            transferBootGateProvider.overrideWithValue(
              () async => TransferGateOutcome.proceed,
            ),
            appDatabaseProvider.overrideWith((ref) {
              builds++;
              final db = AppDatabase.forTesting(
                OpenFailureTolerantLazyDatabase(() async {
                  opens++;
                  throw StateError('fixture: açılış hatası');
                }),
              );
              ref.onDispose(db.close);
              return db;
            }),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BootScreen(child: Text('boot-complete')),
          ),
        ),
      ),
    );
    await settle(shown);
    expect(find.byType(RecoveryScreen), findsOneWidget);
    expect(builds, 1);
    expect(opens, 1);

    await tester.tap(find.text('Try again'));
    await settle(() => opens >= 2 && shown());

    expect(builds, 2, reason: 'sağlayıcı tazelenmeden eski hatalı örnek kalır');
    expect(opens, 2, reason: 'taze örnek yeniden açılmayı dener');
    expect(find.byType(RecoveryScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
