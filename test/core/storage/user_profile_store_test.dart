// YENİ-10 dilim 1: profil `app_meta`dan şifreli `user_profile` kutusuna göçer.
// Kanıt ham disk baytlarıyla: düz metin dizgisi dosyada aranır.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';

void main() {
  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 11 + 3) % 256);
  const blood = 'KAN_GRUBU_PROBE_YENI10A';
  const allergy = 'ALERJI_PROBE_YENI10A';
  final profile = <String, dynamic>{
    'bloodType': blood,
    'chronicConditions': [allergy],
    'heightCm': 181,
  };

  Future<void> boot() =>
      HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(testKey));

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
    await HiveService.writeAppMeta({'userProfile': profile, 'keep': 1});
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10a_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test(
    '1 göç sonrası ham baytlarda düz profil yok (app_meta + yeni kutu)',
    () async {
      await seedLegacy();
      expect(rawContains('app_meta', blood), isTrue, reason: 'ön koşul');
      await boot(); // yeniden başlatma → göç
      // LIFE-245: göç kapsamsız anahtara yazar; sahibi sahiplenmeyle belli olur.
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readUserProfile(), profile);
      expect(HiveService.readAppMeta()!.containsKey('userProfile'), isFalse);
      expect(HiveService.readAppMeta()!['keep'], 1);
      await Hive.close();
      expect(rawContains('app_meta', blood), isFalse);
      expect(rawContains('app_meta', allergy), isFalse);
      expect(File('${tempDir.path}/user_profile.hive').existsSync(), isTrue);
      expect(rawContains('user_profile', blood), isFalse);
      expect(rawContains('user_profile', allergy), isFalse);
    },
  );

  test(
    '2 yazma sonrası silme öncesi kesinti → yeniden başlatma: kayıp 0',
    () async {
      await seedLegacy();
      await expectLater(
        UserProfileStore.migrateFrom(
          readLegacy: () => HiveService.readAppMeta()!['userProfile'] == null
              ? null
              : Map<String, dynamic>.from(
                  HiveService.readAppMeta()!['userProfile'] as Map,
                ),
          deleteLegacy: () async => throw StateError('kesinti'),
        ),
        throwsStateError,
      );
      expect(HiveService.readAppMeta()!.containsKey('userProfile'), isTrue);
      await boot(); // yeniden başlatma
      await boot(); // ve bir kez daha (idempotent)
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readUserProfile(), profile);
      expect(HiveService.readAppMeta()!.containsKey('userProfile'), isFalse);
      await Hive.close();
      expect(rawContains('app_meta', blood), isFalse);
    },
  );

  test('3 doğrulama başarısızsa eski kopya SİLİNMEZ', () async {
    await seedLegacy();
    var deleted = false;
    await UserProfileStore.migrateFrom(
      readLegacy: () => Map<String, dynamic>.from(
        HiveService.readAppMeta()!['userProfile'] as Map,
      ),
      deleteLegacy: () async => deleted = true,
      readBack: () => {'bloodType': 'FARKLI'},
    );
    expect(deleted, isFalse);
    expect(HiveService.readAppMeta()!.containsKey('userProfile'), isTrue);
    expect(rawContains('app_meta', blood), isTrue);
  });

  // L2-018: 1.6.2 profili app_meta.scopes.<kapsam> diliminde tutar ve aynı
  // "sahiplenildi" işaretlerini koyar; 2.0 onu oradan almalıdır.
  Map<String, dynamic> from162(Map<String, dynamic> scopes) => {
    'profileStreakScopeAdopted': true,
    'profileStreakAdoptedBy': ScopeService.currentScope(),
    'scopes': scopes,
    'keep': 1,
  };

  test('L2-018: 1.6.2 profilleri hesap başına şifreli kutuya geçer; iki hesap '
      've misafir kendi profilini korur', () async {
    addTearDown(() => ScopeService.setCurrentUserId(null));
    const probe = 'BASKA_HESAP_PROBE';
    await boot();
    final guest = ScopeService.currentScope();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeAppMeta(
      from162({
        'hesap-a': {'userProfile': profile, 'x': 1},
        'hesap-b': {
          'userProfile': {'bloodType': '${probe}_B'},
        },
        guest: {
          'userProfile': {'bloodType': '${probe}_M'},
        },
      }),
    );
    await boot(); // 2.0 ilk açılış
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    for (var start = 0; start < 2; start++) {
      expect(HiveService.readUserProfile(), profile);
      expect(UserProfileStore.read(scope: 'hesap-b'), {
        'bloodType': '${probe}_B',
      });
      expect(UserProfileStore.read(scope: guest), {'bloodType': '${probe}_M'});
      final meta = HiveService.readAppMeta()!;
      expect(meta['keep'], 1);
      expect((meta['scopes'] as Map)['hesap-a'], {'x': 1});
      await boot(); // sonraki açılış bir şey değiştirmez
    }
    await Hive.close();
    expect(rawContains('app_meta', blood), isFalse);
    expect(rawContains('app_meta', probe), isFalse);
    expect(rawContains('user_profile', probe), isFalse);
  });

  test('L2-018: üst düzeyde kalmış daha eski kopya hesabın profilinin '
      'yerine geçmez', () async {
    final own = ScopeService.currentScope();
    await boot();
    await HiveService.writeAppMeta({
      ...from162({
        own: {'userProfile': profile},
      }),
      'userProfile': {'bloodType': 'ESKI'},
    });
    await boot();
    expect(HiveService.readUserProfile(), profile);
    expect(HiveService.readAppMeta()!['userProfile'], {'bloodType': 'ESKI'});
  });

  test('L2-018: silinen hesabın profili geri gelmez: ne taşınan ne üst '
      'düzeyde kalan eski kopya; başkasınınki kalır', () async {
    final own = ScopeService.currentScope();
    final other = {'bloodType': 'BASKA'};
    await boot();
    await HiveService.writeAppMeta({
      ...from162({
        own: {'userProfile': profile},
        'hesap-b': {'userProfile': other},
      }),
      'userProfile': {'bloodType': 'ESKI_KOPYA_PROBE'},
    });
    await boot();
    expect(HiveService.readUserProfile(), profile);
    await HiveService.clearScopeData('hesap-c');
    expect(HiveService.readAppMeta(), contains('userProfile'));
    await HiveService.clearScopeData(own);
    expect(HiveService.readUserProfile(), isNull);
    await boot();
    expect(HiveService.readUserProfile(), isNull);
    expect(UserProfileStore.read(scope: 'hesap-b'), other);
    await Hive.close();
    expect(rawContains('app_meta', 'ESKI_KOPYA_PROBE'), isFalse);
  });

  test('L2-018: bozuk dilim diğer hesapları durdurmaz', () async {
    final own = ScopeService.currentScope();
    await boot();
    await HiveService.writeAppMeta(
      from162({
        'bozuk': {
          'userProfile': {7: 'x'},
        },
        own: {'userProfile': profile},
      }),
    );
    await boot();
    expect(HiveService.readUserProfile(), profile);
  });

  test('L2-018: kutudaki farklı profil ezilmez, eski kopya silinmez', () async {
    final own = ScopeService.currentScope();
    await boot();
    await HiveService.writeUserProfile({'bloodType': 'YENI'});
    await HiveService.writeAppMeta(
      from162({
        own: {'userProfile': profile},
      }),
    );
    await boot();
    expect(HiveService.readUserProfile(), {'bloodType': 'YENI'});
    final scopes = HiveService.readAppMeta()!['scopes'] as Map;
    expect((scopes[own] as Map)['userProfile'], profile);
  });

  test('4 profil yokken göç hiçbir şey yazmaz', () async {
    await boot();
    await boot();
    expect(HiveService.readUserProfile(), isNull);
    expect(Hive.box<dynamic>(UserProfileStore.boxName).isEmpty, isTrue);
  });

  test(
    '6a göç başarısızken okuma eski kopyayı döndürür, app_meta değişmez',
    () async {
      await seedLegacy();
      // LIFE-245: eski kopya yalnız sahiplenen kapsama (misafir) görünür.
      await HiveService.writeAppMeta({
        'userProfile': profile,
        'keep': 1,
        'profileStreakAdoptedBy': 'guest',
      });
      final before = File('${tempDir.path}/app_meta.hive').readAsBytesSync();
      final metaBefore = Map<String, dynamic>.from(HiveService.readAppMeta()!);
      // Göç hiç çalışmadı: yeni kutu açık değil.
      await Hive.box<dynamic>(UserProfileStore.boxName).close();
      expect(Hive.isBoxOpen(UserProfileStore.boxName), isFalse);
      expect(HiveService.readUserProfile(), profile);
      // Kutu açık ama boş (göç ertelendi): yine eski kopya.
      await Hive.openBox<dynamic>(
        UserProfileStore.boxName,
        encryptionCipher: HiveAesCipher(testKey),
      );
      expect(HiveService.readUserProfile(), profile);
      expect(HiveService.readAppMeta(), metaBefore);
      expect(Hive.box<dynamic>(UserProfileStore.boxName).isEmpty, isTrue);
      expect(File('${tempDir.path}/app_meta.hive').readAsBytesSync(), before);
    },
  );

  test(
    '6b yeni kutuda profil varken bayat eski kopya değil yeni döner',
    () async {
      await boot();
      await HiveService.writeUserProfile(profile);
      await HiveService.writeAppMeta({
        'userProfile': {'bloodType': 'BAYAT_ESKI'},
      });
      expect(HiveService.readUserProfile(), profile);
    },
  );

  test('6c anahtar yokken göç hiçbir şey yazmaz/silmez', () async {
    // Anahtarsız test yolu (hive_service :389 koruması); üretim yolundaki
    // aynı koruma (:~287) bu ortamda ayrıca sürülemez.
    EncryptedBoxOpener.debugCipherProvider = null;
    await HiveService.initForTesting(tempDir.path);
    await HiveService.writeAppMeta({
      'userProfile': profile,
      'profileStreakAdoptedBy': 'guest',
    });
    await HiveService.initForTesting(tempDir.path);
    expect(HiveService.readAppMeta()!.containsKey('userProfile'), isTrue);
    expect(File('${tempDir.path}/user_profile.hive').existsSync(), isFalse);
    expect(HiveService.readUserProfile(), profile); // salt okuma geri düşme
  });

  test('5 hesap silmede yeni kutu temizlenir', () async {
    await boot();
    await HiveService.writeUserProfile(profile);
    expect(HiveService.readUserProfile(), profile);
    await HiveService.clearAllUserData();
    expect(HiveService.readUserProfile(), isNull);
    expect(File('${tempDir.path}/user_profile.hive').existsSync(), isFalse);
    expect(rawContains('user_profile', blood), isFalse);
  });
}
