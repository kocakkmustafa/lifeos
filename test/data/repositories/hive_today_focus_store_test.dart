// LIFE-P0-04b + YENİ-10 dilim 5: odak alanı tercihi sahip kapsamlı ŞİFRELİ
// kutudadır (`today_focus`); eski `app_meta` değeri doğrula-sonra-sil ile
// taşınır; anahtar yokken yazma/silme yok; hesap silme kaydı siler.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';
import 'package:lifeos/data/repositories/hive_today_focus_store.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';

void main() {
  late Directory tempDir;
  const store = HiveTodayFocusStore();
  final key = List<int>.generate(32, (i) => (i * 7 + 3) % 256);

  Future<void> boot({bool withKey = true}) async {
    EncryptedBoxOpener.debugCipherProvider = withKey
        ? () async => HiveAesCipher(key)
        : null;
    await HiveService.initForTesting(
      tempDir.path,
      cipher: withKey ? HiveAesCipher(key) : null,
    );
  }

  Future<void> reboot({bool withKey = true}) async {
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await boot(withKey: withKey);
  }

  bool rawContains(String box, String needle) {
    final f = File('${tempDir.path}/$box.hive');
    if (!f.existsSync()) return false;
    return utf8
        .decode(f.readAsBytesSync(), allowMalformed: true)
        .contains(needle);
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_p04b_focus_');
    await boot();
    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await tempDir.delete(recursive: true);
  });

  test('eski kayıt (alan yok) boş küme okunur', () async {
    expect(await store.read(), isEmpty);
    await HiveService.updateScopedMeta({'baska': 1});
    expect(await store.read(), isEmpty);
  });

  test(
    'yaz/oku gidiş-dönüş; boş yazım kaydı kaldırır, diğer meta durur',
    () async {
      await HiveService.updateScopedMeta({'baska': 1});
      await store.write({TodayFocusArea.bills, TodayFocusArea.warranties});
      expect(await store.read(), {
        TodayFocusArea.bills,
        TodayFocusArea.warranties,
      });
      await store.write(const {});
      expect(await store.read(), isEmpty);
      expect(HiveService.readScopedMeta()['baska'], 1);
    },
  );

  test('sahip kapsamlı: B, A\'nın seçimini görmez', () async {
    await store.write({TodayFocusArea.appointments});
    ScopeService.setCurrentUserId('user-b');
    expect(await store.read(), isEmpty);
    ScopeService.setCurrentUserId('user-a');
    expect(await store.read(), {TodayFocusArea.appointments});
  });

  test('clearAllUserData odak tercihini temizler (eski yol)', () async {
    await store.write({TodayFocusArea.bills});
    ScopeService.setCurrentUserId('user-b');
    await store.write({TodayFocusArea.warranties});
    ScopeService.setCurrentUserId('user-a');

    await HiveService.clearAllUserData();

    expect(await store.read(), isEmpty);
  });

  // (d) yazım şifreli kutuya gider, app_meta'da yok.
  test(
    'd yazım today_focus kutusuna gider; app_meta baytlarında yok',
    () async {
      await store.write({TodayFocusArea.bills});
      expect(
        HiveService.readScopedMeta().containsKey(TodayFocusBox.legacyMetaKey),
        isFalse,
      );
      await Hive.close();
      expect(rawContains('app_meta', 'todayFocusAreas'), isFalse);
      expect(rawContains('app_meta', TodayFocusArea.bills.storageId), isFalse);
      expect(
        rawContains('today_focus', TodayFocusArea.bills.storageId),
        isFalse,
      );
      expect(File('${tempDir.path}/today_focus.hive').existsSync(), isTrue);
    },
  );

  // (d) göç: kayıp 0, kalıntı yok, kesinti sonrası yeniden başlatma idempotent.
  test(
    'd eski meta değeri taşınır: kayıp 0, kalıntı yok, idempotent',
    () async {
      await HiveService.updateScopedMeta({
        TodayFocusBox.legacyMetaKey: ['bill', 'warranty'],
      });
      ScopeService.setCurrentUserId('user-b');
      await HiveService.updateScopedMeta({
        TodayFocusBox.legacyMetaKey: ['appointment'],
      });
      await Hive.close();
      expect(rawContains('app_meta', 'warranty'), isTrue, reason: 'ön koşul');

      await reboot();
      ScopeService.setCurrentUserId('user-a');
      expect(await store.read(), {
        TodayFocusArea.bills,
        TodayFocusArea.warranties,
      });
      ScopeService.setCurrentUserId('user-b');
      expect(await store.read(), {TodayFocusArea.appointments});
      expect(
        HiveService.readScopedMeta().containsKey(TodayFocusBox.legacyMetaKey),
        isFalse,
      );
      await Hive.close();
      expect(rawContains('app_meta', 'warranty'), isFalse);
      expect(rawContains('app_meta', 'todayFocusAreas'), isFalse);

      await reboot();
      ScopeService.setCurrentUserId('user-a');
      expect(await store.read(), {
        TodayFocusArea.bills,
        TodayFocusArea.warranties,
      });
    },
  );

  test(
    'd doğrulama başarısızsa eski kopya SİLİNMEZ; okuma ona düşer',
    () async {
      await HiveService.updateScopedMeta({
        TodayFocusBox.legacyMetaKey: ['bill'],
      });
      await TodayFocusBox.migrateLegacy(
        readMeta: HiveService.readAppMeta,
        writeMeta: HiveService.writeAppMeta,
        compactMeta: () async {},
        readBack: (_) => null,
      );
      expect(HiveService.readScopedMeta()[TodayFocusBox.legacyMetaKey], [
        'bill',
      ]);
      expect(await store.read(), {TodayFocusArea.bills});
    },
  );

  // (e) anahtar yok → yazma/silme yok.
  test(
    'e anahtar yokken yazma fırlatır; eski kopya ve dosya dokunulmaz',
    () async {
      await HiveService.updateScopedMeta({
        TodayFocusBox.legacyMetaKey: ['bill'],
      });
      await reboot(withKey: false);
      ScopeService.setCurrentUserId('user-a');
      expect(await store.read(), {
        TodayFocusArea.bills,
      }, reason: 'okuma eski kopyadan, salt okuma');
      await expectLater(
        store.write({TodayFocusArea.warranties}),
        throwsStateError,
      );
      expect(HiveService.readScopedMeta()[TodayFocusBox.legacyMetaKey], [
        'bill',
      ]);
      expect(File('${tempDir.path}/today_focus.hive').existsSync(), isFalse);
    },
  );

  // (f) hesap silme kapsam temizliği.
  test('f clearScopeData odak kaydını siler; başka sahibinki kalır', () async {
    await store.write({TodayFocusArea.bills, TodayFocusArea.warranties});
    ScopeService.setCurrentUserId('user-b');
    await store.write({TodayFocusArea.appointments});

    final deleted = await HiveService.clearScopeData('user-a');
    expect(deleted, greaterThanOrEqualTo(1));

    ScopeService.setCurrentUserId('user-a');
    expect(await store.read(), isEmpty);
    await Hive.close();
    expect(rawContains('today_focus', 'warranty'), isFalse);
    await boot();
    ScopeService.setCurrentUserId('user-b');
    expect(await store.read(), {TodayFocusArea.appointments});
  });

  // LIFE-P0-06: bozuk saklama Bugün'ü düşürmez.
  test('bozuk kayıt: liste dışı tip ve bilinmeyen tür boş küme; '
      'karışık listede yalnız geçerli kimlikler kalır', () async {
    await store.write({TodayFocusArea.bills});
    expect(await store.read(), {TodayFocusArea.bills});
    final box = Hive.box<dynamic>(TodayFocusBox.boxName);

    for (final bad in <Object?>[
      'bills',
      42,
      true,
      {'bills': true},
      <Object?>['kesin-bilinmeyen-tur', 'baska-bilinmeyen'],
      <Object?>[
        1,
        null,
        2.5,
        {'x': 1},
      ],
    ]) {
      await box.put('user-a', bad);
      expect(await store.read(), isEmpty, reason: 'bozuk girdi: $bad');
    }

    await box.put('user-a', <Object?>[
      TodayFocusArea.warranties.storageId,
      'kesin-bilinmeyen-tur',
      7,
      null,
    ]);
    expect(await store.read(), {TodayFocusArea.warranties});

    await box.put('user-a', 'bozuk');
    await store.write({TodayFocusArea.appointments});
    expect(await store.read(), {TodayFocusArea.appointments});
  });
}
