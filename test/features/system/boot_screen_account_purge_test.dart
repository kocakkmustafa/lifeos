import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

// L2-021 · her açılış, ilk ekrandan ÖNCE yarım kalmış hesap silmeyi tamamlar;
// depolar o anda açıktır.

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

class _HeldPurge extends AccountDeletionService {
  _HeldPurge(super.ref, this.release);
  final Completer<void> release;
  int calls = 0;
  bool storesOpen = false;

  @override
  Future<void> resumeInterruptedPurge() {
    calls++;
    storesOpen = HiveService.isInitialized;
    return release.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late PathProviderPlatform previousPaths;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_boot_purge_');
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

  tearDown(() {
    HiveService.debugCipherProvider = null;
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    PathProviderPlatform.instance = previousPaths;
    SharedPreferences.setMockInitialValues({});
    fixture.deleteSync(recursive: true);
  });

  testWidgets('açılış, silme tamamlanmadan ekranı göstermez', (tester) async {
    final release = Completer<void>();
    late _HeldPurge purge;
    Future<void> settle() async {
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    await tester.runAsync(
      () => tester.pumpWidget(
        ProviderScope(
          overrides: [
            transferBootGateProvider.overrideWithValue(
              () async => TransferGateOutcome.proceed,
            ),
            accountDeletionServiceProvider.overrideWith(
              (ref) => purge = _HeldPurge(ref, release),
            ),
            appDatabaseProvider.overrideWith((ref) {
              final db = AppDatabase.forTesting(NativeDatabase.memory());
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
    await settle();
    expect(purge.calls, 1);
    expect(purge.storesOpen, isTrue);
    expect(find.text('boot-complete'), findsNothing);

    release.complete();
    await settle();
    expect(find.text('boot-complete'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(Hive.close);
  });
}
