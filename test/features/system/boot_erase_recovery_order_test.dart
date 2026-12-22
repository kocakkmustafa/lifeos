// L2-021 (YENI-66c): the real BootScreen finishes a half-done erase BEFORE the
// first screen is built and BEFORE the write gate starts; a recovery that hangs
// does not hold the start.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// The production step, noting what was already running around it.
class _Observed extends CaptureEraseRecovery {
  _Observed(super._ref, this.log);
  final List<String> log;

  static String get _gate =>
      WriteGateRuntime.current == null ? 'gate off' : 'gate on';

  @override
  Future<void> start() async {
    log.add('start, $_gate');
    await super.start();
    log.add('end, $_gate');
  }
}

class _Hanging extends CaptureRecordEraser {
  const _Hanging(super._s, this.never);
  final Future<CaptureEraseRecoveryReport> never;
  @override
  Future<CaptureEraseRecoveryReport> recover() => never;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final day = DateTime(2026, 11, 8);
  late Directory fixture;
  late PathProviderPlatform previousPaths;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_boot_erase_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(fixture.path);
    SharedPreferences.setMockInitialValues({
      'integrity_wipe_state': 'completed',
    });
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    Future<HiveAesCipher> cipher() async =>
        HiveAesCipher(List<int>.generate(32, (i) => i));
    HiveService.debugCipherProvider = cipher;
    EncryptedBoxOpener.debugCipherProvider = cipher;
    ScopeService.setCurrentUserId(null);
    WriteGateRuntime.resetForTest();
  });

  tearDown(() {
    WriteGateRuntime.resetForTest();
    AccountSwitchBarrier.debugReset();
    HiveService.debugCipherProvider = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    PathProviderPlatform.instance = previousPaths;
    SharedPreferences.setMockInitialValues({});
    fixture.deleteSync(recursive: true);
  });

  /// Last session: the record was written, the entry is still on disk.
  Future<void> interruptedSession() async {
    await HiveService.init();
    await DailyEntryRepository().addEntry(
      DailyEntry(
        id: 'h-1',
        date: day,
        trackerType: TrackerTypes.hydrationMl,
        value: 250,
        source: 'quick_capture',
      ),
    );
    await const CaptureEraseIntents().begin(
      ScopeService.guestScope,
      const CaptureEraseIntent(
        kind: 'water',
        day: '2026-11-08',
        entryId: 'h-1',
      ),
    );
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
  }

  Future<void> boot(
    WidgetTester tester,
    List<String> log, {
    CaptureRecordEraser? eraser,
  }) async {
    await tester.runAsync(interruptedSession);
    await tester.runAsync(
      () => tester.pumpWidget(
        ProviderScope(
          overrides: [
            transferBootGateProvider.overrideWithValue(
              () async => TransferGateOutcome.proceed,
            ),
            appDatabaseProvider.overrideWith((ref) {
              final db = AppDatabase.forTesting(NativeDatabase.memory());
              ref.onDispose(db.close);
              return db;
            }),
            captureEraseRecoveryProvider.overrideWith(
              (ref) => _Observed(ref, log),
            ),
            if (eraser != null)
              captureRecordEraserProvider.overrideWithValue(eraser),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BootScreen(
              child: Builder(
                builder: (_) {
                  final rows = DailyEntryRepository().listEntriesByDate(day);
                  final open = CaptureEraseIntents.hasPending('guest');
                  log.add('screen, rows ${rows.length}, pending $open');
                  return const Text('boot-complete');
                },
              ),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 2000; i++) {
      if (find.text('boot-complete').evaluate().isNotEmpty) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('boot-complete'), findsOneWidget);
  }

  /// Hive writes begun in fake time only finish while frames are pumped.
  Future<void> shutDown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    var closed = false;
    unawaited(Hive.close().whenComplete(() => closed = true));
    for (var i = 0; i < 1000 && !closed; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
    expect(closed, isTrue);
  }

  testWidgets('recovery ends before the first screen and before the gate', (
    tester,
  ) async {
    final log = <String>[];
    await boot(tester, log);
    expect(log.take(3), [
      'start, gate off',
      'end, gate off',
      'screen, rows 0, pending false',
    ]);
    expect(WriteGateRuntime.current, isNotNull, reason: 'the gate did start');
    await shutDown(tester);
  });

  testWidgets('a recovery that hangs: the app still opens, the record stays', (
    tester,
  ) async {
    final log = <String>[];
    final eraser = _Hanging(
      ProviderContainer().read(captureEraseStoresProvider),
      Completer<CaptureEraseRecoveryReport>().future,
    );
    await boot(tester, log, eraser: eraser);
    expect(log.take(2), ['start, gate off', 'end, gate off']);
    expect(
      log[2],
      'screen, rows 0, pending true',
      reason: 'the half-deleted row is not shown as an ordinary record',
    );
    expect(
      Hive.box<Map>('health_daily_entries').containsKey('guest::h-1'),
      isTrue,
      reason: 'it is still on disk, for the next start',
    );
    await shutDown(tester);
  });
}
