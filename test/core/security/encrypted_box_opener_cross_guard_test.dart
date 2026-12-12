import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/storage/hive_service.dart';

// LIFE-243 · Tembel kutu açıcısı da init ile aynı bileşik anahtar-kaybı
// kanıtını görmeli: anahtar deposu boş + ana DB dolu + Hive kutuları boşken
// açıcı YENİ Hive anahtarı üretmemeli.
class _Paths extends PathProviderPlatform {
  _Paths(this.documents, this.cache, this.support);
  final Directory documents;
  final Directory cache;
  final Directory support;
  bool documentsUnavailable = false;
  @override
  Future<String?> getApplicationDocumentsPath() async =>
      documentsUnavailable ? null : documents.path;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
  @override
  Future<String?> getApplicationSupportPath() async => support.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory root;
  late Directory documents;
  late Directory support;
  late PathProviderPlatform previous;
  late _Paths paths;
  late Map<String, String> secure;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    root = Directory.systemTemp.createTempSync('lifeos_opener_cross_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    final cache = Directory('${root.path}/cache')..createSync();
    previous = PathProviderPlatform.instance;
    paths = _Paths(documents, cache, support);
    PathProviderPlatform.instance = paths;
    secure = {};
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = Map<Object?, Object?>.from(
        (call.arguments as Map?) ?? const {},
      );
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
          return null;
        case 'delete':
          secure.remove(key);
          return null;
        case 'readAll':
          return Map.of(secure);
        default:
          return null;
      }
    });
    Hive.init(support.path);
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveEncryptionService.disableDevFallbackForTesting = false;
    root.deleteSync(recursive: true);
  });

  test(
    'anahtar deposu boş + DB dolu + Hive boş: açıcı Hive anahtarı ÜRETMEZ',
    () async {
      File(
        p.join(documents.path, HiveKeyCrossGuard.dbFileNames.first),
      ).writeAsBytesSync([1, 2, 3]);
      expect(await HiveService.encryptedBoxDataPresentOnDisk(), isFalse);

      await EncryptedBoxOpener.open<dynamic>('life243_box');

      expect(secure.containsKey('lifeos_hive_encryption_key'), isFalse);
    },
  );

  test('temiz kurulum (DB yok): açıcı anahtarı üretir', () async {
    await EncryptedBoxOpener.open<dynamic>('life243_clean');

    expect(secure.containsKey('lifeos_hive_encryption_key'), isTrue);
  });

  test('belge dizini bulunamazsa kanıt kapalı kapıdır: anahtar deposu boşken '
      'açıcı Hive anahtarı ÜRETMEZ', () async {
    paths.documentsUnavailable = true;

    expect(
      await HiveKeyCrossGuard.hiveKeyLossEvidence(boxDataPresent: false),
      isTrue,
    );
    await EncryptedBoxOpener.open<dynamic>('life243_nodocs');

    expect(secure.containsKey('lifeos_hive_encryption_key'), isFalse);
  });
}
