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
  Object? readError;

  bool boxFileExists(String name) =>
      File(p.join(support.path, '$name.hive')).existsSync();

  setUp(() {
    readError = null;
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
          if (readError != null) throw readError!;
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

      await expectLater(
        EncryptedBoxOpener.open<dynamic>('life243_box'),
        throwsStateError,
      );

      expect(secure.containsKey('lifeos_hive_encryption_key'), isFalse);
      // LIFE-244: kapalı kapı düz metne dönmez.
      expect(boxFileExists('life243_box'), isFalse);
    },
  );

  test(
    'LIFE-244: anahtar okuma hatası → hassas kutu şifresiz AÇILMAZ',
    () async {
      readError = PlatformException(code: 'locked');

      // LIFE-234: LIFE-244 dalı da tipli hata (StateError alt tipi) fırlatır
      // ve okuma hatasını neden olarak taşır.
      await expectLater(
        EncryptedBoxOpener.open<dynamic>('life244_read'),
        throwsA(
          isA<EncryptedBoxKeyUnavailableException>().having(
            (e) => e.cause,
            'cause',
            isA<HiveKeyUnavailableException>(),
          ),
        ),
      );

      expect(boxFileExists('life244_read'), isFalse);
      expect(Hive.isBoxOpen('life244_read'), isFalse);
      expect(secure.containsKey('lifeos_hive_encryption_key'), isFalse);
    },
  );

  // LIFE-234 sözleşme değişikliği: LIFE-244'te genel hata düz açılışa
  // dönüyordu; LIFE-234 bunu bilerek kapattı. Genel hata da tipli hata
  // fırlatır, kutu düz metin açılmaz, diskte dosya oluşmaz.
  test('LIFE-234: başka tür hata (genel Exception) de kutuyu şifresiz '
      'AÇMAZ (tipli hata, diskte düz .hive yok)', () async {
    final failure = Exception('beklenmedik');
    EncryptedBoxOpener.debugCipherProvider = () async => throw failure;
    addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);

    await expectLater(
      EncryptedBoxOpener.open<dynamic>('life244_generic'),
      throwsA(
        isA<EncryptedBoxKeyUnavailableException>().having(
          (e) => e.cause,
          'cause',
          same(failure),
        ),
      ),
    );

    expect(Hive.isBoxOpen('life244_generic'), isFalse);
    expect(boxFileExists('life244_generic'), isFalse);
  });

  test('LIFE-244: anahtar geri gelince aynı kutu şifreli açılır, defter '
      'bozulmaz', () async {
    File(
      p.join(documents.path, HiveKeyCrossGuard.dbFileNames.first),
    ).writeAsBytesSync([1, 2, 3]);
    await expectLater(
      EncryptedBoxOpener.open<dynamic>('life244_back'),
      throwsStateError,
    );
    expect(await EncryptedBoxOpener.isCommitted('life244_back'), isFalse);

    // Anahtar/kanıt döndü: DB kanıtı kalktı, okuma sağlam.
    File(
      p.join(documents.path, HiveKeyCrossGuard.dbFileNames.first),
    ).deleteSync();
    final box = await EncryptedBoxOpener.open<dynamic>('life244_back');
    await box.put('k', 'v');

    expect(box.isOpen, isTrue);
    expect(secure.containsKey('lifeos_hive_encryption_key'), isTrue);
    expect(await EncryptedBoxOpener.isCommitted('life244_back'), isTrue);
    expect(box.get('k'), 'v');
  });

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
    await expectLater(
      EncryptedBoxOpener.open<dynamic>('life243_nodocs'),
      throwsStateError,
    );

    expect(secure.containsKey('lifeos_hive_encryption_key'), isFalse);
    expect(boxFileExists('life243_nodocs'), isFalse);
  });
}
