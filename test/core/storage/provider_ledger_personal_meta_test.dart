// YENİ-10 dilim 7a: sağlayıcı kimlik bilgisi defteri şifreli kutuya göçer;
// `e2eAuthUser` gerekçeli sistem istisnasıdır (yalnız kE2E).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../helpers/provider_credential_test_fakes.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 7 + 3) % 256);
  const probe = 'BAG_PROBE_YENI10G';
  const ledger = HiveProviderBindingLedger();

  Future<void> boot() =>
      HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(testKey));

  bool rawContains(String box, String needle) {
    final f = File('${tempDir.path}/$box.hive');
    if (!f.existsSync()) return false;
    final bytes = f.readAsBytesSync();
    final p = utf8.encode(needle);
    for (var i = 0; i + p.length <= bytes.length; i++) {
      var ok = true;
      for (var j = 0; j < p.length; j++) {
        if (bytes[i + j] != p[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return true;
    }
    return false;
  }

  bool metaHasLedger() {
    final meta = HiveService.readAppMeta() ?? const {};
    return meta.containsKey('providerCredentialDenied') ||
        meta.containsKey('providerCredentialAccountBinding');
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10g_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('1 yazım şifreli kutuya gider, düz app_meta\'da yok', () async {
    await boot();
    await ledger.writeCurrentBinding(probe);
    await ledger.writeDenied(ProviderId.finnhub, true);
    expect(metaHasLedger(), isFalse);
    expect(await ledger.readCurrentBinding(), probe);
    expect(await ledger.readDenied(ProviderId.finnhub), isTrue);
    expect(await ledger.readDenied(ProviderId.coinGecko), isFalse);
    final box = Hive.box<dynamic>(PersonalMetaBox.boxName);
    expect(box.get('providerCredentialAccountBinding'), probe);
    await Hive.close();
    expect(rawContains('app_meta', probe), isFalse);
    expect(rawContains(PersonalMetaBox.boxName, probe), isFalse);
  });

  test('2 eski düz değer göçle taşınır, doğrulanınca silinir', () async {
    await boot();
    await HiveService.writeAppMeta({
      'providerCredentialAccountBinding': probe,
      'providerCredentialDenied': {'huggingFace': true},
    });
    expect(rawContains('app_meta', probe), isTrue, reason: 'ön koşul');
    await boot(); // yeniden başlatma → göç
    expect(metaHasLedger(), isFalse);
    expect(await ledger.readCurrentBinding(), probe);
    expect(await ledger.readDenied(ProviderId.huggingFace), isTrue);
    await Hive.close();
    expect(rawContains('app_meta', probe), isFalse);
  });

  test('3 doğrulama başarısızsa eski düz kopya silinmez', () async {
    await boot();
    await HiveService.writeAppMeta({'providerCredentialAccountBinding': probe});
    await PersonalMetaBox.migrateLegacy(
      readMeta: HiveService.readAppMeta,
      writeMeta: HiveService.writeAppMeta,
      compactMeta: () async {},
      readBack: (_) => null,
    );
    expect(metaHasLedger(), isTrue);
  });

  test('4 bağ silme (null) kutudan ve eski kalıntıdan siler', () async {
    await boot();
    await ledger.writeCurrentBinding(probe);
    await HiveService.writeAppMeta({'providerCredentialAccountBinding': probe});
    await ledger.writeCurrentBinding(null);
    expect(await ledger.readCurrentBinding(), isNull);
    expect(metaHasLedger(), isFalse);
  });

  test('5 hesap silmede defter kutusu gider, okuma boş döner', () async {
    await boot();
    await ledger.writeCurrentBinding(probe);
    await HiveService.clearAllUserData();
    // L2-102: silinen dosyanın yerine boş kutu açılır; içinde bayt yoktur.
    expect(
      File('${tempDir.path}/${PersonalMetaBox.boxName}.hive').lengthSync(),
      0,
    );
    expect(await ledger.readCurrentBinding(), isNull);
    expect(await ledger.readDenied(ProviderId.finnhub), isFalse);
  });

  group('veri anahtarı yokken', () {
    Future<void> bootNoKey() async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await HiveService.initForTesting(tempDir.path);
    }

    test('7 writeCurrentBinding ve writeDenied StateError fırlatır', () async {
      await bootNoKey();
      expect(ledger.writeCurrentBinding(probe), throwsStateError);
      expect(ledger.writeDenied(ProviderId.finnhub, true), throwsStateError);
      expect(await ledger.readCurrentBinding(), isNull);
      expect(await ledger.readDenied(ProviderId.finnhub), isFalse);
      expect(
        File('${tempDir.path}/${PersonalMetaBox.boxName}.hive').existsSync(),
        isFalse,
      );
    });

    ProviderCredentialService serviceWithMemoryStore(
      MemoryProviderSecureStorageDriver driver,
    ) => ProviderCredentialService(
      store: SecureProviderCredentialStore(
        storage: NamespacedProviderSecureStorage(driver),
      ),
      ledger: ledger,
      verifier: FakeProviderCredentialVerifier(),
    );

    test('8 replaceAndVerify anahtarsızken hiçbir kimlik bilgisi kaydetmez; '
        'delete localDeny fişi döner', () async {
      await bootNoKey();
      final driver = MemoryProviderSecureStorageDriver(events: <String>[]);
      final service = serviceWithMemoryStore(driver);
      await expectLater(
        service.replaceAndVerify(ProviderId.finnhub, 'fh_user_value_123456'),
        throwsStateError,
      );
      expect(driver.values, isEmpty);
      final receipt = await service.delete(ProviderId.finnhub);
      expect(receipt.localDenyDurable, isFalse);
      expect(receipt.retryFrom, ProviderDeletionPhase.localDeny);
      expect(receipt.complete, isFalse);
    });
  });

  test('6 e2eAuthUser: sahte oturum yalnız kE2E dalında kurulur', () {
    final src = File('lib/core/services/auth_service.dart').readAsStringSync();
    expect(
      RegExp(
        r'if\s*\(\s*kE2E\s*\)\s*\{\s*return\s+FakeAuthService\.instance\s*;',
      ).hasMatch(src),
      isTrue,
    );
    // Yazan kod yalnız FakeAuthService içinde; başka yerde örneklenmez.
    expect('FakeAuthService.instance'.allMatches(src).length, 1);
    expect("'e2eAuthUser'".allMatches(src).length, 2); // _restore + _persist
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('auth_service.dart')) continue;
      final t = f.readAsStringSync();
      if (f.path.endsWith('transfer_restore_service.dart')) continue;
      expect(t.contains('FakeAuthService'), isFalse, reason: f.path);
      // L2-037: the inventory of old keys names the key only to hold its
      // value in the protected area; it reads and writes no session.
      if (f.path.endsWith('domain/migration/legacy_settings_keys.dart')) {
        expect("'e2eAuthUser'".allMatches(t).length, 1, reason: f.path);
        continue;
      }
      expect(t.contains("'e2eAuthUser'"), isFalse, reason: f.path);
    }
  });
}
