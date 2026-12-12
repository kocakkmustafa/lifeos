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

// YENİ-53 (b) · Kurtarma ekranında hızlı çift dokunuş iki tam açılış
// (`BootPreparation.run`) başlatmaz: tek uçuş koruması (`_retryBusy`).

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
    fixture = await Directory.systemTemp.createTemp('lifeos_boot_double_tap_');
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

  testWidgets('Çift dokunuş tek tam açılış koşturur', (tester) async {
    var gateRuns = 0;
    var opens = 0;
    // Koşul tabanlı bekleme: sabit süreye değil, gözlenen duruma bağlıdır.
    // Üst sınır yalnız takılma güvenliğidir (yavaş makinede de yeter).
    Future<void> pumpUntil(bool Function() done) async {
      for (var i = 0; i < 2000 && !done(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 2)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(done(), isTrue, reason: 'beklenen duruma ulaşılmadı');
      // Sessizlik: fazladan bir açılış başlamışsa görünmesi için birkaç kare.
      for (var i = 0; i < 25; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    bool recoveryShown() => find.byType(RecoveryScreen).evaluate().isNotEmpty;

    await tester.runAsync(
      () => tester.pumpWidget(
        ProviderScope(
          overrides: [
            transferBootGateProvider.overrideWithValue(() async {
              gateRuns++;
              return TransferGateOutcome.proceed;
            }),
            appDatabaseProvider.overrideWith((ref) {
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
    await pumpUntil(() => opens >= 1 && recoveryShown());
    expect(find.byType(RecoveryScreen), findsOneWidget);
    expect(gateRuns, 1);

    // Aynı karede iki dokunuş: düğme henüz yeniden kurulmadan ikisi de ulaşır.
    final retry = find.text('Try again');
    await tester.tap(retry);
    await tester.tap(retry, warnIfMissed: false);
    await pumpUntil(() => opens >= 2 && recoveryShown());

    expect(
      gateRuns,
      2,
      reason: 'çift dokunuş iki tam açılış başlatmamalı (1 ilk + 1 yeniden)',
    );
    expect(opens, 2, reason: 'veri tabanı da yalnız bir kez daha açılır');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
