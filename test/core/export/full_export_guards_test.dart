import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/export_value_codec.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

/// `keys` ve `close` hata verebilen sahte kutu.
class _FakeBox implements Box<dynamic> {
  _FakeBox({this.readError, this.closeError});
  final Object? readError;
  final Object? closeError;
  int closed = 0;

  @override
  Iterable<dynamic> get keys => throw readError ?? StateError('yok');

  @override
  Future<void> close() async {
    closed++;
    if (closeError != null) throw closeError!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('full_export_guards');
    Hive.init(tmp.path);
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    final pre = await Hive.openBox<dynamic>('lifeos_lifestyle');
    await pre.put('k', 'degerA');
    await pre.close();
    final open = await Hive.openBox<dynamic>('app_meta');
    await open.put('bloodType', 'AB-negatif');
  });

  tearDownAll(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  FullExportService service() =>
      FullExportService(databases: const {}, appVersion: '9.9.9');

  test(
    '(a) açık kutu dışa aktarımdan sonra hâlâ açık; kendi açtığı kapalı',
    () async {
      expect(Hive.isBoxOpen('app_meta'), isTrue);
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isFalse);
      final zip = _unzip(await service().buildZip());
      expect(zip['boxes/app_meta.json'], contains('AB-negatif'));
      expect(zip['boxes/lifeos_lifestyle.json'], contains('degerA'));
      expect(Hive.isBoxOpen('app_meta'), isTrue);
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isFalse);
    },
  );

  test(
    '(a) aynı kutuya eşzamanlı iki dışa aktarım: ikisi de eksiksiz, kutu kapalı',
    () async {
      final results = await Future.wait([
        service().buildZip(),
        service().buildZip(),
      ]);
      for (final r in results) {
        final zip = _unzip(r);
        final manifest = jsonDecode(zip['manifest.json']!) as Map;
        expect(manifest['errors'], isEmpty);
        expect(zip['boxes/lifeos_lifestyle.json'], contains('degerA'));
      }
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isFalse);
    },
  );

  test('(a) kutuyu başka akış açmış: açık olan okunur, kapatılmaz', () async {
    final other = await Hive.openBox<dynamic>('lifeos_lifestyle');
    final zip = _unzip(await service().buildZip());
    expect(zip['boxes/lifeos_lifestyle.json'], contains('degerA'));
    expect(other.isOpen, isTrue);
    await other.close();
  });

  test(
    '(b) okuma hatası + kapanış hatası: fırlatılan asıl hata (manifestte)',
    () async {
      final box = _FakeBox(
        readError: const FormatException('ASIL'),
        closeError: StateError('KAPANIS'),
      );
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
      expect(box.closed, 1);
    },
  );

  test(
    '(b) yalnız kapanış hatası: döküm yine tamam, hata yutulmaz ama fırlamaz',
    () async {
      final svc = FullExportService(
        databases: const {},
        appVersion: '9.9.9',
        boxOpener: (name) async => name == 'lifeos_daily'
            ? _EmptyBox(closeError: StateError('KAPANIS'))
            : null,
      );
      final zip = _unzip(await svc.buildZip());
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      expect(manifest['complete'], isTrue);
      expect(zip['boxes/lifeos_daily.json'], '[]');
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
    ];
    final codec = ExportValueCodec();
    for (final n in names) {
      expect(codec.isSensitiveKey(n), isTrue, reason: n);
    }
    for (final n in ['pinned', 'spinner', 'optional', 'title', 'cvvx']) {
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

class _EmptyBox extends _FakeBox {
  _EmptyBox({super.closeError});
  @override
  Iterable<dynamic> get keys => const [];
}

class _MapBox extends _FakeBox {
  _MapBox(this.m);
  final Map<dynamic, dynamic> m;
  @override
  Iterable<dynamic> get keys => m.keys;
  @override
  dynamic get(dynamic key, {dynamic defaultValue}) => m[key] ?? defaultValue;
}
