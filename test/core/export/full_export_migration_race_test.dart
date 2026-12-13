import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// LIFE-252: tam dışa aktarım ile `EncryptedBoxOpener` göçü aynı kayıtsız
/// kutuda yarışırsa sıra kapıyla (Completer) belirlenir; iki sırada da düz
/// yazım yok, manifestte hata yok, veri kaybı yok.
Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

void main() {
  const box = 'life_habits';
  final key = List<int>.generate(32, (i) => i + 7);
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('full_export_race');
    Hive.init(tmp.path);
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    final habits = await Hive.openBox<Map>(box);
    await habits.put('h1', {'name': 'su-ic'});
    await habits.close();
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    FullExportService.debugAfterBoxOpened = null;
    EncryptedBoxOpener.debugLockWaiting = null;
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  FullExportService service() =>
      FullExportService(databases: const {}, appVersion: '9.9.9');

  Future<void> expectEncryptedAndIntact() async {
    expect(await EncryptedBoxOpener.isCommitted(box), isTrue);
    final b = await EncryptedBoxOpener.open<Map>(box);
    expect(b.get('h1'), {'name': 'su-ic'});
    await b.close();
    // Düz yazım yok: şifresiz açmak (kurtarmasız) başarısız olmalı ya da
    // düz anahtar okunamamalı; kayıt defteri şifreli diyor, dosya düz değil.
    final bytes = await File('${tmp.path}/$box.hive').readAsBytes();
    expect(utf8.decode(bytes, allowMalformed: true), isNot(contains('su-ic')));
  }

  test(
    'sıra 1: göç önce başlar, dışa aktarım kapıda bekler, veri tam',
    () async {
      final entered = Completer<void>();
      final gate = Completer<void>();
      EncryptedBoxOpener.debugCipherProvider = () async {
        if (!entered.isCompleted) entered.complete();
        await gate.future;
        return HiveAesCipher(key);
      };
      final opening = EncryptedBoxOpener.open<Map>(box);
      await entered.future; // açıcı kilidi tuttu, göç kapıda
      var exportTouched = false;
      final waiting = Completer<void>();
      final touched = Completer<void>();
      FullExportService.debugAfterBoxOpened = (name) async {
        if (name == box) {
          exportTouched = true;
          if (!touched.isCompleted) touched.complete();
        }
      };
      EncryptedBoxOpener.debugLockWaiting = (name) {
        if (name == box && !waiting.isCompleted) waiting.complete();
      };
      final export = service().buildZip();
      // Olumlu kanıt (süre/tur yok): dışa aktarım ya kilitte BEKLER ya da
      // kutuya dokunur; kilit yoksa ikincisi olur ve test düşer.
      await Future.any([waiting.future, touched.future]);
      expect(
        waiting.isCompleted,
        isTrue,
        reason: 'dışa aktarım kilitte beklemeli',
      );
      expect(exportTouched, isFalse, reason: 'dışa aktarım kilidi aşmamalı');
      expect(Hive.isBoxOpen(box), isFalse);
      gate.complete();
      final opened = await opening;
      expect(opened.get('h1'), {'name': 'su-ic'});
      final zip = _unzip(await export);
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      expect(manifest['errors'], isEmpty);
      expect(zip['boxes/$box.json'], contains('su-ic'));
      await expectEncryptedAndIntact();
    },
  );

  test(
    'sıra 2: dışa aktarım düz açıp tutar, göç ardından; düz oturum kalmaz',
    () async {
      final read = Completer<void>();
      final gate = Completer<void>();
      FullExportService.debugAfterBoxOpened = (name) async {
        if (name != box) return;
        if (!read.isCompleted) {
          read.complete();
          await gate.future;
        }
      };
      final export = service().buildZip();
      await read.future; // dışa aktarım kutuyu düz açtı, kilitte
      expect(Hive.isBoxOpen(box), isTrue);
      final waiting = Completer<void>();
      EncryptedBoxOpener.debugLockWaiting = (name) {
        if (name == box && !waiting.isCompleted) waiting.complete();
      };
      final opening = EncryptedBoxOpener.open<Map>(box);
      // Olumlu kanıt: açıcı kilitte kuyruğa girdi; göç başlayamaz.
      await waiting.future;
      expect(await EncryptedBoxOpener.isCommitted(box), isFalse);
      expect(Hive.box<Map>(box).isOpen, isTrue);
      gate.complete();
      final zip = _unzip(await export);
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      expect(manifest['errors'], isEmpty);
      expect(zip['boxes/$box.json'], contains('su-ic'));
      final opened = await opening;
      expect(opened.get('h1'), {'name': 'su-ic'});
      await opened.close();
      await expectEncryptedAndIntact();
    },
  );

  test('bayat işaret: düz örnek başka yerden kapanıp şifreli açılırsa, '
      'açıcı canlı şifreli örneği kapatmaz', () async {
    await service().buildZip(); // kutu düz açık kalır, işaretlenir
    expect(EncryptedBoxOpener.isExportPlain(box), isTrue);
    await Hive.box<Map>(box).close();
    await Hive.deleteBoxFromDisk(box);
    // Canlı örnek düz, defterde kayıtsız: bayat işaret varken açıcı onu
    // kapatıp göçe sokmamalı (başka akışın örneği).
    final live = await Hive.openBox<Map>(box);
    await live.put('h1', {'name': 'su-ic'});
    final got = await EncryptedBoxOpener.open<Map>(box);
    expect(identical(got, live), isTrue);
    expect(live.isOpen, isTrue);
    expect(EncryptedBoxOpener.isExportPlain(box), isFalse);
  });
}
