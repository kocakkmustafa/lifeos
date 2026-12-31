// L2-198: a full erase switches crash reporting off first. Real Hive boxes, the
// real device wipe and the real account deletion; Sentry and the platform
// channel are stand-ins that note the order.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:sentry_flutter/sentry_flutter.dart' show SentryFlutterOptions;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show GoTrueClient, Session, SignOutScope, SupabaseClient;

import '../../helpers/account_deletion_safety_fakes.dart';
import '../../helpers/consent_fixtures.dart';

class _Session extends Fake implements Session {}

/// A sign-in that cannot be ended: the erase stops before it deletes anything.
class _StuckAuth extends Fake implements GoTrueClient {
  @override
  Session? get currentSession => _Session();
  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {}
}

class _StuckClient extends Fake implements SupabaseClient {
  @override
  final GoTrueClient auth = _StuckAuth();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
  late Directory dir;
  late List<String> steps;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_wipe_reports_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    BackupLifecycle.debugResetForTesting();
    AccountDeletionService.resetPendingForTesting();
    resetConsentProcessState();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    ScopeService.setCurrentUserId('a');
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    final owner = ConsentLocal.ownerId;
    ConsentLocal.ownerId = () => 'a';
    addTearDown(() => ConsentLocal.ownerId = owner);
    await const SecureSettingsConsentStore().write(
      ConsentSnapshot.empty.withGrant(
        ConsentPurpose.crashReport,
        at: DateTime.utc(2026, 12, 3),
        source: 'test',
        accountId: 'a',
      ),
    );
    await HiveService.writeCrashReportingEnabled(true);

    steps = [];
    String consent() => crashReportingAllowed() ? 'stored' : 'gone';
    CrashReportingRuntime.debugReset();
    CrashReportingRuntime.configure(
      dsn: 'https://public@sentry.invalid/1',
      environment: 'test',
    );
    CrashReportingRuntime.debugHasPlatformReports = true;
    CrashReportingRuntime.debugInit = (configure) async {
      await configure(
        SentryFlutterOptions(dsn: 'https://public@sentry.invalid/1'),
      );
      steps.add('start');
    };
    CrashReportingRuntime.debugClose = () async =>
        steps.add('close, consent ${consent()}');
    messenger.setMockMethodCallHandler(CrashReportingRuntime.platformReports, (
      call,
    ) async {
      final on = (call.arguments as Map)['on'] as bool;
      steps.add('handler $on, consent ${consent()}');
      return on;
    });
    await CrashReportingRuntime.apply(crashReportingAllowed());
    expect(steps, ['start', 'handler true, consent stored']);
    steps.clear();
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(
      CrashReportingRuntime.platformReports,
      null,
    );
    CrashReportingRuntime.debugReset();
    resetConsentProcessState();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  const offFirst = ['handler false, consent stored', 'close, consent stored'];

  Future<void> wipe({Directory? supportDir, SupabaseClient? client}) =>
      SecureWipeService.wipeAllData(
        documentsDir: dir,
        supportDir: supportDir ?? dir,
        tempDir: Directory('${dir.path}/cache'),
        authClient: client,
      );

  test('the device erase switches crash reporting off first', () async {
    await wipe();
    expect(steps, offFirst);
    expect(crashReportingAllowed(), isFalse);
    expect(CrashReportingRuntime.isRunning, isFalse);
    // A new yes after the erase counts again.
    await CrashReportingRuntime.apply(true);
    expect(CrashReportingRuntime.isRunning, isTrue);
  });

  test('the account deletion switches crash reporting off first', () async {
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
        authServiceProvider.overrideWithValue(SafetyTraceAuth([], userId: 'a')),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => [
              for (final provider in ProviderId.values)
                ProviderDeletionReceipt(
                  provider: provider,
                  localDenyDurable: true,
                  runtimeDenied: true,
                  secureBytesRemoved: true,
                  bindingRemoved: true,
                  retryFrom: ProviderDeletionPhase.complete,
                ),
            ],
            deleteSyncKeys: (_) async {},
            clearWidget: () async {},
            cancelNotifications: () async {},
            supportDir: dir,
            tempDir: Directory('${dir.path}/cache'),
            othersHaveData: () async => false,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(accountDeletionServiceProvider)
        .deleteAccountAndWipe(documentsDir: dir);
    expect(steps, offFirst);
    expect(crashReportingAllowed(), isFalse);
  });

  test('a later step fails: it stays off until an erase is finished', () async {
    final notAFolder = File('${dir.path}/plain')..writeAsStringSync('x');
    await expectLater(
      wipe(supportDir: Directory(notAFolder.path)),
      throwsA(anything),
    );
    expect(steps, offFirst);
    await CrashReportingRuntime.apply(true);
    expect(CrashReportingRuntime.isRunning, isFalse);
    expect(steps, offFirst);

    await wipe();
    expect(CrashReportingRuntime.isRunning, isFalse);
    await CrashReportingRuntime.apply(true);
    expect(CrashReportingRuntime.isRunning, isTrue);
  });

  test('a yes read while the erase runs starts nothing', () async {
    final erase = wipe();
    final late = CrashReportingRuntime.apply(crashReportingAllowed());
    await Future.wait([erase, late]);
    expect(steps.where((s) => s.startsWith('start')), isEmpty);
    expect(CrashReportingRuntime.isRunning, isFalse);
  });

  test('stopped before the first deletion: the kept consent counts', () async {
    await expectLater(wipe(client: _StuckClient()), throwsStateError);
    await CrashReportingRuntime.apply(crashReportingAllowed());
    expect(crashReportingAllowed(), isTrue);
    expect(steps, [...offFirst, 'start', 'handler true, consent stored']);
  });
}
