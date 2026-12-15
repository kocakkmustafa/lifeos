// v2 L-088 + Hive güvenlik dalgası — EncryptedBoxOpener sözleşmesi.
//
// Bu test dosyasının İLK sürümü kritik bir Hive CE davranışı yakaladı:
// yanlış/eksik cipher'la açılan kutu FIRLATMAZ — "Recovering corrupted box"
// deyip içeriği SESSİZCE SİLER. Yani "şifreli dene, catch'te göç" deseni
// üretimde kullanıcı verisini yok ederdi. Açıcı bu yüzden yıkıcı deneme
// yapmaz: hangi kutunun şifreli olduğunu kalıcı deftere yazar; kayıtsız
// kutuyu önce DÜZ açıp güvenle şifreliye göçürür.
//
// Şifreleme kanıtı davranışsal ve doğrudan: kutunun HAM disk baytlarında
// düz metin içerik aranır — göç öncesi görünür, göç sonrası görünmez.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => i * 7 % 256);

  Future<bool> rawFileContains(String boxName, String needle) async {
    final f = File('${tempDir.path}/$boxName.hive');
    if (!await f.exists()) return false;
    final bytes = await f.readAsBytes();
    final pattern = utf8.encode(needle);
    for (var i = 0; i + pattern.length <= bytes.length; i++) {
      var match = true;
      for (var j = 0; j < pattern.length; j++) {
        if (bytes[i + j] != pattern[j]) {
          match = false;
          break;
        }
      }
      if (match) return true;
    }
    return false;
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_l088_');
    Hive.init(tempDir.path);
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test(
    'DÜZ METİN eski kutu şifreliye GÖÇER — veri korunur, disk şifreli',
    () async {
      // Eski sürüm davranışı: cipher'sız kutu + gerçek kullanıcı verisi.
      final plain = await Hive.openBox<Map>('l088_habits');
      await plain.put('h1', {
        'name': 'SuIcAliskanligi',
        'createdAt': '2026-07-01',
      });
      await plain.put('h2', {
        'name': 'YuruyusAliskanligi',
        'createdAt': '2026-07-02',
      });
      await plain.close();

      // Göç ÖNCESİ ham dosya düz metni içerir — kanıtın kontrol grubu.
      expect(
        await rawFileContains('l088_habits', 'SuIcAliskanligi'),
        isTrue,
        reason: 'kontrol grubu: eski kutu gerçekten düz metin olmalı',
      );

      // Yeni sürüm: açıcı kayıtsız kutuyu düz açar, şifreliye göçürür.
      final migrated = await EncryptedBoxOpener.open<Map>('l088_habits');
      expect(migrated.length, 2);
      expect(migrated.get('h1')?['name'], 'SuIcAliskanligi');
      await migrated.close();

      // Göç SONRASI ham dosyada düz metin YOK — şifreleme iddiasının kanıtı.
      expect(
        await rawFileContains('l088_habits', 'SuIcAliskanligi'),
        isFalse,
        reason: 'göçten sonra disk baytlarında düz metin kalamaz',
      );

      // Yeniden açılış (defter kayıtlı → doğrudan şifreli): veri yerinde.
      final again = await EncryptedBoxOpener.open<Map>('l088_habits');
      expect(again.length, 2);
      expect(again.get('h2')?['name'], 'YuruyusAliskanligi');
    },
  );

  test(
    'yeni kutu doğrudan şifreli açılır — disk baytlarında düz metin yok',
    () async {
      final box = await EncryptedBoxOpener.open<Map>('l088_fresh');
      await box.put('k', {'v': 'GizliDeger12345'});
      await box.close();

      expect(
        await rawFileContains('l088_fresh', 'GizliDeger12345'),
        isFalse,
        reason: 'yeni kutunun diski düz metin içeriyorsa şifreleme sahte',
      );
    },
  );

  // ── P0-1 (adversarial tur 2026-07-29) — bu testin YOKLUĞU bulguydu ──
  //
  // Eski `open()` sırası cipher'ı deftere BAKMADAN kontrol ediyordu:
  //   if (cipher == null) return Hive.openBox(name);   // defter okunmadan
  // Yani göç etmiş (ŞİFRELİ) bir kutu, keychain arızasında DÜZ açılmaya
  // çalışılıyordu ve Hive onu "Recovering corrupted box" ile SESSİZCE
  // siliyordu — tam da bu sınıfın önlemek için var olduğu senaryo.
  // Mevcut test yalnız "hiç şifrelenmemiş kutu + cipher yok" halini
  // sınıyordu; asıl tehlikeli kombinasyon (KAYITLI + cipher yok) testsizdi.
  test('P0-1: kutu ŞİFRELİ (defterde kayıtlı) ama cipher YOKSA açılmaz — '
      'veri silinmesindense hata', () async {
    final box = await EncryptedBoxOpener.open<Map>('l088_p01');
    await box.put('k', {'v': 'SilinmemesiGerekenVeri'});
    await box.close();

    // Keychain arızası: anahtar alınamıyor.
    EncryptedBoxOpener.debugCipherProvider = () async => null;

    await expectLater(
      EncryptedBoxOpener.open<Map>('l088_p01'),
      throwsA(isA<EncryptedBoxKeyUnavailableException>()),
      reason: 'düz açma denenirse Hive kutuyu sessizce boşaltır',
    );

    // Anahtar geri gelince veri YERİNDE — dosyaya dokunulmamış olması şart.
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    final recovered = await EncryptedBoxOpener.open<Map>('l088_p01');
    expect(recovered.get('k')?['v'], 'SilinmemesiGerekenVeri');
  });

  test('P0-3: göç sırasında düz kopya silinmeden ÖNCE şifreli kopya yazılır '
      '(çökme penceresi kapalı)', () async {
    final plain = await Hive.openBox<Map>('l088_p03');
    // ⚠️ Ayırt edici, UZUN değerler şart. İlk sürümde `{'v': 1}` yazıp ham
    // baytlarda `'v'` aranıyordu; tek bayt, şifreli çıktıda tesadüfen
    // bulunabildiği için test FLAKY oldu (~3 koşumda 1 kırmızı, merge
    // doğrulamasında yakalandı). Şifreleme iddiası ancak rastlantı
    // olasılığı ihmal edilebilir bir dizeyle sınanabilir.
    await plain.put('a', {'v': 'AtomikGocKanitiAAA'});
    await plain.put('b', {'v': 'AtomikGocKanitiBBB'});
    await plain.close();

    final migrated = await EncryptedBoxOpener.open<Map>('l088_p03');
    expect(migrated.length, 2);
    expect(migrated.get('a')?['v'], 'AtomikGocKanitiAAA');

    // Ara (staging) kutu temizlenmiş olmalı — artık dosya bırakmaz.
    expect(
      File('${tempDir.path}/l088_p03__enc.hive').existsSync(),
      isFalse,
      reason: 'göç tamamlandıysa ara dosya kalmamalı',
    );
    // Ve kutu gerçekten şifreli.
    expect(await rawFileContains('l088_p03', 'AtomikGocKanitiAAA'), isFalse);
  });

  group('LIFE-234: anahtarsız kutu şifresiz AÇILMAZ', () {
    final providers = <String, Future<HiveAesCipher?> Function()>{
      'sağlayıcı null': () async => null,
      'sağlayıcı fırlatır': () async => throw Exception('keychain arızası'),
      'LocalDataKeyMissingException': () async =>
          throw const LocalDataKeyMissingException('hive'),
    };
    for (final e in providers.entries) {
      test('${e.key}: tipli hata, diskte düz .hive YOK', () async {
        EncryptedBoxOpener.debugCipherProvider = e.value;
        await expectLater(
          EncryptedBoxOpener.open<Map>('l234_nokey'),
          throwsA(isA<EncryptedBoxKeyUnavailableException>()),
        );
        expect(Hive.isBoxOpen('l234_nokey'), isFalse);
        expect(File('${tempDir.path}/l234_nokey.hive').existsSync(), isFalse);
        expect(await Hive.boxExists('l234_nokey'), isFalse);
      });
    }

    test('kayıtsız MEVCUT düz kutu + anahtar yok: açılmaz, dosya aynen kalır, '
        'göç/silme yok', () async {
      final plain = await Hive.openBox<Map>('l234_legacy');
      await plain.put('a', {'v': 'EskiDuzMetinKayit555'});
      await plain.close();
      final file = File('${tempDir.path}/l234_legacy.hive');
      final before = await file.readAsBytes();

      for (final p in <Future<HiveAesCipher?> Function()>[
        () async => null,
        () async => throw Exception('keychain arızası'),
        () async => throw const LocalDataKeyMissingException('hive'),
      ]) {
        EncryptedBoxOpener.debugCipherProvider = p;
        await expectLater(
          EncryptedBoxOpener.open<Map>('l234_legacy'),
          throwsA(isA<EncryptedBoxKeyUnavailableException>()),
        );
        expect(Hive.isBoxOpen('l234_legacy'), isFalse);
        expect(file.existsSync(), isTrue, reason: 'dosya silinmemeli');
        expect(await file.readAsBytes(), before, reason: 'bayt değişmemeli');
        expect(
          File('${tempDir.path}/l234_legacy__enc.hive').existsSync(),
          isFalse,
          reason: 'göç başlamamalı',
        );
        expect(
          await EncryptedBoxOpener.registeredBoxNames(),
          isNot(contains('l234_legacy')),
        );
      }

      // Anahtar dönünce göç normal çalışır, veri korunur.
      EncryptedBoxOpener.debugCipherProvider = () async =>
          HiveAesCipher(testKey);
      final box = await EncryptedBoxOpener.open<Map>('l234_legacy');
      expect(box.get('a')?['v'], 'EskiDuzMetinKayit555');
    });

    test('hata nedeni (cause) taşınır', () async {
      EncryptedBoxOpener.debugCipherProvider = () async =>
          throw const LocalDataKeyMissingException('hive');
      await expectLater(
        EncryptedBoxOpener.open<Map>('l234_cause'),
        throwsA(
          isA<EncryptedBoxKeyUnavailableException>().having(
            (x) => x.cause,
            'cause',
            isA<LocalDataKeyMissingException>(),
          ),
        ),
      );
    });

    test('regresyon: cipher varken yeni kutu şifreli açılır, anahtar '
        'dönünce sonradan da açılır', () async {
      EncryptedBoxOpener.debugCipherProvider = () async => null;
      await expectLater(
        EncryptedBoxOpener.open<Map>('l234_ok'),
        throwsA(isA<EncryptedBoxKeyUnavailableException>()),
      );
      EncryptedBoxOpener.debugCipherProvider = () async =>
          HiveAesCipher(testKey);
      final box = await EncryptedBoxOpener.open<Map>('l234_ok');
      await box.put('k', {'v': 'RegresyonGizliDeger777'});
      await box.flush();
      expect(box.get('k')?['v'], 'RegresyonGizliDeger777');
      expect(
        await rawFileContains('l234_ok', 'RegresyonGizliDeger777'),
        isFalse,
      );
    });
  });

  test('kutu zaten açıksa aynı örnek döner (çift açılış yarışı yok)', () async {
    final first = await EncryptedBoxOpener.open<Map>('l088_race');
    final second = await EncryptedBoxOpener.open<Map>('l088_race');
    expect(identical(first, second), isTrue);
  });

  test('registerExternallyEncrypted: HiveService kutusu açıcıdan istenirse '
      'düz-metin denemesi yapılmaz (Hive sessiz-silme koruması)', () async {
    // HiveService'in şifreli açtığı bir kutuyu taklit et.
    final cipher = HiveAesCipher(testKey);
    final serviceBox = await Hive.openBox<Map>(
      'l088_service',
      encryptionCipher: cipher,
    );
    await serviceBox.put('k', {'v': 'KorunacakVeri999'});
    await serviceBox.close();
    await EncryptedBoxOpener.registerExternallyEncrypted(['l088_service']);

    // Açıcı deftere bakar → doğrudan şifreli açar; Hive'ın "Recovering
    // corrupted box" silmesi tetiklenmez, veri yerindedir.
    final viaOpener = await EncryptedBoxOpener.open<Map>('l088_service');
    expect(
      viaOpener.get('k')?['v'],
      'KorunacakVeri999',
      reason: 'defter kaydı olmasaydı düz-metin denemesi kutuyu boşaltırdı',
    );
  });
}
