import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory directory;
  final testKey = List<int>.generate(32, (index) => index);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_byok_ledger_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    // Defter şifreli kişisel meta kutusuna yazar; veri anahtarı şart.
    await HiveService.initForTesting(
      directory.path,
      cipher: HiveAesCipher(testKey),
    );
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.deleteFromDisk();
    if (directory.existsSync()) await directory.delete(recursive: true);
  });

  test(
    'deny and binding ledger store non-secret fail-closed metadata',
    () async {
      const ledger = HiveProviderBindingLedger();
      expect(await ledger.readDenied(ProviderId.huggingFace), isFalse);
      expect(await ledger.readCurrentBinding(), isNull);
      await ledger.writeDenied(ProviderId.huggingFace, true);
      await ledger.writeCurrentBinding('local-random-binding');
      expect(await ledger.readDenied(ProviderId.huggingFace), isTrue);
      expect(await ledger.readCurrentBinding(), 'local-random-binding');
      final encoded = HiveService.readAppMeta().toString();
      expect(encoded, isNot(contains('hf_user_value')));
      expect(encoded, isNot(contains('generation')));
    },
  );
}
