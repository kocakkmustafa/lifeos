// YENİ-10 dilim 5 (c): 1.6.x'in düz app_meta'ya yazdığı ham eşitleme hata
// metni açılışta koda indirgenir; sayı/zaman korunur; ikinci koşu değişmez.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/sync_meta_sanitizer.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';

void main() {
  late Directory tempDir;
  const probe = 'ESKI_HATA_PROBE_YENI10E';
  final key = List<int>.generate(32, (i) => (i * 11 + 5) % 256);

  Map<String, dynamic> legacyMeta() => {
    'deviceId': 'd1',
    'scopes': {
      'user-a': {
        'locale': 'tr',
        'lastSyncError': 'SocketException: $probe host=x',
        'syncLogs': [
          {'at': 30, 'status': 'error', 'message': 'Exception: $probe'},
          {'at': 20, 'status': 'ok'},
          {
            'at': 10,
            'status': 'quota_exceeded',
            'message': 'sync_quota_exceeded',
          },
          {'at': 5, 'status': 'held_resurrection', 'count': 3},
        ],
      },
      'user-b': {'lastSyncError': 'network'},
    },
  };

  bool rawHas(String needle) {
    final bytes = File('${tempDir.path}/app_meta.hive').readAsBytesSync();
    return utf8.decode(bytes, allowMalformed: true).contains(needle);
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10e_meta_');
    ScopeService.setCurrentUserId(null);
  });

  tearDown(() async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('saf işlev: ileti gider, sayı/zaman/durum korunur, ikinci kez null', () {
    final once = SyncMetaSanitizer.sanitize(legacyMeta())!;
    final a = (once['scopes'] as Map)['user-a'] as Map;
    expect(a['lastSyncError'], kSyncErrUnknown);
    final logs = (a['syncLogs'] as List).cast<Map>();
    expect(logs.length, 4);
    expect([for (final l in logs) l['at']], [30, 20, 10, 5]);
    expect(
      [for (final l in logs) l['status']],
      ['error', 'ok', 'quota_exceeded', 'held_resurrection'],
    );
    expect(logs.any((l) => l.containsKey('message')), isFalse);
    expect(logs[0]['code'], kSyncErrLegacy);
    expect(logs[1].containsKey('code'), isFalse);
    expect(logs[2]['code'], 'sync_quota_exceeded');
    expect(logs[3]['count'], 3);
    expect(a['locale'], 'tr');
    expect(
      ((once['scopes'] as Map)['user-b'] as Map)['lastSyncError'],
      'network',
    );
    expect(jsonEncode(once), isNot(contains(probe)));
    expect(SyncMetaSanitizer.sanitize(once), isNull);
  });

  for (final withKey in [false, true]) {
    test('açılış göçü (anahtar ${withKey ? 'var' : 'yok'}): metin diskten de '
        'gider; yeniden başlatma aynı sonucu verir', () async {
      final cipher = withKey ? HiveAesCipher(key) : null;
      await HiveService.initForTesting(tempDir.path, cipher: cipher);
      await HiveService.writeAppMeta(legacyMeta());
      await Hive.close();
      expect(rawHas(probe), isTrue, reason: 'ön koşul: ham metin diskte');

      await HiveService.initForTesting(tempDir.path, cipher: cipher);
      final after = jsonEncode(HiveService.readAppMeta());
      await Hive.close();
      expect(after, isNot(contains(probe)));
      expect(rawHas(probe), isFalse);

      // Yeniden başlatma: aynı sonuç.
      await HiveService.initForTesting(tempDir.path, cipher: cipher);
      expect(jsonEncode(HiveService.readAppMeta()), after);
      ScopeService.setCurrentUserId('user-a');
      final logs = HiveService.readSyncLogs();
      expect(logs.length, 4);
      expect(logs.first['at'], 30);
      expect(logs.first['code'], kSyncErrLegacy);
      expect(HiveService.readScopedMeta()['lastSyncError'], kSyncErrUnknown);
    });
  }
}
