// L2-025 · Hatalı/eksik anahtar ve yarıda kesilme: hiçbir dosya kısalmaz,
// silinmez ya da boş yaratılmaz; doğru anahtar sonradan bütün satırları açar.
//
// Gerçek dosyalar (geçici klasör); dosya katmanında sahte yok. Her deneme
// klasördeki BÜTÜN dosyaların (kutu, hazırlık, `.hivec`, `.lock`, defter)
// boyutunu ve SHA-256 özetini karşılaştırır.
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_plain_migration.dart';

void main() {
  late Directory dir;
  final right = HiveAesCipher(List.generate(32, (i) => (i * 11 + 5) % 256));
  final wrong = HiveAesCipher(List.filled(32, 99));
  final rows = {for (var i = 0; i < 20; i++) 'k$i': 'SATIR_${i}_${'x' * 40}'};

  File file(String name) => File('${dir.path}/$name');
  void useKey(HiveAesCipher? key) =>
      EncryptedBoxOpener.debugCipherProvider = () async => key;

  /// Klasördeki her dosya: ad → boyut + özet.
  Map<String, String> snapshot() => {
    for (final f in dir.listSync().whereType<File>())
      f.uri.pathSegments.last:
          '${f.lengthSync()}:${sha256.convert(f.readAsBytesSync())}',
  };

  Future<void> write(
    String name,
    Map<String, String> values, {
    HiveAesCipher? key,
  }) async {
    final box = await Hive.openBox<String>(
      name,
      encryptionCipher: key,
      crashRecovery: false,
    );
    await box.putAll(values);
    await box.flush();
    await box.close();
  }

  Future<void> ledger(String name, Object state) async {
    final reg = await Hive.openBox<dynamic>('box_cipher_registry');
    await reg.put(name, state);
    await reg.close();
  }

  /// Dosyanın yalnız ilk [length] baytı yazılabildi, sonra güç kesildi.
  void tearTo(String name, int length) {
    final bytes = file(name).readAsBytesSync();
    file(name).writeAsBytesSync(Uint8List.sublistView(bytes, 0, length));
  }

  Future<void> expectRefusedUntouched(String name) async {
    await Hive.close();
    final before = snapshot();
    await expectLater(EncryptedBoxOpener.open<String>(name), throwsA(anything));
    await Hive.close();
    expect(snapshot(), before);
  }

  Future<void> expectAllRows(String name) async {
    useKey(right);
    final box = await EncryptedBoxOpener.open<String>(name);
    expect(box.toMap(), rows);
    await Hive.close();
    final again = await EncryptedBoxOpener.open<String>(name);
    expect(again.toMap(), rows);
    await Hive.close();
    expect(file('${name}__enc.hive').existsSync(), isFalse);
  }

  setUp(() {
    dir = Directory.systemTemp.createTempSync('lifeos_l2_025_');
    Hive.init(dir.path);
    useKey(right);
  });
  tearDown(() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    HiveService.debugResetInitializedForTesting();
    dir.deleteSync(recursive: true);
  });

  for (final (label, key) in [('hatalı', wrong), ('eksik', null)]) {
    group('$label anahtar', () {
      test('şifreli kutu + çökmeden kalan .lock ve .hivec: hepsi '
          'aynen', () async {
        await write('dolu', rows, key: right);
        await ledger('dolu', true);
        file('dolu.lock').writeAsStringSync('{"isolated":false}');
        file(
          'dolu.hivec',
        ).writeAsBytesSync(file('dolu.hive').readAsBytesSync().sublist(0, 60));
        useKey(key);
        await expectRefusedUntouched('dolu');
        await expectAllRows('dolu');
      });

      test('yalnız .hivec kalmış kutu: ad değişmez, satırlar durur', () async {
        await write('sikisik', rows, key: right);
        await ledger('sikisik', true);
        file('sikisik.hive').renameSync(file('sikisik.hivec').path);
        useKey(key);
        await expectRefusedUntouched('sikisik');
        await expectAllRows('sikisik');
      });

      test('düz eski kutu göç etmez: düz kaynak silinmez', () async {
        await write('kanit', {'a': 'b'}, key: right);
        await ledger('kanit', true);
        await write('eski', rows);
        useKey(key);
        await expectRefusedUntouched('eski');
        await expectAllRows('eski');
      });

      test('yeni kutu boş yaratılmaz', () async {
        await write('kanit', rows, key: right);
        await ledger('kanit', true);
        useKey(key);
        await expectRefusedUntouched('yeni');
        expect(file('yeni.hive').existsSync(), isFalse);
      });

      for (final state in ['copying', 'promoting']) {
        test('$state aşamasında kesilen göç aynen durur', () async {
          await write('yarim', state == 'copying' ? rows : {'k0': 'YARIM'});
          await write('yarim__enc', rows, key: right);
          await ledger('yarim', state);
          useKey(key);
          await expectRefusedUntouched('yarim');
          await expectAllRows('yarim');
        });
      }
    });
  }

  group('yarıda kesilme + doğru anahtar', () {
    // 11 bayt: ilk satır bile tam değil. 700 bayt: birkaç satır tam.
    for (final length in [11, 700]) {
      test('copying: hazırlık kopyasının yalnız $length baytı yazılmış → düz '
          'kaynaktan yeniden kurulur', () async {
        await write('yirtik', rows);
        await write('yirtik__enc', rows, key: right);
        tearTo('yirtik__enc.hive', length);
        await ledger('yirtik', 'copying');
        await expectAllRows('yirtik');
      });
    }

    test('copying: hazırlık kopyası sıfır baytlarla dolmuş', () async {
      await write('sifir', rows);
      file('sifir__enc.hive').writeAsBytesSync(Uint8List(512));
      await ledger('sifir', 'copying');
      await expectAllRows('sifir');
    });

    test('tam hazırlık + sonradan boş yaratılmış asıl kutu: hazırlık '
        'boşaltılmaz', () async {
      await write('bos__enc', rows, key: right);
      file('bos.hive').createSync();
      await expectAllRows('bos');
    });

    test('tam hazırlık + asıl kutudan yalnız .lock kalmış', () async {
      await write('kilit__enc', rows, key: right);
      file('kilit.lock').writeAsStringSync('{"isolated":false}');
      await expectAllRows('kilit');
    });

    test('copying + düz kaynak kayıp: hata, kopya durur', () async {
      await write('kayip__enc', rows, key: right);
      file('kayip.lock').writeAsStringSync('');
      await ledger('kayip', 'copying');
      await expectRefusedUntouched('kayip');
    });

    test('şifreli kutunun son yazımı yarım: hata, dosya kısaltılmaz', () async {
      await write('kuyruk', rows, key: right);
      await ledger('kuyruk', true);
      tearTo('kuyruk.hive', file('kuyruk.hive').lengthSync() - 3);
      await expectRefusedUntouched('kuyruk');
      useKey(wrong);
      await expectRefusedUntouched('kuyruk');
    });
  });

  test('açılışta tamamlanamayan taşıma "tamam" sayılmaz: hazırlık kopyası '
      'sonraki açılışta silinmez', () async {
    // HiveService.init sırası: göç denenir (geçici hata), bütün kutular
    // doğrudan açılır (asıl kutu BOŞ yaratılır), sonra adlar deftere işlenir.
    await write('lifeos__enc', rows, key: right);
    await ledger('lifeos', 'promoting');
    useKey(null);
    final pending = await LegacyPlainMigration.run(
      names: ['lifeos'],
      keyAvailable: true,
      openTyped: EncryptedBoxOpener.open<dynamic>,
    );
    expect(pending, ['lifeos']);
    await Hive.close();
    useKey(right);
    await expectLater(
      HiveService.initForTesting(dir.path, cipher: right),
      throwsStateError,
    );
    expect(Hive.isBoxOpen('lifeos'), isFalse);
    await expectAllRows('lifeos');
  });

  test('karşı örnek: dolu şifreli asıl kutunun yanındaki bayat hazırlık '
      'açılışı durdurmaz', () async {
    await write('lifeos', rows, key: right);
    await write('lifeos__enc', {'k0': 'BAYAT'}, key: right);
    await HiveService.initForTesting(dir.path, cipher: right);
    expect(Hive.box<dynamic>('lifeos').toMap(), rows);
    await Hive.close();
    await expectAllRows('lifeos');
  });

  test('ön koşul: Hive kurtarması AÇIKKEN yarım ilk satırlı kutu hatalı '
      'anahtarla gerçekten sıfırlanır; açıcı aynı dosyaya dokunmaz', () async {
    await write('tehlike', rows, key: right);
    await ledger('tehlike', true);
    tearTo('tehlike.hive', 11);
    useKey(wrong);
    await expectRefusedUntouched('tehlike');
    final box = await Hive.openBox<String>('tehlike', encryptionCipher: wrong);
    await box.close();
    expect(file('tehlike.hive').lengthSync(), 0);
  });
}
