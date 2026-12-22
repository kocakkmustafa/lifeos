// L2-024: ağ kapısı yalnız izin kaydı ve hata günlüğü ayarı gerçekten
// okunabildiğinde açılır; kapalıyken istekler bekler, düşmez.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../helpers/consent_fixtures.dart' show resetConsentProcessState;

void main() {
  late Directory dir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    resetConsentProcessState();
    StartNetworkGate.debugReset();
    dir = await Directory.systemTemp.createTemp('lifeos_start_gate_');
    await HiveService.initForTesting(dir.path);
  });

  tearDown(() async {
    StartNetworkGate.debugReset();
    resetConsentProcessState();
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  // Kutular üretimdeki türleriyle istenir; başka türle istemek hata verir.
  final boxes = <String, BoxBase<dynamic> Function()>{
    'secure_settings': () => Hive.box<dynamic>('secure_settings'),
    'app_meta': () => Hive.box<Map>('app_meta'),
  };
  for (final MapEntry(key: box, value: find) in boxes.entries) {
    test('$box kapalı: kapı kapalı kalır', () async {
      await find().close();
      expect(StartNetworkGate.openAfterRead(), isFalse);
      expect(StartNetworkGate.isOpen, isFalse);
    });

    test('$box kapalı ve dosyası da yok: yine kapalı', () async {
      await find().deleteFromDisk();
      expect(StartNetworkGate.openAfterRead(), isFalse);
    });
  }

  test('açılışın izin okuması kapıyı açar', () async {
    await SecureSettingsConsentStore.persistBootClosure();
    expect(StartNetworkGate.isOpen, isTrue);
  });

  test('çözülemeyen izin kaydı kapıyı kapatmaz: izin kapalı sayılır', () async {
    await HiveService.writeSecureSetting(
      SecureSettingsConsentStore.recordsKey,
      '{bozuk',
    );
    expect(StartNetworkGate.openAfterRead(), isTrue);
    expect(const SecureSettingsConsentStore().read().entries, isEmpty);
  });

  group('kapı kapalıyken', () {
    late List<String> sent;
    late MockClient inner;
    Matcher dropped() => throwsA(isA<http.ClientException>());

    setUp(() {
      BackupLifecycle.debugResetForTesting();
      sent = [];
      inner = MockClient((request) async {
        sent.add(request.url.path);
        return http.Response('', 200);
      });
    });

    test('bekleyen istek, arada cihaz verisi silinirse gitmez', () async {
      final link = expectLater(
        StartGatedHttpClient(inner).post(Uri.https('gate.invalid', '/token')),
        dropped(),
      );
      await Future<void>.delayed(Duration.zero);
      await BackupLifecycle.wipe(() async {});
      expect(StartNetworkGate.openAfterRead(), isTrue);
      await link;
      expect(sent, isEmpty);
    });

    test('silme sürerken istek bekletilmez', () async {
      await BackupLifecycle.wipe(
        () => expectLater(
          StartGatedHttpClient(
            inner,
          ).post(Uri.https('gate.invalid', '/logout')),
          dropped(),
        ),
      );
      expect(sent, isEmpty);
    });

    test('izin eşitlemesi hemen düşer, sonradan gönderilmez', () async {
      await expectLater(
        StartGatedHttpClient.failing(
          inner,
        ).delete(Uri.https('gate.invalid', '/')),
        dropped(),
      );
      expect(StartNetworkGate.openAfterRead(), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(sent, isEmpty);
    });
  });

  test('istek kapı açılana kadar bekler, sonra sırayla gider', () async {
    final sent = <String>[];
    final client = StartGatedHttpClient(
      MockClient((request) async {
        sent.add(request.url.path);
        return http.Response('', 200);
      }),
    );
    final both = Future.wait([
      client.get(Uri.https('gate.invalid', '/1')),
      client.get(Uri.https('gate.invalid', '/2')),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(sent, isEmpty);
    expect(StartNetworkGate.openAfterRead(), isTrue);
    await both;
    expect(sent, ['/1', '/2']);
  });
}
