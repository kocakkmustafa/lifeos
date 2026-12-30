// L2-226: the start screen can leave the tree while the start is still
// running. Each case holds one start step, removes the screen, lets the step
// finish and expects the start to end without an error.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../helpers/delete_when_quiet.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  Future<String> _dir(String name) async =>
      (Directory('${root.path}/$name')..createSync()).path;
  @override
  Future<String?> getApplicationDocumentsPath() => _dir('documents');
  @override
  Future<String?> getTemporaryPath() => _dir('cache');
  @override
  Future<String?> getApplicationSupportPath() => _dir('support');
}

/// A point of the start the test holds until it lets it go.
class _Hold {
  final reached = Completer<void>();
  final release = Completer<void>();

  Future<void> wait() {
    if (!reached.isCompleted) reached.complete();
    return release.future;
  }
}

class _HeldRecovery extends Fake implements CaptureEraseRecovery {
  _HeldRecovery(this.hold);
  final _Hold hold;
  @override
  Future<void> start() => hold.wait();
}

class _HeldClose extends QueryInterceptor {
  _HeldClose(this.hold);
  final _Hold hold;
  @override
  Future<void> close(QueryExecutor inner) async {
    await hold.wait();
    await inner.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory root;
  late PathProviderPlatform previousPaths;
  late Map<String, String> secure;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    BackupLifecycle.debugResetForTesting();
    DbInstanceGuard.reset();
    root = Directory.systemTemp.createTempSync('lifeos_boot_unmount_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    secure = {};
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = (call.arguments as Map?) ?? const {};
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
        case 'delete':
          secure.remove(key);
        case 'readAll':
          return Map.of(secure);
      }
      return null;
    });
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previousPaths;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    await deleteWhenQuiet(root);
  });

  /// The start does real file work and runs partly on the test clock: pump and
  /// give real time in turns until [done].
  Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
    final clock = Stopwatch()..start();
    while (!done() && clock.elapsed < const Duration(seconds: 60)) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(done(), isTrue);
  }

  /// Starts the real screen, waits for [hold], removes the screen, releases
  /// the step and waits for the start to end.
  Future<void> removeWhileHeld(
    WidgetTester tester,
    _Hold hold, {
    required List<Override> overrides,
    void Function(ProviderContainer)? before,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final container = ProviderContainer(
      overrides: [
        transferBootGateProvider.overrideWithValue(
          () async => TransferGateOutcome.proceed,
        ),
        ...overrides,
      ],
    );
    try {
      before?.call(container);
      await tester.runAsync(
        () => tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: BootScreen(child: SizedBox()),
            ),
          ),
        ),
      );
      await pumpUntil(tester, () => hold.reached.isCompleted);
      await tester.pumpWidget(const SizedBox());
      hold.release.complete();
      await pumpUntil(tester, () => !BootScreen.debugBootBusy);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.runAsync(() async {
        container.dispose();
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      debugDefaultTargetPlatformOverride = null;
    }
  }

  testWidgets('removed during the erase recovery: the start ends without '
      'an error', (tester) async {
    final hold = _Hold();
    await removeWhileHeld(
      tester,
      hold,
      overrides: [
        captureEraseRecoveryProvider.overrideWithValue(_HeldRecovery(hold)),
      ],
    );
  });

  testWidgets('removed while the earlier database closes: the start ends '
      'without an error', (tester) async {
    final hold = _Hold();
    await removeWhileHeld(
      tester,
      hold,
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final registration = DbInstanceRegistration();
          final db = AppDatabase.forTesting(
            createAppDatabase(
              registration: registration,
            ).interceptWith(_HeldClose(hold)),
            registration,
          );
          ref.onDispose(db.close);
          return db;
        }),
      ],
      // An instance from an earlier attempt: the start closes it first.
      before: (container) => container.read(appDatabaseProvider),
    );
  });
}
