// L2-025 · Son yazımı yarım kalmış şifreli kutu: ondan önceki satırlar okunur
// kalır, kullanıcı yıkıcı sıfırlamaya yönlendirilmez. Dosyanın tam kopyası
// saklanır, yalnız yarım son satır atılır ve yalnız ilk satır anahtarı
// kanıtlıyorsa. Her başka durumda hiçbir dosyaya dokunulmaz.
//
// Gerçek dosyalar, gerçek açılış sırası (`HiveService.initForTesting`).
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/torn_box_repair.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  final right = HiveAesCipher(List.generate(32, (i) => (i * 11 + 5) % 256));
  final wrong = HiveAesCipher(List.filled(32, 99));

  /// Biri HiveService'in kendi açtığı, biri yalnız açıcıdan geçen kutu.
  const boxes = ['vehicles_data', 'bloodwork_entries'];
  Map<String, Map<String, String>> rows(String box, [int count = 20]) => {
    for (var i = 0; i < count; i++) 'k$i': {'v': '${box}_${i}_${'x' * 40}'},
  };

  File file(String name) => File('${dir.path}/$name');
  File copyOf(String box) => file('$box.hive${TornBoxRepair.suffix}');

  Map<String, String> snapshot() => {
    for (final f in dir.listSync().whereType<File>())
      f.uri.pathSegments.last:
          '${f.lengthSync()}:${sha256.convert(f.readAsBytesSync())}',
  };

  Future<void> close() async {
    await HiveService.closeForTransfer();
  }

  Future<void> boot(HiveAesCipher key) =>
      HiveService.initForTesting(dir.path, cipher: key);

  void cut(String name, int bytes) {
    final all = file(name).readAsBytesSync();
    file(
      name,
    ).writeAsBytesSync(Uint8List.sublistView(all, 0, all.length - bytes));
  }

  /// Uzunluğu bozulmuş satırın başlangıcı: [index]. satır.
  int rowStart(Uint8List bytes, int index) {
    var at = 0;
    for (var i = 0; i < index; i++) {
      at += ByteData.sublistView(bytes).getUint32(at, Endian.little);
    }
    return at;
  }

  Future<Map<dynamic, dynamic>> read(String box) async =>
      (await EncryptedBoxOpener.open<Map>(box)).toMap();

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('lifeos_l2_025_torn_');
    await boot(right);
    for (final name in boxes) {
      final box = await EncryptedBoxOpener.open<Map>(name);
      await box.putAll(rows(name));
      await box.flush();
    }
    await close();
  });
  tearDown(() async {
    await close();
    dir.deleteSync(recursive: true);
  });

  for (final name in boxes) {
    for (final bytes in [1, 3, 60]) {
      test('$name: son satırdan $bytes bayt eksik → önceki 19 satır açılır, '
          'kopya durur', () async {
        cut('$name.hive', bytes);
        final torn = file('$name.hive').readAsBytesSync();
        await boot(right);
        expect(await read(name), rows(name, 19));
        expect(copyOf(name).readAsBytesSync(), torn);
        // Onarılan kutuya yazılır ve sonraki açılışta her şey yerindedir.
        final box = await EncryptedBoxOpener.open<Map>(name);
        await box.put('yeni', {'v': 'sonra'});
        await close();
        await boot(right);
        expect(await read(name), {
          ...rows(name, 19),
          'yeni': {'v': 'sonra'},
        });
        // Kutu sağlam açıldı: kopya artık gereksiz.
        expect(copyOf(name).existsSync(), isFalse);
      });
    }

    test('$name: dosyanın sonu sıfırla dolmuş (güç kesintisi)', () async {
      file(
        '$name.hive',
      ).writeAsBytesSync(Uint8List(512), mode: FileMode.append);
      await boot(right);
      expect(await read(name), rows(name));
      expect(copyOf(name).existsSync(), isTrue);
    });
  }

  test('defterin kendi son yazımı yarım: açılış durmaz', () async {
    cut('box_cipher_registry.hive', 2);
    await boot(right);
    for (final name in boxes) {
      expect(await read(name), rows(name));
    }
  });

  group('dokunulmaz', () {
    Future<void> expectUntouched(HiveAesCipher key, {String? only}) async {
      final before = snapshot();
      try {
        await boot(key);
        await read(boxes.last);
        fail('açılmamalıydı');
      } on HiveError catch (_) {
      } on StateError catch (_) {}
      await close();
      final after = snapshot();
      for (final name in only == null ? before.keys : [only]) {
        expect(after[name], before[name], reason: name);
      }
      expect(after.keys.where((n) => n.contains('torn')), isEmpty);
    }

    test('hatalı anahtar: hiçbir dosya değişmez, yeni dosya yok', () async {
      for (final name in boxes) {
        cut('$name.hive', 3);
      }
      cut('box_cipher_registry.hive', 2);
      file('vehicles_data.hivec').writeAsStringSync('yarim sikistirma');
      file('onboarding_flags.hive').deleteSync();
      final before = snapshot();
      await expectLater(
        boot(wrong),
        throwsA(isA<EncryptedBoxKeyUnavailableException>()),
      );
      await close();
      expect(snapshot(), before);
      // Doğru anahtar dönünce satırlar yerinde.
      await boot(right);
      for (final name in boxes) {
        expect(await read(name), rows(name, 19));
      }
    });

    test('ilk satırı bile tam değil: anahtar kanıtlanamaz', () async {
      final bytes = file('bloodwork_entries.hive').readAsBytesSync();
      cut('bloodwork_entries.hive', bytes.length - 11);
      await expectUntouched(right, only: 'bloodwork_entries.hive');
    });

    test('ortadaki satırın uzunluğu bozuk: arkasındaki sağlam satırlar '
        '"yarım son satır" sanılmaz', () async {
      final bytes = file('bloodwork_entries.hive').readAsBytesSync();
      ByteData.sublistView(
        bytes,
      ).setUint32(rowStart(bytes, 5), 0x7fffffff, Endian.little);
      file('bloodwork_entries.hive').writeAsBytesSync(bytes);
      await expectUntouched(right, only: 'bloodwork_entries.hive');
    });

    test('ortadaki satırın içeriği bozuk + son satır yarım', () async {
      final bytes = file('bloodwork_entries.hive').readAsBytesSync();
      bytes[rowStart(bytes, 5) + 20] ^= 0xff;
      file('bloodwork_entries.hive').writeAsBytesSync(bytes);
      cut('bloodwork_entries.hive', 3);
      await expectUntouched(right, only: 'bloodwork_entries.hive');
    });

    /// Kopyanın yerinde silinemeyen bir klasör var (dolu disk gibi: kopya
    /// yazılamaz).
    void blockCopy(String box) {
      Directory(copyOf(box).path).createSync();
      File('${copyOf(box).path}/x').createSync();
    }

    test('kopya yazılamıyor, açılışın gerektirmediği kutu: açılış sürer, kutu '
        'kısalmaz', () async {
      cut('bloodwork_entries.hive', 3);
      final before = snapshot()['bloodwork_entries.hive'];
      blockCopy('bloodwork_entries');
      await boot(right);
      expect(await read('vehicles_data'), rows('vehicles_data'));
      await expectLater(read('bloodwork_entries'), throwsA(isA<HiveError>()));
      await close();
      expect(snapshot()['bloodwork_entries.hive'], before);
      expect(file('bloodwork_entries.hive.torn.tmp').existsSync(), isFalse);
      // Yer açıldı: sonraki açılış onarır.
      Directory(copyOf('bloodwork_entries').path).deleteSync(recursive: true);
      await boot(right);
      expect(await read('bloodwork_entries'), rows('bloodwork_entries', 19));
    });

    test('kopya yazılamıyor, açılışın gerektirdiği kutu: dosya hatası '
        '("bozuk" değil), kutu kısalmaz', () async {
      cut('vehicles_data.hive', 3);
      final before = snapshot()['vehicles_data.hive'];
      blockCopy('vehicles_data');
      await expectLater(boot(right), throwsA(isA<FileSystemException>()));
      await close();
      expect(snapshot()['vehicles_data.hive'], before);
    });
  });

  group('dosya hatası', () {
    void chmod(String mode, String path) =>
        expect(Process.runSync('chmod', [mode, path]).exitCode, 0);

    test('okunamayan tek özellik kutusu, anahtarı başka kutu kanıtlıyor: '
        'açılış sürer', () async {
      final path = file('bloodwork_entries.hive').path;
      chmod('000', path);
      try {
        await boot(right);
        expect(await read('vehicles_data'), rows('vehicles_data'));
      } finally {
        chmod('600', path);
      }
    });

    test('okunamayan kutu dışında kanıt yok: anahtar kabul edilmez, hiçbir '
        'dosya değişmez', () async {
      for (final f in dir.listSync().whereType<File>()) {
        if (!f.path.endsWith('/bloodwork_entries.hive')) f.deleteSync();
      }
      final before = snapshot();
      final path = file('bloodwork_entries.hive').path;
      chmod('000', path);
      try {
        await expectLater(boot(wrong), throwsA(isA<FileSystemException>()));
      } finally {
        chmod('600', path);
      }
      expect(snapshot(), before);
    });

    test('sağlam kutunun eski kopyası silinemiyor: hata yükselmez', () {
      final box = file('vehicles_data.hive');
      final copy = copyOf('vehicles_data')..writeAsBytesSync([1]);
      chmod('500', dir.path);
      try {
        expect(TornBoxRepair.run(box, right.calculateKeyCrc()), isFalse);
      } finally {
        chmod('700', dir.path);
      }
      expect(copy.existsSync(), isTrue);
    });
  });

  group('defter eksikse kutunun kendisi kanıttır', () {
    for (final (label, breakLedger) in <(String, void Function(File))>[
      ('yok', (f) => f.deleteSync()),
      ('boş', (f) => f.writeAsBytesSync(const [])),
      (
        'ilk kaydı yarım',
        (f) => f.writeAsBytesSync(f.readAsBytesSync().sublist(0, 9)),
      ),
    ]) {
      test('defter $label: hatalı anahtar hiçbir şeyi değiştirmez, doğru '
          'anahtar her satırı açar', () async {
        breakLedger(file('box_cipher_registry.hive'));
        // Henüz düz kalmış eski kutu hatalı anahtarla göç etmemeli.
        file('lifeos_categories.hive').deleteSync();
        Hive.init(dir.path);
        final plain = await Hive.openBox<Map>('lifeos_categories');
        await plain.put('guest::a', {'title': 'eski'});
        await plain.close();
        final before = snapshot();
        await expectLater(
          boot(wrong),
          throwsA(isA<EncryptedBoxKeyUnavailableException>()),
        );
        await close();
        expect(snapshot(), before);

        await boot(right);
        for (final name in boxes) {
          expect(await read(name), rows(name));
        }
        expect((await read('lifeos_categories'))['guest::a'], {
          'title': 'eski',
        });
      });
    }
  });

  test('kutu boşalınca ya da kaldırılınca kopyası da gider', () async {
    for (final empty in [true, false]) {
      cut('bloodwork_entries.hive', 3);
      await boot(right);
      expect(copyOf('bloodwork_entries').existsSync(), isTrue);
      final box = await EncryptedBoxOpener.open<Map>('bloodwork_entries');
      await box.clear();
      await close();
      if (!empty) file('bloodwork_entries.hive').deleteSync();
      await boot(right);
      expect(copyOf('bloodwork_entries').existsSync(), isFalse);
      final again = await EncryptedBoxOpener.open<Map>('bloodwork_entries');
      await again.putAll(rows('bloodwork_entries'));
      await close();
    }
  });

  test('yalnız .hivec kalmış ve o da yarım: onarılır, silmede kopyası '
      'kalmaz', () async {
    cut('bloodwork_entries.hive', 3);
    file(
      'bloodwork_entries.hive',
    ).renameSync(file('bloodwork_entries.hivec').path);
    await boot(right);
    expect(await read('bloodwork_entries'), rows('bloodwork_entries', 19));
    await HiveService.clearScopeData('hesap-a');
    expect(dir.listSync().where((f) => f.path.contains('.torn')), isEmpty);
  });

  group('silmede kopya kalmaz', () {
    setUp(() async {
      cut('bloodwork_entries.hive', 3);
      await boot(right);
      expect(copyOf('bloodwork_entries').existsSync(), isTrue);
    });
    tearDown(() {
      expect(copyOf('bloodwork_entries').existsSync(), isFalse);
    });

    test('hesap silme (yalnız bir hesap)', () async {
      await HiveService.clearScopeData('hesap-a');
    });
    test('bütün veriyi silme', HiveService.clearAllUserData);
    test('cihazı sıfırlama', () async {
      await HiveService.wipeAllDeviceBoxes(supportDir: dir);
    });
  });
}
