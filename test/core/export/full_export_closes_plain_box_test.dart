import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// LIFE-257: dışa aktarım kendi düz açtığı (önceden açık olmayan) kayıtsız
/// kutuyu okuma sonunda kapatır; önceden açık kutuya dokunmaz.
Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

void main() {
  const closed = 'life_habits';
  const preOpen = 'education_plans';
  final key = List<int>.generate(32, (i) => i + 3);
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('full_export_close_plain');
    Hive.init(tmp.path);
    final a = await Hive.openBox<Map>(closed);
    await a.put('guest::h1', {'name': 'su-ic'});
    await a.close();
    final b = await Hive.openBox<Map>(preOpen);
    await b.put('guest::p1', {'ders': 'mat'});
    await b.close();
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  FullExportService service() =>
      FullExportService(databases: const {}, appVersion: '9.9.9');

  tearDown(() {
    FullExportService.debugBeforePlainOpen = null;
    FullExportService.debugCloseOwned = null;
  });

  test('denetim ile açılış arasında başkası kutuyu açarsa: kapatılmaz, '
      'aynı örnek açık', () async {
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    late Box<Map> foreign;
    FullExportService.debugBeforePlainOpen = (name) async {
      if (name == closed) foreign = await Hive.openBox<Map>(closed);
    };
    final zip = _unzip(await service().buildZip());
    expect(zip['boxes/$closed.json'], contains('su-ic'));
    expect(Hive.isBoxOpen(closed), isTrue);
    expect(identical(Hive.box<Map>(closed), foreign), isTrue);
  });

  test('kapatma hatası dökümü bozmaz: veri ZIP\'te, errors boş', () async {
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    FullExportService.debugCloseOwned = (b) async {
      await b.close();
      throw StateError('kapatma-hatasi');
    };
    final zip = _unzip(await service().buildZip());
    expect(zip['boxes/$closed.json'], contains('su-ic'));
    final manifest = jsonDecode(zip['manifest.json']!) as Map;
    expect(manifest['errors'], isEmpty);
  });

  for (final hasKey in [false, true]) {
    test('anahtar ${hasKey ? 'VAR' : 'YOK'}: kendi açtığı kutu kapanır, '
        'önceden açık kutu aynı örnek ve açık', () async {
      EncryptedBoxOpener.debugCipherProvider = () async =>
          hasKey ? HiveAesCipher(key) : null;
      final live = await Hive.openBox<Map>(preOpen);
      final zip = _unzip(await service().buildZip());
      expect(zip['boxes/$closed.json'], contains('su-ic'));
      expect(zip['boxes/$preOpen.json'], contains('mat'));
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      expect(manifest['errors'], isEmpty);
      expect(Hive.isBoxOpen(closed), isFalse);
      expect(Hive.isBoxOpen(preOpen), isTrue);
      expect(identical(Hive.box<Map>(preOpen), live), isTrue);
      expect(live.get('guest::p1'), {'ders': 'mat'});
      if (hasKey) {
        final b = await EncryptedBoxOpener.open<Map>(closed);
        expect(b.get('guest::h1'), {'name': 'su-ic'});
        expect(await EncryptedBoxOpener.isCommitted(closed), isTrue);
        final bytes = await File('${tmp.path}/$closed.hive').readAsBytes();
        expect(
          utf8.decode(bytes, allowMalformed: true),
          isNot(contains('su-ic')),
        );
      }
    });
  }
}
