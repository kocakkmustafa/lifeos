// YENİ-10 dilim 4: yeniden eşitleme yedeği düz `app_meta`dan şifreli
// `resync_backups` kutusuna göçer. Kanıt ham disk baytlarıyla.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 13 + 7) % 256);
  const probe = 'YEDEK_BASLIK_PROBE_YENI10D';
  final runs = <String, dynamic>{
    'run-1': {
      'at': 1700000000000,
      'records': {
        'tr1': {
          'kind': 'tracker',
          'record': {'id': 'tr1', 'title': probe, 'updatedAtEpochMs': 5},
        },
      },
    },
  };

  Future<void> boot({bool withKey = true}) async {
    EncryptedBoxOpener.debugCipherProvider = withKey
        ? () async => HiveAesCipher(testKey)
        : null;
    await HiveService.initForTesting(
      tempDir.path,
      cipher: withKey ? HiveAesCipher(testKey) : null,
    );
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

  Future<void> seedLegacy() async {
    await boot();
    await HiveService.updateScopedMeta({
      ResyncBackupStore.legacyMetaKey: runs,
      'syncStatus': 'idle',
    });
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10d_');
    ScopeService.setCurrentUserId(null);
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test(
    'a yedek yazımı şifreli kutuya gider; düz app_meta baytlarında yok',
    () async {
      await boot();
      await ResyncBackupStore.write(runs);
      expect(ResyncBackupStore.read(), runs);
      expect(
        HiveService.readScopedMeta().containsKey(
          ResyncBackupStore.legacyMetaKey,
        ),
        isFalse,
      );
      await Hive.close();
      expect(rawContains('app_meta', probe), isFalse);
      expect(File('${tempDir.path}/resync_backups.hive').existsSync(), isTrue);
      expect(rawContains('resync_backups', probe), isFalse);
      expect(rawContains('resync_backups', 'tr1'), isFalse);
    },
  );

  test('b eski meta yedeği taşınır: kayıp 0, düz kalıntı yok', () async {
    await seedLegacy();
    expect(rawContains('app_meta', probe), isTrue, reason: 'ön koşul');
    await boot(); // yeniden başlatma → göç
    expect(ResyncBackupStore.read(), runs);
    final meta = HiveService.readScopedMeta();
    expect(meta.containsKey(ResyncBackupStore.legacyMetaKey), isFalse);
    expect(meta['syncStatus'], 'idle');
    await Hive.close();
    expect(rawContains('app_meta', probe), isFalse);
    expect(rawContains('resync_backups', probe), isFalse);
  });

  test(
    'b2 yazma sonrası silme öncesi kesinti → yeniden başlatma idempotent',
    () async {
      await seedLegacy();
      await expectLater(
        ResyncBackupStore.migrateLegacy(
          readMeta: HiveService.readAppMeta,
          writeMeta: (_) async => throw StateError('kesinti'),
          compactMeta: () async {},
        ),
        throwsStateError,
      );
      expect(rawContains('app_meta', probe), isTrue);
      await boot();
      await boot();
      expect(ResyncBackupStore.read(), runs);
      await Hive.close();
      expect(rawContains('app_meta', probe), isFalse);
    },
  );

  test('b3 doğrulama başarısızsa eski kopya SİLİNMEZ', () async {
    await seedLegacy();
    var wrote = false;
    await ResyncBackupStore.migrateLegacy(
      readMeta: HiveService.readAppMeta,
      writeMeta: (_) async => wrote = true,
      compactMeta: () async {},
      readBack: (_) => {'x': 1},
    );
    expect(wrote, isFalse);
    expect(
      HiveService.readScopedMeta().containsKey(ResyncBackupStore.legacyMetaKey),
      isTrue,
    );
  });

  test('c anahtar yokken yazma/silme yok; okuma eski kopyaya düşer', () async {
    await seedLegacy();
    final before = File('${tempDir.path}/app_meta.hive').readAsBytesSync();
    await boot(withKey: false);
    expect(File('${tempDir.path}/resync_backups.hive').existsSync(), isFalse);
    await expectLater(ResyncBackupStore.write({'x': 1}), throwsStateError);
    expect(File('${tempDir.path}/resync_backups.hive').existsSync(), isFalse);
    expect(ResyncBackupStore.read(), runs); // salt okuma geri düşme
    expect(File('${tempDir.path}/app_meta.hive').readAsBytesSync(), before);
  });

  test(
    'e kaydı düşmüş kutu: anahtar kanıtlıyorsa açılışta geri alınır; kayıtsız '
    've açıcı anahtarsızsa AÇILMAZ; ikisinde de baytlar değişmez',
    () async {
      await boot();
      await ResyncBackupStore.write(runs);
      await boot(); // kayıtlı kutu yeniden başlatmada yine okunur
      expect(Hive.isBoxOpen(ResyncBackupStore.boxName), isTrue);
      expect(ResyncBackupStore.read(), runs);
      // Defter kaydını düşür (kayıtsız kutu).
      Future<void> forget() => Hive.box<dynamic>(
        'box_cipher_registry',
      ).delete(ResyncBackupStore.boxName);
      await forget();
      await Hive.close();
      final file = File('${tempDir.path}/resync_backups.hive');
      final before = file.readAsBytesSync();
      // L2-025: açılışta anahtar kutunun ilk satırını doğrular → kutu deftere
      // döner, yedek kaybolmuş görünmez.
      await boot();
      expect(
        await EncryptedBoxOpener.isCommitted(ResyncBackupStore.boxName),
        isTrue,
      );
      expect(ResyncBackupStore.read(), runs);
      expect(file.readAsBytesSync(), before);
      // Kutu gerçekten kapalı ve kayıtsızken geçici keychain hatası: açıcı
      // anahtarı alamaz (null).
      await Hive.box<dynamic>(ResyncBackupStore.boxName).close();
      await forget();
      expect(
        await EncryptedBoxOpener.isCommitted(ResyncBackupStore.boxName),
        isFalse,
      );
      expect(Hive.isBoxOpen(ResyncBackupStore.boxName), isFalse);
      EncryptedBoxOpener.debugCipherProvider = () async => null;
      await ResyncBackupStore.migrateLegacy(
        readMeta: HiveService.readAppMeta,
        writeMeta: (_) async {},
        compactMeta: () async {},
      );
      expect(Hive.isBoxOpen(ResyncBackupStore.boxName), isFalse);
      expect(ResyncBackupStore.read(), isNull);
      await expectLater(ResyncBackupStore.write({'x': 1}), throwsStateError);
      await Hive.close();
      expect(file.readAsBytesSync(), before);
    },
  );

  test('d hesap silmede yedek kutusu temizlenir', () async {
    await boot();
    await ResyncBackupStore.write(runs);
    await HiveService.clearAllUserData();
    expect(ResyncBackupStore.read(), isNull);
    expect(rawContains('resync_backups', probe), isFalse);
  });
}
