// Age lock: it is still there after an account was deleted from it. The app's
// own start, route table, screens, deletion and stores in a temporary folder;
// only the server's answer, the phone's key store and the plugins are stood in
// for. Accounts and records are invented.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// Only a stand-in for the phone's own key store.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/app/private_data_boundary.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/services/erase_offer.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/search/meaning_forget_debts.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../helpers/provider_credential_test_fakes.dart';

const _account = 'synthetic-lock-account';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final String root;
  @override
  Future<String?> getApplicationSupportPath() async => '$root/support';
  @override
  Future<String?> getApplicationDocumentsPath() async => '$root/documents';
  @override
  Future<String?> getTemporaryPath() async => '$root/cache';
}

/// The server knows one account and deletes it when asked.
class _Server extends Fake implements AuthService {
  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _user;
  int deletions = 0;

  void signInNow() {
    _user = const AuthUser(id: _account, email: 'fixture@example.test');
    ScopeService.setCurrentUserId(_account);
    _changes.add(_user);
  }

  @override
  AuthUser? get currentUser => _user;
  @override
  Stream<AuthUser?> get onAuthStateChange => _changes.stream;
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    signInNow();
    return _user;
  }

  @override
  Future<void> deleteAccount({String? idempotencyKey}) async => deletions++;
  @override
  Future<void> signOut() async {
    _user = null;
    ScopeService.setCurrentUserId(null);
    _changes.add(null);
  }
}

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<void> cancelAll() async {}
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

/// The phone's key store, which does not let everything be deleted.
class _Refusing extends FlutterSecureStoragePlatform {
  _Refusing(this._real);
  final FlutterSecureStoragePlatform _real;
  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) => _real.read(key: key, options: options);
  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) => _real.write(key: key, value: value, options: options);
  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) => _real.delete(key: key, options: options);
  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) => _real.containsKey(key: key, options: options);
  @override
  Future<Map<String, String>> readAll({required Map<String, String> options}) =>
      _real.readAll(options: options);
  @override
  Future<void> deleteAll({required Map<String, String> options}) =>
      throw StateError('synthetic');
}

class _Shop extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const widgetChannel = MethodChannel('home_widget');
  final locked = find.byKey(const Key('ageGateLocked'));

  late Directory dir;
  late PathProviderPlatform paths;
  late _Server server;
  ProviderContainer? container;

  /// What only lives as long as a run of the app: a new one has none of it.
  void newProcess() {
    WriteGateRuntime.resetForTest();
    AccountErasureUi.resetForTesting();
    AccountDeletionService.resetPendingForTesting();
    BackupLifecycle.debugResetForTesting();
    AccountSwitchBarrier.debugReset();
    MeaningForgetDebts.debugReset();
    CrashReportingRuntime.debugReset();
    SecureSettingsConsentStore.debugReset();
    ConsentService.debugResetQueues();
  }

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('age_lock_deletion_');
    for (final name in ['support', 'documents', 'cache']) {
      await Directory('${dir.path}/$name').create();
    }
    paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(dir.path);
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, (_) async => true);
    ScopeService.setCurrentUserId(null);
    // Here once more: a queue made inside a test ends with that test's clock.
    newProcess();
    server = _Server();
  });

  tearDown(() async {
    await Hive.close();
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    newProcess();
    ScopeService.setCurrentUserId(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, null);
    PathProviderPlatform.instance = paths;
    await dir.delete(recursive: true);
  });

  /// Real files need real time, the screens need frames.
  Future<void> until(WidgetTester t, bool Function() done, String what) async {
    for (var i = 0; i < 1500 && !done(); i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await t.pump(const Duration(milliseconds: 20));
    }
    expect(done(), isTrue, reason: what);
  }

  /// The start goes on behind the first screen and opens boxes there. A box
  /// that opens while storage closes loses its lock file to the closing one,
  /// so a run ends only when no box was opened or closed for a while.
  Future<void> settled(WidgetTester t) async {
    var last = '';
    var quiet = 0;
    await until(t, () {
      final now = [
        for (final f in Directory('${dir.path}/support').listSync())
          if (f.path.endsWith('.lock')) f.path,
      ]..sort();
      quiet = '$now' == last ? quiet + 1 : 0;
      last = '$now';
      return quiet >= 40;
    }, 'storage at rest');
  }

  Future<void> endRun(WidgetTester t) async {
    await settled(t);
    await t.pumpWidget(const SizedBox.shrink());
    container?.dispose();
    container = null;
    var closed = false;
    unawaited(Hive.close().whenComplete(() => closed = true));
    await until(t, () => closed, 'storage closed');
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    newProcess();
  }

  /// A start of the app, up to its first screen.
  Future<void> startApp(WidgetTester t) async {
    t.view.physicalSize = const Size(800, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    BrainOpenResult brain() => BrainOpenResult(
      BrainDatabase(NativeDatabase(File('${dir.path}/documents/brain.sqlite'))),
      BrainStorageMode.inMemoryFallback, // plain test file
    );
    final own = container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(brain().db, reopen: () async => brain()),
        authServiceProvider.overrideWithValue(server),
        sessionReadProvider.overrideWithValue(() async => true),
        providerCredentialServiceProvider.overrideWithValue(
          CredentialFixture.onlineAccepted().service,
        ),
        routineNotificationServiceProvider.overrideWithValue(_Reminders()),
        subscriptionServiceProvider.overrideWithValue(_Shop()),
        transferBootGateProvider.overrideWithValue(
          () async => TransferGateOutcome.proceed,
        ),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(
            NativeDatabase(
              File('${dir.path}/documents/lifeos_encrypted.sqlite'),
            ),
          );
          ref.onDispose(db.close);
          return db;
        }),
      ],
    );
    own.read(privateDataErasureProvider);
    router.go('/age-gate');
    await t.runAsync(
      () => t.pumpWidget(
        UncontrolledProviderScope(
          container: own,
          child: PrivateDataBoundary(
            locale: const Locale('en'),
            themeMode: ThemeMode.light,
            child: MaterialApp.router(
              routerConfig: router,
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (_, child) => BootScreen(child: child!),
            ),
          ),
        ),
      ),
    );
    await until(
      t,
      () =>
          locked.evaluate().isNotEmpty ||
          find.byKey(const Key('ageGateYear')).evaluate().isNotEmpty,
      'the first screen',
    );
    await until(
      t,
      () => WriteGateRuntime.current != null,
      'the start behind the first screen',
    );
  }

  /// Ends the last run in the test's own time, also after a failure.
  void lockTest(String what, Future<void> Function(WidgetTester t) body) =>
      testWidgets(what, (t) async {
        try {
          await body(t);
        } finally {
          await endRun(t);
        }
      });

  Future<void> earlierRun({required bool guestRecords}) async {
    await HiveService.init();
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
    if (guestRecords) {
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      await HiveService.writeJournalEntries([
        {
          'id': 'guest-1',
          'date': '2026-01-05T00:00:00.000',
          'title': '',
          'content': 'invented',
        },
      ]);
    }
    await HiveService.writeAgeDeclaration('under18');
    await Hive.close();
    Hive.resetAdapters();
    HiveService.debugResetInitializedForTesting();
  }

  Future<void> expectLocked(WidgetTester t, String when) async {
    await until(t, () => locked.evaluate().isNotEmpty, 'the lock, $when');
    expect(HiveService.readAgeDeclaration(), 'under18', reason: when);
    for (final to in ['/', '/home', '/onboarding']) {
      router.go(to);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(locked, findsOneWidget, reason: '$when: $to');
    }
  }

  /// Deletes the account with the screens, up to the typed word.
  Future<void> typeAndDelete(WidgetTester t, {required bool signedIn}) async {
    final l10n = AppLocalizations.of(t.element(locked))!;
    Future<void> tapFound(Finder what) async {
      await until(t, () => what.evaluate().isNotEmpty, '$what');
      await t.tap(what);
      await t.pump(const Duration(milliseconds: 400));
    }

    if (signedIn) {
      await tapFound(find.byKey(const Key('ageGateDeleteAccount')));
    } else {
      await tapFound(find.byKey(const Key('ageGateSignInToDelete')));
      final email = find.byKey(const Key('auth_email'));
      await until(t, () => email.evaluate().isNotEmpty, 'the sign-in');
      await t.enterText(email, 'fixture@example.test');
      await t.enterText(
        find.byKey(const Key('auth_password')),
        'Synthetic-word-1!',
      );
      await tapFound(find.byKey(const Key('auth_submit')));
    }
    final word = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await until(t, () => word.evaluate().isNotEmpty, 'the confirmation');
    await t.enterText(word, l10n.settingsDeleteConfirmWord);
    await t.pump();
    await t.tap(
      find.widgetWithText(ElevatedButton, l10n.settingsDeleteAccountButton),
    );
  }

  for (final signedIn in [false, true]) {
    for (final guestRecords in [false, true]) {
      lockTest('${signedIn ? 'signed in before' : 'signs in on the lock'}, '
          '${guestRecords ? 'with' : 'without'} guest records: the lock holds '
          'after the deletion and after a new start', (t) async {
        await t.runAsync(() => earlierRun(guestRecords: guestRecords));
        if (signedIn) server.signInNow();
        await startApp(t);
        await typeAndDelete(t, signedIn: signedIn);
        await until(
          t,
          () => server.deletions == 1 && server.currentUser == null,
          'the deletion',
        );
        await expectLocked(t, 'after the deletion');

        expect(
          HiveService.readJournalEntriesRaw(),
          hasLength(guestRecords ? 1 : 0),
        );
        if (!guestRecords) {
          // Everything was erased; of before, only the outcome is there again.
          expect('${HiveService.readAppMeta()}', isNot(contains(_account)));
          expect(HiveService.readMedicalDisclaimerAccepted(), isFalse);
        }
        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getKeys().where((k) => k.contains('age')),
          isEmpty,
          reason: 'nothing kept aside once the lock is back',
        );

        await endRun(t);
        await startApp(t);
        await expectLocked(t, 'after a new start');
      });
    }
  }

  lockTest('the app ends in the middle of the erase: the next start '
      'finishes it and the lock holds', (t) async {
    await t.runAsync(() => earlierRun(guestRecords: false));
    server.signInNow();
    await startApp(t);
    // The boxes are gone by the time the key store refuses.
    final keyStore = FlutterSecureStoragePlatform.instance;
    FlutterSecureStoragePlatform.instance = _Refusing(keyStore);
    addTearDown(() => FlutterSecureStoragePlatform.instance = keyStore);
    await typeAndDelete(t, signedIn: true);
    await until(
      t,
      () => AccountErasureUi.state.value.failed,
      'the erase stops',
    );
    expect(await FailureJournal.getWipeState(), 'started');
    expect(HiveService.isInitialized, isFalse);

    await endRun(t);
    FlutterSecureStoragePlatform.instance = keyStore;
    await server.signOut();
    await startApp(t);
    expect(await FailureJournal.getWipeState(), 'completed');
    await expectLocked(t, 'after the erase was finished');
  });
}
