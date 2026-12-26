// YENİ-10 dilim 3: v1 göçünde doğrula-sonra-sil, defter esaslı atlama,
// anahtarsız hiçbir şey yazılmaz/silinmez, günlük kutuları şifreli.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_plain_migration.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 5 + 3) % 256);
  const boxA = 'legacy_box_a';
  const boxB = 'legacy_box_b';

  String probe(String box) => 'PROBE_${box.toUpperCase()}_YENI10C';

  Map<String, Map<dynamic, dynamic>> sample(String box) => {
    'k1': {
      'id': 1,
      'text': probe(box),
      'list': <int>[1, 2],
    },
    'k2': {'id': 2, 'text': '${probe(box)}_2'},
  };

  Future<void> seedPlain(Iterable<String> names) async {
    Hive.init(tempDir.path);
    for (final name in names) {
      final box = await Hive.openBox<Map>(name);
      await box.putAll(sample(name));
      await box.flush();
      await box.close();
    }
    await Hive.close();
  }

  bool rawContains(String box, String needle) {
    final f = File('${tempDir.path}/$box.hive');
    if (!f.existsSync()) return false;
    final bytes = f.readAsBytesSync();
    final p = utf8.encode(needle);
    for (var i = 0; i + p.length <= bytes.length; i++) {
      var ok = true;
      for (var j = 0; j < p.length; j++) {
        if (bytes[i + j] != p[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return true;
    }
    return false;
  }

  Future<List<String>> run(
    Iterable<String> names, {
    bool keyAvailable = true,
  }) async {
    Hive.init(tempDir.path);
    final pending = await LegacyPlainMigration.run(
      names: names,
      keyAvailable: keyAvailable,
      openTyped: EncryptedBoxOpener.open<Map>,
    );
    await Hive.close();
    return pending;
  }

  Future<String?> marker() async {
    Hive.init(tempDir.path);
    final box = await Hive.openBox<String>(LegacyPlainMigration.markerBoxName);
    final v = box.get(LegacyPlainMigration.markerKey);
    await box.close();
    await Hive.close();
    return v;
  }

  Future<Map<String, dynamic>> registry() async {
    Hive.init(tempDir.path);
    final box = await Hive.openBox('box_cipher_registry');
    final out = Map<String, dynamic>.from(box.toMap());
    await box.close();
    await Hive.close();
    return out;
  }

  Future<bool> plainOpenSucceeds(String name) async {
    final copyDir = await Directory.systemTemp.createTemp('lifeos_y10c_c_');
    try {
      File('${tempDir.path}/$name.hive').copySync('${copyDir.path}/$name.hive');
      Hive.init(copyDir.path);
      try {
        final box = await Hive.openBox(name, crashRecovery: false);
        await box.close();
        return true;
      } catch (_) {
        return false;
      }
    } finally {
      await Hive.close();
      await copyDir.delete(recursive: true);
    }
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10c_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    EncryptedBoxOpener.debugAfterStagingClosed = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('a doğrulama başarısız: düz dosya durur, işaret ilerlemez', () async {
    await seedPlain([boxA, boxB]);
    final before = File('${tempDir.path}/$boxA.hive').readAsBytesSync();
    EncryptedBoxOpener.debugAfterStagingClosed = (n) async {
      if (n != boxA) return;
      final stage = await Hive.openBox<Map>(
        '${n}__enc',
        encryptionCipher: HiveAesCipher(testKey),
        crashRecovery: false,
      );
      // İçerik farklı, kayıt sayısı aynı: yalnız anahtar sayısı bakan
      // doğrulama bunu kaçırır.
      await stage.put('k1', {'id': 99, 'text': 'BOZUK'});
      await stage.close();
    };
    final pending = await run([boxA, boxB]);
    expect(pending, [boxA]);
    expect(
      File('${tempDir.path}/$boxA.hive').readAsBytesSync(),
      before,
      reason: 'düz kaynak aynen duruyor',
    );
    expect(rawContains(boxA, probe(boxA)), isTrue);
    expect(await marker(), isNull, reason: 'işaret ilerlemedi');
    final reg = await registry();
    expect(reg[boxA], isNot(true));
    expect(reg[boxB], true, reason: 'sağlam kutu göç etti');
  });

  test(
    'b yeniden başlatma: ikinci denemede tamam, kayıp 0, kalıntı yok',
    () async {
      await seedPlain([boxA]);
      EncryptedBoxOpener.debugAfterStagingClosed = (_) async =>
          throw StateError('simulated crash');
      expect(await run([boxA]), [boxA]);
      EncryptedBoxOpener.debugAfterStagingClosed = null;
      expect(await run([boxA]), isEmpty);
      expect(await marker(), LegacyPlainMigration.markerValue);
      expect(rawContains(boxA, probe(boxA)), isFalse);
      expect(File('${tempDir.path}/${boxA}__enc.hive').existsSync(), isFalse);
      Hive.init(tempDir.path);
      final box = await EncryptedBoxOpener.open<Map>(boxA);
      expect(box.toMap(), equals(sample(boxA)));
      await box.close();
      await Hive.close();
      // Üçüncü koşu idempotent.
      expect(await run([boxA]), isEmpty);
    },
  );

  test('c v1 işaretli ama düz kutusu kalmış kurulum göç edilir', () async {
    await seedPlain([boxA]);
    Hive.init(tempDir.path);
    final m = await Hive.openBox<String>(LegacyPlainMigration.markerBoxName);
    await m.put(
      LegacyPlainMigration.markerKey,
      LegacyPlainMigration.markerValue,
    );
    await m.close();
    await Hive.close();
    expect(rawContains(boxA, probe(boxA)), isTrue);
    expect(await run([boxA]), isEmpty);
    expect(rawContains(boxA, probe(boxA)), isFalse);
    expect((await registry())[boxA], true);
    expect(await marker(), LegacyPlainMigration.markerValue);
    Hive.init(tempDir.path);
    final box = await EncryptedBoxOpener.open<Map>(boxA);
    expect(box.toMap(), equals(sample(boxA)));
  });

  test('d anahtar yok: hiçbir şey yazılmaz ya da silinmez', () async {
    await seedPlain([boxA]);
    final before = File('${tempDir.path}/$boxA.hive').readAsBytesSync();
    expect(await run([boxA], keyAvailable: false), [boxA]);
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    expect(await run([boxA]), [boxA]);
    expect(File('${tempDir.path}/$boxA.hive').readAsBytesSync(), before);
    expect(File('${tempDir.path}/${boxA}__enc.hive').existsSync(), isFalse);
    expect(await marker(), isNull);
    expect((await registry()).containsKey(boxA), isFalse);
  });

  test(
    'e günlük kutuları: 1.6.1 düz veri göç eder, anahtarsız açma 0',
    () async {
      const logProbe = 'PROBE_LOG_YENI10C';
      const auditProbe = 'PROBE_AUDIT_YENI10C';
      Hive.init(tempDir.path);
      final logs = await Hive.openBox('app_health_logs');
      await logs.put('logs', [
        {
          'level': 'error',
          'message': 'category_unarchived',
          'data': {'title': logProbe},
        },
      ]);
      await logs.close();
      final audits = await Hive.openBox('conflict_audits');
      await audits.put('audits', [
        {
          'id': 'x',
          // One without a time counts as older than the limit and is cleared.
          'detectedAt': DateTime.now().toIso8601String(),
          'localSnapshot': {'note': auditProbe},
        },
      ]);
      await audits.close();
      await Hive.close();
      expect(rawContains('app_health_logs', logProbe), isTrue);

      await HiveService.initForTesting(
        tempDir.path,
        cipher: HiveAesCipher(testKey),
      );
      expect(HiveService.getRecentLogs(5).single['data']['title'], logProbe);
      expect(
        HiveService.readConflictAudits().single['localSnapshot']['note'],
        auditProbe,
      );
      await HiveService.appendLog({
        'level': 'error',
        'message': 'm',
        'data': {'title': '${logProbe}_NEW'},
      });
      await Hive.close();
      expect(rawContains('app_health_logs', logProbe), isFalse);
      expect(rawContains('app_health_logs', '${logProbe}_NEW'), isFalse);
      expect(rawContains('conflict_audits', auditProbe), isFalse);
      expect(await plainOpenSucceeds('app_health_logs'), isFalse);
      expect(await plainOpenSucceeds('conflict_audits'), isFalse);
    },
  );

  test(
    'f anahtar yokken şifreli günlük dosyası AÇILMAZ, baytlar aynı',
    () async {
      await HiveService.initForTesting(
        tempDir.path,
        cipher: HiveAesCipher(testKey),
      );
      await HiveService.appendLog({
        'level': 'error',
        'message': 'm',
        'data': {'title': 'PROBE_F_YENI10C'},
      });
      await Hive.close();
      final file = File('${tempDir.path}/app_health_logs.hive');
      final before = file.readAsBytesSync();
      expect(before, isNotEmpty);

      // Defterde kayıtlı: açılmaz.
      Hive.init(tempDir.path);
      expect(
        await LegacyPlainMigration.openLog(
          'app_health_logs',
          keyAvailable: false,
        ),
        isNull,
      );
      await Hive.close();
      expect(file.readAsBytesSync(), before);

      // Defter kaydı yok ama dosya şifreli: düz açış denemesi bozmaz, açılmaz.
      File('${tempDir.path}/box_cipher_registry.hive').deleteSync();
      Hive.init(tempDir.path);
      expect(
        await LegacyPlainMigration.openLog(
          'app_health_logs',
          keyAvailable: false,
        ),
        isNull,
      );
      await Hive.close();
      expect(file.readAsBytesSync(), before);

      // Anahtar dönünce içerik aynı (defter kaydı yeniden işlenir).
      Hive.init(tempDir.path);
      await EncryptedBoxOpener.registerExternallyEncrypted(['app_health_logs']);
      await Hive.close();
      await HiveService.initForTesting(
        tempDir.path,
        cipher: HiveAesCipher(testKey),
      );
      expect(
        HiveService.getRecentLogs(5).single['data']['title'],
        'PROBE_F_YENI10C',
      );
    },
  );

  test('g kapatma sonrası denetim yazımı kapalı kutuya gitmez', () async {
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
    await HiveService.closeForTransfer();
    // Kapalı kutuya yazma denemesi yakalanıp günlüğe düşer; hiç denenmemeli.
    final printed = <String>[];
    final oldPrint = debugPrint;
    debugPrint = (String? m, {int? wrapWidth}) => printed.add(m ?? '');
    try {
      // L2-132: the caller has to know that nothing was kept.
      expect(
        () => HiveService.appendConflictAudit({'id': 'kapali'}),
        throwsA(isA<HiveError>()),
      );
      HiveService.readConflictAudits();
    } finally {
      debugPrint = oldPrint;
    }
    expect(printed.where((m) => m.contains('conflict audit')), isEmpty);
    expect(HiveService.readConflictAudits(), isEmpty);
    await HiveService.initForTesting(
      tempDir.path,
      cipher: HiveAesCipher(testKey),
    );
    await HiveService.appendConflictAudit({'id': 'acik'});
    expect(HiveService.readConflictAudits().map((a) => a['id']), ['acik']);
  });
}
