// LIFE-P0-04b: odak alanı tercihi sahip kapsamlı Hive dilimidir; eski kayıtta
// alan yoksa boş, hesaplar birbirini görmez, silme (clearScopeData) onu temizler.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/hive_today_focus_store.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';

void main() {
  late Directory tempDir;
  const store = HiveTodayFocusStore();

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_p04b_focus_');
    await HiveService.initForTesting(tempDir.path);
    ScopeService.setCurrentUserId('user-a');
  });

  tearDown(() async {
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
      final meta = HiveService.readScopedMeta();
      expect(meta.containsKey(HiveTodayFocusStore.metaKey), isFalse);
      expect(meta['baska'], 1);
    },
  );

  test('sahip kapsamlı: B, A\'nın seçimini görmez', () async {
    await store.write({TodayFocusArea.appointments});
    ScopeService.setCurrentUserId('user-b');
    expect(await store.read(), isEmpty);
    ScopeService.setCurrentUserId('user-a');
    expect(await store.read(), {TodayFocusArea.appointments});
  });

  // Not: clearAllUserData üretimde çağrılmaz; hesap silmenin gerçek yolu
  // clearScopeData'dır (clear_scope_data_test odak silmeyi orada sınar).
  test('clearAllUserData odak tercihini temizler (eski yol)', () async {
    await store.write({TodayFocusArea.bills});
    ScopeService.setCurrentUserId('user-b');
    await store.write({TodayFocusArea.warranties});
    ScopeService.setCurrentUserId('user-a');

    await HiveService.clearAllUserData();

    expect(await store.read(), isEmpty);
    ScopeService.setCurrentUserId('user-b');
    expect(await store.read(), {TodayFocusArea.warranties});
  });

  // LIFE-P0-06: bozuk saklama (elle/eski sürüm/bozuk yedek) Bugün'ü düşürmez.
  test('bozuk kayıt: liste dışı tip ve bilinmeyen tür boş küme; '
      'karışık listede yalnız geçerli kimlikler kalır', () async {
    // Ön koşul: geçerli kayıt gerçekten okunuyor (test boşta yeşil değil).
    await store.write({TodayFocusArea.bills});
    expect(await store.read(), {TodayFocusArea.bills});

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
      await HiveService.updateScopedMeta({HiveTodayFocusStore.metaKey: bad});
      expect(
        HiveService.readScopedMeta()[HiveTodayFocusStore.metaKey],
        isNotNull,
        reason: 'bozuk değer gerçekten saklandı: $bad',
      );
      expect(await store.read(), isEmpty, reason: 'bozuk girdi: $bad');
    }

    await HiveService.updateScopedMeta({
      HiveTodayFocusStore.metaKey: <Object?>[
        TodayFocusArea.warranties.storageId,
        'kesin-bilinmeyen-tur',
        7,
        null,
      ],
    });
    expect(await store.read(), {TodayFocusArea.warranties});

    // Bozuk kayıt üzerine yazma yine çalışır.
    await HiveService.updateScopedMeta({HiveTodayFocusStore.metaKey: 'bozuk'});
    await store.write({TodayFocusArea.appointments});
    expect(await store.read(), {TodayFocusArea.appointments});
  });
}
