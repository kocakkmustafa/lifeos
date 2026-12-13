import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/export_value_codec.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

import '../../helpers/test_box_cipher.dart';

Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

/// `keys` hata verebilen, `close` çağrısını sayan sahte kutu.
class _FakeBox implements Box<dynamic> {
  _FakeBox({this.readError});
  final Object? readError;
  int closed = 0;

  @override
  Iterable<dynamic> get keys => throw readError ?? StateError('yok');

  @override
  Future<void> close() async {
    closed++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('full_export_guards');
    Hive.init(tmp.path);
    // LIFE-234: anahtarsız (null) sağlayıcıyla açıcı artık kutuyu düz AÇMAZ,
    // fırlatır; "başka akışın open çağrısı" senaryosu anahtarlı uygulamayı
    // taklit eder (test anahtarı).
    useTestBoxCipher();
    // Uygulama bu kutuları `Box<Map>` olarak açar; veri de Map'tir.
    final pre = await Hive.openBox<Map>('lifeos_lifestyle');
    await pre.put('guest::k', {'v': 'degerA'});
    await pre.close();
    final open = await Hive.openBox<Map>('app_meta');
    await open.put('bloodType', {'v': 'AB-negatif'});
  });

  tearDownAll(() async {
    clearTestBoxCipher();
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  FullExportService service() =>
      FullExportService(databases: const {}, appVersion: '9.9.9');

  setUp(() async {
    if (Hive.isBoxOpen('lifeos_lifestyle')) {
      await Hive.box<Map>('lifeos_lifestyle').close();
    }
  });

  test(
    '(a) dışa aktarım öncesi açık olan ve kendi açtığı kutu: ikisi de açık ve okunabilir',
    () async {
      expect(Hive.isBoxOpen('app_meta'), isTrue);
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isFalse);
      final zip = _unzip(await service().buildZip());
      expect(zip['boxes/app_meta.json'], contains('AB-negatif'));
      expect(zip['boxes/lifeos_lifestyle.json'], contains('degerA'));
      expect(Hive.isBoxOpen('app_meta'), isTrue);
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isTrue);
      expect(Hive.box<Map>('lifeos_lifestyle').get('guest::k'), {
        'v': 'degerA',
      });
      expect(Hive.box<Map>('app_meta').get('bloodType'), {'v': 'AB-negatif'});
    },
  );

  test(
    '(a) eşzamanlı iki dışa aktarım + başka akışın open çağrısı: hata yok, kutu açık',
    () async {
      // LIFE-234: anahtarlı açıcı kayıtsız düz kutuyu göçürür; göç ile
      // dışa aktarım yarışı bu testin konusu değil (ayrı bilet). Kutu önce
      // tek başına göçer ve kapanır; eşzamanlı koşu kayıtlı kutuda yapılır.
      final migrated = await EncryptedBoxOpener.open<Map>('lifeos_lifestyle');
      await migrated.close();
      final results = await Future.wait<Object>([
        service().buildZip(),
        service().buildZip(),
        EncryptedBoxOpener.open<Map>('lifeos_lifestyle'),
      ]);
      for (final r in results.whereType<Uint8List>()) {
        final zip = _unzip(r);
        final manifest = jsonDecode(zip['manifest.json']!) as Map;
        expect(manifest['errors'], isEmpty);
        expect(zip['boxes/lifeos_lifestyle.json'], contains('degerA'));
      }
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isTrue);
      expect(Hive.box<Map>('lifeos_lifestyle').get('guest::k'), {
        'v': 'degerA',
      });
    },
  );

  test('(a) kutuyu başka akış açmış: açık olan okunur, açık kalır', () async {
    // LIFE-234: önceki test kutuyu açıcıyla şifreliye göçürmüş olabilir;
    // "başka akış" uygulamanın kendi açıcısıdır (düz/şifreli iki durumda da).
    final other = await EncryptedBoxOpener.open<Map>('lifeos_lifestyle');
    final zip = _unzip(await service().buildZip());
    expect(zip['boxes/lifeos_lifestyle.json'], contains('degerA'));
    expect(other.isOpen, isTrue);
  });

  test(
    'dışa aktarım kutu kapatmaz; okuma hatası manifestte asıl hata',
    () async {
      final box = _FakeBox(readError: const FormatException('ASIL'));
      final svc = FullExportService(
        databases: const {},
        appVersion: '9.9.9',
        boxOpener: (name) async => name == 'lifeos_daily' ? box : null,
      );
      final zip = _unzip(await svc.buildZip());
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      expect(manifest['errors'], [
        {
          'name': 'lifeos_daily',
          'type': 'hive_box',
          'error_type': 'FormatException',
        },
      ]);
      expect(box.closed, 0);
    },
  );

  test('(c) yeni sır adları ZIP\'te 0', () async {
    const names = [
      'authorization',
      'Authorization',
      'pin',
      'otp',
      'cvv',
      'pinCode',
      'userOtp',
      'accessToken',
      'apiKey',
      'refreshToken',
      'userJWTToken',
      'APIKey',
      'OTPCode',
      'passcode',
      'passwd',
      'pwd',
      'cookie',
      'credential',
      'userPasscode',
      'sessionCookie',
    ];
    final codec = ExportValueCodec();
    for (final n in names) {
      expect(codec.isSensitiveKey(n), isTrue, reason: n);
    }
    for (final n in [
      'pinned',
      'spinner',
      'optional',
      'title',
      'cvvx',
      'session',
      'sessionId',
      'workoutSession',
      'cookbook',
    ]) {
      expect(codec.isSensitiveKey(n), isFalse, reason: n);
    }
    final value = {for (final n in names) n: 'SIR-$n', 'title': 'gorunur'};
    final svc = FullExportService(
      databases: const {},
      appVersion: '9.9.9',
      boxOpener: (name) async =>
          name == 'lifeos_daily' ? _MapBox({'k': value}) : null,
    );
    final zip = _unzip(await svc.buildZip());
    final json = zip['boxes/lifeos_daily.json']!;
    expect(json, isNot(contains('SIR-')));
    expect(json, contains('gorunur'));
    final files = (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
    final f = files.firstWhere((f) => f['path'] == 'boxes/lifeos_daily.json');
    expect(f['redacted_keys'], names.length);
  });
}

class _MapBox extends _FakeBox {
  _MapBox(this.m);
  final Map<dynamic, dynamic> m;
  @override
  Iterable<dynamic> get keys => m.keys;
  @override
  dynamic get(dynamic key, {dynamic defaultValue}) => m[key] ?? defaultValue;
}
