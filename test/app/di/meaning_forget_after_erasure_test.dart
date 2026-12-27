// L2-190: the consent record goes with the account's records; the deletion the
// outside meaning service owes for it must not go with it. Real encrypted
// boxes, the real account deletion and the real device wipe; the service is
// the stand-in, which can be out of reach.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/meaning_consent_binding.dart';
import 'package:lifeos/app/di/meaning_forget_follow.dart';
import 'package:lifeos/app/di/meaning_remote_binding.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/localization/country_names.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/search/meaning/fake_meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_consent_control.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/search/meaning_consent_store.dart';
import 'package:lifeos/data/search/meaning_forget_debts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/account_deletion_safety_fakes.dart';

class _Service extends FakeMeaningProvider {
  bool reachable = true;

  /// Runs while a deletion is on its way.
  Future<void> Function()? meanwhile;
  final asked = <String>[];

  @override
  Future<void> forget(String account) async {
    asked.add(account);
    final during = meanwhile;
    meanwhile = null;
    if (during != null) await during();
    if (!reachable) throw const SocketException('no network');
    await super.forget(account);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = List<int>.generate(32, (i) => (i * 11 + 3) % 256);
  late Directory dir;
  late _Service service;
  late ProviderContainer container;
  late bool others;

  Future<List<String>?> owed() async => (await SharedPreferences.getInstance())
      .getStringList(MeaningForgetDebts.preferenceKey);

  MeaningConsentControl control() =>
      container.read(meaningConsentControlProvider)!;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_190_erase_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    BackupLifecycle.debugResetForTesting();
    AccountDeletionService.resetPendingForTesting();
    MeaningForgetDebts.debugReset();
    StartNetworkGate.debugReset();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    ScopeService.setCurrentUserId('a');
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    service = _Service();
    others = true;
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
        meaningProviderProvider.overrideWithValue(service),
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
            purgeConsent: (_) async => true,
            purgeFinanceOwner: (_) async => 0,
            supportDir: dir,
            tempDir: Directory('${dir.path}/cache'),
            othersHaveData: () async => others,
          ),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    ScopeService.setCurrentUserId(null);
    MeaningForgetDebts.debugReset();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> delete() => container
      .read(accountDeletionServiceProvider)
      .deleteAccountAndWipe(documentsDir: dir);

  for (final whole in [false, true]) {
    test('account deletion without a network '
        '(${whole ? 'whole device' : 'others stay'}): it ends, the request is '
        'kept and goes out later', () async {
      others = !whole;
      expect(await control().grant(), MeaningConsentOutcome.done);
      await service.embed(['x'], account: 'acct:a');
      service.reachable = false;

      await delete();
      expect(
        Hive.isBoxOpen(PersonalMetaBox.boxName)
            ? PersonalMetaBox.read(scope: 'a')[meaningConsentKey]
            : null,
        isNull,
        reason: 'the consent record is gone',
      );
      expect(await owed(), ['acct:a']);

      await control().settleOwed();
      expect(service.asked, ['acct:a']);
      expect(await owed(), ['acct:a'], reason: 'not confirmed: still owed');

      service.reachable = true;
      await control().settleOwed();
      expect(service.forgotten, {'acct:a'});
      expect(service.textsFor('acct:a'), 0);
      expect(await owed(), isNull);
    });
  }

  test('an account that never agreed leaves no trace', () async {
    await delete();
    expect(await owed(), isNull);
    await control().settleOwed();
    expect(service.asked, isEmpty);
  });

  test('a withdrawal not confirmed yet survives the deletion too', () async {
    await control().grant();
    service.reachable = false;
    expect(await control().withdraw(), MeaningConsentOutcome.forgetPending);
    await delete();
    expect(await owed(), ['acct:a']);
  });

  test('a confirmed withdrawal is not owed again', () async {
    await control().grant();
    expect(await control().withdraw(), MeaningConsentOutcome.done);
    await delete();
    expect(await owed(), isNull);
  });

  test('erasing the phone only, with the account kept, asks too', () async {
    await control().grant();
    await container
        .read(accountDeletionServiceProvider)
        .wipeLocalDevice(userId: 'a', documentsDir: dir);
    expect(await owed(), ['acct:a']);
  });

  test('the device wipe keeps it for every account of the phone', () async {
    await control().grant();
    ScopeService.setCurrentUserId('b');
    await control().grant();
    ScopeService.setCurrentUserId('c');
    await SecureWipeService.wipeAllData(
      documentsDir: dir,
      supportDir: dir,
      tempDir: Directory('${dir.path}/cache'),
    );
    expect(await owed(), ['acct:a', 'acct:b']);
  });

  test('a consent that cannot be read counts only while a service is bound; '
      'the guest never does', () async {
    await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
    await MeaningForgetDebts.noteOwner('a');
    expect(await owed(), isNull);
    MeaningForgetDebts.serviceBound = true;
    await MeaningForgetDebts.noteOwner(ScopeService.guestScope);
    expect(await owed(), isNull);
    await MeaningForgetDebts.noteOwner('a');
    expect(await owed(), ['acct:a']);
  });

  test('owed again while the request is on its way: the answer to the first '
      'does not settle the second', () async {
    await control().grant();
    service.reachable = false;
    await delete();
    service
      ..reachable = true
      ..meanwhile = () async {
        ScopeService.setCurrentUserId('a');
        await control().grant();
        await MeaningForgetDebts.noteOwner('a');
      };
    await control().settleOwed();
    expect(await owed(), ['acct:a'], reason: 'the second is still owed');
    await control().settleOwed();
    expect(await owed(), isNull);
  });

  test('confirming one while another is noted loses neither', () async {
    MeaningForgetDebts.serviceBound = true;
    await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
    await MeaningForgetDebts.noteOwner('a');
    final first = await MeaningForgetDebts.read();
    await Future.wait([
      MeaningForgetDebts.paid('acct:a', first['acct:a']!),
      MeaningForgetDebts.noteOwner('b'),
    ]);
    expect(await owed(), ['acct:b']);
  });

  test(
    'followed by the app: after the deletion, and at every return',
    () async {
      await control().grant();
      container.listen(meaningForgetFollowProvider, (_, _) {});
      expect(StartNetworkGate.openAfterRead(), isTrue);
      service.reachable = false;
      await delete();
      await pumpEventQueue(times: 200);
      expect(service.asked, isNotEmpty);
      expect(service.asked.toSet(), {'acct:a'});
      expect(await owed(), ['acct:a']);

      service.reachable = true;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        WidgetsBinding.instance.handleAppLifecycleStateChanged(state);
      }
      await pumpEventQueue(times: 200);
      expect(service.forgotten, {'acct:a'});
      expect(await owed(), isNull);
    },
  );

  test('before the network may be used nothing is asked', () async {
    await control().grant();
    service.reachable = false;
    await control().withdraw();
    service
      ..reachable = true
      ..asked.clear();
    container.listen(meaningForgetFollowProvider, (_, _) {});
    await pumpEventQueue(times: 50);
    expect(service.asked, isEmpty);
    expect(StartNetworkGate.openAfterRead(), isTrue);
    await pumpEventQueue(times: 200);
    expect(service.asked, ['acct:a']);
  });

  test('the country of the service has a name in the app', () {
    expect(kNamedCountries, contains(service.countryCode));
  });
}
