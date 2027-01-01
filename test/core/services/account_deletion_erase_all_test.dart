// L2-232: the records of a deleted account cannot be erased on their own,
// because one of them cannot be read. The person may then erase everything the
// app has on the phone. Over the real stores in a folder of its own; invented
// data only.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/account_deletion_safety_fakes.dart';
import '../../helpers/provider_credential_test_fakes.dart';

const _own = 'user-a';
const _other = 'user-b';

class _NoReminders extends Fake implements RoutineNotificationService {
  @override
  Future<void> cancelAll() async {}
}

class _Auth extends SafetyTraceAuth {
  _Auth() : super([], userId: null);
  bool signOutFails = false;

  @override
  Future<void> signOut() async {
    if (signOutFails) throw StateError('synthetic');
    await super.signOut();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const widgetChannel = MethodChannel('home_widget');
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 11 + 3) % 256));
  final damage = List.generate(64, (i) => (i * 37 + 5) % 256);
  late Directory dir;
  late ProviderContainer container;
  late _Auth auth;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('erase_all_');
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    AccountErasureUi.resetForTesting();
    AccountDeletionService.resetPendingForTesting();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, (_) async => true);
    auth = _Auth();
    Future<BrainOpenResult> brain() async => BrainOpenResult(
      BrainDatabase(NativeDatabase(File('${dir.path}/brain.sqlite'))),
      BrainStorageMode.inMemoryFallback, // plain test file
    );
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides((await brain()).db, reopen: brain),
        authServiceProvider.overrideWithValue(auth),
        providerCredentialServiceProvider.overrideWithValue(
          CredentialFixture.onlineAccepted().service,
        ),
        routineNotificationServiceProvider.overrideWithValue(_NoReminders()),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(
            NativeDatabase(File('${dir.path}/lifeos_encrypted.sqlite')),
          );
          ref.onDispose(db.close);
          return db;
        }),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            supportDir: dir,
            tempDir: Directory('${dir.path}/cache'),
          ),
        ),
      ],
    );
    container.read(privateDataErasureProvider);
  });

  tearDown(() async {
    container.dispose();
    AccountErasureUi.resetForTesting();
    AccountDeletionService.resetPendingForTesting();
    ScopeService.setCurrentUserId(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, null);
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await dir.delete(recursive: true);
  });

  AccountErasureUiState ui() => AccountErasureUi.state.value;
  Box<dynamic> main() => Hive.box<dynamic>('lifeos');

  Future<void> seed(String user) =>
      main().put(JournalStore.key(user), '[{"text":"invented"}]');

  /// A box whose file is on the phone and cannot be read.
  Future<File> damageBox(String name) async {
    if (!Hive.isBoxOpen(name)) await EncryptedBoxOpener.open<Map>(name);
    await Hive.box<Map>(name).put('$_own::x', {'id': 'x'});
    await Hive.box<Map>(name).close();
    return File('${dir.path}/$name.hive')..writeAsBytesSync(damage);
  }

  void signIn(String user) {
    auth.userId = user;
    ScopeService.setCurrentUserId(user);
  }

  Future<void> delete() async {
    signIn(_own);
    await container
        .read(accountDeletionServiceProvider)
        .deleteAccountAndWipe(documentsDir: dir);
  }

  void expectNothingLeft() {
    expect([
      for (final f in dir.listSync(recursive: true).whereType<File>())
        if (RegExp(r'\.(hivec?|json|sqlite)$').hasMatch(f.path)) f.path,
    ], isEmpty);
  }

  for (final name in [
    HiveService.restoreIntentBoxName,
    FinanceRepository.assetsBoxName,
    HealthEntryStore.boxName,
  ]) {
    test('$name cannot be read: the deletion stops, also when tried again; '
        'nothing of others goes until the person chooses it, then all goes '
        'and the deletion is done', () async {
      await seed(_own);
      await seed(_other);
      final file = await damageBox(name);

      await expectLater(delete(), throwsA(anything));
      expect(ui().failed, isTrue);
      await expectLater(ui().retry!(), throwsA(anything));
      expect(ui().failed, isTrue);
      expect(file.readAsBytesSync(), damage);
      expect(main().containsKey(JournalStore.key(_other)), isTrue);
      expect(
        await FailureJournal.getWipeState(),
        '$accountDeletionGonePrefix$_own',
      );

      final eraseAll = ui().eraseAll;
      expect(eraseAll, isNotNull);
      await eraseAll!();
      expect(ui().failed, isFalse);
      expect(ui().eraseAll, isNull);
      expect(await FailureJournal.getWipeState(), 'completed');
      expect(auth.userId, isNull);
      expect(
        auth.calls.where((c) => c == 'remote-delete'),
        hasLength(1),
        reason: 'the server is not asked again',
      );
      expectNothingLeft();
    });
  }

  test('a deletion that stops at the next start offers the same', () async {
    await seed(_other);
    await damageBox(HiveService.restoreIntentBoxName);
    await FailureJournal.setWipeState('$accountDeletionGonePrefix$_own');
    signIn(_other);
    await container
        .read(accountDeletionServiceProvider)
        .resolvePendingDeletion(documentsDir: dir);
    expect(ui().failed, isTrue);
    expect(main().containsKey(JournalStore.key(_other)), isTrue);
    await ui().eraseAll!();
    expect(ui().failed, isFalse);
    expectNothingLeft();
  });

  test('the record can be read again: trying again erases only this account, '
      'and the offer is gone', () async {
    await seed(_own);
    await seed(_other);
    const name = HiveService.restoreIntentBoxName;
    final file = await damageBox(name);
    await expectLater(delete(), throwsA(anything));
    file.deleteSync();
    await ui().retry!();
    expect(ui().failed, isFalse);
    expect(ui().eraseAll, isNull);
    expect(main().containsKey(JournalStore.key(_own)), isFalse);
    expect(main().containsKey(JournalStore.key(_other)), isTrue);
  });

  test('chosen, but a file does not go: trying again goes on with the whole '
      'phone, and so does the next start', () async {
    await seed(_other);
    await damageBox(HiveService.restoreIntentBoxName);
    await expectLater(delete(), throwsA(anything));
    // A folder with something in it, where a box file is expected.
    final stuck = Directory('${dir.path}/stuck.hive')..createSync();
    File('${stuck.path}/x').writeAsStringSync('x');
    File('${dir.path}/stuck.hivec').writeAsStringSync('x');
    await expectLater(ui().eraseAll!(), throwsA(isA<HiveWipeIncomplete>()));
    expect(ui().failed, isTrue);
    expect(ui().eraseAll, isNull, reason: 'the choice was made');
    expect(await SecureWipeService.isResetPending(), isTrue);
    stuck.deleteSync(recursive: true);
    await ui().retry!();
    expect(ui().failed, isFalse);
    expectNothingLeft();
  });

  test(
    'a deletion that works offers nothing and keeps the other account',
    () async {
      await seed(_own);
      await seed(_other);
      final offers = <Object?>[];
      void note() => offers.add(ui().eraseAll);
      AccountErasureUi.state.addListener(note);
      addTearDown(() => AccountErasureUi.state.removeListener(note));
      await delete();
      expect(offers, isNotEmpty);
      expect(offers.nonNulls, isEmpty);
      expect(main().containsKey(JournalStore.key(_other)), isTrue);
    },
  );

  test(
    'the records are gone and only the sign-out fails: nothing is offered',
    () async {
      await seed(_own);
      await seed(_other);
      auth.signOutFails = true;
      await expectLater(delete(), throwsStateError);
      expect(ui().failed, isTrue);
      expect(ui().eraseAll, isNull);
      expect(main().containsKey(JournalStore.key(_other)), isTrue);
    },
  );
}
