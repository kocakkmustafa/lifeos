import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// LOS-02 (Temmuz P1 triyajı): L-098 Hive init hatası BootScreen'de
/// yakalanır; L-099 anahtar yoksa hassas kutular düz metin açılmaz;
/// yanlış anahtarda şifreli kutu sessizce boşaltılmaz (L-091).
class _Paths extends PathProviderPlatform {
  _Paths(this.support, {this.fail = false});
  final String support;
  final bool fail;
  int calls = 0;
  @override
  Future<String?> getApplicationSupportPath() async {
    calls++;
    if (fail) {
      throw const FileSystemException('fixture: support dir unavailable');
    }
    return support;
  }
}

const _marker = 'LosZeroTwoSensitiveMarker';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late PathProviderPlatform previousPaths;
  final keyA = HiveAesCipher(List<int>.generate(32, (i) => i));
  final keyB = HiveAesCipher(List<int>.generate(32, (i) => 255 - i));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_los02_');
    previousPaths = PathProviderPlatform.instance;
    SharedPreferences.setMockInitialValues({
      'integrity_wipe_state': 'completed',
    });
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
  });

  tearDown(() async {
    HiveService.debugCipherProvider = null;
    await Hive.close();
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    PathProviderPlatform.instance = previousPaths;
    SharedPreferences.setMockInitialValues({});
    await fixture.delete(recursive: true);
  });

  Future<void> seedEncrypted() async {
    await HiveService.initForTesting(fixture.path, cipher: keyA);
    await Hive.box<Map>('vehicles_data').put('p', {'v': _marker});
    await Hive.box<dynamic>('lifeos').put('journal_entries', [_marker]);
    await Hive.close();
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
  }

  Map<String, String> snapshot() => {
    for (final f in fixture.listSync().whereType<File>())
      if (f.path.endsWith('.hive'))
        f.uri.pathSegments.last: f.readAsBytesSync().join(','),
  };

  Future<void> pumpBoot(WidgetTester tester, List<int> dbReads) async {
    await tester.runAsync(
      () => tester.pumpWidget(
        ProviderScope(
          overrides: [
            transferBootGateProvider.overrideWithValue(
              () async => TransferGateOutcome.proceed,
            ),
            appDatabaseProvider.overrideWith((ref) {
              dbReads.add(1);
              throw StateError('database must not open after storage failure');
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
    for (
      var i = 0;
      i < 300 && find.byType(RecoveryScreen).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets(
    'L-098: Hive init failure leaves the spinner for RecoveryScreen',
    (tester) async {
      final paths = _Paths(fixture.path, fail: true);
      PathProviderPlatform.instance = paths;
      final dbReads = <int>[];
      try {
        await pumpBoot(tester, dbReads);
        expect(paths.calls, greaterThanOrEqualTo(1));
        expect(find.byType(RecoveryScreen), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('boot-complete'), findsNothing);
        expect(dbReads, isEmpty);
        expect(HiveService.isInitialized, isFalse);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('L-099: unavailable key opens no sensitive box and keeps bytes', (
    tester,
  ) async {
    await tester.runAsync(seedEncrypted);
    final before = snapshot();
    PathProviderPlatform.instance = _Paths(fixture.path);
    HiveService.debugCipherProvider = () async =>
        throw const HiveKeyUnavailableException('fixture: keychain locked');
    final dbReads = <int>[];
    try {
      await pumpBoot(tester, dbReads);
      expect(find.byType(RecoveryScreen), findsOneWidget);
      expect(dbReads, isEmpty);
      expect(HiveService.isInitialized, isFalse);
      for (final name in ['vehicles_data', 'lifeos', 'secure_settings']) {
        expect(Hive.isBoxOpen(name), isFalse, reason: '$name opened keyless');
      }
      expect(snapshot(), before);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
    }
    // The key returns: data is intact.
    await tester.runAsync(() async {
      await Hive.close();
      Hive.resetAdapters();
      HiveService.debugResetInitializedForTesting();
      await HiveService.initForTesting(fixture.path, cipher: keyA);
      expect(Hive.box<Map>('vehicles_data').get('p')?['v'], _marker);
    });
  });

  test(
    'L-091: wrong key fails loudly and never truncates encrypted boxes',
    () async {
      await seedEncrypted();
      final before = snapshot();
      expect(before['vehicles_data.hive'], isNotNull);
      expect(before['lifeos.hive'], isNotNull);

      await expectLater(
        HiveService.initForTesting(fixture.path, cipher: keyB),
        throwsA(anything),
      );
      await Hive.close();
      Hive.resetAdapters();
      HiveService.debugResetInitializedForTesting();
      final after = snapshot();
      for (final name in ['vehicles_data.hive', 'lifeos.hive']) {
        expect(
          after[name],
          before[name],
          reason: '$name changed under wrong key',
        );
      }

      await HiveService.initForTesting(fixture.path, cipher: keyA);
      expect(Hive.box<Map>('vehicles_data').get('p')?['v'], _marker);
      expect(Hive.box<dynamic>('lifeos').get('journal_entries'), [_marker]);
    },
  );
}
